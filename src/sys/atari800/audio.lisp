;;;; audio.lisp - Atari 800 sound: the POKEY on the CPU's clock, 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.atari800)

(define-machine-sound a8-audio
  (:clock +cpu-hz+)
  (:chips (pokey pokey))
  (:frames 48000 :at pokey)
  (:full 16384)
  (:tick a8-audio-tick))
