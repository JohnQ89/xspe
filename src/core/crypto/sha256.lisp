;;;; sha256.lisp - SHA-256 (FIPS 180-4): hardware/software compression over guest memory.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; [FIPS180] 6.2: the eight working words H0-H7 start at the initial hash
;;;; value (SHA256-INIT); each 64-byte block of the padded message, read big
;;;; endian from the flat space, goes through 64 rounds with the constants
;;;; K0-K63 (SHA256-BLOCK / SHA256-BLOCKS). The padding (a 1 bit, zeros, the
;;;; length in bits as 64 bits) is the caller's: a device that hashes (Tegra's
;;;; SE) knows where its message ends. SHA256-MESSAGE hashes a whole message in
;;;; the flat space, its padding in the staging area. When a build-time planned
;;;; native DEFINSN kernel (src/core/crypto/shaplan.lisp, cmake/shahw.lisp) is
;;;; present, SHA256-BLOCKS runs all whole 64-byte blocks through host-code-run-mem
;;;; with zero runtime feature checks on native/fixed builds (or a single cached
;;;; bit-test on dynamic builds) and falls back cleanly to software Lisp otherwise.

(in-package :lib)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun sha256-primes (n)
    (let ((ps nil) (k 2))
      (loop while (< (length ps) n) do
        (when (loop for p in ps never (= 0 (mod k p))) (setq ps (append ps (list k))))
        (setq k (+ k 1)))
      ps))
  (defun sha256-iroot (x r)
    "the integer R-th root of X, rounded down"
    (let ((lo 0) (hi (+ x 1)))
      (loop while (< (+ lo 1) hi) do
        (let ((mid (floor (+ lo hi) 2)))
          (if (<= (expt mid r) x) (setq lo mid) (setq hi mid))))
      lo))
  (defun sha256-frac-root (p r)
    "the first 32 bits of the fractional part of P's R-th root"
    (ldb (byte 32 0) (sha256-iroot (* p (expt 2 (* 32 r))) r)))
  (defun sha256-k-list () (mapcar (lambda (p) (sha256-frac-root p 3)) (sha256-primes 64)))
  (defun sha256-h-list () (mapcar (lambda (p) (sha256-frac-root p 2)) (sha256-primes 8))))

(declaim (type (simple-array (unsigned-byte 32) (64)) *sha256-k*)
         (type (simple-array (unsigned-byte 32) (8)) *sha256-h0*)
         (type (simple-array (unsigned-byte 32) (64)) *sha256-w*)
         (type (simple-array (unsigned-byte 32) (8)) *sha256-msg*)
         (type u32 *sha256-hw-kind* *sha256-hw-req* *sha256-hw-len* *sha256-hw-pad*
               *sha256-hw-epoch* *sha256-hw-entry*)
         (type (simple-array (unsigned-byte 8) (4096)) *sha256-hw-code*)
         (type (simple-array (unsigned-byte 8) (240)) *sha256-hw-state*)
         (type (simple-array (unsigned-byte 8) (16)) *sha256-hw-aux*))
