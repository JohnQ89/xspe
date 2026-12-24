;;;; unittoy.lisp - the unit of the DEFUNIT tests: a small ISA, its state, and the registers of devregbox.lisp's devices.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(defstruct (toy (:constructor make-toy ())) (pc 0 :type (unsigned-byte 32)) (sum 0 :type (unsigned-byte 32)))
(defisa toy :width 32 :endian :big :state toy)
(defconstant +toy-code+ #x4000)
(defparameter *toy* (make-toy))
(defparameter *toy-ran* 0)
(defparameter *toy-code-new* 1)
(defparameter *toy-lost* 0)
(defun toy-step (cpu) (incf (toy-pc cpu) 4) (incf (toy-sum cpu)))
(defun toy-read (n) (if (< n 16) (box-read (* 4 n) ) (bank-read (* 4 (- n 16)))))
(defun toy-write (n v) (if (< n 16) (box-write (* 4 n) v #xFFFFFFFF) (bank-write (* 4 (- n 16)) v)))
