;;;; opts.lisp - unit tests for Xtensa FPU, threadptr, timer, external regs, TLB, cache, and debug options.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.xtensa)

(defvar *opt-checks* 0)
(defvar *opt-wrong* 0)

(defun opt-check (label got want)
  (incf *opt-checks*)
  (unless (equal got want)
    (incf *opt-wrong*)
    (format t "FAIL ~A: got ~S want ~S~%" label got want)))

(defun run-xt-words (words &key (steps 20) (setup nil))
  "Load 24-bit little-endian instruction WORDS at #x1000, run STEPS on de233."
  (let ((cpu (make-xtensa)) (addr #x1000))
    (dolist (w words)
      (mem-write 8 addr (ldb (byte 8 0) w))
      (mem-write 8 (+ addr 1) (ldb (byte 8 8) w))
      (mem-write 8 (+ addr 2) (ldb (byte 8 16) w))
      (incf addr 3))
    (xtensa-start cpu #x1000 #x4000)
    (when setup (funcall setup cpu))
    (xtensa-run cpu steps)
    cpu))

(defun rrr (op2 op1 r s t0)
  (logior (ash op2 20) (ash op1 16) (ash r 12) (ash s 8) (ash t0 4) 0))
(defun rri8 (imm8 r s t0 op0)
  (logior (ash imm8 16) (ash r 12) (ash s 8) (ash t0 4) op0))

;; 1. Thread pointer (WUR.THREADPTR / RUR.THREADPTR) + External regs (WER / RER) + Timer (CCOUNT)
(let ((cpu (run-xt-words
             (list (rrr 15 3 14 7 2)     ; wur.threadptr a2
                   (rrr 14 3 3 14 7)     ; rur.threadptr a3
                   (rrr 4 0 7 4 5)       ; wer a5, a4 (er[a4>>2] = a5)
                   (rrr 4 0 6 4 6)       ; rer a6, a4
                   (rrr 0 3 234 0 7)     ; rsr.ccount a7 -> special register 234 (#xEA: r=14, s=10)
                   )
             :steps 5
             :setup (lambda (c)
                      (setf (aref (xtensa-ar c) 2) #x12345678
                            (aref (xtensa-ar c) 4) #x10
                            (aref (xtensa-ar c) 5) #xCAFEBABE)))))
  (opt-check "threadptr roundtrip" (aref (xtensa-ar cpu) 3) #x12345678)
  (opt-check "rer/wer roundtrip" (aref (xtensa-ar cpu) 6) #xCAFEBABE)
  (opt-check "ccount incremented" (xtensa-ccount cpu) 5))

;; 2. FPU: CPENABLE disabled raises cause 32; enabled runs WFR, ADD.S, MUL.S, MADD.S, FLOAT.S, TRUNC.S, OLT.S, MOVT.S, SSI, LSI
(let ((cpu (run-xt-words (list (rrr 0 10 0 1 2)) :steps 1)))
  (opt-check "fp0 with CPENABLE=0 raises cause 32" (xtensa-exccause cpu) 32))

(let ((cpu (run-xt-words
             (list (rrr 15 10 1 2 5)     ; wfr f1, a2 (2.0 = #x40000000)
                   (rrr 15 10 2 3 5)     ; wfr f2, a3 (3.5 = #x40600000)
                   (rrr 0 10 3 1 2)      ; add.s f3, f1, f2 (5.5 = #x40B00000)
                   (rrr 2 10 4 1 2)      ; mul.s f4, f1, f2 (7.0 = #x40E00000)
                   (rrr 4 10 3 1 2)      ; madd.s f3, f1, f2 (5.5 + 7.0 = 12.5 = #x41480000)
                   (rrr 9 10 5 3 0)      ; trunc.s a5, f3, 0 -> 12
                   (rrr 12 10 6 5 1)     ; float.s f6, a5, 1 -> 12 * 2^-1 = 6.0 (#x40C00000)
                   (rrr 4 11 0 1 2)      ; olt.s b0, f1, f2 (2.0 < 3.5 -> b0=1)
                   (rrr 13 11 7 6 0)     ; movt.s f7, f6, b0 -> f7 = 6.0
                   (rri8 0 4 4 7 3)      ; ssi f7, a4, 0
                   (rri8 0 0 4 8 3)      ; lsi f8, a4, 0
                   (rrr 15 10 6 8 4))    ; rfr a6, f8
             :steps 12
             :setup (lambda (c)
                      (setf (xtensa-cpenable c) 1
                            (aref (xtensa-ar c) 2) #x40000000
                            (aref (xtensa-ar c) 3) #x40600000
                            (aref (xtensa-ar c) 4) #x3000)))))
  (opt-check "fp0 madd.s f3=12.5" (aref (xtensa-fr cpu) 3) #x41480000)
  (opt-check "fp0 trunc.s a5=12" (aref (xtensa-ar cpu) 5) 12)
  (opt-check "fp0 float.s f6=6.0" (aref (xtensa-fr cpu) 6) #x40C00000)
  (opt-check "fp1 olt.s b0=1" (logand (xtensa-br cpu) 1) 1)
  (opt-check "fp1+lsci+rfr a6=6.0" (aref (xtensa-ar cpu) 6) #x40C00000))

;; 3. TLB: WDTLB, RDTLB0, RDTLB1, PDTLB, IDTLB
(let ((cpu (run-xt-words
             (list (rrr 5 0 14 2 3)      ; wdtlb a3, a2 (vaddr=a2, paddr=a3)
                   (rrr 5 0 11 2 4)      ; rdtlb0 a4, a2
                   (rrr 5 0 15 2 5)      ; rdtlb1 a5, a2
                   (rrr 5 0 13 2 6)      ; pdtlb a6, a2 -> hit (the page | #x10 | way)
                   (rrr 5 0 12 2 0)      ; idtlb a2
                   (rrr 5 0 13 2 7))     ; pdtlb a7, a2 -> miss (0)
             :steps 6
             :setup (lambda (c)
                      (setf (aref (xtensa-ar c) 2) #x00010002 ; vpn #x10000, way 2
                            (aref (xtensa-ar c) 3) #x00050007)))))
  (opt-check "wdtlb+rdtlb0" (aref (xtensa-ar cpu) 4) #x00010001)
  (opt-check "wdtlb+rdtlb1" (aref (xtensa-ar cpu) 5) #x00050007)
  (opt-check "pdtlb hit" (aref (xtensa-ar cpu) 6) #x10012)
  (opt-check "idtlb+pdtlb miss" (aref (xtensa-ar cpu) 7) 0))

;; 4. BREAK sets DEBUGCAUSE.BI (#x04) and jumps to debug vector (level 6)
(let ((cpu (run-xt-words (list (rrr 0 0 4 1 2)) :steps 1)))
  (opt-check "break debugcause BI" (xtensa-debugcause cpu) #x04)
  (opt-check "break epc[6]" (aref (xtensa-epc cpu) 6) #x1000)
  (opt-check "break debug vector" (xtensa-pc cpu) #x2280))

(format t "xtensa_opts: ~D checks, ~D wrong~%" *opt-checks* *opt-wrong*)
(unless (= *opt-wrong* 0) (error "xtensa_opts: ~D wrong" *opt-wrong*))
