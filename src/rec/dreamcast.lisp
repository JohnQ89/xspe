;;;; dreamcast.lisp - Dreamcast binding to the shared SuperH recompiler (src/rec/sh.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :rec)

(define-rec-sh-machine
  :machine :sys.dreamcast
  :step sys.dreamcast::dreamcast-step
  :step-block sys.dreamcast::dreamcast-step-block
  :peek16 sys.dreamcast::dc-peek16
  :run-events sys.dreamcast::run-events
  :now sys.dreamcast::*now*
  :next-event sys.dreamcast::*next-event*
  :insns sys.dreamcast::*insns*
  :insn-limit sys.dreamcast::*insn-limit*
  :ram-base #x0C000000
  :ram-end #x0D000000)
