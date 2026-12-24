;;;; audio.lisp - Intel 8244/8245 VDC 24-bit shift-register audio synthesizer (48 kHz f32).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.odyssey2)

(declaim (type u8 *snd-ctrl* *snd-out* *snd-bit*) (type u32 *snd-shift* *snd-reload* *snd-cnt* *snd-lfsr*))
(defparameter *snd-ctrl* 0)
(defparameter *snd-out* 0)
(defparameter *snd-bit* 0)
(defparameter *snd-shift* 0)
(defparameter *snd-reload* 0)
(defparameter *snd-cnt* 0)
(defparameter *snd-lfsr* #x1F)

(defun o2-sound-load (b0 b1 b2 ctrl)
  "update 24-bit shift register (A7h..A9h) and sound control (AAh)"
  (declare (type u8 b0 b1 b2 ctrl))
  (let ((pat (logior b0 (ash (the u32 b1) 8) (ash (the u32 b2) 16))))
    (declare (type u32 pat))
    (setq *snd-reload* pat
          *snd-shift* pat
          *snd-ctrl* ctrl
          *snd-bit* 0))
  nil)

;; the control's bits: 7 on, 6 again and again, 5 fast, 4 with noise, 3-0 the volume
(defvoice o2-sound ()
  (:while (logbitp 7 *snd-ctrl*) :silent)
  (:every (if (logbitp 5 *snd-ctrl*) 12 49) :up *snd-cnt*)      ; 3933 Hz or 983 Hz of 48 kHz
  (:let (data u8 (logand *snd-shift* 1)))
  (:shift *snd-shift* :right 24 0)
  (:branch (:while (logbitp 4 *snd-ctrl*))
           (:shift *snd-lfsr* :right 5 (logand (logxor *snd-lfsr* (ash *snd-lfsr* -2)) 1)))
  (:set *snd-out* (if (logbitp 4 *snd-ctrl*) (logxor data (logand *snd-lfsr* 1)) data))
  (:branch (:every 24 :up *snd-bit*)
           (:held (logbitp 6 *snd-ctrl*) *snd-shift* *snd-reload*)
           (:set *snd-ctrl* (logand *snd-ctrl* #x7F)))
  (:square (= *snd-out* 1) (* 512 (logand *snd-ctrl* #x0F))))

(define-machine-sound o2-audio
  (:clock +cpu-hz+)
  (:chips (sound :voice o2-sound))
  (:frames 48000)
  (:full 16384)
  (:power-on (setq *snd-ctrl* 0 *snd-out* 0 *snd-bit* 0 *snd-shift* 0 *snd-reload* 0 *snd-cnt* 0 *snd-lfsr* #x1F)))
