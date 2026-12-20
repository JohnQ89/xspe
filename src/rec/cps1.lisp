;;;; cps1.lisp - CPS-1 arcade board binding to the shared 68000 recompiler (src/rec/m68k.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :rec)

(define-rec-m68k-machine
  :step sys.cps1::cps1-step
  :step-block sys.cps1::cps1-step-block
  :peek16 sys.cps1::cps-peek16
  :cycles sys.cps1::cps-cycles
  :bus-clocks sys.cps1::+bus-clocks+
  :now sys.cps1::*now*
  :next-event sys.cps1::*next-event*
  :insns sys.cps1::*insns*
  :insn-limit sys.cps1::*insn-limit*
  :code-dirty sys.cps1::*code-dirty*
  :code-lines sys.cps1::*code-lines*
  :rom-size sys.cps1::*prom-size*
  :rom-max #x400000
  :ram-base #xFF0000
  :ram-end #x1000000)
