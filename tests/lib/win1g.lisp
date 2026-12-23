;;;; win1g.lisp - a 1 GiB guest-memory window build model (:mem-size 40000000h, staging at 20000000h).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(defmodel build :family build :role :build :machine :test :mode :hle
  :mem-size #x40000000 :mem-regions #x000F
  :features (:hle :ppc-bus :a32-bus :interp))
