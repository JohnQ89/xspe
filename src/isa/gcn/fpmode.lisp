;;;; fpmode.lisp - GCN's float mode declared (src/core/fmode.lisp): where its float rules leave IEEE 754.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; [AMDCI] (the Sea Islands ISA guide's VALU floating-point operations): a floating-point
;;;; operation that produces a NaN produces the canonical NaN 0x7FC00000, the kit's default NaN
;;;; (sign 0, the quiet bit only) in binary32. The same canonical NaN in binary64 is
;;;; 0x7FF8000000000000, also the kit's default. The core's primitives already return this NaN on
;;;; every NaN or invalid result, so GCN's semantics need no separate NaN arm; the mode states the
;;;; rule as data for isel (src/isel/fnan.lisp, fnan's FP-DEFAULT-NAN-BODY).

(in-package :isa.gcn)

(deffloat-mode gcn :gcn
  :formats (:f32 :f64)
  :nan-rule :default
  :default-nan :core)
