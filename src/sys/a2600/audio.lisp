;;;; audio.lisp - the TIA's two sound channels on the colour clock, 48 kHz.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.a2600)

(define-machine-sound tia-audio
  (:clock 3579545 ((/= *region* +ntsc+) 3546894))
  (:chips (tia tiasound))
  (:frames 48000 :at tia)
  (:full 30 -0.5)
  (:tick tia-audio-tick))

(defun tia-audio-write (r v)
  "handle writes to AUDC0/1 ($15/$16), AUDF0/1 ($17/$18), AUDV0/1 ($19/$1A)"
  (declare (type u8 r v))
  (tiasound-write (- r #x15) v))
