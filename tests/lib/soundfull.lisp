;;;; soundfull.lisp - a machine's sound with no room for its block in the staging area (src/lib/sound.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; lib_sound_full: after tests/lib/soundcatch.lisp. The guest's memory at address 0, where a block with no address would
;;;; lie, stays as it was, and the host gets no block; with room there are two of 256 frames.

(in-package :lib)

(defun low-bytes () (loop for i below 2048 collect (mem-read 8 i)))

(setq *fmt-verbose* 0)
(dotimes (i 2048) (mem-write 8 i (logand (* i 7) 255)))
(let ((before (low-bytes)) (top *stage-top*))
  (loop while (/= (stage-alloc #x100000) 0))
  (loop while (/= (stage-alloc 64) 0))
  (dotimes (k 600) (sound-frame 0.5 -0.5))
  (format t "full: address 0 ~A, blocks ~D~%" (if (equal before (low-bytes)) "as it was" "WRITTEN") (length *got-periods*))
  (setq *stage-top* top *sound-block* 0)
  (dotimes (k 600) (sound-frame 0.5 -0.5))
  (format t "room: address 0 ~A, blocks ~D of ~D frames~%" (if (equal before (low-bytes)) "as it was" "WRITTEN")
          (length *got-periods*) (length *got*)))
