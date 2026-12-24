;;;; audio.lisp - ColecoVision sound: the SN76489 on the Z80's clock, 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.coleco)

(define-machine-sound coleco-audio
  (:clock +cpu-hz+)
  (:chips (psg sn76489))
  (:frames 48000 :at psg)
  (:full 8192))
