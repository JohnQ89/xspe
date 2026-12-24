;;;; audio.lisp - Williams 6809 PIA0 sound command DAC & tone generator (48 kHz stereo f32).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.williams)

(declaim (type u8 *snd-active* *snd-out*) (type u32 *snd-period* *snd-cnt* *snd-dur*))
(defparameter *snd-active* 0)
(defparameter *snd-out* 0)
(defparameter *snd-period* 32)
(defparameter *snd-cnt* 0)
(defparameter *snd-dur* 0)

(defun wms-sound-trigger (cmd)
  "latch a 6-bit Williams sound command from PIA0 Port B"
  (declare (type u8 cmd))
  (let ((c (logand cmd #x3F)))
    (declare (type u8 c))
    (setq *sound-cmd* c)
    (if (= c 0)
        (setq *snd-active* 0 *snd-dur* 0)
        (setq *snd-active* 1
              *snd-period* (+ 12 (* c 2))
              *snd-cnt* 0
              *snd-dur* 12000)))
  nil)

;; one tone a command, a quarter of a second: the sound board's own CPU is not there
(defvoice wms-tone ()
  (:while (= *snd-active* 1) :silent)
  (:lasts *snd-dur* *snd-active*)
  (:every *snd-period* :up *snd-cnt*)
  (:toggle *snd-out*)
  (:square (= *snd-out* 1) 4096))

(define-machine-sound wms-audio
  (:clock +cpu-hz+)
  (:chips (tone :voice wms-tone))
  (:frames 48000)
  (:full 16384)
  (:power-on (setq *snd-active* 0 *snd-out* 0 *snd-period* 32 *snd-cnt* 0 *snd-dur* 0)))
