;;;; audio.lisp - CPS-1 sound: the YM2151 and the MSM6295, 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cps1)

(define-machine-sound cps1-audio
  (:clock +master-hz+)
  (:chips (fm ym2151 :every 358)
          (adpcm msm6295 :div 20))
  (:frames 48000)
  (:mix :saturate fm (adpcm :shift 1))
  (:full 32768)
  (:power-on (msm-set-rom +adpcm+ *adpcm-size*)))
