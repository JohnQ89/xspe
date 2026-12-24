;;;; audio.lisp - CPC sound: the AY-3-8912 on 1 MHz (the Z80 runs at 4 MHz), 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cpc)

(define-machine-sound cpc-audio
  (:clock +cpu-hz+)
  (:chips (psg ay8910 :hz 1000000))
  (:frames 48000 :at psg)
  (:full 10240))
