;;;; m65c60rf.lisp - an instruction with a write the front refuses keeps the plans of its other writes.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; BRK and JAM of the 6502 (mos6502) on the CDC 6600, set up as m65c60au.lisp says: BRK also writes the NMI
;;;; latch and JAM the halt flag, state that the pair does not name. That one write is refused, by its reason.
;;;; Each other write is a result of its own (GUEST-WRITE-PLANS), so its plan does not depend on it.

(in-package :isel)

(let* ((isa 'isa.m6502::mos6502)
       (*flag-registers* (list isa))
       (*static-flags* (list (list isa (cons 'isa.m6502::d 0))))
       (host (c60-host 'isa.cdc60::cdc6600
                       :memory '(:order :le :word-bits 60 :word-bytes 1 :read word-mem :write word-store
                                 :address-width 16))))
  (print-write-plans "BRK and JAM -> cdc6600"
                     (guest-write-plans isa host :names '(isa.m6502::brk-imp isa.m6502::jam-imp))))
