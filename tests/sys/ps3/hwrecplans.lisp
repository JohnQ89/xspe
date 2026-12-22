;;;; hwrecplans.lisp - no plans for the PPU on x86-64, for tests/sys/ps3/hwrec.lisp: its blocks are made of
;;;; interpreter entries, with no search; which instructions stand for native code is its own list.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isel)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun ppu-x86-tilings () nil))
