;;;; sndout.lisp - the DSP's frames at 32728 Hz to the host, held to 48 kHz frames.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; ctr_sound_out: after tests/lib/soundcatch.lisp. Known levels through the machine's own entry, every block's frames
;;;; against the formula here; ctil evaluates it (tests/golden/ctr_sound_out.out).

(in-package :sys.ctr.hle)

(defun t-left (i) (- (mod (* i 2749) 65536) 32768))
(defun t-right (i) (- 32767 (mod (* i 1009) 65536)))

(setq *fmt-verbose* 0)
(audio-reset)
(dotimes (n 4)
  (let ((frame (make-array 320 :element-type 's16 :initial-element 0)))
    (dotimes (i 160)
      (setf (aref frame (* 2 i)) (t-left (+ (* 160 n) i)) (aref frame (+ (* 2 i) 1)) (t-right (+ (* 160 n) i))))
    (audio-frame frame)))
(lib::sound-caught "4 frames of 160" (floor (* 640 48000) 32728) 32768.0
                   (lambda (k)
                     (let ((i (- (floor (+ (* (+ k 1) 32728) 47999) 48000) 1)))
                       (values (t-left i) (t-right i)))))
