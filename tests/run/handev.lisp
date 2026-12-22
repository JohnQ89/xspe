;;;; handev.lisp - the build model of run_hand's evdev binary (hand.cmake): loaded before src/run, as a kit's build.lisp.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(eval-when (:compile-toplevel :load-toplevel :execute)
  (core::register-model 'core::build
    '(:family build :role :build :platform :unix :os :unix :input-host :evdev :features (:input-evdev))))
