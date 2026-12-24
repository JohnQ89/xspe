;;;; spumap.lisp - which of the SPU's registers holds what in the code written for a machine's unit (spuunit.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The map is derived (regmap.lisp) from the unit's ISA (DEFUNIT, core/unit.lisp) and from the SPU's registers and calls
;;;; (isa/spu/abi.lisp). Loaded before emit.lisp, in the package that this second host of a kit has (ctil's --package-alias
;;;; rec=rec-spu where the kit's own host is there too).

(in-package :rec)

(defmacro define-unit-regmap (host)
  "the register map of the unit declared onto HOST"
  (unless *units* (error "no unit is declared (DEFUNIT), and the ~(~A~)'s registers are for one" host))
  `(define-auto-regmap ,(unit-get (first (first *units*)) :isa) ,host))
(define-unit-regmap :spu)
