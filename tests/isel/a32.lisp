;; AArch32 -> x86-64: covering what A32, T32 and T16 instructions write with
;; x86-64 forms (src/isel/a32x86.lisp), each covering checked against the
;; guest instruction on random inputs, under its ITSTATE and its cond AL
(in-package :isel)
(print-a32-x86 8)
;; the conditions the recompiler tests before a conditional instruction
(dolist (c (guest-predicate-plans 'isa.a32::a32 (isel-host :x86)))
  (format t "cond ~D [~D]~{ ~S~}~%" (first c) (second c) (plan-ssa (third c))))
;; IT's ITSTATE, an expression of its fields
(format t "it writes ~S~%" (guest-predicate-carried-written 'isa.a32::t16 (find-insn 'isa.a32::t16 'isa.a32::it-t1)))
