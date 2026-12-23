;;;; errata.lisp - known faults of other AArch64 models and emulators checked against ours (#4068, [CRYPTONOTES-15]).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;; Copyright 2026 the ScarletNX contributors
;;;;
;;;; Runs on the g4 model (ARMv8.x + FEAT_RDM + 128-bit FEAT_SVE/SVE2).
;;;; Instruction encodings verified with llvm-mc -triple=aarch64 -mattr=+neon,+rdm,+sve2 -show-encoding (LLVM 23.1.7).

(in-package :isa.a64)

(defvar *checks* 0)
(defvar *fails* 0)
(defvar *cpu* (make-a64))

(defun echeck (what got want)
  (setq *checks* (+ *checks* 1))
  (unless (= got want)
    (setq *fails* (+ *fails* 1))
    (format t "FAIL ~A: got ~X, want ~X~%" what got want)))

(defun x (n) (aref (a64-x *cpu*) n))
(defun setx (n v) (setf (aref (a64-x *cpu*) n) v))
(defun v (n) (aref (a64-v *cpu*) n))
(defun setv (n val) (setf (aref (a64-v *cpu*) n) val))
(defun fpsr () (a64-fpsr *cpu*))

(defun lanes (w &rest vals)
  (let ((r 0) (i 0))
    (dolist (val vals r)
      (setq r (logior r (ash (ldb (byte w 0) val) (* w i))))
      (setq i (+ i 1)))))

(defun run-word (word name)
  (let ((i (a64-decode word)))
    (unless (= i (insn-index (find name (isa-insns (find-isa 'a64)) :key #'insn-name)))
      (format t "FAIL decode ~8,'0X: expected ~A~%" word name)
      (setq *fails* (+ *fails* 1))))
  (setf (a64-exc *cpu*) 0 (a64-fpsr *cpu*) 0)
  (a64-execute *cpu* word))

;;; ---- Row 3: sail-arm in Lean, patch A (signed values, negative left shifts, signed products) ---
;;; [CRYPTONOTES-15]: asl_Int was inferred as Nat, turning negative signed integers into 0.
;;; Check scalar and vector signed products, saturating doubling products/accumulates (including
;;; negative accumulators left-shifted by esize), and negative signed vector left shifts.

;; Scalar SMADDL X0, W1, W2, X3 (#x9B220C20) and SMSUBL X0, W1, W2, X3 (#x9B228C20)
(setx 1 #xFFFFFFFF) (setx 2 7) (setx 3 10)
(run-word #x9B220C20 'smaddl)
(echeck "smaddl -1*7+10" (x 0) 3)
(setx 1 #x80000000) (setx 2 #x80000000) (setx 3 0)
(run-word #x9B220C20 'smaddl)
(echeck "smaddl INT32_MIN*INT32_MIN" (x 0) #x4000000000000000)
(setx 1 #xFFFFFFFF) (setx 2 #xFFFFFFFE) (setx 3 0)
(run-word #x9B228C20 'smsubl)
(echeck "smsubl 0-(-1)*(-2)" (x 0) #xFFFFFFFFFFFFFFFE)

;; Scalar SMULH X0, X1, X2 (#x9B427C20): high 64 bits of 128-bit signed product
(setx 1 #xFFFFFFFFFFFFFFFF) (setx 2 #xFFFFFFFFFFFFFFFF) ; (-1) * (-1) = 1 -> high 0
(run-word #x9B427C20 'smulh)
(echeck "smulh (-1)*(-1)" (x 0) 0)
(setx 1 #xFFFFFFFFFFFFFFFF) (setx 2 1)                  ; (-1) * 1 = -1 -> high -1
(run-word #x9B427C20 'smulh)
(echeck "smulh (-1)*1" (x 0) #xFFFFFFFFFFFFFFFF)
(setx 1 #x8000000000000000) (setx 2 #x8000000000000000) ; (-2^63)^2 = 2^126 -> high 2^62
(run-word #x9B427C20 'smulh)
(echeck "smulh INT64_MIN*INT64_MIN" (x 0) #x4000000000000000)
(setx 1 #x8000000000000000) (setx 2 #xFFFFFFFFFFFFFFFF) ; (-2^63)*(-1) = 2^63 -> high 0
(run-word #x9B427C20 'smulh)
(echeck "smulh INT64_MIN*(-1)" (x 0) 0)

;; Vector signed widening multiply: SMULL V0.4S, V1.4H, V2.4H (#x0E62C020)
(setv 1 (lanes 16 #xFFFF #x8000 #xFFFE #x7FFF))  ; -1, -32768, -2, 32767
(setv 2 (lanes 16 #x0003 #x8000 #xFFFD #xFFFF))  ;  3, -32768, -3, -1
(run-word #x0E62C020 'smull-advsimd-vec)
(echeck "smull v0.4s" (v 0) (lanes 32 #xFFFFFFFD #x40000000 6 #xFFFF8001))

;; Vector signed widening multiply (high half): SMULL2 V0.2D, V1.4S, V2.4S (#x4EA2C020)
(setv 1 (lanes 32 0 0 #x80000000 #xFFFFFFFF))
(setv 2 (lanes 32 0 0 #x80000000 #x00000005))
(run-word #x4EA2C020 'smull-advsimd-vec)
(echeck "smull2 v0.2d" (v 0) (lanes 64 #x4000000000000000 #xFFFFFFFFFFFFFFFB))

;; Vector saturating doubling widening multiply: SQDMULL V0.4S, V1.4H, V2.4H (#x0E62D020)
(setv 1 (lanes 16 #x8000 #xFFFF #xC000 #x7FFF))  ; -32768, -1, -16384, 32767
(setv 2 (lanes 16 #x8000 #x0005 #x4000 #xFFFF))  ; -32768,  5,  16384, -1
(run-word #x0E62D020 'sqdmull-advsimd-vec-double-simd)
(echeck "sqdmull v0.4s" (v 0) (lanes 32 #x7FFFFFFF #xFFFFFFF6 #xE0000000 #xFFFF0002))
(echeck "sqdmull qc" (fpsr) #x08000000)

;; Vector saturating doubling high multiply: SQDMULH / SQRDMULH V0.4S, V1.4S, V2.4S
(setv 1 (lanes 32 #x80000000 #xC0000000 #xC0000000 #xFFFFFFFF))
(setv 2 (lanes 32 #x80000000 #x40000000 #xC0000000 #x00000001))
(run-word #x4EA2B420 'sqdmulh-advsimd-vec-doubling-simd)
;; lane 0: sat(2*(-2^31)^2 >> 32) = 0x7FFFFFFF (QC=1)
;; lane 1: (2*(-2^30)*(2^30)) >> 32 = -2^29 = 0xE0000000
;; lane 2: (2*(-2^30)*(-2^30)) >> 32 = +2^29 = 0x20000000
;; lane 3: (2*(-1)*(1)) >> 32 = -2 >> 32 = -1 = 0xFFFFFFFF (floor shift of negative!)
(echeck "sqdmulh v0.4s" (v 0) (lanes 32 #x7FFFFFFF #xE0000000 #x20000000 #xFFFFFFFF))
(echeck "sqdmulh qc" (fpsr) #x08000000)

(run-word #x6EA2B420 'sqrdmulh-advsimd-vec-doubling-simd)
;; lane 3 with rounding: (-2 + 2^31) >> 32 = 0
(echeck "sqrdmulh v0.4s" (v 0) (lanes 32 #x7FFFFFFF #xE0000000 #x20000000 0))
(echeck "sqrdmulh qc" (fpsr) #x08000000)

;; FEAT_RDM SQRDMLAH / SQRDMLSH V0.4S, V1.4S, V2.4S (explicit negative accumulator shifted << 32)
(setv 0 (lanes 32 #xFFFFFFF0 #x80000001 #xFFFFFFFF #x00000005)) ; -16, -2147483647, -1, 5
(setv 1 (lanes 32 #xC0000000 #x80000000 #xC0000000 #x40000000)) ; -2^30, -2^31, -2^30, 2^30
(setv 2 (lanes 32 #x40000000 #x40000000 #xC0000000 #xC0000000)) ;  2^30,  2^30, -2^30, -2^30
(run-word #x6E828420 'sqrdmlah-advsimd-vec-accum-simd)
;; lane 0: -16 + (-2^29) = -536870928 = #xDFFFFFF0
;; lane 1: (-2^31+1) + (-2^30) -> saturates to #x80000000 (QC=1)
;; lane 2: -1 + 2^29 = #x1FFFFFFF
;; lane 3: 5 + (-2^29) = #xE0000005
(echeck "sqrdmlah v0.4s neg acc" (v 0) (lanes 32 #xDFFFFFF0 #x80000000 #x1FFFFFFF #xE0000005))
(echeck "sqrdmlah qc" (fpsr) #x08000000)

(setv 0 (lanes 32 #xFFFFFFF0 #x7FFFFFFF #xFFFFFFFF #x80000000))
(setv 1 (lanes 32 #xC0000000 #x80000000 #xC0000000 #x80000000))
(setv 2 (lanes 32 #x40000000 #x40000000 #xC0000000 #x80000000))
(run-word #x6E828C20 'sqrdmlsh-advsimd-vec-accum-simd)
;; lane 0: -16 - (-2^29) = #x1FFFFFF0
;; lane 1: (2^31-1) - (-2^30) -> saturates to #x7FFFFFFF (QC=1)
;; lane 2: -1 - 2^29 = #xDFFFFFFF
;; lane 3: (-2^31) - (2^31) = -2^32 -> saturates to #x80000000 (QC=1)
(echeck "sqrdmlsh v0.4s neg acc" (v 0) (lanes 32 #x1FFFFFF0 #x7FFFFFFF #xDFFFFFFF #x80000000))
(echeck "sqrdmlsh qc" (fpsr) #x08000000)

;; Negative signed left shifts: SSHL / SQSHL V0.4S, V1.4S, V2.4S
(setv 1 (lanes 32 #xFFFFFFFF #xFFFFFFF0 #x80000000 #xFFFFFF80)) ; -1, -16, -2^31, -128
(setv 2 (lanes 32 4 3 1 #xFE))                                  ; <<4, <<3, <<1, >>2 (arith)
(run-word #x4EA24420 'sshl-advsimd-shift-simd)
(echeck "sshl neg left/right" (v 0) (lanes 32 #xFFFFFFF0 #xFFFFFF80 0 #xFFFFFFE0))
(run-word #x4EA24C20 'sqshl-advsimd-reg-shift-simd)
(echeck "sqshl neg left/right" (v 0) (lanes 32 #xFFFFFFF0 #xFFFFFF80 #x80000000 #xFFFFFFE0))
(echeck "sqshl qc" (fpsr) #x08000000)

;;; ---- Row 4: sail-arm in Lean, patch Q (exact 64-bit UDIV and SDIV, no float64 rounding) ---
;;; [CRYPTONOTES-15]: sail-arm Lean went through floating-point division (53-bit significand),
;;; losing low bits on 64-bit operands.

;; UDIV X0, X1, X2 (#x9AC20820)
(dolist (tc '((#xFFFFFFFFFFFFFFFF 3                  #x5555555555555555 "udiv64 max/3")
              (#x8000000000000001 3                  #x2AAAAAAAAAAAAAAB "udiv64 (2^63+1)/3")
              (#x8000000000000001 2                  #x4000000000000000 "udiv64 (2^63+1)/2")
              (#x1000000000000001 3                  #x0555555555555555 "udiv64 (2^60+1)/3")
              (#xFFFFFFFFFFFFFFFF #x0040000000000001 #x00000000000003FF "udiv64 max/(2^54+1)")
              (#xFFFFFFFFFFFFFFFF 0                  0                  "udiv64 max/0")))
  (setx 1 (first tc)) (setx 2 (second tc))
  (run-word #x9AC20820 'udiv-64)
  (echeck (fourth tc) (x 0) (third tc)))

;; SDIV X0, X1, X2 (#x9AC20C20)
(dolist (tc '((#x7FFFFFFFFFFFFFFF 3                  #x2AAAAAAAAAAAAAAA "sdiv64 INT64_MAX/3")
              (#x8000000000000001 3                  #xD555555555555556 "sdiv64 (-INT64_MAX)/3")
              (#x8000000000000000 3                  #xD555555555555556 "sdiv64 INT64_MIN/3")
              (#x8000000000000000 #xFFFFFFFFFFFFFFFD #x2AAAAAAAAAAAAAAA "sdiv64 INT64_MIN/-3")
              (#x8000000000000000 #xFFFFFFFFFFFFFFFF #x8000000000000000 "sdiv64 INT64_MIN/-1")
              (#x1000000000000001 #xFFFFFFFFFFFFFFFD #xFAAAAAAAAAAAAAAB "sdiv64 (2^60+1)/-3")
              (#xEFFFFFFFFFFFFFFE 3                  #xFAAAAAAAAAAAAAAA "sdiv64 (-(2^60+2))/3")
              (#x7FFFFFFFFFFFFFFF 0                  0                  "sdiv64 INT64_MAX/0")))
  (setx 1 (first tc)) (setx 2 (second tc))
  (run-word #x9AC20C20 'sdiv-64)
  (echeck (fourth tc) (x 0) (third tc)))

;; SDIV/UDIV 32-bit edge cases (#x1AC20C20 / #x1AC20820)
(setx 1 #x80000000) (setx 2 #xFFFFFFFF)
(run-word #x1AC20C20 'sdiv-32)
(echeck "sdiv32 INT32_MIN/-1" (x 0) #x80000000)
(setx 1 #xFFFFFFF9) (setx 2 2)
(run-word #x1AC20C20 'sdiv-32)
(echeck "sdiv32 -7/2" (x 0) #xFFFFFFFD)
(setx 1 7) (setx 2 #xFFFFFFFE)
(run-word #x1AC20C20 'sdiv-32)
(echeck "sdiv32 7/-2" (x 0) #xFFFFFFFD)
(setx 1 #xFFFFFFFF) (setx 2 0)
(run-word #x1AC20820 'udiv-32)
(echeck "udiv32 max/0" (x 0) 0)

;;; ---- Row 5: QEMU 10.0 SVE2 at 256 bits (ld1 {v1.d}[1], [x1]) ------------------------------
;;; [CRYPTONOTES-15] (results/emulators.txt): on Neoverse V1 with 256-bit SVE, ld1 {v1.d}[1], [x1]
;;; updates lane 1 of V1, preserves lane 0 of V1, and zeroes upper SVE lanes [255:128], whereas
;;; QEMU 10.0 kept the upper lanes. xspe currently models SVE only at 128-bit VL (:sve-vl 16;
;;; src/isa/arm/a64/sve.lisp refuses other lengths), so no upper lanes [255:128] exist yet;
;;; verify the 128-bit single-element load semantics and the model's :sve-vl invariant.

(echeck "g4 sve-vl is 16 bytes (128-bit)" (model-prop 'g4 :sve-vl) 16)
(with-isa (a64)
  (set-mem 64 #x4000 #x1122334455667788)
  (set-mem 64 #x4008 #x99AABBCCDDEEFF00))
(setx 1 #x4000)
(setv 1 (lanes 64 #xA07D2DDE57398020 #xE3477DAC3E415973))
(run-word #x4D408421 'ld1-sngl-s) ; ld1 {v1.d}[1], [x1]
(echeck "ld1 {v1.d}[1] preserves lane 0 and writes lane 1"
        (v 1) (lanes 64 #xA07D2DDE57398020 #x1122334455667788))
(setx 1 #x4008)
(run-word #x0D408421 'ld1-sngl-s) ; ld1 {v1.d}[0], [x1]
(echeck "ld1 {v1.d}[0] writes lane 0 and preserves lane 1"
        (v 1) (lanes 64 #x99AABBCCDDEEFF00 #x1122334455667788))

(format t "a64 errata [CRYPTONOTES-15]: ~D checks, ~D failed~%" *checks* *fails*)
(unless (= *fails* 0) (error "a64 errata: ~D checks failed" *fails*))
