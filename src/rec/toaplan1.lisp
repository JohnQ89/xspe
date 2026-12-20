;;;; toaplan1.lisp - Toaplan 1 arcade board binding to the shared 68000 recompiler (src/rec/m68k.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :rec)

(define-rec-m68k-machine
  :step sys.toaplan1::tp1-step
  :step-block sys.toaplan1::tp1-step-block
  :peek16 sys.toaplan1::tp1-peek16
  :cycles sys.toaplan1::tp1-cycles
  :bus-clocks sys.toaplan1::+bus-clocks+
  :now sys.toaplan1::*now*
  :next-event sys.toaplan1::*next-event*
  :insns sys.toaplan1::*insns*
  :insn-limit sys.toaplan1::*insn-limit*
  :code-dirty sys.toaplan1::*code-dirty*
  :code-lines sys.toaplan1::*code-lines*
  :rom-size sys.toaplan1::*prom-size*
  :rom-max #x080000
  :ram-base #x080000
  :ram-end #x090000)
