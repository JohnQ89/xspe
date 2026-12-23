;;;; mxgen.lisp - the Switch 2's neutral 3D events (src/sys/nx/presentgen.lisp) on a host whose draws the software rasterizer takes.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Loaded over the presenter of a host (present_mxgen: the CPU's; present_mxgen_i9: the i915's, on the reference
;;;; kernel; present_mxgen_nvrm: nvrm's, without a device). A clear reaches the surface the draws go to, and a
;;;; DRAW_TEXTURE event, which nothing here draws, is counted as one of the rasterizer's named gaps.

(in-package :dev.gpu.nvgpu)

(defconstant +mxgen-at+ #x10000)

(present:present-open 64 64 2)
(setq *mx-gfx* (make-gfx))
(let ((gfx *mx-gfx*))
  (setf (gs pass width) 8 (gs pass height) 4 (gs color-target count) 1
        (gs color-target 0 format) (mx-color-texfmt #xD5) ; A8B8G8R8 (gen/formats.lisp)
        (gs attachment 0 address) +mxgen-at+ (gs attachment 0 pitch) 32)
  (gfx-clear gfx 1 0 1.0 0.0 0.0 1.0 0.0 0 0 0 8 4))
(mx-event 0 +mx-event-clear+)
(let ((pixel (present:present-sw-surface-pixel +mxgen-at+ 7 3)))
  (format t "the cleared surface: ~8,'0X~%" pixel)
  (unless (= pixel #xFF0000FF) (error "the clear did not reach the surface")))
(dotimes (k 2) (mx-event 0 +mx-event-draw-texture+))
(let ((n (aref present::*sw-reason-n* present::+sw-r-texture-rect+)))
  (format t "DRAW_TEXTURE events counted: ~D~%" n)
  (unless (= n 2) (error "2 DRAW_TEXTURE events, ~D counted" n)))
