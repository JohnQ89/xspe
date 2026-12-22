;;;; examples.lisp - the worked examples that AMD's RDNA 1 guide prints, for the opcodes GCN and RDNA share
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.gcn)

;; The guide's own worked examples: the 100 that [RDNA1ISA] chapter 12 prints under the opcodes GCN has too, its
;; section, then rows of the operands and the result. They were written by neither author of the two readings.
;; A result of #xFFC00000 there is any NaN: the default one's sign is the generation's.
(defparameter *gcn-examples*
  '(
    (s_absdiff_i32 "12.1" (2 5 3) (#xFFFFFFFF 0 1) (#x80000000 0 #x80000000) (#x80000000 1 #x7FFFFFFF)
   (#x80000000 #xFFFFFFFF #x7FFFFFFF) (#x80000000 #xFFFFFFFE #x7FFFFFFE))
    (s_bcnt0_i32_b32 "12.3" (0 #x20) (#xCCCCCCCC #x10) (#xFFFFFFFF 0) (0 #x20) (#xCCCCCCCC #x10) (#xFFFFFFFF 0))
    (s_bcnt1_i32_b32 "12.3" (0 0) (#xCCCCCCCC #x10) (#xFFFFFFFF #x20) (0 0) (#xCCCCCCCC #x10) (#xFFFFFFFF #x20))
    (s_ff0_i32_b32 "12.3" (#xAAAAAAAA 0) (#x55555555 1) (0 0) (#xFFFFFFFF #xFFFFFFFF) (#xFFFEFFFF #x10)
   (#xAAAAAAAA 0) (#x55555555 1) (0 0) (#xFFFFFFFF #xFFFFFFFF) (#xFFFEFFFF #x10))
    (s_ff1_i32_b32 "12.3" (#xAAAAAAAA 1) (#x55555555 0) (0 #xFFFFFFFF) (#xFFFFFFFF 0) (#x10000 #x10) (#xAAAAAAAA 1)
   (#x55555555 0) (0 #xFFFFFFFF) (#xFFFFFFFF 0) (#x10000 #x10))
    (s_flbit_i32_b32 "12.3" (0 #xFFFFFFFF) (#xCCCC #x10) (#xFFFF3333 0) (#x7FFFFFFF 1) (#x80000000 0) (#xFFFFFFFF 0)
   (0 #xFFFFFFFF) (#xCCCC #x10) (#xFFFF3333 0) (#x7FFFFFFF 1) (#x80000000 0) (#xFFFFFFFF 0))
    (s_flbit_i32 "12.3" (0 #xFFFFFFFF) (#xCCCC #x10) (#xFFFF3333 #x10) (#x7FFFFFFF 1) (#x80000000 1)
   (#xFFFFFFFF #xFFFFFFFF) (0 #xFFFFFFFF) (#xCCCC #x10) (#xFFFF3333 #x10) (#x7FFFFFFF 1) (#x80000000 1)
   (#xFFFFFFFF #xFFFFFFFF))
    (s_abs_i32 "12.3" (1 1) (#x7FFFFFFF #x7FFFFFFF) (#x80000000 #x80000000) (#x80000001 #x7FFFFFFF)
   (#x80000002 #x7FFFFFFE) (#xFFFFFFFF 1))
    (v_rcp_f32 "12.8" (#xFF800000 #x80000000) (#xC0000000 #xBF000000) (#x80000000 #xFF800000) (0 #x7F800000)
   (#x7F800000 0))
    (v_rsq_f32 "12.8" (#xFF800000 #xFFC00000) (#x80000000 #xFF800000) (0 #x7F800000) (#x40800000 #x3F000000)
   (#x7F800000 0))
    (v_sqrt_f32 "12.8" (#xFF800000 #xFFC00000) (#x80000000 #x80000000) (0 0) (#x40800000 #x40000000)
   (#x7F800000 #x7F800000))
    (v_ffbh_u32 "12.8" (0 #xFFFFFFFF) (#x800000FF 0) (#x100000FF 3) (#xFFFF #x10) (1 #x1F))
    (v_ffbl_b32 "12.8" (0 #xFFFFFFFF) (#xFF000001 0) (#xFF000008 3) (#xFFFF0000 #x10) (#x80000000 #x1F))
    (v_ffbh_i32 "12.8" (0 #xFFFFFFFF) (#x40000000 1) (#x80000000 1) (#xFFFFFFF 4) (#xFFFF0000 #x10)
   (#xFFFFFFFE #x1F) (#xFFFFFFFF #xFFFFFFFF))))
