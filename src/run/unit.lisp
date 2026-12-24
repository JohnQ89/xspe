;;;; unit.lisp - the command line of a machine's unit (core/unit.lisp): whether an SPU may have it, and the comparison.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; For the unit NAME: --no-NAME-spu leaves it to the PPU, --NAME-spu-check N has the PPU run each of an SPU's jobs again up to
;;;; field N. A machine with a unit loads this file before its main program, where (DEFINE-UNIT-OPTIONS NAME) makes the
;;;; variables, (UNIT-OPTIONS NAME) is the options for DEFINE-MACHINE-OPTIONS, (UNIT-BEGIN NAME) the start and (UNIT-END NAME)
;;;; the end of a run.

(in-package :run)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(define-unit-options unit-options unit-begin unit-end))
  (defun unit-text (name text) "TEXT with the unit's name for each ~A or ~(~A~)" (apply #'format nil text (make-list 4 :initial-element (symbol-name name))))
  (defun unit-options (name)
    `((:flag ,(unit-text name "--no-~(~A~)-spu") ,(unit-symbol name "*~A-UNIT-OFF*")
             ,(unit-text name "on a PS3: the ~A on the PPU (default: on an SPU, in a kit that writes code for them)"))
      (:number ,(unit-text name "--~(~A~)-spu-check") ,(unit-symbol name "*~A-UNIT-CHECK*") "N"
               "on a PS3: up to field N the PPU runs each of the SPU's jobs again to compare (default 0: never)"))))

(defmacro define-unit-options (name)
  (let ((off (unit-symbol name "*~A-UNIT-OFF*")) (check (unit-symbol name "*~A-UNIT-CHECK*")))
    `(progn (declaim (type u64 ,off ,check)) (defparameter ,off 0) (defparameter ,check 0))))

(defmacro unit-begin (name)
  "the unit to an SPU, where the options leave it one and the kit has code for it -> 0; -1: a comparison was asked for, and there
   is nothing to compare, which is said"
  (let ((check (unit-symbol name "*~A-UNIT-CHECK*")))
    `(let ((got (if (= ,(unit-symbol name "*~A-UNIT-OFF*") 0) (,(unit-symbol name "~A-UNIT-OPEN") (wrap 32 ,check)) 3)))
       (declare (type u32 got))
       (cond ((or (= got 1) (= ,check 0)) 0)
             (t (case got
                  (2 (say 0 ,(unit-text name "~(~A~): --~(~A~)-spu-check ") (udec ,check) ,(unit-text name ": this kit has no SPU to run the ~A on")))
                  (3 (say 0 ,(unit-text name "~(~A~): --~(~A~)-spu-check ") (udec ,check)
                          ,(unit-text name " compares an SPU's jobs, and --no-~(~A~)-spu gives it none"))))
                -1)))))

(defmacro unit-end (name) `(,(unit-symbol name "~A-UNIT-CLOSE")))
