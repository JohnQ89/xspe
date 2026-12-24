;;;; audio.lisp - TI-99/4A sound: the SN76489 and the TMS5220, 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.ti99)

(define-machine-sound ti99-audio
  (:clock +cpu-hz+)
  (:chips (psg sn76489 :hz 3579545)
          (speech tms5220 :hz 640000))
  (:frames 48000)
  (:mix :saturate (psg :shift 1) (speech :shift -1))
  (:full 32768))
