;;;; unitwinbuild.lisp - the build of unitwin.lisp: one with host threads.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(defmodel build :family build :role :build :machine :toy :features (:threads-host))
