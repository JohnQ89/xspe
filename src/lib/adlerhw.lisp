;;;; adlerhw.lisp - SIMD-accelerated guest-memory Adler-32 with 8-byte parallel SW fallback.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Guest-memory Adler-32 in the static Lisp subset (docs/lisp.md):
;;;;   - Native SIMD kernel generated at build time from core:adler-plan
;;;;     (<build>/gen/adlerhwpl.lisp, loaded before this file) is committed and invoked
;;;;     via host-code-commit-kern / host-code-run-mem.
;;;;   - Native / fixed-model builds (*adler-hw-static* = 1) emit ZERO runtime CPU feature
;;;;     checks (unconditional dispatch straight to the planned kernel).
;;;;   - Dynamic / portable builds (*adler-hw-static* = 0) probe host CPU features ONCE
;;;;     at startup into a single cached u64 bitmask *adler-hw-caps* (never probing on the
;;;;     hot path), gating dispatch with a single cached bit-test.
;;;;   - When hardware kernels are unavailable (ctil --eval, DOS, missing host feature, or
;;;;     short buffers < 64 bytes), falls back to the 8-byte parallel pure-Lisp SW path.

(in-package :lib)

;;; ---- compile-time static vs dynamic dispatch switch -----------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *adler-hw-static* 0
    "1 on native / fixed-model builds (zero runtime feature check); 0 on dynamic/portable builds."))

;;; ---- transpile-time weight constants (240-byte rk table) ------------------------------------
;;; Layout shared by all host SIMD kernels:
;;;   [  0.. 63]: wt64     = [64, 63, ..., 1]  (u8/s8, 512-bit ZMM weights)
;;;   [ 64.. 95]: wt32     = [32, 31, ..., 1]  (u8/s8, 256-bit YMM weights; [64..79] & [80..95] for 128-bit 2x)
;;;   [ 80.. 95]: wt16     = [16, 15, ..., 1]  (alias of upper half of wt32, 128-bit XMM / tail weights)
;;;   [ 96..159]: ones16   = 32x u16 LE value 1 (for PMADDWD / VPMADDWD)
;;;   [160..175]: ones8    = 16x u8 value 1     (for UDOT byte sum)
;;;   [176..207]: wt16_u16 = [16, 15, ..., 1] as 16x u16 LE (for ARMv8.0 UMLAL/UMLAL2)
;;;   [208..239]: zero padding

(declaim (type (simple-array (unsigned-byte 8) (240)) *adler32-hw-rk*)
         (type (simple-array (unsigned-byte 8) (16)) *adler-hw-iv*))

