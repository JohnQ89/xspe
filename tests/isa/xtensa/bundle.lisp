;;;; bundle.lisp - an Xtensa word that the table names and no source describes stops the run with its name.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; On kc705be: HiFi2's 8-byte bundle, op0 15 (gen/opcodes.lisp, AE_FORMAT).

(in-package :isa.xtensa)

(run-forms '((.byte #xF0 0 0 0 0 0 0 0)) '())
(format t "past it~%")
