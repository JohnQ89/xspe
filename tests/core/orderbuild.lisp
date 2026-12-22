;;;; orderbuild.lisp - a build whose guest threads run at once (the threads-host switch), for the tests of what a guest's
;;;; barriers order (core_order, a64_order, a32_order, rec_a64_order).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)
(defmodel build :family build :role :build :machine :test :mode :hle :features (:threads-host :a64-cas))
