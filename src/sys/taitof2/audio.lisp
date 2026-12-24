;;;; audio.lisp - Taito F2 sound: the YM2610 OPNB, clocked per scanline (three steps a line, about 47.2 kHz), stereo.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.taitof2)

(define-machine-sound tf2-audio
  (:clock :line)
  (:chips (opnb ym2610 :per 3))
  (:frames :step :at opnb)
  (:full 16384)
  (:tick tf2-audio-line))
