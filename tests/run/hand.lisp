;;;; hand.lisp - a machine for the test of a deterministic run's input (hand.cmake): a guest that polls every device.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A frame samples the eight pad slots, a key, the pointer and the key events, as the machines do. What the guest
;;;; reads goes into its state, and steers it as a menu does a game: a pressed button costs it instructions. The
;;;; summary says both, so two runs that got other input end on other numbers.

(defpackage :handtest
  (:use :cl :core :lib :run))

(in-package :handtest)

(declaim (type u64 *frames* *insns* *state* *pressed*))
(defparameter *frames* 0)
(defparameter *insns* 0)
(defparameter *state* #xCBF29CE484222325)
(defparameter *pressed* 0)             ; the reads that found something pressed, moved or plugged in

(define-machine-options "IMAGE: anything (the test machine boots nothing)")

(defun machine-boot () 0)
(define-machine-counters :frames *frames* :insns *insns*)

(defun got (value rest)
  "the guest read VALUE from a device that gives REST when nobody touches it"
  (declare (type u64 value rest))
  (setq *state* (wrap 64 (* (logxor *state* value) #x100000001B3))
        *insns* (+ *insns* 10 (logcount value)))
  (unless (= value rest)
    (setq *pressed* (+ *pressed* 1)))
  nil)

(defun machine-run (until)
  (declare (type u64 until) (ignorable until))
  (dotimes (slot 8)
    (got (host-hid-sample slot) (if (= slot 0) #x100000000 0))
    (got (wrap 32 (host-hid-axis slot hid-lx)) 0)
    (got (host-hid-stamp slot) 0))
  (got (host-pad-axes 0) #x80808080)
  (dotimes (usage 256) (got (host-hid-key usage) 0))
  (dotimes (panel 5) (got (host-pointer panel) 0))
  (dotimes (k 4) (got (host-key-event) 0))
  (setq *frames* (+ *frames* 1))
  +run-go+)

(defun machine-summary (real-us)
  (declare (type u64 real-us) (ignorable real-us))
  (say 0 "run: instructions " (udec *insns*) ", state " (hex *state* 16) ", reads of a hand " (udec *pressed*))
  nil)

(define-machine-entry)
