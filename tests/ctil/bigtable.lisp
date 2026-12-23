;;;; bigtable.lisp - a table with more floats than ctil can hold as objects at once (CTIL_MAX_FLOATS, 1 << 20).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun fill-some (v from to)
    (loop for i from from below to do (setf (aref v i) (+ 0.5 (mod i 1021)))))
  (defun filled (n)
    (let ((v (make-array n :element-type 'single-float)))
      (loop for i from 0 below n by 1000 do (fill-some v i (min n (+ i 1000))))
      v)))

(declaim (type (simple-array single-float (1100000)) *floats*))
(defvar *floats* (filled 1100000))

(define-entry main "main" ()
  (host-write-dec (if (= (aref *floats* 1099999) 382.5) 1 0)) ; so that the table is reached
  nil)
