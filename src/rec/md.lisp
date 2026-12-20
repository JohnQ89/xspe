;;;; md.lisp - the MD machine's binding to the shared 68000 recompiler (src/rec/m68k.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :rec)

(define-rec-m68k-machine
  :step sys.md::md-step
  :step-block sys.md::md-step-block
  :peek16 sys.md::md-peek16
  :cycles sys.md::md-cycles
  :bus-clocks sys.md::+bus-clocks+
  :now sys.md::*now*
  :next-event sys.md::*next-event*
  :insns sys.md::*insns*
  :insn-limit sys.md::*insn-limit*
  :code-dirty sys.md::*code-dirty*
  :code-lines sys.md::*code-lines*
  :rom-size sys.md::*rom-size*
  :ram-base #xE00000
  :ram-end #x1000000)
