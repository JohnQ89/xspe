;;;; crc-modes.lisp - runtime CRC-32 (IEEE), CRC-32C (Castagnoli), and GHASH (NIST SP 800-38D).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Guest-memory CRC-32, CRC-32C, and GHASH in the static Lisp subset (docs/lisp.md):
;;;;   - Native hardware kernels generated at build time from core:crc-plan / core:ghash-plan
;;;;     (<build>/gen/crchwpl.lisp, loaded before this file) are committed and invoked via
;;;;     host-code-commit-kern / host-code-run-mem.
;;;;   - Native / fixed-model builds (*crc-hw-static* = 1) emit ZERO runtime CPU feature checks
;;;;     (unconditional dispatch straight to the planned kernel).
;;;;   - Dynamic / portable builds (*crc-hw-static* = 0) probe host CPU features ONCE at startup
;;;;     into a single cached bitmask *crc-hw-caps* (never probing on the hot path), gating
;;;;     dispatch with a single cached bit-test.
;;;;   - When hardware kernels are unavailable (ctil --eval, DOS, or missing host feature),
;;;;     CRC-32 / CRC-32C use an 8x256 slicing-by-8 table derived at transpile time from
;;;;     core:crc32-slice8-table, and GHASH uses a 4-bit Shoup table over GF(2^128).

(in-package :lib)

;;; ---- compile-time static vs dynamic dispatch switch -----------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *crc-hw-static* 0
    "1 on native / fixed-model builds (zero runtime feature check); 0 on dynamic/portable builds."))

;;; ---- transpile-time folding constants and slicing-by-8 tables -------------------------------

(declaim (type (simple-array (unsigned-byte 8) (240)) *crc32-fold-rk* *crc32c-fold-rk* *ghash-hw-rk*)
         (type (simple-array u32 (2048)) *crc32-s8* *crc32c-s8*)
         (type (simple-array (unsigned-byte 8) (16)) *crc-hw-iv* *ghash-state* *ghash-h* *ghash-blk*)
         (type (simple-array u64 (16)) *ghash-sw-hi* *ghash-sw-lo*)
         (type (simple-array u32 (16)) *ghash-red-tbl*))

