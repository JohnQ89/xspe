;;;; ppca64fp.lisp - the PPU's floats onto A64 under an hle build (the kit's: the FPSCR's flags left out).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; isel_ppca64 counts the auto pair's plans with no build model, where every float instruction writes the FPSCR's
;;;; flags too, so it says nothing of the floats a kit runs. Here each scalar float instruction is
;;;; searched and proved as the kit's build does it (GUEST-PLANS: the plans kept are the proved ones), one line
;;;; each: its plans, or the reason it has none.
(in-package :isel)

(defun ppca64fp-report (title names)
  (multiple-value-bind (plans refusals)
      (guest-plans 'isa.ppc::ppu (isel-host :a64) :names names :narrow-scalar t :limit 3600)
    (dolist (n names)
      (let ((plan (assoc n plans)) (why (second (assoc n refusals))))
        (format t "~(~A~): ~:[none~;proved~]~@[, ~A~]~%" n (cdr plan) why)))
    (format t "~A: ~D of ~D with a proved A64 plan~%" title (length plans) (length names))))

(ppca64fp-report "the PPU's scalar floats"
                 '(isa.ppc::fadd isa.ppc::fsub isa.ppc::fmul isa.ppc::fdiv isa.ppc::fsqrt isa.ppc::fmadd isa.ppc::fmsub
                   isa.ppc::fnmadd isa.ppc::fnmsub isa.ppc::frsp isa.ppc::fadds isa.ppc::fsubs isa.ppc::fmuls
                   isa.ppc::fdivs isa.ppc::fsqrts isa.ppc::fmadds isa.ppc::fmsubs isa.ppc::fnmadds isa.ppc::fnmsubs))
