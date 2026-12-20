;;;; decomphw.lisp - SIMD-accelerated guest-memory LZ4 & Inflate runtime dispatch.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Native host DEFINSN kernels generated at build time from core:decomp-plan
;;;; (<build>/gen/decomphwpl.lisp, loaded before this file) are committed and invoked
;;;; via host-code-commit-kern / host-code-run-spans.
;;;;   - Native / fixed-model builds (*decomp-hw-static* = 1) emit ZERO runtime CPU
;;;;     feature checks.
;;;;   - Dynamic / portable builds (*decomp-hw-static* = 0) probe host CPU features ONCE
;;;;     at startup into a single cached u64 bitmask *decomp-hw-caps*.
;;;;   - When hardware kernels are unavailable (ctil --eval, DOS, missing host feature,
;;;;     aliased pages, or short streams/tails), callers fall back seamlessly to pure Lisp.

(in-package :lib)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *decomp-hw-static* 0
    "1 on native / fixed-model builds (zero runtime feature check); 0 on dynamic/portable builds."))

;;; ---- pre-generated native kernel descriptors (populated by <build>/gen/decomphwpl.lisp) ---

(declaim (type u32 *decomp-hw-kind* *decomp-hw-epoch* *decomp-hw-caps-probed*
               *decomp-lz4-hw-req* *decomp-lz4-hw-pad* *decomp-lz4-hw-len* *decomp-lz4-hw-entry*
               *decomp-inf-hw-req* *decomp-inf-hw-pad* *decomp-inf-hw-len* *decomp-inf-hw-entry*)
         (type u64 *decomp-hw-caps*)
         (type (simple-array u8 (4096)) *decomp-lz4-hw-code* *decomp-inf-hw-code*)
         (type (simple-array u8 (8192)) *decomp-lz4-tbl* *decomp-inf-tbl*)
         (type (simple-array u64 (16)) *decomp-hw-state*))

