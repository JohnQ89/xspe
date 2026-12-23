;;;; madename.lisp - a local function named by GENSYM, after as many other GENSYMs as (%setting "made") says.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (dotimes (i (parse-integer (%setting "made"))) (gensym "X")))

(defmacro with-made (n)
  (let ((f (gensym "MADE")) (x (gensym "X")))
    `(flet ((,f (,x) (declare (type (unsigned-byte 32) ,x)) (wrap 32 (+ ,x 3))))
       (+ (,f ,n) (,f 4)))))

(defun use-made (n)
  (declare (type (unsigned-byte 32) n))
  (wrap 32 (with-made n)))

(define-entry main "main" ()
  (host-write-dec (use-made 5))
  nil)
