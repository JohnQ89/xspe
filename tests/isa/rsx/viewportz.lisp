;;;; viewportz.lisp - the RSX viewport's Z range (rsx_viewportz).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The RSX's viewport scale and offset carry a Z scale and a Z offset; the host viewport's depth
;;;; range is [offset - scale, offset + scale], reflected when depth-negative-one is set. This checks
;;;; the mapping the presenter reads, for a plain range, an offset range, and the reflection.

(in-package :isa.rsx)

(defun viewportz-check (name zscale zoffset negative want-min want-max)
  (let* ((r (make-rsx)) (gfx (rsx-gfx r)))
    (setf (gs raster depth-negative-one) negative)
    (rsx-method r #x0A30 (f32-bits zscale)) (rsx-method r #x0A34 (f32-bits zscale))
    (rsx-method r #x0A38 (f32-bits zscale))
    (rsx-method r #x0A20 (f32-bits zoffset)) (rsx-method r #x0A24 (f32-bits zoffset))
    (rsx-method r #x0A28 (f32-bits zoffset))
    (let ((lo (gfx-ref gfx viewport 0 min-depth))
          (hi (gfx-ref gfx viewport 0 max-depth)))
      (format t "~A: ~8,'0X ~8,'0X~%" name (f32-bits lo) (f32-bits hi))
      (unless (and (= (f32-bits lo) (f32-bits want-min)) (= (f32-bits hi) (f32-bits want-max)))
        (error "~A: the depth range is ~A..~A, not ~A..~A" name lo hi want-min want-max)))))

(viewportz-check "full" 0.5 0.5 1 0.0 1.0)
(viewportz-check "offset" 0.25 0.5 0 0.5 0.75)
(viewportz-check "negative" 0.25 0.5 1 0.25 0.75)

;; the hardware's flat shading takes the last submitted vertex ([HWTEST-RPCS3-19251]):
;; the RSX derive states it, because the guest has no register for it
(let* ((r (make-rsx)) (gfx (rsx-gfx r)))
  (rsx-reset r)
  (let ((pv (gfx-ref gfx raster provoking-vertex)))
    (format t "provoking: ~8,'0X~%" pv)
    (unless (= pv (gfx-code provoking-vertex last-vertex))
      (error "the RSX provoking vertex is ~A, not last-vertex" pv))))
