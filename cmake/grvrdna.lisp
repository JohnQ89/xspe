;;;; grvrdna.lisp - print grv's plans and fusions on RDNA 2's forms (src/isel/grvrules.lisp; cmake/isplans.cmake runs it).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :isel)
;; The prices of the kinds that grvrdna.lisp lowers by hand and of a constant: a kit has no class prices to make them of.
;; ctil's own engines compile these plans without cost.lisp and price none.
(format t "(in-package :isel)~%~(~S~)~%" `(eval-when (:compile-toplevel :execute)
                                               (when (boundp 'isa.rdna:*rdna-grv-own-costs*)
                                                 (set 'isa.rdna:*rdna-grv-own-costs* ',(isa.rdna:rdna-grv-kind-costs))
                                                 (set 'isa.rdna:*rdna-grv-mov-cost* ,(isa.rdna:rdna-op-price "v_mov_b32")))))
(grv-dump-host-plans :rdna (isel-host :rdna-grv) 'define-grvrdna-plans)