(defparameter *sha256-k* (make-array 64 :element-type '(unsigned-byte 32) :initial-contents (sha256-k-list)))
(defparameter *sha256-h0* (make-array 8 :element-type '(unsigned-byte 32) :initial-contents (sha256-h-list)))
(defparameter *sha256-w* (make-array 64 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *sha256-msg* (make-array 8 :element-type '(unsigned-byte 32) :initial-element 0))
(defvar *sha256-hw-kind* 0)
(defvar *sha256-hw-req* 0)
(defvar *sha256-hw-len* 0)
(defvar *sha256-hw-pad* 0)
(defvar *sha256-hw-code* (make-array 4096 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *sha256-hw-epoch* #xFFFFFFFF)
(defparameter *sha256-hw-entry* #xFFFFFFFF)
(defparameter *sha256-hw-state* (make-array 240 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *sha256-hw-aux* (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))

(defmacro sha256-rotr (x k) `(wrap 32 (logior (ash ,x (- ,k)) (ash ,x (- 32 ,k)))))

(defun sha256-init (h)
  "H, eight words, set to the initial hash value"
  (declare (type (simple-array (unsigned-byte 32) (8)) h))
  (dotimes (i 8) (setf (aref h i) (aref *sha256-h0* i)))
  nil)

(defun sha256-block-sw (h ea)
  "Compress one 64-byte block at flat EA into H in software."
  (declare (type (simple-array (unsigned-byte 32) (8)) h) (type u32 ea))
  (let ((w *sha256-w*))
    (dotimes (i 16)
      (setf (aref w i) (mem-read 32 (+ ea (* 4 i)) :be)))
    (loop for i of-type u32 from 16 below 64 do
      (let* ((x (aref w (- i 15))) (y (aref w (- i 2)))
             (s0 (logxor (sha256-rotr x 7) (sha256-rotr x 18) (ash x -3)))
             (s1 (logxor (sha256-rotr y 17) (sha256-rotr y 19) (ash y -10))))
        (declare (type u32 x y s0 s1))
        (setf (aref w i) (wrap 32 (+ (aref w (- i 16)) s0 (aref w (- i 7)) s1)))))
    (let ((a (aref h 0)) (b (aref h 1)) (c (aref h 2)) (d (aref h 3))
          (e (aref h 4)) (f (aref h 5)) (g (aref h 6)) (hh (aref h 7)))
      (declare (type u32 a b c d e f g hh))
      (dotimes (i 64)
        (let* ((s1 (logxor (sha256-rotr e 6) (sha256-rotr e 11) (sha256-rotr e 25)))
               (ch (logxor (logand e f) (logand (logxor e #xFFFFFFFF) g)))
               (t1 (wrap 32 (+ hh s1 ch (aref *sha256-k* i) (aref w i))))
               (s0 (logxor (sha256-rotr a 2) (sha256-rotr a 13) (sha256-rotr a 22)))
               (maj (logxor (logand a b) (logand a c) (logand b c)))
               (t2 (wrap 32 (+ s0 maj))))
          (declare (type u32 s1 ch t1 s0 maj t2))
          (setq hh g g f f e e (wrap 32 (+ d t1)) d c c b b a a (wrap 32 (+ t1 t2)))))
      (setf (aref h 0) (wrap 32 (+ (aref h 0) a)) (aref h 1) (wrap 32 (+ (aref h 1) b))
            (aref h 2) (wrap 32 (+ (aref h 2) c)) (aref h 3) (wrap 32 (+ (aref h 3) d))
            (aref h 4) (wrap 32 (+ (aref h 4) e)) (aref h 5) (wrap 32 (+ (aref h 5) f))
            (aref h 6) (wrap 32 (+ (aref h 6) g)) (aref h 7) (wrap 32 (+ (aref h 7) hh)))))
  nil)

(defun sha256-blocks-sw (h ea nblocks)
  "Compress NBLOCKS consecutive 64-byte blocks at flat EA into H in software."
  (declare (type (simple-array (unsigned-byte 32) (8)) h) (type u32 ea nblocks))
  (dotimes (b nblocks)
    (sha256-block-sw h (+ ea (* 64 b))))
  nil)

(defun sha256-blocks-hw (h ea nblocks)
  "Attempt to run the compiled native SHA-256 kernel on NBLOCKS 64-byte blocks at guest EA ->
   1 if executed in hardware (updating H in place), 0 to fall back to software."
  (declare (type (simple-array (unsigned-byte 32) (8)) h) (type u32 ea nblocks))
  (when (or (= *sha256-hw-kind* 0) (= nblocks 0) (= *sha256-hw-len* 0))
    (return-from sha256-blocks-hw 0))
  (unless (sha-hw-gate-ok-p *sha256-hw-kind* *sha256-hw-req*)
    (return-from sha256-blocks-hw 0))
  (let ((ep (host-code-epoch-kern)))
    (declare (type u32 ep))
    (when (/= ep *sha256-hw-epoch*)
      (setq *sha256-hw-entry* #xFFFFFFFF *sha256-hw-epoch* ep)))
  (let ((entry *sha256-hw-entry*))
    (declare (type u32 entry))
    (when (= entry #xFFFFFFFF)
      (setq entry (host-code-commit-kern *sha256-hw-code* *sha256-hw-len*))
      (when (= entry #xFFFFFFFF) (return-from sha256-blocks-hw 0))
      (setq *sha256-hw-entry* entry))
    (dotimes (i 8)
      (let ((w (aref h i)) (o (* 4 i)))
        (declare (type u32 w o))
        (setf (aref *sha256-hw-state* o) (logand w #xFF)
              (aref *sha256-hw-state* (+ o 1)) (logand (ash w -8) #xFF)
              (aref *sha256-hw-state* (+ o 2)) (logand (ash w -16) #xFF)
              (aref *sha256-hw-state* (+ o 3)) (ash w -24))))
    (let ((ok (host-code-run-mem entry ea (ash nblocks 2) *sha256-hw-state* *sha256-hw-aux*)))
      (declare (type u32 ok))
      (when (= ok 1)
        (dotimes (i 8)
          (let ((o (* 4 i)))
            (declare (type u32 o))
            (setf (aref h i)
                  (logior (the u32 (aref *sha256-hw-state* o))
                          (ash (the u32 (aref *sha256-hw-state* (+ o 1))) 8)
                          (ash (the u32 (aref *sha256-hw-state* (+ o 2))) 16)
                          (ash (the u32 (aref *sha256-hw-state* (+ o 3))) 24))))))
      ok)))

(defun sha256-blocks (h ea nblocks)
  "Compress NBLOCKS consecutive 64-byte blocks at flat EA into H (hardware if available, else SW)."
  (declare (type (simple-array (unsigned-byte 32) (8)) h) (type u32 ea nblocks))
  (when (> nblocks 0)
    (when (= (sha256-blocks-hw h ea nblocks) 0)
      (sha256-blocks-sw h ea nblocks)))
  nil)

(defun sha256-block (h ea)
  "the 64-byte block at flat EA compressed into H"
  (declare (type (simple-array (unsigned-byte 32) (8)) h) (type u32 ea))
  (sha256-blocks h ea 1))

(defun sha256-message-sw (ea n out)
  "Software SHA-256 of the N bytes at flat EA, its 32 bytes to OUT."
  (declare (type u32 ea n out))
  (let* ((h *sha256-msg*) (whole (ash n -6)) (left (logand n 63)) (top *stage-top*) (tail (stage-alloc 128))
         (blocks (if (< left 56) 1 2)) (bits (ash (the u64 n) 3)))
    (declare (type u32 whole left top tail blocks) (type u64 bits))
    (sha256-init h)
    (when (> whole 0) (sha256-blocks-sw h ea whole))
    (dotimes (i 128) (mem-write 8 (+ tail i) 0))
    (dotimes (i left) (mem-write 8 (+ tail i) (mem-read 8 (+ ea (ash whole 6) i))))
    (mem-write 8 (+ tail left) #x80)
    (dotimes (i 8) (mem-write 8 (- (+ tail (* 64 blocks)) 1 i) (ldb (byte 8 (* 8 i)) bits)))
    (sha256-blocks-sw h tail blocks)
    (dotimes (i 8)
      (dotimes (k 4) (mem-write 8 (+ out (* 4 i) k) (ldb (byte 8 (- 24 (* 8 k))) (aref h i)))))
    (setq *stage-top* top)
    nil))

(defun sha256-message (ea n out)
  "the SHA-256 of the N bytes at flat EA, its 32 bytes to OUT"
  (declare (type u32 ea n out))
  (let* ((h *sha256-msg*) (whole (ash n -6)) (left (logand n 63)) (top *stage-top*) (tail (stage-alloc 128))
         (blocks (if (< left 56) 1 2)) (bits (ash (the u64 n) 3)))
    (declare (type u32 whole left top tail blocks) (type u64 bits))
    (sha256-init h)
    (when (> whole 0) (sha256-blocks h ea whole))
    (dotimes (i 128) (mem-write 8 (+ tail i) 0))
    (dotimes (i left) (mem-write 8 (+ tail i) (mem-read 8 (+ ea (ash whole 6) i))))
    (mem-write 8 (+ tail left) #x80)
    (dotimes (i 8) (mem-write 8 (- (+ tail (* 64 blocks)) 1 i) (ldb (byte 8 (* 8 i)) bits)))
    (sha256-blocks h tail blocks)
    (dotimes (i 8)
      (dotimes (k 4) (mem-write 8 (+ out (* 4 i) k) (ldb (byte 8 (- 24 (* 8 k))) (aref h i)))))
    (setq *stage-top* top)
    nil))
