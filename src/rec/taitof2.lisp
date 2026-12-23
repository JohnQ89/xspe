;;;; taitof2.lisp - F2 arcade board binding to the shared 68000 recompiler (src/rec/m68k.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :rec)

(define-rec-m68k-machine
  :step sys.taitof2::tf2-step
  :step-block sys.taitof2::tf2-step-block
  :peek16 sys.taitof2::tf2-peek16
  :cycles sys.taitof2::tf2-cycles
  :bus-clocks sys.taitof2::+bus-clocks+
  :now sys.taitof2::*now*
  :next-event sys.taitof2::*next-event*
  :insns sys.taitof2::*insns*
  :insn-limit sys.taitof2::*insn-limit*
  :machine :sys.taitof2
  :rom-size sys.taitof2::*prom-size*
  :rom-max #x100000)