(defvar *crc32-fold-rk*  (crc32-fold-table #x104C11DB7))
(defvar *crc32c-fold-rk* (crc32-fold-table #x11EDC6F41))
(defvar *crc32-s8*       (crc32-slice8-table #xEDB88320))
(defvar *crc32c-s8*      (crc32-slice8-table #x82F63B78))

(defparameter *crc-hw-iv*    (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
;; the kernel's running value, in and out: each thread its own, as guest threads and the presenter check memory at once
(define-tls *crc-hw-iv*)
(defparameter *ghash-state*  (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *ghash-h*      (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *ghash-blk*    (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *ghash-hw-rk*  (make-array 240 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *ghash-sw-hi*  (make-array 16 :element-type 'u64 :initial-element 0))
(defparameter *ghash-sw-lo*  (make-array 16 :element-type 'u64 :initial-element 0))

;; 4-bit GF(2^128) reduction table for Shoup's 4-bit method (x^128 + x^7 + x^2 + x + 1, #xE100..00).
(defvar *ghash-red-tbl*
  (let ((v (make-array 16 :element-type 'u32 :initial-element 0)))
    (dotimes (i 16 v)
      (let ((r 0))
        (dotimes (b 4)
          (when (logbitp b i)
            (setq r (logxor r (ash #xE100 (- (- 3 b)))))))
        (setf (aref v i) (logand r #xFFFF))))))

;;; ---- pre-generated native kernel descriptors (populated by <build>/gen/crchwpl.lisp) --------

(declaim (type u32 *crc-hw-kind* *crc-hw-epoch* *crc-hw-caps-probed* *crc-hw-caps*
               *crc32-hw-req* *crc32-hw-width* *crc32-hw-pad* *crc32-hw-len*
               *crc32c-hw-req* *crc32c-hw-width* *crc32c-hw-pad* *crc32c-hw-len*
               *ghash-hw-req* *ghash-hw-width* *ghash-hw-pad* *ghash-hw-len*
               *ghash-key-ready*)
         (type u64 *ghash-mul-hi* *ghash-mul-lo*)
         (type (simple-array (unsigned-byte 8) (4096))
               *crc32-hw-code* *crc32c-hw-code* *ghash-hw-code*)
         (type (simple-array u32 (3)) *crc-hw-entry*))

(defvar *crc-hw-kind* 0)
(defvar *crc32-hw-req* 0)
(defvar *crc32-hw-width* 0)
(defvar *crc32-hw-pad* 0)
(defvar *crc32-hw-len* 0)
(defvar *crc32-hw-code* (make-array 4096 :element-type '(unsigned-byte 8) :initial-element 0))

(defvar *crc32c-hw-req* 0)
(defvar *crc32c-hw-width* 0)
(defvar *crc32c-hw-pad* 0)
(defvar *crc32c-hw-len* 0)
(defvar *crc32c-hw-code* (make-array 4096 :element-type '(unsigned-byte 8) :initial-element 0))

(defvar *ghash-hw-req* 0)
(defvar *ghash-hw-width* 0)
(defvar *ghash-hw-pad* 0)
(defvar *ghash-hw-len* 0)
(defvar *ghash-hw-code* (make-array 4096 :element-type '(unsigned-byte 8) :initial-element 0))

(defparameter *crc-hw-epoch* #xFFFFFFFF)
(defparameter *crc-hw-caps-probed* 0)
(defparameter *crc-hw-caps* 0)
(defparameter *crc-hw-entry* (make-array 3 :element-type 'u32 :initial-element #xFFFFFFFF))
(defparameter *ghash-key-ready* 0)
(defparameter *ghash-mul-hi* 0)
(defparameter *ghash-mul-lo* 0)

;;; ---- one-shot startup capability probe (used ONLY on dynamic/portable builds) ---------------

(defun crc-hw-probe-caps ()
  "Probe host CPU crypto capabilities ONCE into *crc-hw-caps* for dynamic/portable builds.
   Kind 1 bitmask: bit0=CLMUL+SSSE3, bit1=AVX+XCR0, bit2=256b-CLMUL+AVX2+AVX+XCR0,
                   bit3=HW-CRC32C, bit4=512b-CLMUL+AVX512F+AVX512BW+XCR0[#xE6].
   Kind 2 bitmask: bit0=HWCAP[4] (PMULL), bit1=HWCAP[7] (CRC32)."
  (let ((caps 0))
    (declare (type u32 caps))
    (cond
      ((= *crc-hw-kind* 1)
       (when (= (host-cpuid-ok) 1)
         (let ((max-leaf (host-cpuid 0 0 0))
               (ecx1 (host-cpuid 1 0 2))
               (xcr0 0)
               (avx-ok 0))
           (declare (type u32 max-leaf ecx1 avx-ok) (type u64 xcr0))
           (when (and (= (ldb (byte 1 1) ecx1) 1) (= (ldb (byte 1 9) ecx1) 1))
             (setq caps (logior caps 1)))
           (when (= (ldb (byte 1 20) ecx1) 1)
             (setq caps (logior caps 8)))
           (when (and (= (ldb (byte 1 28) ecx1) 1)
                      (= (ldb (byte 1 27) ecx1) 1))
             (setq xcr0 (host-xgetbv0))
             (when (= (logand xcr0 6) 6)
               (setq avx-ok 1 caps (logior caps 2))))
           (when (and (= avx-ok 1) (>= max-leaf 7))
             (let ((ebx7 (host-cpuid 7 0 1))
                   (ecx7 (host-cpuid 7 0 2)))
               (declare (type u32 ebx7 ecx7))
               (when (and (= (ldb (byte 1 5) ebx7) 1)
                          (= (ldb (byte 1 10) ecx7) 1))
                 (setq caps (logior caps 4))
                 (when (and (= (ldb (byte 1 16) ebx7) 1)
                            (= (ldb (byte 1 30) ebx7) 1)
                            (= (logand xcr0 #xE6) #xE6))
                   (setq caps (logior caps 16)))))))))
      ((= *crc-hw-kind* 2)
       (when (= (host-auxv-ok) 1)
         (let ((h1 (host-auxv-hwcap 0)))
           (declare (type u64 h1))
           (when (= (ldb (byte 1 4) h1) 1) (setq caps (logior caps 1)))
           (when (= (ldb (byte 1 7) h1) 1) (setq caps (logior caps 2)))))))
    (setq *crc-hw-caps* caps *crc-hw-caps-probed* 1)
    caps))

(defun crc-hw-dynamic-ok-p (req)
  "Dynamic/portable single-bit-test feature check against cached *crc-hw-caps* (probed once)."
  (declare (type u32 req))
  (when (= *crc-hw-caps-probed* 0) (crc-hw-probe-caps))
  (if (= (logand *crc-hw-caps* req) req) 1 0))

;; Native / fixed-model builds (*crc-hw-static* = 1) expand to constant 1 (ZERO runtime check);
;; dynamic/portable builds (*crc-hw-static* = 0) perform a single cached bit-test.
(defmacro crc-hw-gate-ok (req)
  (if (and (boundp '*crc-hw-static*) (= *crc-hw-static* 1))
      1
      `(crc-hw-dynamic-ok-p ,req)))

(defun crc-hw-commit-slot (slot)
  "Return committed host code entry for SLOT (0=CRC32, 1=CRC32C, 2=GHASH), or #xFFFFFFFF."
  (declare (type u32 slot))
  (let ((ep (host-code-epoch-kern)))
    (declare (type u32 ep))
    (when (/= ep *crc-hw-epoch*)
      (setf (aref *crc-hw-entry* 0) #xFFFFFFFF
            (aref *crc-hw-entry* 1) #xFFFFFFFF
            (aref *crc-hw-entry* 2) #xFFFFFFFF
            *crc-hw-epoch* ep)))
  (let ((entry (aref *crc-hw-entry* slot)))
    (declare (type u32 entry))
    (when (= entry #xFFFFFFFF)
      (setq entry
            (cond ((and (= slot 0) (> *crc32-hw-len* 0))
                   (host-code-commit-kern *crc32-hw-code* *crc32-hw-len*))
                  ((and (= slot 1) (> *crc32c-hw-len* 0))
                   (host-code-commit-kern *crc32c-hw-code* *crc32c-hw-len*))
                  ((and (= slot 2) (> *ghash-hw-len* 0))
                   (host-code-commit-kern *ghash-hw-code* *ghash-hw-len*))
                  (t #xFFFFFFFF)))
      (when (/= entry #xFFFFFFFF)
        (setf (aref *crc-hw-entry* slot) entry)))
    entry))

;;; ---- Slicing-by-8 software CRC-32 & CRC-32C -------------------------------------------------

(defmacro crc-slice8-update-body (tbl crc ea n)
  `(let ((c (wrap 32 (logxor ,crc #xFFFFFFFF)))
         (p ,ea)
         (rem ,n))
     (declare (type u32 c p rem))
     ;; 8 bytes per iteration using 8x256 slicing-by-8 table
     (loop while (>= rem 8) do
       (let* ((w0 (logxor c (mem-read 32 p :le)))
              (w1 (mem-read 32 (+ p 4) :le)))
         (declare (type u32 w0 w1))
         (setq c (logxor (aref ,tbl (+ 1792 (logand w0 #xFF)))
                         (aref ,tbl (+ 1536 (logand (ash w0 -8) #xFF)))
                         (aref ,tbl (+ 1280 (logand (ash w0 -16) #xFF)))
                         (aref ,tbl (+ 1024 (ash w0 -24)))
                         (aref ,tbl (+ 768  (logand w1 #xFF)))
                         (aref ,tbl (+ 512  (logand (ash w1 -8) #xFF)))
                         (aref ,tbl (+ 256  (logand (ash w1 -16) #xFF)))
                         (aref ,tbl (ash w1 -24)))
               p (+ p 8)
               rem (- rem 8))))
     ;; Byte-by-byte tail (0..7 bytes) using slice 0
     (loop while (> rem 0) do
       (setq c (logxor (aref ,tbl (logand (logxor c (mem-read 8 p)) #xFF))
                       (ash c -8))
             p (+ p 1)
             rem (- rem 1)))
     (wrap 32 (logxor c #xFFFFFFFF))))

(defun crc32-update-sw (crc ea n)
  "Software slicing-by-8 incremental IEEE CRC-32 (reflected #xEDB88320, pre/post inverted)."
  (declare (type u32 crc ea n))
  (crc-slice8-update-body *crc32-s8* crc ea n))

(defun crc32-sw (ea n)
  "Software slicing-by-8 IEEE CRC-32 of N bytes at guest EA."
  (declare (type u32 ea n))
  (crc32-update-sw 0 ea n))

(defun crc32c-update-sw (crc ea n)
  "Software slicing-by-8 incremental Castagnoli CRC-32C (reflected #x82F63B78, pre/post inverted)."
  (declare (type u32 crc ea n))
  (crc-slice8-update-body *crc32c-s8* crc ea n))

(defun crc32c-sw (ea n)
  "Software slicing-by-8 Castagnoli CRC-32C of N bytes at guest EA."
  (declare (type u32 ea n))
  (crc32c-update-sw 0 ea n))

;;; ---- Hardware-accelerated CRC-32 & CRC-32C dispatch -----------------------------------------

(defun crc32-hw-run (slot req rk init-state ea blocks)
  "Run committed CRC hardware kernel SLOT over BLOCKS full 16-byte blocks at EA.
   Updates *crc-hw-iv*[0..3] with the new raw (non-inverted) 32-bit CRC and returns 1, or 0 to fall back."
  (declare (type u32 slot req init-state ea blocks)
           (type (simple-array (unsigned-byte 8) (240)) rk))
  (when (or (= *crc-hw-kind* 0) (= blocks 0)) (return-from crc32-hw-run 0))
  (when (= (crc-hw-gate-ok req) 0) (return-from crc32-hw-run 0))
  (let ((entry (crc-hw-commit-slot slot)))
    (declare (type u32 entry))
    (when (= entry #xFFFFFFFF) (return-from crc32-hw-run 0))
    (setf (aref *crc-hw-iv* 0) (logand init-state #xFF)
          (aref *crc-hw-iv* 1) (logand (ash init-state -8) #xFF)
          (aref *crc-hw-iv* 2) (logand (ash init-state -16) #xFF)
          (aref *crc-hw-iv* 3) (ash init-state -24))
    (host-code-run-mem entry ea blocks rk *crc-hw-iv*)))

(defun crc32-hw-iv-u32 ()
  (logior (the u32 (aref *crc-hw-iv* 0))
          (ash (the u32 (aref *crc-hw-iv* 1)) 8)
          (ash (the u32 (aref *crc-hw-iv* 2)) 16)
          (ash (the u32 (aref *crc-hw-iv* 3)) 24)))

(defun crc32-update (crc ea n)
  "Incremental IEEE CRC-32 (#xEDB88320, pre/post inverted) of N bytes at guest EA starting from CRC."
  (declare (type u32 crc ea n))
  (let ((blocks (ash n -4))
        (c crc)
        (done 0))
    (declare (type u32 blocks c done))
    (when (and (> blocks 0)
               (= (crc32-hw-run 0 *crc32-hw-req* *crc32-fold-rk*
                                (wrap 32 (logxor crc #xFFFFFFFF)) ea blocks)
                  1))
      (setq c (wrap 32 (logxor (crc32-hw-iv-u32) #xFFFFFFFF))
            done (ash blocks 4)))
    (if (< done n)
        (crc32-update-sw c (+ ea done) (- n done))
        c)))

(defun crc32 (ea n)
  "The CRC-32 of the N bytes at EA, as zip and gzip check their members: the reflected
   polynomial EDB88320h, kept and given back inverted [APPNOTE 4.4.7]."
  (declare (type u32 ea n))
  (crc32-update 0 ea n))

(defun crc32c-update (crc ea n)
  "Incremental Castagnoli CRC-32C (#x82F63B78, pre/post inverted) of N bytes at guest EA starting from CRC."
  (declare (type u32 crc ea n))
  (let ((blocks (ash n -4))
        (c crc)
        (done 0))
    (declare (type u32 blocks c done))
    (when (and (> blocks 0)
               (= (crc32-hw-run 1 *crc32c-hw-req* *crc32c-fold-rk*
                                (wrap 32 (logxor crc #xFFFFFFFF)) ea blocks)
                  1))
      (setq c (wrap 32 (logxor (crc32-hw-iv-u32) #xFFFFFFFF))
            done (ash blocks 4)))
    (if (< done n)
        (crc32c-update-sw c (+ ea done) (- n done))
        c)))

(defun crc32c (ea n)
  "Castagnoli CRC-32C (#x82F63B78, pre/post inverted) of N bytes at guest EA."
  (declare (type u32 ea n))
  (crc32c-update 0 ea n))

;; the build's kernel alone, for a caller that has a faster way than the tables where there is none
(defun crc32c-kernel (ea n)
  "the CRC-32C of the N bytes at guest EA by the build's kernel, and 1; 0 and 0 when it did not run: no kernel, a CPU
   without its instructions, or memory that is not in one piece"
  (declare (type u32 ea n))
  (let ((blocks (ash n -4)))
    (declare (type u32 blocks))
    (if (and (> blocks 0) (= (crc32-hw-run 1 *crc32c-hw-req* *crc32c-fold-rk* #xFFFFFFFF ea blocks) 1))
        (let ((c (wrap 32 (logxor (crc32-hw-iv-u32) #xFFFFFFFF))) (done (ash blocks 4)))
          (declare (type u32 c done))
          (values (if (< done n) (crc32c-update-sw c (+ ea done) (- n done)) c) 1))
        (values 0 0))))

;;; ---- GHASH over GF(2^128) (NIST SP 800-38D, x^128 + x^7 + x^2 + x + 1) ----------------------

(defun ghash-pack-be64 (arr off)
  (declare (type (simple-array (unsigned-byte 8) (16)) arr) (type u32 off))
  (logior (ash (the u64 (aref arr off)) 56)
          (ash (the u64 (aref arr (+ off 1))) 48)
          (ash (the u64 (aref arr (+ off 2))) 40)
          (ash (the u64 (aref arr (+ off 3))) 32)
          (ash (the u64 (aref arr (+ off 4))) 24)
          (ash (the u64 (aref arr (+ off 5))) 16)
          (ash (the u64 (aref arr (+ off 6))) 8)
          (the u64 (aref arr (+ off 7)))))

(defun ghash-unpack-be64 (arr off v)
  (declare (type (simple-array (unsigned-byte 8) (16)) arr) (type u32 off) (type u64 v))
  (setf (aref arr off)       (ldb (byte 8 56) v)
        (aref arr (+ off 1)) (ldb (byte 8 48) v)
        (aref arr (+ off 2)) (ldb (byte 8 40) v)
        (aref arr (+ off 3)) (ldb (byte 8 32) v)
        (aref arr (+ off 4)) (ldb (byte 8 24) v)
        (aref arr (+ off 5)) (ldb (byte 8 16) v)
        (aref arr (+ off 6)) (ldb (byte 8 8) v)
        (aref arr (+ off 7)) (ldb (byte 8 0) v))
  nil)

(defun ghash-put-rk-u64-le (off v)
  (declare (type u32 off) (type u64 v))
  (dotimes (i 8)
    (setf (aref *ghash-hw-rk* (+ off i)) (ldb (byte 8 (* 8 i)) v)))
  nil)

(defun ghash-gf128-mul-u64 (xhi xlo yhi ylo)
  "Exact NIST SP 800-38D GF(2^128) product of (XHI:XLO) and (YHI:YLO) -> *ghash-mul-hi*/*ghash-mul-lo*."
  (declare (type u64 xhi xlo yhi ylo))
  (let ((zhi 0) (zlo 0) (vhi yhi) (vlo ylo))
    (declare (type u64 zhi zlo vhi vlo))
    ;; Upper 64 bits of X (x^0 .. x^63)
    (dotimes (i 64)
      (when (= (logand (ash xhi (- (- 63 i))) 1) 1)
        (setq zhi (logxor zhi vhi) zlo (logxor zlo vlo)))
      (let ((lsb (logand vlo 1))
            (carry (logand vhi 1)))
        (declare (type u64 lsb carry))
        (setq vlo (logior (ash vlo -1) (ash carry 63))
              vhi (logxor (ash vhi -1) (if (= lsb 1) #xE100000000000000 0)))))
    ;; Lower 64 bits of X (x^64 .. x^127)
    (dotimes (i 64)
      (when (= (logand (ash xlo (- (- 63 i))) 1) 1)
        (setq zhi (logxor zhi vhi) zlo (logxor zlo vlo)))
      (let ((lsb (logand vlo 1))
            (carry (logand vhi 1)))
        (declare (type u64 lsb carry))
        (setq vlo (logior (ash vlo -1) (ash carry 63))
              vhi (logxor (ash vhi -1) (if (= lsb 1) #xE100000000000000 0)))))
    (setq *ghash-mul-hi* zhi *ghash-mul-lo* zlo))
  nil)

(defun ghash-store-rk-power (slot hi lo)
  "Store mul_x_ref(HI:LO) in little-endian 128-bit format at *ghash-hw-rk* slot SLOT (0..7)."
  (declare (type u32 slot) (type u64 hi lo))
  (let* ((carry (ash hi -63))
         (nhi (wrap 64 (logior (ash hi 1) (ash lo -63))))
         (nlo (wrap 64 (ash lo 1))))
    (declare (type u64 carry nhi nlo))
    (when (= carry 1)
      (setq nhi (logxor nhi #xC200000000000000)
            nlo (logxor nlo 1)))
    (ghash-put-rk-u64-le (* 16 slot) nlo)
    (ghash-put-rk-u64-le (+ (* 16 slot) 8) nhi))
  nil)

(defun ghash-build-tables ()
  "Populate 4-bit Shoup SW table (*ghash-sw-hi*/lo) and HW power table (*ghash-hw-rk*: H^8..H^1 + masks)."
  (let ((hhi (ghash-pack-be64 *ghash-h* 0))
        (hlo (ghash-pack-be64 *ghash-h* 8)))
    (declare (type u64 hhi hlo))
    ;; 4-bit Shoup table: entry [8] = H, [4] = H*x, [2] = H*x^2, [1] = H*x^3; remaining by XOR
    (setf (aref *ghash-sw-hi* 0) 0 (aref *ghash-sw-lo* 0) 0
          (aref *ghash-sw-hi* 8) hhi (aref *ghash-sw-lo* 8) hlo)
    (let ((i 4))
      (declare (type u32 i))
      (loop while (> i 0) do
        (let* ((phi (aref *ghash-sw-hi* (* 2 i)))
               (plo (aref *ghash-sw-lo* (* 2 i)))
               (lsb (logand plo 1))
               (carry (logand phi 1)))
          (declare (type u64 phi plo lsb carry))
          (setf (aref *ghash-sw-lo* i) (logior (ash plo -1) (ash carry 63))
                (aref *ghash-sw-hi* i) (logxor (ash phi -1) (if (= lsb 1) #xE100000000000000 0))))
        (setq i (ash i -1))))
    (let ((i 2))
      (declare (type u32 i))
      (loop while (< i 16) do
        (dotimes (j i)
          (setf (aref *ghash-sw-hi* (+ i j)) (logxor (aref *ghash-sw-hi* i) (aref *ghash-sw-hi* j))
                (aref *ghash-sw-lo* (+ i j)) (logxor (aref *ghash-sw-lo* i) (aref *ghash-sw-lo* j))))
        (setq i (* i 2))))
    ;; Hardware power table: slots 7..0 hold mul_x_ref(H^1) .. mul_x_ref(H^8)
    (let ((phi hhi) (plo hlo))
      (declare (type u64 phi plo))
      (dotimes (k 8)
        (ghash-store-rk-power (- 7 k) phi plo)
        (when (< k 7)
          (ghash-gf128-mul-u64 phi plo hhi hlo)
          (setq phi *ghash-mul-hi* plo *ghash-mul-lo*))))
    ;; bswap128 mask duplicated across 32 bytes at rk+128..159
    (dotimes (lane 2)
      (dotimes (b 16)
        (setf (aref *ghash-hw-rk* (+ 128 (* 16 lane) b)) (- 15 b))))
    ;; Gueron reduction polynomial #xC200000000000000 duplicated at rk+160..175
    (ghash-put-rk-u64-le 160 #xC200000000000000)
    (ghash-put-rk-u64-le 168 #xC200000000000000))
  (setq *ghash-key-ready* 1)
  nil)

(defun ghash-set-key (ea)
  "Load 16-byte GHASH subkey H from guest EA (cached when unchanged) and reset state to 0."
  (declare (type u32 ea))
  (let ((same *ghash-key-ready*))
    (declare (type u32 same))
    (dotimes (i 16)
      (let ((b (mem-read 8 (+ ea i))))
        (when (/= b (aref *ghash-h* i))
          (setq same 0)
          (setf (aref *ghash-h* i) b))))
    (when (= same 0) (ghash-build-tables)))
  (dotimes (i 16) (setf (aref *ghash-state* i) 0))
  nil)

(defun ghash-reset ()
  "Zero the 16-byte GHASH state while keeping the current key H."
  (dotimes (i 16) (setf (aref *ghash-state* i) 0))
  nil)

(defun ghash-mul-block-sw (xhi xlo)
  "Multiply 128-bit state (XHI:XLO) by H using 4-bit Shoup table -> *ghash-mul-hi*/*ghash-mul-lo*."
  (declare (type u64 xhi xlo))
  (let ((zhi 0) (zlo 0))
    (declare (type u64 zhi zlo))
    ;; Process nibbles from LSB (bit 0 of xlo) to MSB (bit 60 of xhi)
    (dotimes (nib 16)
      (let* ((idx (logand (ash xlo (- (* nib 4))) #xF))
             (rem (logand zlo #xF)))
        (declare (type u32 idx rem))
        (setq zlo (logior (ash zlo -4) (ash (logand zhi #xF) 60))
              zhi (logxor (ash zhi -4) (ash (the u64 (aref *ghash-red-tbl* rem)) 48)))
        (setq zhi (logxor zhi (aref *ghash-sw-hi* idx))
              zlo (logxor zlo (aref *ghash-sw-lo* idx)))))
    (dotimes (nib 16)
      (let* ((idx (logand (ash xhi (- (* nib 4))) #xF))
             (rem (logand zlo #xF)))
        (declare (type u32 idx rem))
        (setq zlo (logior (ash zlo -4) (ash (logand zhi #xF) 60))
              zhi (logxor (ash zhi -4) (ash (the u64 (aref *ghash-red-tbl* rem)) 48)))
        (setq zhi (logxor zhi (aref *ghash-sw-hi* idx))
              zlo (logxor zlo (aref *ghash-sw-lo* idx)))))
    (setq *ghash-mul-hi* zhi *ghash-mul-lo* zlo))
  nil)

(defun ghash-update-sw (ea n)
  "Software 4-bit Shoup-table GHASH update over N bytes at guest EA (zero-padding a partial final block)."
  (declare (type u32 ea n))
  (let ((yhi (ghash-pack-be64 *ghash-state* 0))
        (ylo (ghash-pack-be64 *ghash-state* 8))
        (p ea)
        (rem n))
    (declare (type u64 yhi ylo) (type u32 p rem))
    (loop while (>= rem 16) do
      (let ((xhi (logxor yhi (mem-read 64 p :be)))
            (xlo (logxor ylo (mem-read 64 (+ p 8) :be))))
        (declare (type u64 xhi xlo))
        (ghash-mul-block-sw xhi xlo)
        (setq yhi *ghash-mul-hi* ylo *ghash-mul-lo* p (+ p 16) rem (- rem 16))))
    (when (> rem 0)
      (dotimes (i 16)
        (setf (aref *ghash-blk* i) (if (< i rem) (mem-read 8 (+ p i)) 0)))
      (let ((xhi (logxor yhi (ghash-pack-be64 *ghash-blk* 0)))
            (xlo (logxor ylo (ghash-pack-be64 *ghash-blk* 8))))
        (declare (type u64 xhi xlo))
        (ghash-mul-block-sw xhi xlo)
        (setq yhi *ghash-mul-hi* ylo *ghash-mul-lo*)))
    (ghash-unpack-be64 *ghash-state* 0 yhi)
    (ghash-unpack-be64 *ghash-state* 8 ylo))
  nil)

(defun ghash-hw-run (ea blocks)
  "Run committed native GHASH kernel over BLOCKS full 16-byte blocks at EA -> 1 if ran, 0 to fall back."
  (declare (type u32 ea blocks))
  (when (or (= *crc-hw-kind* 0) (= blocks 0)) (return-from ghash-hw-run 0))
  (when (= (crc-hw-gate-ok *ghash-hw-req*) 0) (return-from ghash-hw-run 0))
  (let ((entry (crc-hw-commit-slot 2)))
    (declare (type u32 entry))
    (when (= entry #xFFFFFFFF) (return-from ghash-hw-run 0))
    (host-code-run-mem entry ea blocks *ghash-hw-rk* *ghash-state*)))

(defun ghash-update (ea n)
  "Update *ghash-state* with N bytes at guest EA using native CLMUL kernel when available,
   falling back to 4-bit Shoup software table (and zero-padding any partial final block)."
  (declare (type u32 ea n))
  (let ((blocks (ash n -4))
        (done 0))
    (declare (type u32 blocks done))
    (when (and (> blocks 0) (= (ghash-hw-run ea blocks) 1))
      (setq done (ash blocks 4))
      (when (= done n) (return-from ghash-update nil)))
    (when (< done n)
      (ghash-update-sw (+ ea done) (- n done))))
  nil)

(defun ghash-finish (out-ea)
  "Write the 16-byte GHASH digest to guest memory at OUT-EA."
  (declare (type u32 out-ea))
  (dotimes (i 16) (mem-write 8 (+ out-ea i) (aref *ghash-state* i)))
  nil)

(defun ghash (key-ea ea n out-ea)
  "One-shot GHASH of N bytes at EA under 16-byte key H at KEY-EA -> 16-byte digest at OUT-EA."
  (declare (type u32 key-ea ea n out-ea))
  (ghash-set-key key-ea)
  (ghash-update ea n)
  (ghash-finish out-ea)
  nil)

(defun ghash-sw (key-ea ea n out-ea)
  "One-shot software GHASH of N bytes at EA under 16-byte key H at KEY-EA -> 16-byte digest at OUT-EA."
  (declare (type u32 key-ea ea n out-ea))
  (ghash-set-key key-ea)
  (ghash-update-sw ea n)
  (ghash-finish out-ea)
  nil)
