;;;; audio.lisp - BBC Micro sound: the SN76489 on its 4 MHz (the 6502 runs at 2 MHz), 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.bbcmicro)

(define-machine-sound bbc-audio
  (:clock +cpu-hz+)
  (:chips (psg sn76489 :hz 4000000))
  (:frames 48000 :at psg)
  (:full 10240)
  (:tick bbc-audio-tick))
