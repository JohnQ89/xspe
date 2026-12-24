;;;; audio.lisp - Signetics 2637 UVI 3-channel audio (2 tones + LFSR noise) at 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.arcadia)

(declaim (type u8 *aud-p1-out* *aud-p2-out* *aud-n-out*) (type u16 *aud-p1-cnt* *aud-p2-cnt* *aud-n-cnt* *aud-lfsr*))
(defparameter *aud-p1-cnt* 0)
(defparameter *aud-p2-cnt* 0)
(defparameter *aud-n-cnt* 0)
(defparameter *aud-p1-out* 0)
(defparameter *aud-p2-out* 0)
(defparameter *aud-n-out* 0)
(defparameter *aud-lfsr* #x7FFF)

(defmacro uvi-pitch (reg) "the pitch at 18xxh, seven bits: 0 is off" `(logand (mem-read 8 (+ +uvi-ram+ ,reg)) #x7F))
(defmacro uvi-mode (bit)
  "register 18FBh: bits 0-2 the volume, 3 the tones, 4 the noise"
  `(logbitp ,bit (mem-read 8 (+ +uvi-ram+ #xFB))))
(defmacro uvi-volume () `(the s32 (logand (mem-read 8 (+ +uvi-ram+ #xFB)) 7)))

(defvoice uvi-tone-1 ()
  (:while (> (uvi-pitch #xFA) 0) :silent)
  (:every (* 2 (uvi-pitch #xFA)) :up *aud-p1-cnt*)
  (:toggle *aud-p1-out*)
  (:square (= *aud-p1-out* 1) (if (uvi-mode 3) (* 512 (uvi-volume)) 0)))

(defvoice uvi-tone-2 ()
  (:while (> (uvi-pitch #xFC) 0) :silent)
  (:every (* 2 (uvi-pitch #xFC)) :up *aud-p2-cnt*)
  (:toggle *aud-p2-out*)
  (:square (= *aud-p2-out* 1) (if (uvi-mode 3) (* 256 (uvi-volume)) 0)))

(defvoice uvi-noise ()                  ; stands still at volume 0
  (:while (and (uvi-mode 4) (> (uvi-volume) 0)) :silent)
  (:every (max 4 (ash (uvi-pitch #xFA) -1)) :up *aud-n-cnt*)
  (:set *aud-n-out* (logand *aud-lfsr* 1))
  (:shift *aud-lfsr* :right 15 (logand (logxor *aud-lfsr* (ash *aud-lfsr* -1)) 1))
  (:square (= *aud-n-out* 1) (* 512 (uvi-volume))))

(define-machine-sound arc-audio
  (:clock +cpu-hz+)
  (:chips (tone-1 :voice uvi-tone-1) (tone-2 :voice uvi-tone-2) (noise :voice uvi-noise))
  (:frames 48000)
  (:full 16384)
  (:power-on (setq *aud-p1-cnt* 0 *aud-p2-cnt* 0 *aud-n-cnt* 0 *aud-p1-out* 0 *aud-p2-out* 0 *aud-n-out* 0
                   *aud-lfsr* #x7FFF)))
