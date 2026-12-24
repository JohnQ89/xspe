;;;; audio.lisp - System 16B sound: the YM2151, 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.segas16)

(define-machine-sound s16-audio
  (:clock +master-hz+)
  (:chips (fm ym2151 :every 358))
  (:frames 48000)
  (:full 32768))
