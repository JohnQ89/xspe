;;;; fpmode.lisp - the SH-4's float mode declared (src/core/fmode.lisp): where FPSCR leaves IEEE 754.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The rules are fpu.lisp's ([SH4SM] 6, [MAME] sh4fpu.cpp): every NaN
;;;; operand or invalid result gives the SH-4's canonical quiet NaN
;;;; (#x7FBFFFFF in binary32, #x7FF7FFFFFFFFFFFF in binary64); FPSCR.RM
;;;; selects round-to-nearest (0) or toward zero (1); FPSCR.DN flushes
;;;; subnormal operands and results to signed zero; FPSCR.PR selects single
;;;; or double precision; FPSCR.SZ selects 32-bit or pair FMOV.

(in-package :isa.sh)

(deffloat-mode sh4 :fpscr
  :formats (:f32 :f64)
  :control (fpscr (rm 0 2) (enables 7 5) (dn 18 1) (prbit 19 1) (szbit 20 1))
  :rounding (:rne :rtz :field (0 2) :codes (:rne :rtz :rne :rne))
  :nan-rule :default
  :default-nan ((:f32 . #x7FBFFFFF) (:f64 . #x7FF7FFFFFFFFFFFF))
  :daz (18) :ftz (18) :ftz-tiny :after
  :exceptions (:slot fpscr :sticky ((:invalid 6) (:divzero 5) (:overflow 4) (:underflow 3) (:inexact 2))
               :last ((:invalid 16) (:divzero 15) (:overflow 14) (:underflow 13) (:inexact 12))))
