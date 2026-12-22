;;;; partstop.lisp - an instruction no source describes, run by an executor that takes its word in parts, stops with its name.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)
(defstruct (vc (:conc-name vc-)) (r 0 :type (unsigned-byte 64)))
(defisa vc :width 8 :word 72 :state vc)
(defregs vc (r :width 64))
(definsn vc low "00000001 ------------------------------------------------------------- lo:3" (set-reg r lo))
(definsn vc gone "00000010 ----------------------------------------------------------------" (unsourced "[KEY]: its address alone"))
(define-executor vc-write vc :parts ((addr 8) (value 64)))
(let ((c (make-vc)))
  (vc-write c 1 5)
  (format t "low: ~D~%" (vc-r c))
  (vc-write c 2 5)
  (format t "past it~%"))
