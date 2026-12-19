;;;; params.lisp - the PS3's sizes and clocks under LV1.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The clocks: the PPU runs one instruction a tick of +PPU-HZ+, the
;;;; Cell's 3.2 GHz; the time base counts at +TB-HZ+, 79.8 MHz (the cell
;;;; model's :timebase-hz). The memory: XDR, 256 MiB at real address 0
;;;; *(unverified: the size LV1's own image and the Linux kernel's ps3
;;;; platform see; no document of the board is at hand)*. The wide space
;;;; (src/core: host memory a machine reserves, sparse) holds XDR at 0.

(in-package :sys.ps3.hw)

(defconstant +ppu-hz+ 3200000000)
(defconstant +tb-hz+ 79800000)
(defconstant +xdr-size+ #x10000000)        ; 256 MiB of XDR at real address 0
(defconstant +threads+ 2)                  ; the PPU's two hardware threads ([PPCISA] Book III 1.7; PIR 0, 1)
(defconstant +slice+ 20000)                ; ticks a thread runs at most before the other one and the timers

(declaim (type u64 *ticks* *insns*))
(defparameter *ticks* 0)
(defparameter *insns* 0)

(declaim (type u64 *pc-now*))
(defparameter *pc-now* 0)                  ; the running thread's pc, for the names (cpu.lisp sets it)
