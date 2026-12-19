;; The N64's RSP -> A64: each instruction with one GPR result, a guest register a host register's low
;; half; the conditions of the branches a block holds; the loads and stores of DMEM, a window a block
;; reads and writes natively where the bytes do not wrap; every plan proved against the guest's semantics
;; (src/isel/guest-mips.lisp)
(in-package :isel)
(print-mips-rec :a64 'isa.mips::rsp)
(print-mips-rec-branches :a64 'isa.mips::rsp)
(print-mips-rec-windows :a64 'isa.mips::rsp)
