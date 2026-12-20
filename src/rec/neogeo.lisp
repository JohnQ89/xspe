;;;; neogeo.lisp - Neo Geo arcade board binding to the shared 68000 recompiler (src/rec/m68k.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :rec)

(define-rec-m68k-machine
  :step sys.neogeo::neogeo-step
  :step-block sys.neogeo::neogeo-step-block
  :peek16 sys.neogeo::ng-peek16
  :cycles sys.neogeo::ng-cycles
  :bus-clocks sys.neogeo::+bus-clocks+
  :now sys.neogeo::*now*
  :next-event sys.neogeo::*next-event*
  :insns sys.neogeo::*insns*
  :insn-limit sys.neogeo::*insn-limit*
  :code-dirty sys.neogeo::*code-dirty*
  :code-lines sys.neogeo::*code-lines*
  :rom-size sys.neogeo::*prom-size*
  :rom-max #x100000
  :ram-base #x100000
  :ram-end #x200000
  :extra-code-p (or (and (>= a #x200000) (< a #x300000)
                         (let ((base (+ #x100000 (* sys.neogeo::*prom-bank* #x100000))))
                           (declare (type u32 base))
                           (and (> sys.neogeo::*prom-size* (+ base margin))
                                (let ((span (min #x100000 (- sys.neogeo::*prom-size* base))))
                                  (declare (type u32 span))
                                  (< (- a #x200000) (- span margin))))))
                    (and (>= a #xC00000) (< a #xD00000)
                         (> sys.neogeo::*bios-size* margin)
                         (let ((span (min sys.neogeo::*bios-size* #x20000)))
                           (declare (type u32 span))
                           (< (logand a #x1FFFF) (- span margin))))))
