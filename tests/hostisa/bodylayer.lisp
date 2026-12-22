;;;; bodylayer.lisp - the layer of body.lisp's own host functions: a global and a sum.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(defhost-body host-body-stored () *body-n*)
(defhost-body host-body-sum (x y) (wrap 32 (+ x y)))

#-ctil (body-main)
