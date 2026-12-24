;;;; audio.lisp - CAVE sound: the YM2413 OPLL and the MSM6295 ADPCM, clocked per scanline (about 47.2 kHz frames).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;; Three OPLL steps and one ADPCM step a line, a frame at each OPLL step: this board's rates, not the chips' crystals.

(in-package :sys.cave)

(define-machine-sound cave-audio
  (:clock :line)
  (:chips (opll ym2413 :per 3)
          (adpcm msm6295 :per 1))
  (:frames :step :at opll)
  (:mix :saturate opll (adpcm :shift 2))
  (:full 32768)
  (:power-on (msm-set-rom +adpcm+ *adpcm-size*))
  (:tick cave-audio-line))
