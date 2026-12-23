;;;; iopps2.lisp - the build a test of the PS2's two recompiled CPUs (tests/rec/iopdiff.lisp) describes, whatever the tree's.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; eeps2.lisp's build, with the IOP's R3000A recompiled beside the R5900 (:rec-also: cmake/switch.cmake,
;;;; XSPE_MACHINE_REC_ALSO).

(in-package :core)

(defmodel build :family build :role :build :machine :ps2 :cpu :r5900 :rec-also (:r3000a) :mode :hle
  :features (:hle :services :mips-bus))
