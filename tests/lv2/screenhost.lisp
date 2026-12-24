;;;; screenhost.lisp - the processor's side of screen.c: the MC6847's pixel by the same rules, lowered and linked with it.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :isa.mc6847)

(declaim (type vdg *screen*) (type u32 *screen-base* *screen-lines*))
(defvar *screen* (make-vdg))
(defparameter *screen-base* 0)
(defparameter *screen-lines* 12)
(define-entry screen-byte "screen_byte" (at byte)
  "byte AT of the machine's memory"
  (declare (type u32 at byte))
  (setf (aref (vdg-memory *screen*) (logand at 65535)) (logand byte 255))
  0)
(define-entry screen-start "screen_start" (pins base)
  "the pins and where the picture begins"
  (declare (type u32 pins base))
  (macrolet ((colours () `(progn ,@(loop for c in *vdg-colours* for i from 0 collect `(setf (aref (vdg-palette *screen*) ,i) ,c)))))
    (colours))
  (setq *screen-base* (logand base 65535)
        *screen-lines* (if (logbitp 7 pins) (case (logand (ash pins -4) 7) ((6 7) 1) (4 2) (t 3)) 12))
  (vdg-assemble *screen* pins)
  0)
(define-entry screen-pixel "screen_pixel" (x y)
  "the pixel's colour, #xRRGGBB"
  (declare (type u32 x y))
  (setf (vdg-row *screen*) (wrap 16 (+ *screen-base* (* 32 (floor y *screen-lines*))))
        (vdg-x *screen*) x (vdg-y *screen*) y)
  (dotimes (k +vdg-steps+) (vdg-step *screen* (aref (vdg-program *screen*) k)))
  (the u32 (vdg-rgb *screen*)))
