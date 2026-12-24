;;;; audio.lisp - Midway 8080 discrete sound trigger synthesizer (ports 3 and 5) to 48 kHz f32.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Ports 3 (*SOUND1*) and 5 (*SOUND2*) hold a gate for each circuit of the sound board. The circuits themselves
;;;; are not described: each gate lets a square of its own through, a bit of one counter.

(in-package :sys.midway8080)

(declaim (type u32 *aud-osc*))
(defparameter *aud-osc* 0)

(defvoice mw-counter ()
  (:add *aud-osc* 1 32))

(defmacro mw-gate (latch bit octave amp)
  "bit OCTAVE of the counter, +-AMP, while BIT of LATCH is 1"
  `(if (logbitp ,bit ,latch) (if (logbitp ,octave *aud-osc*) ,amp (- ,amp)) 0))

(define-machine-sound mw-audio
  (:clock +cpu-hz+)
  (:chips (counter :voice mw-counter)
          (saucer :level (mw-gate *sound1* 0 5 1200))
          (shot :level (mw-gate *sound1* 1 4 1400))
          (base-hit :level (mw-gate *sound1* 2 6 1400))
          (hit :level (mw-gate *sound1* 3 3 1200))
          (step-1 :level (mw-gate *sound2* 0 7 1100))
          (step-2 :level (mw-gate *sound2* 1 6 1100))
          (step-3 :level (mw-gate *sound2* 2 5 1100))
          (step-4 :level (mw-gate *sound2* 3 4 1100))
          (saucer-hit :level (mw-gate *sound2* 4 3 1200)))
  (:frames 48000)
  (:full 8192)
  (:power-on (setq *sound1* 0 *sound2* 0 *aud-osc* 0)))
