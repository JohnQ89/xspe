;;;; audio.lisp - Galaxian-class 48 kHz audio mixer (AY-3-8910 PSG + discrete tone).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.galaxian)

(declaim (type u8 *tone-out*) (type u32 *tone-cnt*))
(defparameter *tone-out* 0)
(defparameter *tone-cnt* 0)

(defvoice gx-tone ()                    ; the pitch latch: FFh is silence
  (:while (/= *pitch-reg* #xFF) :silent)
  (:every (max 4 (- 256 *pitch-reg*)) :up *tone-cnt*)
  (:toggle *tone-out*)
  (:square (= *tone-out* 1) 2048))

(define-machine-sound gx-audio
  (:clock +cpu-hz+)
  (:chips (psg ay8910 :with :frame)
          (tone :voice gx-tone))
  (:frames 48000)
  (:full 16384)
  (:power-on (setq *pitch-reg* #xFF *tone-out* 0 *tone-cnt* 0)))
