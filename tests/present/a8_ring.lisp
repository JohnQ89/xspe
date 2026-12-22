;;;; a8_ring.lisp - GPU-free test (present_a8_ring_{a610,a830}): a draw's descriptors in its own batch's segment of the ring.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Two things end the open batch while a draw is being made: it samples a target drawn just before it, or a colour target
;;;; of it past the first asks for a window of guest memory when none is left. The segment of the ring that batch had is given
;;;; away with it: a later batch fills it while the GPU may still read this draw's texture descriptors, if they were left
;;;; there.

(in-package :present-a8-inplace-test)

(let ((gfx (make-gfx)))
  (begin gfx)
  (draw gfx 0)
  (want "a draw that samples the target before it: taken" (draw gfx 1 0) 1)
  (want "its descriptors in its own batch's segment, draws in that" (segment-p) '(t 1))
  ;; each window taken, by targets the GPU holds; then a draw to one of those and to one with none, a texture that is no
  ;; target of theirs: only the window can end the batch
  (dotimes (s 24) (draw gfx s))
  (setf present::*sw-ncolor* 2 (aref present::*sw-cslot* 1) 30 (aref present::*sw-wmask* 1) 15
        (aref present::*sw-blend-on* 1) 0)
  (want "a textured draw to two targets, no window left for the second: taken" (draw gfx 23 39) 1)
  (want "its descriptors in its own batch's segment" (first (segment-p)) t))
(done "present_a8_ring")
