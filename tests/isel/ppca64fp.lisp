;;;; ppca64fp.lisp - the PPU's floats and the SPU's doubles onto A64 under an hle build (the kit's: the FPSCRs' flags
;;;; left out).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; isel_ppca64 counts the auto pair's plans with no build model, where every float instruction writes the FPSCR's
;;;; flags too, so it says nothing of the floats a kit runs; isel_spua64 says nothing of the SPU's doubles for the same
;;;; reason. Here each scalar float instruction, each VMX one and each of those doubles is
;;;; searched and proved as the kit's build does it (GUEST-PLANS: the plans kept are the proved ones), one line
;;;; each: its plans, or the reason it has none.
(in-package :isel)

(defun ppca64fp-report (title names &optional (guest 'isa.ppc::ppu))
  (multiple-value-bind (plans refusals)
      (guest-plans guest (isel-host :a64) :names names :narrow-scalar t :limit 3600)
    (dolist (n names)
      (let ((plan (assoc n plans)) (why (second (assoc n refusals))))
        (format t "~(~A~): ~:[none~;proved~]~@[, ~A~]~%" n (cdr plan) why)))
    (format t "~A: ~D of ~D with a proved A64 plan~%" title (length plans) (length names))))

(ppca64fp-report "the PPU's scalar floats"
                 '(isa.ppc::fadd isa.ppc::fsub isa.ppc::fmul isa.ppc::fdiv isa.ppc::fsqrt isa.ppc::fmadd isa.ppc::fmsub
                   isa.ppc::fnmadd isa.ppc::fnmsub isa.ppc::frsp isa.ppc::fadds isa.ppc::fsubs isa.ppc::fmuls
                   isa.ppc::fdivs isa.ppc::fsqrts isa.ppc::fmadds isa.ppc::fmsubs isa.ppc::fnmadds isa.ppc::fnmsubs))

(ppca64fp-report "the PPU's VMX floats"
                 '(isa.ppc::vaddfp isa.ppc::vsubfp isa.ppc::vmaddfp isa.ppc::vnmsubfp isa.ppc::vmaxfp isa.ppc::vminfp
                   isa.ppc::vrefp isa.ppc::vcfsx isa.ppc::vcfux))

(ppca64fp-report "the SPU's doubles"
                 '(isa.spu::dfa isa.spu::dfs isa.spu::dfm isa.spu::dfma isa.spu::dfms isa.spu::dfnms isa.spu::dfnma)
                 'isa.spu::spu)
