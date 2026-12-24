;;;; audio.lisp - Master System sound: the SN76489 on the Z80's clock, 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.sms)

(define-machine-sound sms-audio
  (:clock +cpu-hz+)
  (:chips (psg sn76489))
  (:frames 48000 :at psg)
  (:full 10240))
