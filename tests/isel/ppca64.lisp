;;;; The PPU onto A64 (the auto pair "ppca64", cmake/pairplans.cmake): which of its instructions have an A64
;;;; plan, searched, sampled and proved. The list is the A64 recompiler's native set (src/rec/ppc.lisp takes
;;;; the auto pair's plans, REC-HOST-TILINGS); one leaving it is a tile or a front change that lost it.
(in-package :isel)
(let* ((ts (auto-pair-plans-for 'isa.ppc::ppu :a64))
       (all (isa-insn-list 'isa.ppc::ppu))
       (with (sort (loop for x in ts when (cdr x) collect (string-downcase (symbol-name (car x)))) #'string<)))
  (format t "the PPU's instructions ~D, with an A64 plan ~D~%" (length all) (length with))
  (loop for rest on with by (lambda (l) (nthcdr 12 l))
        do (format t "~{~A~^ ~}~%" (subseq rest 0 (min 12 (length rest))))))
