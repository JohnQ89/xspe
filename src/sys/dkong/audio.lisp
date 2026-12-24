;;;; audio.lisp - TKG4 arcade 48 kHz audio mixer (Intel 8035 8-bit R-2R DAC + discrete triggers).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.dkong)

(declaim (type u8 *disc-out*) (type u32 *disc-cnt* *disc-dur*))
(defparameter *disc-out* 0)
(defparameter *disc-cnt* 0)
(defparameter *disc-dur* 0)

(defun dk-discrete-trigger (mask)
  (declare (type u8 mask))
  (setq *discrete-snd* mask)
  (when (/= mask 0)
    (setq *disc-dur* 2000))
  nil)

(defvoice dk-discrete ()                ; one tone of 1 kHz for every trigger: the circuits behind them are not described
  (:while (> *disc-dur* 0) :silent)
  (:set *disc-dur* (- *disc-dur* 1))
  (:every 24 :up *disc-cnt*)
  (:toggle *disc-out*)
  (:square (= *disc-out* 1) 2048))

(define-machine-sound dk-audio
  (:clock +cpu-hz+)
  (:chips (dac :level (* (- (the s32 *dac-out*) 128) 64))
          (discrete :voice dk-discrete))
  (:frames 48000)
  (:full 16384)
  (:power-on (setq *dac-out* #x80 *discrete-snd* 0 *disc-out* 0 *disc-cnt* 0 *disc-dur* 0)))
