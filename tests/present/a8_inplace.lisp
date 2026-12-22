;;;; a8_inplace.lisp - what the GPU-free tests of the Adreno's drawing in place share (a8_ring, a8_windows, a8_texcheck).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The machine's hooks as the PS3 has them, a fixed fragment program, 40 colour targets of 64 x 64 in guest memory, and a
;;;; triangle drawn into one of them that may sample another, on the reference KGSL.

(defpackage :present-a8-inplace-test
  (:use :cl :core :isa.adreno :present))

(in-package :present-a8-inplace-test)

(defconstant +argb+ (texfmt-code isa.rsx::rsx-surf-a8r8g8b8))
(defconstant +base+ #xC0000000)
(defparameter *bad* 0)

;; the machine's hooks, as the PS3's (src/sys/ps3/localmem.lisp)
(defun present::present-guest-base () +base+)
(defun present::present-guest-size () #x4000000)
(defun present::present-guest-byte-order (code) (if (= code +argb+) 1 0))

;; the host's seams: a fixed fragment program, its one varying the software's 0
(defun present::a8r-fp-hash () #x1122334455667788)
(defun present::a8r-fp-compile ()
  (setf (aref isel::*ad-code* 0) (ir3-encode "bary.f" :full 1 :repeat 3 :ei 1 :src1_r 1 :dst 4
                                             :src1 (ir3-encode "#mulitsrc-immed" :immed 0)
                                             :src2 (ir3-encode "#multisrc-gpr" :src 0))
        (aref isel::*ad-code* 1) (ir3-encode "end")
        isel::*ad-footprint* 2 isel::*ad-stack* 0 isel::*ad-full-quad* 0 isel::*ad-cb-n* 0)
  2)
(defun present::a8r-varyings-ready ()
  (dotimes (k 16) (setf (aref present::*a8r-vary* k) (if (= k 0) 0 255)))
  nil)

(defun want (what got expected)
  (unless (equal got expected) (incf *bad*))
  (format t "~:[WRONG~;ok   ~] ~A: ~A~@[, not ~A~]~%" (equal got expected) what got (and (not (equal got expected)) expected)))

(defun target (slot)
  "surface SLOT: 64 x 64 A8R8G8B8, a page of its own in guest memory for each"
  (setf (aref present::*sw-sf-used* slot) 1 (aref present::*sw-sf-depth* slot) 0
        (aref present::*sw-sf-address* slot) (+ +base+ (* slot #x10000))
        (aref present::*sw-sf-width* slot) 64 (aref present::*sw-sf-height* slot) 64 (aref present::*sw-sf-pitch* slot) 256
        (aref present::*sw-sf-format* slot) +argb+ (aref present::*sw-sf-base* slot) (* slot 16384)
        (aref present::*sw-sf-dirty* slot) 0))

(defun draw (gfx slot &optional sampled)
  "one triangle into surface SLOT, sampling surface SAMPLED -> 1 taken by the GPU"
  (setf (aref present::*sw-cslot* 0) slot)
  (dotimes (u 8) (setf (aref present::*sw-tx-on* u) 0))
  (when sampled
    (setf (aref present::*sw-tx-on* 0) 1 (aref present::*sw-tx-kind* 0) (gfx-code texture-kind d2)
          (aref present::*sw-tx-format* 0) (texfmt-code isa.rsx::rsx-tex-a8r8g8b8)
          (aref present::*sw-tx-address* 0) (wrap 32 (aref present::*sw-sf-address* sampled))
          (aref present::*sw-tx-layout* 0) (gfx-code texture-layout linear) (aref present::*sw-tx-pitch* 0) 256
          (aref present::*sw-tx-width* 0) 64 (aref present::*sw-tx-height* 0) 64 (aref present::*sw-tx-depth* 0) 1
          (aref present::*sw-tx-levels* 0) 1 (aref present::*sw-tx-codec* 0) 0 (aref present::*sw-tx-bytes* 0) 4
          (aref present::*sw-tx-edge* 0) 0))
  (dotimes (c 3)
    (setf (present::sw-v c 0) (case c (0 -0.5) (1 0.5) (t 0.0)) (present::sw-v c 1) (if (= c 2) 0.5 -0.5)
          (present::sw-v c 2) 0.5 (present::sw-v c 3) 1.0)
    (dotimes (k 4) (setf (present::sw-v c (+ 4 k)) 1.0)))
  (setf (aref present::*sw-ta* 0) 0 (aref present::*sw-tb* 0) 1 (aref present::*sw-tc* 0) 2 (aref present::*sw-tkind* 0) 0
        present::*sw-ntri* 1)
  (present::present-sw-gpu-draw gfx))

(defun segment-p ()
  "the last draw's descriptors in the segment of the open batch, which holds that draw?"
  (list (= (floor present::*a8r-cur-doff* present::+a8r-desc-slot-bytes+) present::*a8r-ring-cur*) present::*a8r-pending*))

(setq isa.adreno::*kmd-kernel* :kgsl isa.adreno::*kmd-trace* nil isa.adreno::*kmd-maps* nil present::*a8r-dispatch-mode* 1)

(defun begin (gfx)
  "40 targets to draw to, a 64 x 64 pass, no depth"
  (dotimes (s 40) (target s))
  (setf (gs pass x) 0 (gs pass y) 0 (gs pass width) 64 (gs pass height) 64
        (aref present::*sw-wmask* 0) 15 (aref present::*sw-blend-on* 0) 0
        present::*sw-ncolor* 1 present::*sw-dslot* present::+sw-surfaces+ present::*sw-dwidth* 64
        present::*sw-vx* 0.0 present::*sw-vy* 0.0 present::*sw-vw* 64.0 present::*sw-vh* 64.0
        present::*sw-vn* 0.0 present::*sw-vf* 1.0 present::*sw-z-neg* 0
        present::*sw-rx0* 0 present::*sw-ry0* 0 present::*sw-rx1* 64 present::*sw-ry1* 64
        present::*sw-depth-test* 0 present::*sw-depth-write* 0 present::*sw-stencil-test* 0
        present::*sw-alpha-test* 0 present::*sw-logic* 0)
  (dotimes (c 4) (setf (aref present::*sw-cchan* c) 8)))

(defun done (name)
  (format t "~D wrong~%" *bad*)
  (when (> *bad* 0) (error "~A: ~D wrong" name *bad*)))
