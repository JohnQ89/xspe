;;;; sndout.lisp - the SPU2's 256 frames to the host, a block each time.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; ps2_sound_out: after tests/lib/soundcatch.lisp. Known levels through the machine's own entry, every block's frames
;;;; against the formula here; ctil evaluates it (tests/golden/ps2_sound_out.out).

(in-package :sys.ps2)

(defun t-left (i) (- (mod (* i 2749) 65536) 32768))
(defun t-right (i) (- 32767 (mod (* i 1009) 65536)))

(setq *fmt-verbose* 0)
(dotimes (n 3)
  (dotimes (k 256)
    (setf (aref (spu2-out *spu2*) (* 2 k)) (t-left (+ (* 256 n) k))
          (aref (spu2-out *spu2*) (+ (* 2 k) 1)) (t-right (+ (* 256 n) k))))
  (iop-spu2-out))
(lib::sound-caught "3 blocks of the SPU2" 768 32768.0 (lambda (k) (values (t-left k) (t-right k))))
