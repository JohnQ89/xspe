;;;; soundchip.lisp - what is true of a sound chip on every board that has it, said once in the chip's file (DEFSOUNDCHIP).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;;   (defsoundchip sn76489 :divider 16 :reset (sn-reset) :step (sn-step) :out ((sn-sample)))
;;;;
;;;;   :divider N      input clocks from one step to the next
;;;;   :reset FORM, :step FORM
;;;;   :out (LEVEL)    or (LEFT RIGHT): the signed levels that it gives now
;;;;
;;;; A machine names the chip, its clock and its share of the mix in DEFINE-MACHINE-SOUND (src/lib/sound.lisp).
;;;; Loaded with src/lib and by each chip (soundchip.cmake); no plan search reads it.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(defsoundchip sound-chip sound-words sound-number))

  (defparameter *sound-chips* nil "(NAME . plist) of each DEFSOUNDCHIP")

  (defun sound-chip (name)
    (or (rest (assoc (symbol-name name) *sound-chips* :key #'symbol-name :test #'string=))
        (error "no sound chip ~S (DEFSOUNDCHIP); there are ~{~A~^, ~}" name (mapcar #'car *sound-chips*))))

  (defun sound-words (who words given)
    (loop for (key) on given by #'cddr
          do (unless (member key words) (error "~A has no word ~S (~{~S~^ ~})" who key words))))

  (defun sound-number (who form)
    "FORM's value now, a positive number"
    (let ((v (if (constantp form) (eval form) form)))
      (unless (and (numberp v) (> v 0)) (error "~A: ~S is no positive number known here" who form))
      v)))

(defmacro defsoundchip (name &rest props &key (divider 1) reset step out)
  (sound-words name '(:divider :reset :step :out) props)
  (unless (and step (member (length out) '(1 2)))
    (error "DEFSOUNDCHIP ~S: :step FORM and :out (LEVEL) or (LEFT RIGHT) are needed" name))
  (sound-number name divider)
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (setq *sound-chips* (cons '(,name :divider ,divider :reset ,reset :step ,step :out ,out)
                               (remove ',name *sound-chips* :key #'car)))
     ',name))
