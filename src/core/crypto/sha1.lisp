;;;; sha1.lisp - SHA-1 (FIPS 180-4): compile-time helpers and runtime hardware/software compression.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Compile-time helpers (SHA1-BYTES, STRING-OCTETS, SHA1-HEX) derive names from
;;;; digests (src/sys/ps3/lv2/nid.lisp). Runtime SHA1-INIT / SHA1-BLOCKS /
;;;; SHA1-BLOCK / SHA1-MESSAGE compress guest memory through a build-time planned
;;;; native DEFINSN kernel (src/core/crypto/shaplan.lisp, cmake/shahw.lisp) with
;;;; clean fallback to software Lisp.

(in-package :lib)

(eval-when (:compile-toplevel :load-toplevel :execute)

  (defun sha1-rotl (x k)
    (logand #xFFFFFFFF (logior (ash x k) (ash x (- k 32)))))

  (defun sha1-bytes (bytes)
    "The SHA-1 digest of BYTES (a list of octets), as a list of 20 octets."
    (let* ((len (length bytes))
           (bits (* 8 len))
           (pad (mod (- 55 len) 64))
           (msg (append bytes (list #x80) (make-list pad :initial-element 0)
                        (loop for i from 7 downto 0 collect (ldb (byte 8 (* 8 i)) bits))))
           (h0 #x67452301) (h1 #xEFCDAB89) (h2 #x98BADCFE) (h3 #x10325476) (h4 #xC3D2E1F0)
           (w (make-array 80 :initial-element 0)))
      (loop while msg do
        (dotimes (i 16)
          (setf (aref w i) (logior (ash (pop msg) 24) (ash (pop msg) 16) (ash (pop msg) 8) (pop msg))))
        (loop for i from 16 below 80 do
          (setf (aref w i) (sha1-rotl (logxor (aref w (- i 3)) (aref w (- i 8))
                                              (aref w (- i 14)) (aref w (- i 16)))
                                      1)))
        (let ((a h0) (b h1) (c h2) (d h3) (e h4))
          (dotimes (i 80)
            (multiple-value-bind (f k)
                (cond ((< i 20) (values (logior (logand b c) (logand (logxor b #xFFFFFFFF) d)) #x5A827999))
                      ((< i 40) (values (logxor b c d) #x6ED9EBA1))
                      ((< i 60) (values (logior (logand b c) (logand b d) (logand c d)) #x8F1BBCDC))
                      (t (values (logxor b c d) #xCA62C1D6)))
              (let ((tmp (logand #xFFFFFFFF (+ (sha1-rotl a 5) f e k (aref w i)))))
                (setq e d d c c (sha1-rotl b 30) b a a tmp))))
          (setq h0 (logand #xFFFFFFFF (+ h0 a)) h1 (logand #xFFFFFFFF (+ h1 b))
                h2 (logand #xFFFFFFFF (+ h2 c)) h3 (logand #xFFFFFFFF (+ h3 d))
                h4 (logand #xFFFFFFFF (+ h4 e)))))
      (loop for h in (list h0 h1 h2 h3 h4)
            append (loop for s from 24 downto 0 by 8 collect (ldb (byte 8 s) h)))))

  (defun string-octets (string)
    "The octets of an ASCII STRING, as a list."
    (map 'list #'char-code string))

  (defun sha1-hex (string)
    "The SHA-1 digest of the ASCII STRING as 40 lower-case hex digits."
    (format nil "~(~{~2,'0X~}~)" (sha1-bytes (string-octets string)))))

;;; ---- shared once-probed dynamic feature cache (used ONLY when (host-dynamic-p :cpu)) ----
;;;
;;; Cached bitmask *SHA-HW-CAPS*:
;;;   bit 31 (#x80000000): probe completed
;;;   bit 0  (#x1):        CPUID kind 1 SHA extension (leaf 7 subleaf 0 EBX[29])
;;;   bit 1  (#x2):        CPUID kind 1 SSSE3 (leaf 1 ECX[9])
;;;   bit 2  (#x4):        AUXV  kind 2 SHA-1 extension (HWCAP bit 5)
;;;   bit 3  (#x8):        AUXV  kind 2 SHA-2 extension (HWCAP bit 6)

(declaim (type u32 *sha-hw-caps*))
(defparameter *sha-hw-caps* 0)

(defun sha-hw-init-caps ()
  "Probe host SHA capabilities once and cache them into *SHA-HW-CAPS* (dynamic builds only)."
  (let ((caps #x80000000))
    (declare (type u32 caps))
    (when (= (host-cpuid-ok) 1)
      (when (and (>= (host-cpuid 0 0 0) 7)
                 (= (ldb (byte 1 29) (host-cpuid 7 0 1)) 1))
        (setq caps (logior caps 1)))
      (when (= (ldb (byte 1 9) (host-cpuid 1 0 2)) 1)
        (setq caps (logior caps 2))))
    (when (= (host-auxv-ok) 1)
      (let ((hw (host-auxv-hwcap 0)))
        (declare (type u64 hw))
        (when (= (ldb (byte 1 5) hw) 1) (setq caps (logior caps 4)))
        (when (= (ldb (byte 1 6) hw) 1) (setq caps (logior caps 8)))))
    (setq *sha-hw-caps* caps)
    caps))

(defun sha-hw-caps-match-p (kind req)
  "Single cached bit-test against *SHA-HW-CAPS* (probing once if uninitialized)."
  (declare (type u32 kind req))
  (let ((caps *sha-hw-caps*))
    (declare (type u32 caps))
    (when (= caps 0) (setq caps (sha-hw-init-caps)))
    (let ((need (cond ((= kind 1) req)
                      ((= kind 2) (ash req 2))
                      (t #xFFFFFFFF))))
      (declare (type u32 need))
      (and (/= need #xFFFFFFFF) (= (logand caps need) need)))))

(defmacro sha-hw-gate-ok-p (kind req)
  "Zero runtime check for native/fixed CPU builds; single cached bit-test for dynamic builds."
  (host-model-case :cpu
    (:dynamic `(sha-hw-caps-match-p ,kind ,req))
    (t t)))

;;; ---- runtime SHA-1 state and native kernel tables ------------------------------------

(declaim (type u32 *sha1-hw-kind* *sha1-hw-req* *sha1-hw-len* *sha1-hw-pad*
               *sha1-hw-epoch* *sha1-hw-entry*)
         (type (simple-array (unsigned-byte 8) (4096)) *sha1-hw-code*)
         (type (simple-array (unsigned-byte 8) (240)) *sha1-hw-state*)
         (type (simple-array (unsigned-byte 8) (16)) *sha1-hw-aux*)
         (type (simple-array (unsigned-byte 32) (80)) *sha1-rt-w*)
         (type (simple-array (unsigned-byte 32) (5)) *sha1-rt-msg*))
(defvar *sha1-hw-kind* 0)
(defvar *sha1-hw-req* 0)
(defvar *sha1-hw-len* 0)
(defvar *sha1-hw-pad* 0)
(defvar *sha1-hw-code* (make-array 4096 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *sha1-hw-epoch* #xFFFFFFFF)
(defparameter *sha1-hw-entry* #xFFFFFFFF)
(defparameter *sha1-hw-state* (make-array 240 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *sha1-hw-aux* (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *sha1-rt-w* (make-array 80 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *sha1-rt-msg* (make-array 5 :element-type '(unsigned-byte 32) :initial-element 0))

(defmacro sha1-rt-rotl (x k) `(wrap 32 (logior (ash ,x ,k) (ash ,x (- ,k 32)))))

(defun sha1-init (h)
  "H, five words, set to the FIPS 180-4 SHA-1 initial hash value."
  (declare (type (simple-array (unsigned-byte 32) (5)) h))
  (setf (aref h 0) #x67452301 (aref h 1) #xEFCDAB89 (aref h 2) #x98BADCFE
        (aref h 3) #x10325476 (aref h 4) #xC3D2E1F0)
  nil)

(defun sha1-block-sw (h ea)
  "Compress one 64-byte block at guest EA into H in software."
  (declare (type (simple-array (unsigned-byte 32) (5)) h) (type u32 ea))
  (let ((w *sha1-rt-w*))
    (dotimes (i 16)
      (setf (aref w i) (mem-read 32 (+ ea (* 4 i)) :be)))
    (loop for i of-type u32 from 16 below 80 do
      (setf (aref w i)
            (sha1-rt-rotl (logxor (aref w (- i 3)) (aref w (- i 8))
                                  (aref w (- i 14)) (aref w (- i 16)))
                          1)))
    (let ((a (aref h 0)) (b (aref h 1)) (c (aref h 2)) (d (aref h 3)) (e (aref h 4)))
      (declare (type u32 a b c d e))
      (dotimes (i 80)
        (let* ((f (cond ((< i 20) (logior (logand b c) (logand (logxor b #xFFFFFFFF) d)))
                        ((< i 40) (logxor b c d))
                        ((< i 60) (logior (logand b c) (logand b d) (logand c d)))
                        (t (logxor b c d))))
               (k (cond ((< i 20) #x5A827999) ((< i 40) #x6ED9EBA1)
                        ((< i 60) #x8F1BBCDC) (t #xCA62C1D6)))
               (tmp (wrap 32 (+ (sha1-rt-rotl a 5) f e k (aref w i)))))
          (declare (type u32 f k tmp))
          (setq e d d c c (sha1-rt-rotl b 30) b a a tmp)))
      (setf (aref h 0) (wrap 32 (+ (aref h 0) a))
            (aref h 1) (wrap 32 (+ (aref h 1) b))
            (aref h 2) (wrap 32 (+ (aref h 2) c))
            (aref h 3) (wrap 32 (+ (aref h 3) d))
            (aref h 4) (wrap 32 (+ (aref h 4) e)))))
  nil)

(defun sha1-blocks-sw (h ea nblocks)
  "Compress NBLOCKS consecutive 64-byte blocks at guest EA into H in software."
  (declare (type (simple-array (unsigned-byte 32) (5)) h) (type u32 ea nblocks))
  (dotimes (b nblocks)
    (sha1-block-sw h (+ ea (* 64 b))))
  nil)

(defun sha1-blocks-hw (h ea nblocks)
  "Attempt to run the compiled native SHA-1 kernel on NBLOCKS 64-byte blocks at guest EA ->
   1 if executed in hardware (updating H in place), 0 to fall back to software."
  (declare (type (simple-array (unsigned-byte 32) (5)) h) (type u32 ea nblocks))
  (when (or (= *sha1-hw-kind* 0) (= nblocks 0) (= *sha1-hw-len* 0))
    (return-from sha1-blocks-hw 0))
  (unless (sha-hw-gate-ok-p *sha1-hw-kind* *sha1-hw-req*)
    (return-from sha1-blocks-hw 0))
  (let ((ep (host-code-epoch-kern)))
    (declare (type u32 ep))
    (when (/= ep *sha1-hw-epoch*)
      (setq *sha1-hw-entry* #xFFFFFFFF *sha1-hw-epoch* ep)))
  (let ((entry *sha1-hw-entry*))
    (declare (type u32 entry))
    (when (= entry #xFFFFFFFF)
      (setq entry (host-code-commit-kern *sha1-hw-code* *sha1-hw-len*))
      (when (= entry #xFFFFFFFF) (return-from sha1-blocks-hw 0))
      (setq *sha1-hw-entry* entry))
    (dotimes (i 5)
      (let ((w (aref h i)) (o (* 4 i)))
        (declare (type u32 w o))
        (setf (aref *sha1-hw-state* o) (logand w #xFF)
              (aref *sha1-hw-state* (+ o 1)) (logand (ash w -8) #xFF)
              (aref *sha1-hw-state* (+ o 2)) (logand (ash w -16) #xFF)
              (aref *sha1-hw-state* (+ o 3)) (ash w -24))))
    (let ((ok (host-code-run-mem entry ea (ash nblocks 2) *sha1-hw-state* *sha1-hw-aux*)))
      (declare (type u32 ok))
      (when (= ok 1)
        (dotimes (i 5)
          (let ((o (* 4 i)))
            (declare (type u32 o))
            (setf (aref h i)
                  (logior (the u32 (aref *sha1-hw-state* o))
                          (ash (the u32 (aref *sha1-hw-state* (+ o 1))) 8)
                          (ash (the u32 (aref *sha1-hw-state* (+ o 2))) 16)
                          (ash (the u32 (aref *sha1-hw-state* (+ o 3))) 24))))))
      ok)))

(defun sha1-blocks (h ea nblocks)
  "Compress NBLOCKS consecutive 64-byte blocks at guest EA into H (hardware if available, else SW)."
  (declare (type (simple-array (unsigned-byte 32) (5)) h) (type u32 ea nblocks))
  (when (> nblocks 0)
    (when (= (sha1-blocks-hw h ea nblocks) 0)
      (sha1-blocks-sw h ea nblocks)))
  nil)

(defun sha1-block (h ea)
  "Compress one 64-byte block at guest EA into H."
  (declare (type (simple-array (unsigned-byte 32) (5)) h) (type u32 ea))
  (sha1-blocks h ea 1))

(defun sha1-message-sw (ea n out)
  "Software SHA-1 of the N bytes at guest EA, writing its 20-byte digest to OUT."
  (declare (type u32 ea n out))
  (let* ((h *sha1-rt-msg*) (whole (ash n -6)) (left (logand n 63)) (top *stage-top*) (tail (stage-alloc 128))
         (blocks (if (< left 56) 1 2)) (bits (ash (the u64 n) 3)))
    (declare (type u32 whole left top tail blocks) (type u64 bits))
    (sha1-init h)
    (when (> whole 0) (sha1-blocks-sw h ea whole))
    (dotimes (i 128) (mem-write 8 (+ tail i) 0))
    (dotimes (i left) (mem-write 8 (+ tail i) (mem-read 8 (+ ea (ash whole 6) i))))
    (mem-write 8 (+ tail left) #x80)
    (dotimes (i 8) (mem-write 8 (- (+ tail (* 64 blocks)) 1 i) (ldb (byte 8 (* 8 i)) bits)))
    (sha1-blocks-sw h tail blocks)
    (dotimes (i 5)
      (dotimes (k 4) (mem-write 8 (+ out (* 4 i) k) (ldb (byte 8 (- 24 (* 8 k))) (aref h i)))))
    (setq *stage-top* top)
    nil))

(defun sha1-message (ea n out)
  "SHA-1 of the N bytes at guest EA, writing its 20-byte digest to OUT."
  (declare (type u32 ea n out))
  (let* ((h *sha1-rt-msg*) (whole (ash n -6)) (left (logand n 63)) (top *stage-top*) (tail (stage-alloc 128))
         (blocks (if (< left 56) 1 2)) (bits (ash (the u64 n) 3)))
    (declare (type u32 whole left top tail blocks) (type u64 bits))
    (sha1-init h)
    (when (> whole 0) (sha1-blocks h ea whole))
    (dotimes (i 128) (mem-write 8 (+ tail i) 0))
    (dotimes (i left) (mem-write 8 (+ tail i) (mem-read 8 (+ ea (ash whole 6) i))))
    (mem-write 8 (+ tail left) #x80)
    (dotimes (i 8) (mem-write 8 (- (+ tail (* 64 blocks)) 1 i) (ldb (byte 8 (* 8 i)) bits)))
    (sha1-blocks h tail blocks)
    (dotimes (i 5)
      (dotimes (k 4) (mem-write 8 (+ out (* 4 i) k) (ldb (byte 8 (- 24 (* 8 k))) (aref h i)))))
    (setq *stage-top* top)
    nil))
