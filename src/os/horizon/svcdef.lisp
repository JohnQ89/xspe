;;;; svcdef.lisp - the forms of Horizon's SVC table, which the build generates from ScarletNX's hos.svc.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; tools/isagen/svcgen.lisp writes <build>/gen/svc.lisp at build time from the hos.svc
;;;; of the ScarletNX tree XSPE_SCARLETNX_DIR names (cmake/horizon.cmake: not
;;;; pinned to a commit, not committed). Its forms, read here at transpile
;;;; time into *SVC-DECLS*:
;;;;
;;;;   (defsvc-types ("Name" size32 size64) ...)
;;;;   (defsvc-decl NUMBER lisp-name "Name" :flags (:stub :quiet :nowarn) :ret "Type"
;;;;     :ret64 (registers) :ret32 (registers)
;;;;     :args ((lisp-name "Type" :in|:out|:out-address (64-bit registers) (32-bit registers)) ...))
;;;;
;;;; An :out argument goes out in its registers after the return value; an
;;;; :out-address one is an address the SVC writes through, an input. A
;;;; value wider than a register takes several, low first. svc.lisp makes
;;;; the run-time functions from the table; the kernel's DEFSVC (the next
;;;; step) reads the registers of each argument from it, so no handler
;;;; names a register by hand.

(in-package :os.horizon)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *svc-types* nil "((\"Name\" size32 size64) ...)"))

(os:define-svc-table)   ; DEFSVC-DECL, *SVC-DECLS* and what reads it (src/os/svcdef.lisp)

(defmacro defsvc-types (&rest types)
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (setq *svc-types* ',types)
     nil))
