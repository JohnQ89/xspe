;;;; audio.lisp - Vectrex sound: the AY-3-8912 on the 6809's clock, 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.vectrex)

(define-machine-sound vec-audio
  (:clock +cpu-hz+)
  (:chips (psg ay8910))
  (:frames 48000 :at psg)
  (:full 12288))
