;;;; audio.lisp - TRS-80 Color Computer PIA1 6-bit DAC audio resampled to 48 kHz stereo f32.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.coco)

(declaim (type u8 *dac-val* *dac-en*))

(defparameter *dac-val* 32) ; centered 6-bit DAC (0..63)
(defparameter *dac-en* 0)

(defun coco-dac-update ()
  "read 6-bit DAC level from PIA1 Port A bits 7:2 and enable from PIA1 CB2"
  (setq *dac-val* (ash (pia-out-a *pia1*) -2)
        *dac-en* (pia-cb2-out *pia1*))
  nil)

(define-machine-sound coco-audio
  (:clock +cpu-hz+)
  (:chips (dac :level (if (= *dac-en* 1) (* (- (the s32 *dac-val*) 32) 256) 0)))
  (:frames 48000)
  (:full 16384)
  (:power-on (setq *dac-val* 32 *dac-en* 0)))
