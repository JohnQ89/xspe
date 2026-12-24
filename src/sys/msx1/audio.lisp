;;;; audio.lisp - MSX1 sound: the AY-3-8910 on half the Z80's clock and the key click of the PPI's port C, 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.msx1)

(define-machine-sound msx1-audio
  (:clock +cpu-hz+)
  (:chips (psg ay8910 :div 2)
          (click :level (if (logbitp 7 (ppi-out-c)) 1024 0)))
  (:frames 48000 :at psg)
  (:full 10240))