(defvar *decomp-hw-kind* 0)
(defvar *decomp-lz4-hw-req* 0)
(defvar *decomp-lz4-hw-pad* 0)
(defvar *decomp-lz4-hw-len* 0)
(defvar *decomp-lz4-hw-code* (make-array 4096 :element-type 'u8 :initial-element 0))
(defvar *decomp-inf-hw-req* 0)
(defvar *decomp-inf-hw-pad* 0)
(defvar *decomp-inf-hw-len* 0)
(defvar *decomp-inf-hw-code* (make-array 4096 :element-type 'u8 :initial-element 0))

(defparameter *decomp-hw-epoch* #xFFFFFFFF)
(defparameter *decomp-hw-caps-probed* 0)
(defparameter *decomp-hw-caps* 0)
(defparameter *decomp-lz4-hw-entry* #xFFFFFFFF)
(defparameter *decomp-inf-hw-entry* #xFFFFFFFF)
(defparameter *decomp-hw-state* (make-array 16 :element-type 'u64 :initial-element 0))

;;; ---- shared 16-byte small-offset permutation masks (off = 1..15) ---------------------------
;;; For 1 <= off <= 15:
;;;   mask[off][i] = i mod off (i = 0..15)
;;;   step[off]    = floor(16 / off) * off (largest multiple of off <= 16; always in 9..16)

(defmacro make-decomp-lz4-tbl ()
  (let ((v (make-array 8192 :element-type 'u8 :initial-element 0)))
    (loop for off from 1 to 15 do
      (dotimes (i 16)
        (setf (aref v (+ (* off 16) i)) (mod i off)))
      (setf (aref v (+ 256 off)) (* (floor 16 off) off)))
    `(make-array 8192 :element-type 'u8 :initial-contents ',(coerce v 'list))))

(defparameter *decomp-lz4-tbl* (make-decomp-lz4-tbl))

;;; Inflate 8192-byte runtime table layout (shared by x86-64 and AArch64 DEFINSN kernels):
;;;   [   0..4095]: lfast[1024] x u32 LE (pre-packed 10-bit root litlen LUT, populated by inf-build-lit)
;;;                 lit:   bit31=1 | (sym<<8) | clen
;;;                 match: bit30=1 | (lex<<25) | (lbase<<16) | ((clen+lex)<<8) | clen
;;;                 eob:   bit29=1 | clen;  invalid: bit28=1;  slow(>10b): 0
;;;   [4096..6143]: dfast[512]  x u32 LE (pre-packed 9-bit root dist LUT, populated by inf-build-dist)
;;;                 valid: (dbase<<16) | ((dclen+dex)<<10) | (dex<<6) | dclen
;;;                 invalid: bit31=1;  slow(>9b): 0
;;;   [6144..6399]: shuf[16][16] PSHUFB/TBL masks (off = 1..15)
;;;   [6400..6415]: step[16] x u8 (9..16)
;;;   [6416..6543]: bitmask[16] x u64 LE ((1 << k) - 1, for non-BMI2 fallback)
(defmacro make-decomp-inf-tbl ()
  (let ((v (make-array 8192 :element-type 'u8 :initial-element 0)))
    (flet ((put64 (off val)
             (dotimes (b 8)
               (setf (aref v (+ off b)) (logand (ash val (* -8 b)) #xFF)))))
      (loop for off from 1 to 15 do
        (dotimes (i 16)
          (setf (aref v (+ 6144 (* off 16) i)) (mod i off)))
        (setf (aref v (+ 6400 off)) (* (floor 16 off) off)))
      (dotimes (k 16)
        (put64 (+ 6416 (* 8 k)) (- (ash 1 k) 1))))
    `(make-array 8192 :element-type 'u8 :initial-contents ',(coerce v 'list))))

(defparameter *decomp-inf-tbl* (make-decomp-inf-tbl))

;;; ---- one-shot startup capability probe (used ONLY on dynamic/portable builds) --------------

(defun decomp-hw-probe-caps ()
  "Probe host CPU decompression capabilities ONCE into u64 *decomp-hw-caps*.
   Kind 1 bitmask: bit0=SSSE3, bit1=AVX+XCR0[2:1], bit2=BMI2.
   Kind 2 bitmask: req=0 (mandatory ARMv8.0-A AdvSIMD TBL)."
  (let ((caps 0))
    (declare (type u64 caps))
    (when (= *decomp-hw-kind* 1)
      (when (= (host-cpuid-ok) 1)
        (let ((max-leaf (host-cpuid 0 0 0))
              (ecx1 (host-cpuid 1 0 2))
              (xcr0 0))
          (declare (type u32 max-leaf ecx1 xcr0))
          ;; bit 0: SSSE3 (CPUID.1:ECX[9])
          (when (= (ldb (byte 1 9) ecx1) 1)
            (setq caps (logior caps 1)))
          ;; bit 1: AVX (ECX[28]) + OSXSAVE (ECX[27]) + XCR0[2:1]=11b
          (when (and (= (ldb (byte 1 27) ecx1) 1) (= (ldb (byte 1 28) ecx1) 1))
            (setq xcr0 (host-xgetbv0))
            (when (= (logand xcr0 6) 6)
              (setq caps (logior caps 2))))
          ;; bit 2: BMI2 (CPUID.7.0:EBX[8])
          (when (>= max-leaf 7)
            (let ((ebx7 (host-cpuid 7 0 1)))
              (declare (type u32 ebx7))
              (when (= (ldb (byte 1 8) ebx7) 1)
                (setq caps (logior caps 4))))))))
    (setq *decomp-hw-caps* caps *decomp-hw-caps-probed* 1)
    caps))

(defun decomp-hw-dynamic-ok-p (req)
  (declare (type u32 req))
  (when (= *decomp-hw-caps-probed* 0) (decomp-hw-probe-caps))
  (let ((req64 req))
    (declare (type u64 req64))
    (if (= (logand *decomp-hw-caps* req64) req64) 1 0)))

(defmacro decomp-hw-gate-ok (req)
  (if (and (boundp '*decomp-hw-static*) (= *decomp-hw-static* 1))
      1
      `(decomp-hw-dynamic-ok-p ,req)))

(defun decomp-hw-check-epoch ()
  (let ((ep (host-code-epoch-kern)))
    (declare (type u32 ep))
    (when (/= ep *decomp-hw-epoch*)
      (setq *decomp-lz4-hw-entry* #xFFFFFFFF
            *decomp-inf-hw-entry* #xFFFFFFFF
            *decomp-hw-epoch* ep)))
  nil)

(defun decomp-lz4-hw-commit ()
  "Return committed native host code entry for LZ4 interior, or #xFFFFFFFF if unavailable."
  (decomp-hw-check-epoch)
  (let ((entry *decomp-lz4-hw-entry*))
    (declare (type u32 entry))
    (when (= entry #xFFFFFFFF)
      (when (and (> *decomp-lz4-hw-len* 0)
                 (= (decomp-hw-gate-ok *decomp-lz4-hw-req*) 1))
        (setq entry (host-code-commit-kern *decomp-lz4-hw-code* *decomp-lz4-hw-len*))
        (when (/= entry #xFFFFFFFF)
          (setq *decomp-lz4-hw-entry* entry))))
    entry))

(defun decomp-inf-hw-commit ()
  "Return committed native host code entry for Inflate interior, or #xFFFFFFFF if unavailable."
  (decomp-hw-check-epoch)
  (let ((entry *decomp-inf-hw-entry*))
    (declare (type u32 entry))
    (when (= entry #xFFFFFFFF)
      (when (and (> *decomp-inf-hw-len* 0)
                 (= (decomp-hw-gate-ok *decomp-inf-hw-req*) 1))
        (setq entry (host-code-commit-kern *decomp-inf-hw-code* *decomp-inf-hw-len*))
        (when (/= entry #xFFFFFFFF)
          (setq *decomp-inf-hw-entry* entry))))
    entry))

(defun decomp-lz4-hw-run (src size dst max)
  "Run native DEFINSN LZ4 interior over flat [SRC, SRC+SIZE) -> [DST, DST+MAX).
   Returns 1 if ran (results in *DECOMP-HW-STATE*[2..4]: in-done, out-done, err), else 0."
  (declare (type u32 src size dst max))
  (if (or (< size 48) (< max 64))
      0
      (let ((entry (decomp-lz4-hw-commit)))
        (declare (type u32 entry))
        (if (= entry #xFFFFFFFF)
            0
            (progn
              (setf (aref *decomp-hw-state* 0) (the u64 size)
                    (aref *decomp-hw-state* 1) (the u64 max)
                    (aref *decomp-hw-state* 2) 0
                    (aref *decomp-hw-state* 3) 0
                    (aref *decomp-hw-state* 4) 0)
              (host-code-run-spans entry src size dst max 0 0 *decomp-lz4-tbl* *decomp-hw-state*))))))
