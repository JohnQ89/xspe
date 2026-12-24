;;;; audio.lisp - Toaplan 1 sound: the YM2151 OPM, clocked per scanline (three steps a line, about 47.2 kHz), stereo.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.toaplan1)

(define-machine-sound tp1-audio
  (:clock :line)
  (:chips (opm ym2151 :per 3))
  (:frames :step :at opm)
  (:full 32768)
  (:tick tp1-audio-line))
