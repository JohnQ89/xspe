;;;; segas16.lisp - System 16B arcade board binding to the shared 68000 recompiler (src/rec/m68k.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :rec)

(define-rec-m68k-machine
  :step sys.segas16::s16-step
  :step-block sys.segas16::s16-step-block
  :peek16 sys.segas16::s16-peek16
  :cycles sys.segas16::s16-cycles
  :bus-clocks sys.segas16::+bus-clocks+
  :now sys.segas16::*now*
  :next-event sys.segas16::*next-event*
  :insns sys.segas16::*insns*
  :insn-limit sys.segas16::*insn-limit*
  :code-dirty sys.segas16::*code-dirty*
  :code-lines sys.segas16::*code-lines*
  :rom-size sys.segas16::*prom-size*
  :rom-max #x400000
  :ram-base #xFF0000
  :ram-end #x1000000)
