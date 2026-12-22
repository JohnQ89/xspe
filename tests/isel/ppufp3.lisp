;;;; ppufp3.lisp - the PPU's fused singles onto x86-64 with AVX2 and no AVX-512 (hostzen3.lisp), in an hle build.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Such a host rounds to nearest alone, so each plan rounds to odd from the fused result to nearest and its exact
;;;; error (core's FP-FUSED-ODD). Each instruction is searched and proved as the kit's build does it (GUEST-PLANS with
;;;; the pair's strategy, src/isel/files.cmake: the plans kept are the proved ones).
(in-package :isel)

(let ((names '(isa.ppc::fmadds isa.ppc::fmsubs isa.ppc::fnmadds isa.ppc::fnmsubs)))
  (multiple-value-bind (plans refusals)
      (guest-plans 'isa.ppc::ppu (isel-host :x86) :names names :strategy :best :narrow-scalar t :limit 3600)
    (dolist (n names)
      (format t "~(~A~): ~:[none~;proved~]~@[, ~A~]~%" n (cdr (assoc n plans)) (second (assoc n refusals))))))
