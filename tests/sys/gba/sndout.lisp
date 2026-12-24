;;;; sndout.lisp - the mix's way to the host: a sample every 512 cycles or fewer, held to 48 kHz frames.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; gba_sound_out: after tests/lib/soundcatch.lisp. Known levels through the machine's own entry, every block's frames
;;;; against the formula here; ctil evaluates it (tests/golden/gba_sound_out.out).

(in-package :sys.gba)

(defun t-left (i) (- (mod (* i 37) 1024) 512))
(defun t-right (i) (- 511 (mod (* i 91) 1024)))
(defvar *want* (make-array 4096 :element-type '(signed-byte 32) :initial-element 0))  ; the frames' samples' numbers
(defvar *wanted* 0)
(defvar *phase* 0)                      ; in 131072ths of a 48 kHz frame's time
(defun t-run (res count)
  "COUNT samples at SOUNDBIAS resolution RES, whose rate is 32768 Hz times 2^RES; a frame holds the sample that
   is playing when it falls due"
  (setq *bias-res* res)
  (dotimes (i count)
    (sound-out (t-left i) (t-right i))
    (setq *phase* (+ *phase* (ash 48000 (- 2 res))))
    (loop while (>= *phase* 131072)
          do (setq *phase* (- *phase* 131072))
             (setf (aref *want* *wanted*) i *wanted* (+ *wanted* 1))))
  nil)

(setq *fmt-verbose* 0)
(apu-reset)
(t-run 0 1000)
(t-run 2 3000)
(lib::sound-caught "1000 samples at 32768 Hz, 3000 at 131072 Hz" *wanted* 512.0
                   (lambda (k) (values (t-left (aref *want* k)) (t-right (aref *want* k)))))
