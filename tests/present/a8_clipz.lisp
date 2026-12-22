;;;; a8_clipz.lisp - GPU-free test (present_a8_clipz_{a610,a830}): the chip clips a draw's z as the guest does.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The CPU clips a draw's triangles to the guest's clip volume and the chip clips what is left again. Where the guest's z
;;;; begins at -w (the RSX's, OpenGL's), a chip told that it begins at 0 drops all that is nearest: on an Adreno 610 a
;;;; triangle at z -1/2 had 0 of 4096 pixels (tests/isa/adreno/drawzrun.lisp). GRAS_CL_CNTL as each draw finds it.

(in-package :present-a8-inplace-test)

(defun clip-register ()
  "GRAS_CL_CNTL as the open command buffer leaves it: its fields, and how often it is written"
  (let ((m (aref (isa.adreno::kmd-map present::*a8r-k*) 0)) (at present::*a8r-cmd-base*) (value nil) (writes 0))
    (loop while (< at present::*a8r-cmd-at*)
          do (let* ((w (isa.adreno::host-adreno-map-read32 m (* 4 at))) (n (if (= (ash w -28) 4) (logand w 127) (logand w 16383))))
               (when (= (ash w -28) 4)
                 (dotimes (i n)
                   (when (= (+ (ldb (byte 18 8) w) i) (isa.adreno:adreno-reg "GRAS_CL_CNTL"))
                     (setq value (isa.adreno::host-adreno-map-read32 m (* 4 (+ at i 1))))
                     (incf writes))))
               (setq at (+ at n 1))))
    (values (list (if (logbitp 6 value) :from-0 :from-w) (if (= (logand value 6) 6) :not-clipped :clipped)) writes)))

(let ((gfx (make-gfx)) (before 0))
  (begin gfx)
  (setf present::*sw-z-neg* 0 present::*sw-clip-z* 1)
  (draw gfx 0)
  (want "a guest whose z begins at 0" (clip-register) '(:from-0 :clipped))
  (setf present::*sw-z-neg* 1)
  (draw gfx 0)
  (want "one whose z begins at -w" (clip-register) '(:from-w :clipped))
  (setq before (nth-value 1 (clip-register)))
  (draw gfx 0)
  (want "another draw like it: not written again" (- (nth-value 1 (clip-register)) before) 0)
  (setf present::*sw-clip-z* 0)
  (draw gfx 0)
  (want "its depth clamped, not clipped" (clip-register) '(:from-w :not-clipped))
  (setf present::*sw-clip-z* 1 present::*sw-z-neg* 0)
  (draw gfx 0)
  (want "the first again" (clip-register) '(:from-0 :clipped)))
(done "present_a8_clipz")
