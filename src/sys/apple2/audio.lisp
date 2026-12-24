;;;; audio.lisp - Apple II 1-bit speaker (C030h toggle) mixed to 48 kHz stereo f32.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.apple2)

(declaim (type u8 *spk-level*)
         (type u64 *spk-toggles*))

(defparameter *spk-level* 0)
(defparameter *spk-toggles* 0)

(defun apple2-speaker-toggle ()
  "toggle 1-bit Apple II speaker diaphragm on C030h access"
  (setq *spk-level* (logxor *spk-level* 1)
        *spk-toggles* (+ *spk-toggles* 1))
  nil)

(define-machine-sound apple2-audio
  (:clock +cpu-hz+)
  ;; silent until the speaker has first been touched
  (:chips (speaker :level (if (> *spk-toggles* 0) (if (= *spk-level* 1) 4096 -4096) 0)))
  (:frames 48000)
  (:full 16384)
  (:power-on (setq *spk-level* 0 *spk-toggles* 0))
  (:tick apple2-audio-tick))
