;;;; package.lisp - the ISA.ROP package: the recompiler's own operations.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(defpackage :isa.rop
  (:use :cl :core)
  (:export #:rop-cpu #:make-rop-cpu #:rop-cpu-r #:rop-cpu-pc #:rop-cpu-npc))
