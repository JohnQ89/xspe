;;;; audio.lisp - TRS-80 MC-10 1-bit sound DAC (BFFFh bit 7) resampled to 48 kHz stereo f32.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.mc10)

(declaim (type u8 *sound-bit*))

(defparameter *sound-bit* 0)

(define-machine-sound mc10-audio
  (:clock +cpu-hz+)
  (:chips (dac :level (if (= *sound-bit* 1) 12000 0)))
  (:frames 48000)
  (:full 32768)
  (:power-on (setq *sound-bit* 0)))
