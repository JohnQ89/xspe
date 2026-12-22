;;;; dfp.lisp - comprehensive tests for Xtensa Double-Precision Floating-Point (:dfp) and DFPU across all models.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.xtensa)

(defvar *dfp-checks* 0)
(defvar *dfp-wrong* 0)

(defun dfp-check (label got want)
  (incf *dfp-checks*)
  (unless (equal got want)
    (incf *dfp-wrong*)
    (format t "FAIL ~A: got ~S want ~S~%" label got want)))

(defun dfp-check-hex (label got want)
  (incf *dfp-checks*)
  (unless (= got want)
    (incf *dfp-wrong*)
    (format t "FAIL ~A: got #x~16,'0X want #x~16,'0X~%" label got want)))

;;; ---- model completeness check (all 3 models: de233, kc705be, lx106) ---------------

(dfp-check "ADD.D is an instruction where the model has :dfp"
           (and (find "ADD.D" (isa-insn-list 'xtensa) :key (lambda (i) (symbol-name (insn-name i))) :test #'string=) t)
           (xt-model-has :dfp))

;;; ---- models without :dfp: DFP words must decode as illegal (EXCCAUSE=0) -----------

(unless (xt-model-has :dfp)
  (dolist (pair '(("add.d"  #x0F0120)
                  ("ldi"    #x001203)
                  ("sdi"    #x005203)
                  ("ldx"    #x280230)
                  ("wfrd"   #x8E0230)
                  ("rfrd"   #xFF2040)
                  ("oeq.d"  #x2E0120)
                  ("cvts.d" #xFF1020)
                  ("cvtd.s" #xFA1020)))
    (let* ((name (first pair))
           (le-w (second pair))
           ;; reverse 4-bit units in big-endian configurations
           (w (if (xt-big-p)
                  (logior (ash (ldb (byte 4 0) le-w) 20)
                          (ash (ldb (byte 4 4) le-w) 16)
                          (ash (ldb (byte 4 8) le-w) 12)
                          (ash (ldb (byte 4 12) le-w) 8)
                          (ash (ldb (byte 4 16) le-w) 4)
                          (ldb (byte 4 20) le-w))
                  le-w))
           (cpu (make-xtensa)))
      (dfp-check (format nil "~A decodes illegal" name) (xtensa-decode w) -1)
      (poke-bytes #x1000 (xt-word-bytes w 3 (xt-big-p)))
      (xtensa-start cpu #x1000 #x8000)
      (xtensa-step cpu)
      (dfp-check (format nil "~A raises EXCCAUSE 0" name) (xtensa-exccause cpu) 0))))

;;; ---- full DFP / DFPU suite (de233) ------------------------------------------------

(when (xt-model-has :dfp)
  ;; IEEE 754 binary64 constants
  (defconstant +f64-p0+       #x0000000000000000)
  (defconstant +f64-n0+       #x8000000000000000)
  (defconstant +f64-min-norm+ #x0010000000000000)
  (defconstant +f64-0.5+      #x3FE0000000000000)
  (defconstant +f64-1+        #x3FF0000000000000)
  (defconstant +f64-1.5+      #x3FF8000000000000)
  (defconstant +f64-2+        #x4000000000000000)
  (defconstant +f64-3+        #x4008000000000000)
  (defconstant +f64-4+        #x4010000000000000)
  (defconstant +f64-max-2+    #x7FE0000000000000)
  (defconstant +f64-max+      #x7FEFFFFFFFFFFFFF)
  (defconstant +f64-pinf+     #x7FF0000000000000)
  (defconstant +f64-ninf+     #xFFF0000000000000)
  (defconstant +f64-dnan+     #x7FF8000000000000)
  (defconstant +f64-qnan1+    #x7FF8000000000001)
  (defconstant +f64-qnan2+    #x7FF8000000000002)
  (defconstant +f64-qnan3+    #x7FF8000000000003)
  (defconstant +f64-snan1+    #x7FF0000000000001)
  (defconstant +f64-snan2+    #x7FF0000000000002)

  ;; FSR sticky flag masks
  (defconstant +fsr-none+ #x000)
  (defconstant +fsr-i+    #x080)
  (defconstant +fsr-u+    #x100)
  (defconstant +fsr-o+    #x200)
  (defconstant +fsr-z+    #x400)
  (defconstant +fsr-v+    #x800)
  (defconstant +fsr-ui+   #x180)
  (defconstant +fsr-oi+   #x280)

  (defun run-dfp (forms &key (ar-init nil) (fr-init nil) (fcr 0) (cpenable 1) (steps nil))
    (let ((cpu (setup forms)))
      (setf (xtensa-cpenable cpu) cpenable
            (xtensa-fcr cpu) fcr
            (xtensa-fsr cpu) 0)
      (loop for (r v) in ar-init do (setf (aref (xtensa-ar cpu) r) (ldb (byte 32 0) v)))
      (loop for (r v) in fr-init do (setf (aref (xtensa-fr cpu) r) (ldb (byte 64 0) v)))
      (steps cpu (or steps (length forms)))
      cpu))

  ;; 1. Encoding & decode roundtrip checks against core-de233_fpu/xtensa-modules.c.inc
  (dolist (e '(((ldi f2 a4 24)      #x03 #x14 #x02)   ; imm8=3, r=1, s=4, t=2, op0=3 -> #x031423
               ((sdi f5 a6 16)      #x02 #x56 #x05)   ; imm8=2, r=5, s=6, t=5, op0=3 -> #x025653
               ((ldip f3 a4 8)      #x01 #x94 #x03)   ; imm8=1, r=9, s=4, t=3, op0=3 -> #x019433
               ((sdip f7 a2 32)     #x04 #xD2 #x07)   ; imm8=4, r=13, s=2, t=7, op0=3 -> #x04D273
               ((ldx f3 a4 a5)      #x28 #x34 #x50)
               ((ldxp f3 a4 a5)     #x38 #x34 #x50)
               ((sdx f3 a4 a5)      #x68 #x34 #x50)
               ((sdxp f3 a4 a5)     #x78 #x34 #x50)
               ((add.d f3 f1 f2)    #x0F #x31 #x20)
               ((sub.d f3 f1 f2)    #x1F #x31 #x20)
               ((mul.d f3 f1 f2)    #x2F #x31 #x20)
               ((madd.d f3 f1 f2)   #x4F #x31 #x20)
               ((msub.d f3 f1 f2)   #x5F #x31 #x20)
               ((maddn.d f3 f1 f2)  #x6F #x31 #x20)
               ((divn.d f3 f1 f2)   #x7F #x31 #x20)
               ((round.d a3 f1 2)   #x8F #x31 #x20)
               ((trunc.d a3 f1 2)   #x9F #x31 #x20)
               ((floor.d a3 f1 2)   #xAF #x31 #x20)
               ((ceil.d a3 f1 2)    #xBF #x31 #x20)
               ((float.d f3 a1 2)   #xCF #x31 #x20)
               ((ufloat.d f3 a1 2)  #xDF #x31 #x20)
               ((utrunc.d a3 f1 2)  #xEF #x31 #x20)
               ((mov.d f3 f1)       #xFF #x31 #x00)
               ((abs.d f3 f1)       #xFF #x31 #x10)
               ((cvts.d f3 f1)      #xFF #x31 #x20)
               ((cvtd.s f3 f1)      #xFA #x31 #x20)
               ((const.d f3 2)      #xFF #x32 #x30)
               ((const.s f3 3)      #xFA #x33 #x30)
               ((div0.s f3 f1)      #xFA #x31 #x70)
               ((recip0.s f3 f1)    #xFA #x31 #x80)
               ((sqrt0.s f3 f1)     #xFA #x31 #x90)
               ((rsqrt0.s f3 f1)    #xFA #x31 #xA0)
               ((nexp01.s f3 f1)    #xFA #x31 #xB0)
               ((mksadj.s f3 f1)    #xFA #x31 #xC0)
               ((mkdadj.s f3 f1)    #xFA #x31 #xD0)
               ((addexp.s f3 f1)    #xFA #x31 #xE0)
               ((addexpm.s f3 f1)   #xFA #x31 #xF0)
               ((divn.s f3 f1 f2)   #x7A #x31 #x20)
               ((maddn.s f3 f1 f2)  #x6A #x31 #x20)
               ((rfrd a3 f1)        #xFF #x31 #x40)
               ((wfrd f3 a1 a2)     #x8E #x31 #x20)
               ((neg.d f3 f1)       #xFF #x31 #x60)
               ((div0.d f3 f1)      #xFF #x31 #x70)
               ((recip0.d f3 f1)    #xFF #x31 #x80)
               ((sqrt0.d f3 f1)     #xFF #x31 #x90)
               ((rsqrt0.d f3 f1)    #xFF #x31 #xA0)
               ((nexp01.d f3 f1)    #xFF #x31 #xB0)
               ((mksadj.d f3 f1)    #xFF #x31 #xC0)
               ((mkdadj.d f3 f1)    #xFF #x31 #xD0)
               ((addexp.d f3 f1)    #xFF #x31 #xE0)
               ((addexpm.d f3 f1)   #xFF #x31 #xF0)
               ((un.d b3 f1 f2)     #x1E #x31 #x20)
               ((oeq.d b3 f1 f2)    #x2E #x31 #x20)
               ((ueq.d b3 f1 f2)    #x3E #x31 #x20)
               ((olt.d b3 f1 f2)    #x4E #x31 #x20)
               ((ult.d b3 f1 f2)    #x5E #x31 #x20)
               ((ole.d b3 f1 f2)    #x6E #x31 #x20)
               ((ule.d b3 f1 f2)    #x7E #x31 #x20)))
    (let* ((form (first e))
           (b-hi (second e)) (b-mid (third e)) (b-lo (fourth e))
           ;; Note: RRI8 entries encoded above as (imm8, (r<<4)|s, t) -> word = (imm8<<16)|(r<<12)|(s<<8)|(t<<4)|3
           (want-w (if (member (first form) '(ldi sdi ldip sdip))
                       (logior (ash b-hi 16) (ash b-mid 8) (ash b-lo 4) 3)
                       (logior (ash b-hi 16) (ash b-mid 8) b-lo)))
           (bytes (xtensa-assemble (list form) 0))
           (got-w (logior (first bytes) (ash (second bytes) 8) (ash (third bytes) 16)))
           (insn (find (first form) (isa-insn-list 'xtensa) :key #'insn-name :test #'xt-same-p)))
      (dfp-check-hex (format nil "enc ~(~A~)" (first form)) got-w want-w)
      (dfp-check (format nil "dec ~(~A~)" (first form)) (xtensa-decode got-w) (insn-index insn))))

  ;; 2. CPENABLE=0 traps with Coprocessor0Disabled (cause 32) on DFP instructions
  (dolist (form '((add.d f0 f1 f2) (ldi f0 a2 0) (wfrd f0 a2 a3) (rfrd a2 f0) (oeq.d b0 f1 f2) (cvts.d f0 f1)))
    (let ((cpu (run-dfp (list form) :cpenable 0 :ar-init '((2 #x3000)))))
      (dfp-check (format nil "cp0 disabled ~(~A~)" (first form)) (xtensa-exccause cpu) 32)))

  ;; 3. WFRD / RFRD / RFR / MOV.D / ABS.D / NEG.D / CONST.D
  (let ((cpu (run-dfp '((wfrd f0 a2 a3)
                        (rfrd a4 f0)
                        (rfr a5 f0)
                        (mov.d f1 f0)
                        (neg.d f2 f0)
                        (abs.d f3 f2)
                        (const.d f4 0)
                        (const.d f5 1)
                        (const.d f6 2)
                        (const.d f7 3))
                      :ar-init '((2 #x400921FB) (3 #x54442D18)))))
    (dfp-check-hex "wfrd pi" (aref (xtensa-fr cpu) 0) #x400921FB54442D18)
    (dfp-check-hex "rfrd hi" (aref (xtensa-ar cpu) 4) #x400921FB)
    (dfp-check-hex "rfr lo"  (aref (xtensa-ar cpu) 5) #x54442D18)
    (dfp-check-hex "mov.d"   (aref (xtensa-fr cpu) 1) #x400921FB54442D18)
    (dfp-check-hex "neg.d"   (aref (xtensa-fr cpu) 2) #xC00921FB54442D18)
    (dfp-check-hex "abs.d"   (aref (xtensa-fr cpu) 3) #x400921FB54442D18)
    (dfp-check-hex "const.d 0" (aref (xtensa-fr cpu) 4) +f64-p0+)
    (dfp-check-hex "const.d 1" (aref (xtensa-fr cpu) 5) +f64-1+)
    (dfp-check-hex "const.d 2" (aref (xtensa-fr cpu) 6) +f64-2+)
    (dfp-check-hex "const.d 3" (aref (xtensa-fr cpu) 7) +f64-0.5+)
    (dfp-check "sign/move/const no FSR" (xtensa-fsr cpu) +fsr-none+))

  ;; 4. Loads and stores: SDI, LDI, SDIP, LDIP, SDX, LDX, SDXP, LDXP + alignment
  (let ((cpu (run-dfp '((sdi f0 a2 8)
                        (sdip f1 a2 16)
                        (ldi f2 a3 8)
                        (ldip f3 a3 16)
                        (sdx f0 a4 a5)
                        (sdxp f1 a4 a5)
                        (ldx f4 a6 a5)
                        (ldxp f5 a6 a5))
                      :ar-init '((2 #x3000) (3 #x3000) (4 #x3100) (5 8) (6 #x3100))
                      :fr-init '((0 #x400921FB54442D18) (1 #xBFF0000000000001)))))
    (dfp-check-hex "sdi+ldi"  (aref (xtensa-fr cpu) 2) #x400921FB54442D18)
    (dfp-check-hex "sdip+ldip" (aref (xtensa-fr cpu) 3) #xBFF0000000000001)
    (dfp-check-hex "sdip postinc" (aref (xtensa-ar cpu) 2) #x3010)
    (dfp-check-hex "ldip postinc" (aref (xtensa-ar cpu) 3) #x3010)
    (dfp-check-hex "sdx+ldx"  (aref (xtensa-fr cpu) 4) #x400921FB54442D18)
    (dfp-check-hex "sdxp+ldxp" (aref (xtensa-fr cpu) 5) #xBFF0000000000001)
    (dfp-check-hex "sdxp postinc" (aref (xtensa-ar cpu) 4) #x3108)
    (dfp-check-hex "ldxp postinc" (aref (xtensa-ar cpu) 6) #x3108)
    ;; little-endian layout in memory: low 32 at +8, high 32 at +12
    (dfp-check-hex "mem lo word" (peek32 #x3008) #x54442D18)
    (dfp-check-hex "mem hi word" (peek32 #x300C) #x400921FB))

  ;; Unaligned 64-bit load (4-byte aligned, not 8-byte aligned) raises alignment exception & no writeback
  (let ((cpu (run-dfp '((ldip f0 a2 8)) :ar-init '((2 #x3004)))))
    (dfp-check "ldip unaligned EXCCAUSE 9" (xtensa-exccause cpu) 9)
    (dfp-check-hex "ldip unaligned EXCVADDR" (xtensa-excvaddr cpu) #x3004)
    (dfp-check-hex "ldip unaligned no writeback" (aref (xtensa-ar cpu) 2) #x3004))

  ;; 5. ADD.D / SUB.D / MUL.D across all 4 rounding modes, overflow, underflow, special values, NaNs
  (defun check-op2-all-rm (label op a b want-list fsr-list)
    (loop for rm from 0 to 3
          for want in want-list
          for wfsr in fsr-list
          do (let ((cpu (run-dfp (list (list op 'f2 'f0 'f1))
                                 :fcr rm :fr-init (list (list 0 a) (list 1 b)))))
               (dfp-check-hex (format nil "~A rm=~D" label rm) (aref (xtensa-fr cpu) 2) want)
               (dfp-check (format nil "~A rm=~D fsr" label rm) (xtensa-fsr cpu) wfsr))))

  (check-op2-all-rm "add.d max+max" 'add.d +f64-max+ +f64-max+
                    (list +f64-pinf+ +f64-max+ +f64-pinf+ +f64-max+)
                    (list +fsr-oi+ +fsr-oi+ +fsr-oi+ +fsr-oi+))
  (check-op2-all-rm "add.d 1+pinf" 'add.d +f64-1+ +f64-pinf+
                    (list +f64-pinf+ +f64-pinf+ +f64-pinf+ +f64-pinf+)
                    (list +fsr-none+ +fsr-none+ +fsr-none+ +fsr-none+))
  (check-op2-all-rm "add.d pinf+ninf" 'add.d +f64-pinf+ +f64-ninf+
                    (list +f64-dnan+ +f64-dnan+ +f64-dnan+ +f64-dnan+)
                    (list +fsr-v+ +fsr-v+ +fsr-v+ +fsr-v+))
  (check-op2-all-rm "add.d -0 + +0" 'add.d +f64-n0+ +f64-p0+
                    (list +f64-p0+ +f64-p0+ +f64-p0+ +f64-n0+)
                    (list +fsr-none+ +fsr-none+ +fsr-none+ +fsr-none+))
  (check-op2-all-rm "add.d 1+qnan1" 'add.d +f64-1+ +f64-qnan1+
                    (list +f64-qnan1+ +f64-qnan1+ +f64-qnan1+ +f64-qnan1+)
                    (list +fsr-none+ +fsr-none+ +fsr-none+ +fsr-none+))
  (check-op2-all-rm "add.d snan1+snan2" 'add.d +f64-snan1+ +f64-snan2+
                    (list +f64-qnan1+ +f64-qnan1+ +f64-qnan1+ +f64-qnan1+)
                    (list +fsr-v+ +fsr-v+ +fsr-v+ +fsr-v+))
  (check-op2-all-rm "add.d qnan1+snan2" 'add.d +f64-qnan1+ +f64-snan2+
                    (list +f64-qnan1+ +f64-qnan1+ +f64-qnan1+ +f64-qnan1+)
                    (list +fsr-v+ +fsr-v+ +fsr-v+ +fsr-v+))
  (check-op2-all-rm "sub.d norm-norm=denorm" 'sub.d (logior +f64-min-norm+ 1) +f64-min-norm+
                    '(1 1 1 1)
                    (list +fsr-none+ +fsr-none+ +fsr-none+ +fsr-none+))
  (check-op2-all-rm "mul.d (1+u)^2" 'mul.d (logior +f64-1+ 1) (logior +f64-1+ 1)
                    (list (logior +f64-1+ 2) (logior +f64-1+ 2) (logior +f64-1+ 3) (logior +f64-1+ 2))
                    (list +fsr-i+ +fsr-i+ +fsr-i+ +fsr-i+))
  (check-op2-all-rm "mul.d max/2^2" 'mul.d +f64-max-2+ +f64-max-2+
                    (list +f64-pinf+ +f64-max+ +f64-pinf+ +f64-max+)
                    (list +fsr-oi+ +fsr-oi+ +fsr-oi+ +fsr-oi+))
  (check-op2-all-rm "mul.d min_norm^2" 'mul.d +f64-min-norm+ +f64-min-norm+
                    (list +f64-p0+ +f64-p0+ 1 +f64-p0+)
                    (list +fsr-ui+ +fsr-ui+ +fsr-ui+ +fsr-ui+))
  (check-op2-all-rm "mul.d pinf*0" 'mul.d +f64-pinf+ +f64-p0+
                    (list +f64-dnan+ +f64-dnan+ +f64-dnan+ +f64-dnan+)
                    (list +fsr-v+ +fsr-v+ +fsr-v+ +fsr-v+))

  ;; 6. MADD.D / MSUB.D / MADDN.D: single-rounding precision, NaN priority, no-flags MADDN
  (let ((cpu (run-dfp '((madd.d f0 f1 f2))
                      :fr-init (list (list 0 (logior #x8000000000000000 +f64-1+ 2))
                                     (list 1 (logior +f64-1+ 1))
                                     (list 2 (logior +f64-1+ 1))))))
    (dfp-check-hex "madd.d fused precision 2^-104" (aref (xtensa-fr cpu) 0) #x3970000000000000)
    (dfp-check "madd.d fused exact FSR" (xtensa-fsr cpu) +fsr-none+))
  ;; MSUB.D: 10.0 - 2.0 * 3.0 = 4.0
  (let ((cpu (run-dfp '((msub.d f0 f1 f2))
                      :fr-init '((0 #x4024000000000000) (1 #x4000000000000000) (2 #x4008000000000000)))))
    (dfp-check-hex "msub.d 10 - 2*3 = 4" (aref (xtensa-fr cpu) 0) +f64-4+)
    (dfp-check "msub.d exact FSR" (xtensa-fsr cpu) +fsr-none+))
  ;; DFPU MADD NaN priority: fr (c), then ft (b), then fs (a); inf*0 + qNaN -> qNaN + FSR_V
  (let ((cpu (run-dfp '((madd.d f0 f1 f2))
                      :fr-init (list (list 0 +f64-1+) (list 1 +f64-qnan2+) (list 2 +f64-qnan3+)))))
    (dfp-check-hex "madd.d NaN priority ft over fs" (aref (xtensa-fr cpu) 0) +f64-qnan3+)
    (dfp-check "madd.d qnan FSR" (xtensa-fsr cpu) +fsr-none+))
  (let ((cpu (run-dfp '((madd.d f0 f1 f2))
                      :fr-init (list (list 0 +f64-qnan1+) (list 1 +f64-pinf+) (list 2 +f64-p0+)))))
    (dfp-check-hex "madd.d qnan1 + inf*0" (aref (xtensa-fr cpu) 0) +f64-qnan1+)
    (dfp-check "madd.d qnan1 + inf*0 FSR_V" (xtensa-fsr cpu) +fsr-v+))
  ;; MADDN.D: always RNE (ignores FCR=RUP=2) and does not modify FSR
  (let ((cpu (run-dfp '((maddn.d f0 f1 f2))
                      :fcr 2
                      :fr-init (list (list 0 +f64-p0+) (list 1 (logior +f64-1+ 1)) (list 2 (logior +f64-1+ 1))))))
    (dfp-check-hex "maddn.d ignores FCR=RUP (RNE)" (aref (xtensa-fr cpu) 0) (logior +f64-1+ 2))
    (dfp-check "maddn.d leaves FSR 0" (xtensa-fsr cpu) +fsr-none+))

  ;; 7. Full compiler double-precision division and square-root sequences + RECIP0.D / RSQRT0.D
  (defun run-divd-seq (a b rm)
    (run-dfp '((div0.d f11 f2) (nexp01.d f13 f2) (const.d f14 1) (maddn.d f14 f13 f11)
               (mov.d f10 f11) (mov.d f15 f2) (nexp01.d f12 f1) (maddn.d f10 f14 f11)
               (const.d f14 1) (const.d f0 0) (neg.d f9 f12) (maddn.d f14 f13 f10)
               (maddn.d f0 f9 f11) (mkdadj.d f15 f1) (maddn.d f10 f14 f10) (maddn.d f9 f13 f0)
               (const.d f14 1) (maddn.d f14 f13 f10) (maddn.d f0 f9 f10) (neg.d f9 f12)
               (maddn.d f10 f14 f10) (maddn.d f9 f13 f0) (addexpm.d f0 f15) (addexp.d f10 f15)
               (divn.d f0 f9 f10))
             :fcr rm :fr-init (list (list 1 a) (list 2 b))))

  (loop for rm from 0 to 3
        for want in '(#x3FE5555555555555 #x3FE5555555555555 #x3FE5555555555556 #x3FE5555555555555)
        do (let ((cpu (run-divd-seq +f64-2+ +f64-3+ rm)))
             (dfp-check-hex (format nil "divd_seq 2/3 rm=~D" rm) (aref (xtensa-fr cpu) 0) want)
             (dfp-check (format nil "divd_seq 2/3 rm=~D fsr" rm) (xtensa-fsr cpu) +fsr-i+)))
  (let ((cpu (run-divd-seq +f64-1+ +f64-p0+ 0)))
    (dfp-check-hex "divd_seq 1/0 = +inf" (aref (xtensa-fr cpu) 0) +f64-pinf+)
    (dfp-check "divd_seq 1/0 FSR_Z" (xtensa-fsr cpu) +fsr-z+))
  (let ((cpu (run-divd-seq +f64-p0+ +f64-p0+ 0)))
    (dfp-check-hex "divd_seq 0/0 = dnan" (aref (xtensa-fr cpu) 0) +f64-dnan+)
    (dfp-check "divd_seq 0/0 FSR_V" (xtensa-fsr cpu) +fsr-v+))
  (let ((cpu (run-divd-seq +f64-0.5+ +f64-max+ 2)))
    (dfp-check-hex "divd_seq 0.5/max RUP subnormal" (aref (xtensa-fr cpu) 0) #x0002000000000001)
    (dfp-check "divd_seq 0.5/max FSR_UI" (xtensa-fsr cpu) +fsr-ui+))

  (defun run-sqrtd-seq (a rm)
    (run-dfp '((sqrt0.d f10 f1) (const.d f11 0) (maddn.d f11 f10 f10) (nexp01.d f12 f1)
               (const.d f0 3) (addexp.d f12 f0) (maddn.d f0 f11 f12) (nexp01.d f11 f1)
               (neg.d f13 f11) (maddn.d f10 f0 f10) (const.d f0 0) (const.d f14 0) (const.d f15 0)
               (maddn.d f0 f13 f10) (maddn.d f14 f10 f12) (const.d f12 3) (maddn.d f15 f12 f10)
               (maddn.d f11 f0 f0) (maddn.d f12 f14 f10) (neg.d f10 f15) (maddn.d f0 f11 f10)
               (maddn.d f15 f12 f15) (mksadj.d f10 f1) (nexp01.d f1 f1) (maddn.d f1 f0 f0)
               (neg.d f11 f15) (addexpm.d f0 f10) (addexp.d f11 f10) (divn.d f0 f1 f11))
             :fcr rm :fr-init (list (list 1 a))))

  (loop for rm from 0 to 3
        for want in '(#x3FF6A09E667F3BCD #x3FF6A09E667F3BCC #x3FF6A09E667F3BCD #x3FF6A09E667F3BCC)
        do (let ((cpu (run-sqrtd-seq +f64-2+ rm)))
             (dfp-check-hex (format nil "sqrtd_seq sqrt(2) rm=~D" rm) (aref (xtensa-fr cpu) 0) want)
             (dfp-check (format nil "sqrtd_seq sqrt(2) rm=~D fsr" rm) (xtensa-fsr cpu) +fsr-i+)))
  (let ((cpu (run-sqrtd-seq (logior #x8000000000000000 +f64-1+) 0)))
    (dfp-check-hex "sqrtd_seq sqrt(-1) = dnan" (aref (xtensa-fr cpu) 0) +f64-dnan+)
    (dfp-check "sqrtd_seq sqrt(-1) FSR_V" (xtensa-fsr cpu) +fsr-v+))

  ;; RECIP0.D & RSQRT0.D
  (let ((cpu (run-dfp '((recip0.d f1 f0) (rsqrt0.d f2 f0)) :fr-init (list (list 0 +f64-4+)))))
    (dfp-check-hex "recip0.d 1/4 = 0.25" (aref (xtensa-fr cpu) 1) #x3FD0000000000000)
    (dfp-check-hex "rsqrt0.d 1/sqrt(4) = 0.5" (aref (xtensa-fr cpu) 2) +f64-0.5+)
    (dfp-check "recip0/rsqrt0 exact FSR" (xtensa-fsr cpu) +fsr-none+))
  (let ((cpu (run-dfp '((rsqrt0.d f1 f0)) :fr-init (list (list 0 +f64-n0+)))))
    (dfp-check-hex "rsqrt0.d -0 = -inf" (aref (xtensa-fr cpu) 1) +f64-ninf+)
    (dfp-check "rsqrt0.d -0 FSR_Z" (xtensa-fsr cpu) +fsr-z+))

  ;; Single-precision div/sqrt sequences (matches QEMU test_fp0_div.S / test_fp0_sqrt.S)
  (let ((cpu (run-dfp '((div0.s f11 f2) (nexp01.s f13 f2) (const.s f14 1) (maddn.s f14 f13 f11)
                        (mov.s f10 f11) (mov.s f15 f2) (nexp01.s f12 f1) (maddn.s f10 f14 f11)
                        (mkdadj.s f15 f1) (addexpm.s f0 f15) (addexp.s f10 f15) (divn.s f0 f9 f10))
                      :fcr 0 :fr-init '((1 #x40000000) (2 #x40400000))))) ; 2.0 / 3.0
    (dfp-check-hex "divs_seq 2/3 RNE" (aref (xtensa-fr cpu) 0) #x3F2AAAAB)
    (dfp-check "divs_seq 2/3 FSR_I" (xtensa-fsr cpu) +fsr-i+))
  (let ((cpu (run-dfp '((sqrt0.s f10 f1) (mksadj.s f10 f1) (addexpm.s f0 f10) (addexp.s f11 f10)
                        (divn.s f0 f1 f11))
                      :fcr 2 :fr-init '((1 #x40000000))))) ; sqrt(2.0) RUP
    (dfp-check-hex "sqrt_seq sqrt(2) RUP" (aref (xtensa-fr cpu) 0) #x3FB504F4)
    (dfp-check "sqrt_seq sqrt(2) FSR_I" (xtensa-fsr cpu) +fsr-i+))

  ;; 8. Conversions: CVTD.S, CVTS.D, ROUND.D, TRUNC.D, FLOOR.D, CEIL.D, UTRUNC.D, FLOAT.D, UFLOAT.D
  ;; CVTD.S normal + NaN payload preservation
  (let ((cpu (run-dfp '((cvtd.s f1 f0) (cvtd.s f3 f2))
                      :fr-init '((0 #x3FC00000) (2 #x7FC00005)))))
    (dfp-check-hex "cvtd.s 1.5" (aref (xtensa-fr cpu) 1) +f64-1.5+)
    (dfp-check-hex "cvtd.s qnan payload" (aref (xtensa-fr cpu) 3) #x7FF80000A0000000)
    (dfp-check "cvtd.s qnan FSR" (xtensa-fsr cpu) +fsr-none+))
  (let ((cpu (run-dfp '((cvtd.s f1 f0)) :fr-init '((0 #x7F800005)))))
    (dfp-check-hex "cvtd.s snan quieted" (aref (xtensa-fr cpu) 1) #x7FF80000A0000000)
    (dfp-check "cvtd.s snan FSR_V" (xtensa-fsr cpu) +fsr-v+))

  ;; CVTS.D rounding modes + overflow + NaN narrowing
  (loop for rm from 0 to 3
        for want in '(#x3F800000 #x3F800000 #x3F800001 #x3F800000)
        do (let ((cpu (run-dfp '((cvts.d f1 f0)) :fcr rm :fr-init '((0 #x3FF0000000000001)))))
             (dfp-check-hex (format nil "cvts.d 1+2^-52 rm=~D" rm) (aref (xtensa-fr cpu) 1) want)
             (dfp-check (format nil "cvts.d 1+2^-52 rm=~D fsr" rm) (xtensa-fsr cpu) +fsr-i+)))
  (let ((cpu (run-dfp '((cvts.d f1 f0)) :fcr 1 :fr-init (list (list 0 +f64-max+)))))
    (dfp-check-hex "cvts.d DBL_MAX RTZ = FLT_MAX" (aref (xtensa-fr cpu) 1) #x7F7FFFFF)
    (dfp-check "cvts.d DBL_MAX FSR_OI" (xtensa-fsr cpu) +fsr-oi+))

  ;; ROUND.D / TRUNC.D / FLOOR.D / CEIL.D on -1.25 * 2^1 = -2.5, +1.5, NaN, -Inf, +Inf
  (let ((cpu (run-dfp '((round.d a2 f0 1) (trunc.d a3 f0 1) (floor.d a4 f0 1) (ceil.d a5 f0 1))
                      :fr-init '((0 #xBFF4000000000000))))) ; -1.25
    (dfp-check-hex "round.d -1.25*2 = -2" (aref (xtensa-ar cpu) 2) #xFFFFFFFE)
    (dfp-check-hex "trunc.d -1.25*2 = -2" (aref (xtensa-ar cpu) 3) #xFFFFFFFE)
    (dfp-check-hex "floor.d -1.25*2 = -3" (aref (xtensa-ar cpu) 4) #xFFFFFFFD)
    (dfp-check-hex "ceil.d  -1.25*2 = -2" (aref (xtensa-ar cpu) 5) #xFFFFFFFE)
    (dfp-check "ftoi inexact FSR_I" (xtensa-fsr cpu) +fsr-i+))
  (let ((cpu (run-dfp '((round.d a2 f0 0) (trunc.d a3 f1 0) (floor.d a4 f2 0))
                      :fr-init (list (list 0 +f64-qnan1+) (list 1 +f64-ninf+) (list 2 +f64-pinf+)))))
    (dfp-check-hex "round.d NaN = INT32_MAX" (aref (xtensa-ar cpu) 2) #x7FFFFFFF)
    (dfp-check-hex "trunc.d -Inf = INT32_MIN" (aref (xtensa-ar cpu) 3) #x80000000)
    (dfp-check-hex "floor.d +Inf = INT32_MAX" (aref (xtensa-ar cpu) 4) #x7FFFFFFF)
    (dfp-check "ftoi special FSR_V" (xtensa-fsr cpu) +fsr-v+))

  ;; UTRUNC.D: unsigned > 2^31, overflow >= 2^32, NaN, negative
  (let ((cpu (run-dfp '((utrunc.d a2 f0 0)) :fr-init '((0 #x41E8000000000000))))) ; 3221225472.0 = #xC0000000
    (dfp-check-hex "utrunc.d 0xC0000000" (aref (xtensa-ar cpu) 2) #xC0000000)
    (dfp-check "utrunc.d exact FSR" (xtensa-fsr cpu) +fsr-none+))
  (let ((cpu (run-dfp '((utrunc.d a2 f0 0)) :fr-init '((0 #x41F0000000000000))))) ; 2^32
    (dfp-check-hex "utrunc.d 2^32 saturates" (aref (xtensa-ar cpu) 2) #xFFFFFFFF)
    (dfp-check "utrunc.d 2^32 FSR_V" (xtensa-fsr cpu) +fsr-v+))
  (let ((cpu (run-dfp '((utrunc.d a2 f0 0)) :fr-init (list (list 0 +f64-qnan1+)))))
    (dfp-check-hex "utrunc.d NaN = 0xFFFFFFFF" (aref (xtensa-ar cpu) 2) #xFFFFFFFF)
    (dfp-check "utrunc.d NaN FSR_V" (xtensa-fsr cpu) +fsr-v+))
  (let ((cpu (run-dfp '((utrunc.d a2 f0 0)) :fr-init '((0 #xBFF8000000000000))))) ; -1.5
    (dfp-check-hex "utrunc.d -1.5 = -1" (aref (xtensa-ar cpu) 2) #xFFFFFFFF)
    (dfp-check "utrunc.d -1.5 FSR_V" (xtensa-fsr cpu) +fsr-v+))

  ;; FLOAT.D & UFLOAT.D (exact in f64 for all 32-bit ints, with scale 2^-tt)
  (let ((cpu (run-dfp '((float.d f0 a2 0) (float.d f1 a3 2) (ufloat.d f2 a2 0) (ufloat.d f3 a4 1))
                      :ar-init '((2 #xFFFFFFFF) (3 #xFFFFFFFC) (4 #x80000000)))))
    (dfp-check-hex "float.d -1" (aref (xtensa-fr cpu) 0) #xBFF0000000000000)
    (dfp-check-hex "float.d -4 * 2^-2 = -1" (aref (xtensa-fr cpu) 1) #xBFF0000000000000)
    (dfp-check-hex "ufloat.d 0xFFFFFFFF" (aref (xtensa-fr cpu) 2) #x41EFFFFFFFE00000)
    (dfp-check-hex "ufloat.d 2^31 * 2^-1 = 2^30" (aref (xtensa-fr cpu) 3) #x41D0000000000000)
    (dfp-check "float.d/ufloat.d exact FSR" (xtensa-fsr cpu) +fsr-none+))

  ;; 9. Comparisons: UN.D, OEQ.D, UEQ.D, OLT.D, ULT.D, OLE.D, ULE.D (+ signaling vs quiet NaN flags)
  (let ((cpu (run-dfp '((un.d b0 f0 f1) (oeq.d b1 f0 f1) (ueq.d b2 f0 f1)
                        (olt.d b3 f0 f1) (ult.d b4 f0 f1) (ole.d b5 f0 f1) (ule.d b6 f0 f1))
                      :fr-init (list (list 0 +f64-1+) (list 1 +f64-2+)))))
    ;; 1.0 vs 2.0: un=0 oeq=0 ueq=0 olt=1 ult=1 ole=1 ule=1 -> #b1111000 = #x78
    (dfp-check-hex "cmp.d 1 < 2" (xtensa-br cpu) #x78)
    (dfp-check "cmp.d 1 < 2 FSR" (xtensa-fsr cpu) +fsr-none+))
  (let ((cpu (run-dfp '((oeq.d b0 f0 f1) (ole.d b1 f0 f1) (olt.d b2 f0 f1))
                      :fr-init (list (list 0 +f64-p0+) (list 1 +f64-n0+)))))
    ;; +0.0 == -0.0: oeq=1 ole=1 olt=0 -> #b011 = 3
    (dfp-check-hex "cmp.d +0 == -0" (xtensa-br cpu) 3))
  ;; Quiet comparisons on QNaN do NOT set FSR_V; OLT.D and OLE.D DO set FSR_V!
  (let ((cpu (run-dfp '((un.d b0 f0 f1) (oeq.d b1 f0 f1) (ueq.d b2 f0 f1)
                        (ult.d b3 f0 f1) (ule.d b4 f0 f1))
                      :fr-init (list (list 0 +f64-1+) (list 1 +f64-qnan1+)))))
    ;; un=1 oeq=0 ueq=1 ult=1 ule=1 -> #b11101 = #x1D
    (dfp-check-hex "quiet cmp.d QNaN" (xtensa-br cpu) #x1D)
    (dfp-check "quiet cmp.d QNaN no FSR_V" (xtensa-fsr cpu) +fsr-none+))
  (let ((cpu (run-dfp '((olt.d b0 f0 f1)) :fr-init (list (list 0 +f64-1+) (list 1 +f64-qnan1+)))))
    (dfp-check "olt.d QNaN = 0" (xtensa-br cpu) 0)
    (dfp-check "olt.d QNaN FSR_V" (xtensa-fsr cpu) +fsr-v+))
  (let ((cpu (run-dfp '((ole.d b0 f0 f1)) :fr-init (list (list 0 +f64-1+) (list 1 +f64-qnan1+)))))
    (dfp-check "ole.d QNaN = 0" (xtensa-br cpu) 0)
    (dfp-check "ole.d QNaN FSR_V" (xtensa-fsr cpu) +fsr-v+))
  (let ((cpu (run-dfp '((oeq.d b0 f0 f1)) :fr-init (list (list 0 +f64-1+) (list 1 +f64-snan1+)))))
    (dfp-check "oeq.d SNaN = 0" (xtensa-br cpu) 0)
    (dfp-check "oeq.d SNaN FSR_V" (xtensa-fsr cpu) +fsr-v+))

  ;; 10. Conditional moves on 64-bit doubles (DFPU moves full 64 bits)
  (let ((cpu (run-dfp '((olt.d b0 f1 f2)
                        (moveqz.s f3 f1 a2)   ; a2=0 -> taken
                        (movnez.s f4 f1 a2)   ; a2=0 -> not taken
                        (movltz.s f5 f2 a3)   ; a3=-1 -> taken
                        (movgez.s f6 f2 a3)   ; a3=-1 -> not taken
                        (movt.s   f7 f1 b0)   ; b0=1 -> taken
                        (movf.s   f8 f1 b0))  ; b0=1 -> not taken
                      :ar-init '((2 0) (3 #xFFFFFFFF))
                      :fr-init '((1 #x400921FB54442D18) (2 #x401921FB54442D18)
                                 (3 #x1111111111111111) (4 #x2222222222222222)
                                 (5 #x3333333333333333) (6 #x4444444444444444)
                                 (7 #x5555555555555555) (8 #x6666666666666666)))))
    (dfp-check-hex "moveqz.s 64-bit taken"     (aref (xtensa-fr cpu) 3) #x400921FB54442D18)
    (dfp-check-hex "movnez.s 64-bit not taken" (aref (xtensa-fr cpu) 4) #x2222222222222222)
    (dfp-check-hex "movltz.s 64-bit taken"     (aref (xtensa-fr cpu) 5) #x401921FB54442D18)
    (dfp-check-hex "movgez.s 64-bit not taken" (aref (xtensa-fr cpu) 6) #x4444444444444444)
    (dfp-check-hex "movt.s   64-bit taken"     (aref (xtensa-fr cpu) 7) #x400921FB54442D18)
    (dfp-check-hex "movf.s   64-bit not taken" (aref (xtensa-fr cpu) 8) #x6666666666666666)))

(format t "xtensa_dfp: ~D checks, ~D wrong~%" *dfp-checks* *dfp-wrong*)
(unless (= *dfp-wrong* 0) (error "xtensa_dfp: ~D wrong" *dfp-wrong*))