(defvar *adler32-hw-rk*
  (let ((v (make-array 240 :element-type '(unsigned-byte 8) :initial-element 0)))
    (dotimes (i 64) (setf (aref v i) (- 64 i)))
    (dotimes (i 32) (setf (aref v (+ 64 i)) (- 32 i)))
    (dotimes (i 32)
      (setf (aref v (+ 96 (* 2 i))) 1
            (aref v (+ 97 (* 2 i))) 0))
    (dotimes (i 16) (setf (aref v (+ 160 i)) 1))
    (dotimes (i 16)
      (setf (aref v (+ 176 (* 2 i))) (- 16 i)
            (aref v (+ 177 (* 2 i))) 0))
    v))

(defparameter *adler-hw-iv* (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))

;;; ---- pre-generated native kernel descriptor (populated by <build>/gen/adlerhwpl.lisp) -------

(declaim (type u32 *adler-hw-kind* *adler-hw-epoch* *adler-hw-caps-probed*
               *adler32-hw-req* *adler32-hw-width* *adler32-hw-pad* *adler32-hw-len*
               *adler-hw-entry*)
         (type u64 *adler-hw-caps*)
         (type (simple-array (unsigned-byte 8) (4096)) *adler32-hw-code*))

(defvar *adler-hw-kind* 0)
(defvar *adler32-hw-req* 0)
(defvar *adler32-hw-width* 0)
(defvar *adler32-hw-pad* 0)
(defvar *adler32-hw-len* 0)
(defvar *adler32-hw-code* (make-array 4096 :element-type '(unsigned-byte 8) :initial-element 0))

(defparameter *adler-hw-epoch* #xFFFFFFFF)
(defparameter *adler-hw-caps-probed* 0)
(defparameter *adler-hw-caps* 0)
(defparameter *adler-hw-entry* #xFFFFFFFF)

;;; ---- one-shot startup capability probe (used ONLY on dynamic/portable builds) ---------------

(defun adler-hw-probe-caps ()
  "Probe host CPU SIMD capabilities ONCE into u64 *adler-hw-caps* for dynamic/portable builds.
   Kind 1 bitmask: bit0=SSSE3, bit1=AVX2+AVX+XCR0[2:1], bit2=AVX512F+BW+XCR0[7:5,2:1], bit3=AVX512VNNI.
   Kind 2 bitmask: bit0=HWCAP_ASIMDDP (AT_HWCAP[20], UDOT); req=0 is baseline ARMv8.0 AdvSIMD."
  (let ((caps 0))
    (declare (type u64 caps))
    (cond
      ((= *adler-hw-kind* 1)
       (when (= (host-cpuid-ok) 1)
         (let ((max-leaf (host-cpuid 0 0 0))
               (ecx1 (host-cpuid 1 0 2))
               (xcr0 0)
               (avx-ok 0))
           (declare (type u32 max-leaf ecx1 xcr0 avx-ok))
           ;; bit 0: SSSE3 (CPUID.1:ECX[9])
           (when (= (ldb (byte 1 9) ecx1) 1)
             (setq caps (logior caps 1)))
           ;; OSXSAVE (ECX[27]) + AVX (ECX[28])
           (when (and (= (ldb (byte 1 27) ecx1) 1) (= (ldb (byte 1 28) ecx1) 1))
             (setq xcr0 (host-xgetbv0))
             (when (= (logand xcr0 6) 6)
               (setq avx-ok 1)))
           (when (and (= avx-ok 1) (>= max-leaf 7))
             (let ((ebx7 (host-cpuid 7 0 1))
                   (ecx7 (host-cpuid 7 0 2)))
               (declare (type u32 ebx7 ecx7))
               ;; bit 1: AVX2 (CPUID.7.0:EBX[5])
               (when (= (ldb (byte 1 5) ebx7) 1)
                 (setq caps (logior caps 2)))
               ;; bit 2: AVX512F (EBX[16]) + AVX512BW (EBX[30]) + ZMM OS state (XCR0[7:5,2:1]=0xE6)
               (when (and (= (logand xcr0 #xE6) #xE6)
                          (= (ldb (byte 1 16) ebx7) 1)
                          (= (ldb (byte 1 30) ebx7) 1))
                 (setq caps (logior caps 4))
                 ;; bit 3: AVX512VNNI (ECX[11])
                 (when (= (ldb (byte 1 11) ecx7) 1)
                   (setq caps (logior caps 8)))))))))
      ((= *adler-hw-kind* 2)
       (when (= (host-auxv-ok) 1)
         (let ((h1 (host-auxv-hwcap 0)))
           (declare (type u64 h1))
           ;; bit 0: HWCAP_ASIMDDP (bit 20)
           (when (= (ldb (byte 1 20) h1) 1)
             (setq caps (logior caps 1)))))))
    (setq *adler-hw-caps* caps *adler-hw-caps-probed* 1)
    caps))

(defun adler-hw-dynamic-ok-p (req)
  "Dynamic/portable single-bit-test feature check against cached u64 *adler-hw-caps*."
  (declare (type u32 req))
  (when (= *adler-hw-caps-probed* 0) (adler-hw-probe-caps))
  (let ((req64 req))
    (declare (type u64 req64))
    (if (= (logand *adler-hw-caps* req64) req64) 1 0)))

;; Native / fixed-model builds (*adler-hw-static* = 1) expand to constant 1 (ZERO runtime check);
;; dynamic/portable builds (*adler-hw-static* = 0) perform a single cached u64 bit-test.
(defmacro adler-hw-gate-ok (req)
  (if (and (boundp '*adler-hw-static*) (= *adler-hw-static* 1))
      1
      `(adler-hw-dynamic-ok-p ,req)))

(defun adler-hw-commit ()
  "Return committed native host code entry for Adler-32, or #xFFFFFFFF if unavailable."
  (let ((ep (host-code-epoch-kern)))
    (declare (type u32 ep))
    (when (/= ep *adler-hw-epoch*)
      (setq *adler-hw-entry* #xFFFFFFFF *adler-hw-epoch* ep)))
  (let ((entry *adler-hw-entry*))
    (declare (type u32 entry))
    (when (= entry #xFFFFFFFF)
      (when (and (> *adler32-hw-len* 0)
                 (= (adler-hw-gate-ok *adler32-hw-req*) 1))
        (setq entry (host-code-commit-kern *adler32-hw-code* *adler32-hw-len*))
        (when (/= entry #xFFFFFFFF)
          (setq *adler-hw-entry* entry))))
    entry))

;;; ---- 8-byte parallel pure-Lisp software Adler-32 fallback -----------------------------------

(defun adler32-update-sw (init ea n)
  "Update Adler-32 state INIT over N guest bytes at EA using 8-byte parallel pure-Lisp arithmetic."
  (declare (type u32 init ea n))
  (let ((a (logand init #xFFFF))
        (b (ash init -16))
        (pos 0))
    (declare (type u32 a b pos))
    ;; NMAX = 5552: largest block without 32-bit unsigned overflow of B
    (loop while (< pos n) do
      (let ((chunk (min 5552 (- n pos))) (k 0))
        (declare (type u32 chunk k))
        (loop while (<= (+ k 8) chunk) do
          (let* ((w (mem-read 64 (+ ea pos) :le))
                 (lo (wrap 32 w)) (hi (wrap 32 (ash w -32)))
                 (d0 (logand lo #xFF)) (d1 (logand (ash lo -8) #xFF))
                 (d2 (logand (ash lo -16) #xFF)) (d3 (ash lo -24))
                 (d4 (logand hi #xFF)) (d5 (logand (ash hi -8) #xFF))
                 (d6 (logand (ash hi -16) #xFF)) (d7 (ash hi -24))
                 (sum8 (+ (+ d0 d1) (+ d2 d3) (+ d4 d5) (+ d6 d7)))
                 (wsum (+ (ash d0 3) (* d1 7) (* d2 6) (* d3 5) (ash d4 2) (* d5 3) (ash d6 1) d7)))
            (declare (type u64 w) (type u32 lo hi d0 d1 d2 d3 d4 d5 d6 d7 sum8 wsum))
            (setq b (+ b (ash a 3) wsum)
                  a (+ a sum8)))
          (setq k (+ k 8) pos (+ pos 8)))
        (loop while (< k chunk) do
          (setq a (+ a (mem-read 8 (+ ea pos))) b (+ b a) k (+ k 1) pos (+ pos 1)))
        (setq a (mod a 65521) b (mod b 65521))))
    (logior (ash b 16) a)))

;;; ---- public guest-memory Adler-32 API -------------------------------------------------------

(defun adler32-update (init ea n)
  "Update Adler-32 state INIT over N guest bytes at EA. Uses the native DEFINSN SIMD kernel
   for buffers >= 64 bytes when available, with exact 8-byte parallel SW tail and fallback."
  (declare (type u32 init ea n))
  (let ((cur init) (pos 0))
    (declare (type u32 cur pos))
    (when (>= n 64)
      (let ((entry (adler-hw-commit)))
        (declare (type u32 entry))
        (when (/= entry #xFFFFFFFF)
          (let ((blocks (ash n -4))
                (a (logand cur #xFFFF))
                (b (ash cur -16)))
            (declare (type u32 blocks a b))
            (setf (aref *adler-hw-iv* 0) (logand a #xFF)
                  (aref *adler-hw-iv* 1) (logand (ash a -8) #xFF)
                  (aref *adler-hw-iv* 2) (logand (ash a -16) #xFF)
                  (aref *adler-hw-iv* 3) (logand (ash a -24) #xFF)
                  (aref *adler-hw-iv* 4) (logand b #xFF)
                  (aref *adler-hw-iv* 5) (logand (ash b -8) #xFF)
                  (aref *adler-hw-iv* 6) (logand (ash b -16) #xFF)
                  (aref *adler-hw-iv* 7) (logand (ash b -24) #xFF))
            (when (= (host-code-run-mem entry ea blocks *adler32-hw-rk* *adler-hw-iv*) 1)
              (let ((na (logior (aref *adler-hw-iv* 0)
                                (ash (aref *adler-hw-iv* 1) 8)
                                (ash (aref *adler-hw-iv* 2) 16)
                                (ash (aref *adler-hw-iv* 3) 24)))
                    (nb (logior (aref *adler-hw-iv* 4)
                                (ash (aref *adler-hw-iv* 5) 8)
                                (ash (aref *adler-hw-iv* 6) 16)
                                (ash (aref *adler-hw-iv* 7) 24))))
                (declare (type u32 na nb))
                (setq cur (logior (ash nb 16) na)
                      pos (ash blocks 4))))))))
    (if (< pos n)
        (adler32-update-sw cur (+ ea pos) (- n pos))
        cur)))

(defun adler32 (ea n)
  "RFC 1950 Adler-32 checksum over N guest bytes at EA."
  (declare (type u32 ea n))
  (adler32-update 1 ea n))
