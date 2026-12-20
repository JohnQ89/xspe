;; The PS2 vector units' upper and lower instructions on x86-64: the auto pair (src/isel/vux86.lisp,
;; autopair.lisp), every instruction searched, sampled and proved; VF and ACC as 128-bit registers,
;; an FMAC a lane map (src/isa/vu/micro.lisp's VU-FMAC) of the EE's exact double operations
;; (src/isa/mips/eefloat.lisp's -FORM macros). Each FMAC plan writes fd (or ACC), MAC and status;
;; a guard leaves out the cases the plan does not take (vf0 as an operand, whose lanes are constants):
;; the recompiler falls back to the interpreter there.
(in-package :isel)

(dolist (g '(isa.vu::vu-upper isa.vu::vu-lower))
  (let ((title (format nil "~(~A~) -> x86-64" (core::isa-key g))))
    (print-auto-pair title g (auto-pair-plans-for g :x86) (auto-pair-refusals g :x86))
    (print-auto-pair-tilings g :x86 :samples 8)
    (print-auto-pair-proofs title g :x86)))
