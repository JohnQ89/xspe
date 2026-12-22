;;;; a8_guestpic.lisp - GPU-free test (present_a8_guestpic_{a610,a830}): a picture the machine's CPU wrote in guest memory, shown from there on the Adreno.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; PRESENT-SW-GPU-SHOW-GUEST on the reference KGSL (its calls traced, in order): the picture's pages imported,
;;;; the CPU's caches cleaned over the picture before the copy is submitted, the picture counted as shown from
;;;; guest memory; shown again, no second import; a picture that starts in a mapped window and ends past it, a new
;;;; import that holds all of it, the caches cleaned from its own start. A pitch or a place the 2D engine does not take gives 0 with no
;;;; call, and so does a screen that is not open: the machine makes the picture itself then.

(in-package :present)

(setq isa.adreno::*kmd-kernel* :kgsl isa.adreno::*kmd-trace* nil isa.adreno::*kmd-maps* nil
      isa.adreno::*kmd-ref-ts* 5)

(defun guestpic-try (what ea w h pitch)
  (format t "== ~A~%" what)
  (let ((r (present-sw-gpu-show-guest ea w h pitch)))
    (format t "-> ~D, shown ~D, from guest memory ~D~%" r *a8-shown* *a8-shown-direct*)))

(let ((k *a8-k*) (w 64) (h 32))
  (unless (and (= (isa.adreno::kmd-open-kgsl k) 1) (= (isa.adreno::kmd-context k) 1)
               (= (isa.adreno::kmd-alloc k 16384) 0) (= (isa.adreno::kmd-alloc k 4096) 1))
    (error "a8_guestpic: the reference device did not open"))
  ;; the window's three buffers, as A8-BUFFERS leaves them (the reference window has none to give)
  (dotimes (i 3)
    (setf (aref *a8-bo* i) (isa.adreno::kmd-alloc k 65536) (aref *a8-layout* i) isa.adreno::+apr-linear+
          (aref *a8-bpitch* i) 256))
  (setq *a8-bw* w *a8-bh* h isa.adreno::*kmd-trace* t)
  (guestpic-try "the screen is not open" #xC0001000 w h 256)
  (setq *sw-open* 1 *sw-screen* 1 *a8-open* 1 *a8-on* 1)
  (guestpic-try "a picture at C0001040, rows of 256 bytes" #xC0001040 w h 256)
  (guestpic-try "the same again" #xC0001040 w h 256)
  (guestpic-try "at C0003000, in the last page of that window and past its end: a window of its own" #xC0003000 w h 256)
  (guestpic-try "rows of 260 bytes" #xC0001000 w h 260)
  (guestpic-try "at C0001010" #xC0001010 w h 256))
