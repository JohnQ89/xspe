;;;; slipbox.lisp - a voice and a chip that are right, for the forms of slips.lisp.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :lib)
(export '(define-machine-sound define-sound-out))
(in-package :core)
(import '(lib::define-machine-sound lib::define-sound-out))

(defparameter *a* 0)
(defparameter *b* 0)
(defparameter *c* 0)
(defvoice tone () (:every 5 :down *a*) (:toggle *b*) (:on-off (= *b* 1) 3))
(defsoundchip beep :step (beep-step) :out ((beep-out)) :voices (tone))
