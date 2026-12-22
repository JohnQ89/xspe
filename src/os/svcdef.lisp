;;;; svcdef.lisp - DEFSVC-DECL: a call of an operating system, declared once for the kernel that answers it (a guest's) and
;;;; the kit that makes it (a host's).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; (define-svc-table) in an operating system's package gives it a table of its own and what reads it, at transpile time:
;;;;
;;;;   (defsvc-decl NUMBER lisp-name "Name" property value ...)    one call; :args is ((lisp-name type ...) ...), in order
;;;;   *svc-decls*                the calls declared, ((number lisp-name "Name" plist) ...), by number
;;;;   (svc-decl n)               the declaration of call N, or NIL
;;;;   (svc-decl-by-name name)    the declaration of the call named NAME (its lisp-name, or its "Name"), or NIL
;;;;   (svc-arg n arg)            the argument named ARG of call N
;;;;
;;;; What a type is and what else an argument says (its registers, where they do not follow from its place) are the
;;;; system's, said beside its declarations. The tables are apart, as a kit may answer one system's calls and run on
;;;; another.

(defpackage :os
  (:use :cl)
  (:export #:define-svc-table))

(in-package :os)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun svc-declare-form (table number lisp-name name plist)
    "DEFSVC-DECL's expansion: the call among those of the variable TABLE, in place of an older one of its number"
    `(eval-when (:compile-toplevel :load-toplevel :execute)
       (setq ,table (sort (cons (list ,number ',lisp-name ,name ',plist)
                                (remove ,number ,table :key #'first))
                          #'< :key #'first))
       ',lisp-name)))

(defmacro define-svc-table ()
  (let ((table (intern "*SVC-DECLS*")) (decl (intern "SVC-DECL")))
    `(progn
       (eval-when (:compile-toplevel :load-toplevel :execute)
         (defvar ,table nil "((number lisp-name \"Name\" plist) ...), by number")
         (defun ,decl (n)
           "the declaration of SVC N, or NIL"
           (find n ,table :key #'first))
         (defun ,(intern "SVC-DECL-BY-NAME") (name)
           "the declaration of the SVC named NAME, its lisp-name or its \"Name\", or NIL"
           (if (stringp name)
               (find name ,table :key #'third :test #'string=)
               (find name ,table :key #'second)))
         (defun ,(intern "SVC-ARG") (n arg)
           "the argument named ARG (a symbol) of SVC N: (name type ...)"
           (find arg (getf (fourth (,decl n)) :args) :key #'first :test #'string=)))
       (defmacro ,(intern "DEFSVC-DECL") (number lisp-name name &rest plist)
         (svc-declare-form ',table number lisp-name name plist)))))
