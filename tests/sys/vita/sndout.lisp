;;;; sndout.lisp - the mixed ports' played frames to the host, held to 16 bits.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; vita_sound_out: after tests/lib/soundcatch.lisp. Known levels through the machine's own entry, every block's frames
;;;; against the formula here; ctil evaluates it (tests/golden/vita_sound_out.out).

(in-package :sys.vita)

;; twice the 16 bits' range: half of the levels are past it
(defun t-left (i) (- (mod (* i 2749) 131072) 65536))
(defun t-right (i) (- 65535 (mod (* i 1009) 131072)))
(defun t-held (v) (max -32768 (min 32767 v)))

(setq *fmt-verbose* 0)
(dotimes (k 800)
  (setf (aref *mix-l* k) (t-left k) (aref *mix-r* k) (t-right k)))
(setq *mix-sent* 0 *cpu-insns* (* 800 +insns-per-frame+))
(mix-flush)
(lib::sound-caught "800 frames played" 800 32768.0 (lambda (k) (values (t-held (t-left k)) (t-held (t-right k)))))
(format t "cleared ~D ~D, kept ~D~%" (aref *mix-l* 767) (aref *mix-r* 0) (if (= (aref *mix-l* 768) (t-left 768)) 1 0))
