;;;; clear.lisp - a machine's clear on the i915 host: one store in the surface, no batch, guest memory at the write-back.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The surfaces are swraster.lisp's, in the CPU's memory until they are written back. A fill of guest memory by
;;;; the GPU beside that store did the clear twice: two batches here, and the write-back wrote the same bytes over
;;;; them. The first clear is of the whole target, the second of a rectangle.

(in-package :present)

;; the bytes of the test's format in guest memory, as a machine names them (src/sys/ps3/localmem.lisp)
(defun present-guest-byte-order (code) (declare (ignore code)) 2)

(defconstant +w+ 8)
(defconstant +h+ 4)
(defconstant +at+ #x10000)

(defun row-text (y)
  (format nil "~{~8,'0X~^ ~}" (loop for x below +w+ collect (mem-read 32 (+ +at+ (* 4 (+ (* y +w+) x))) :le))))

(setq isa.i915::*drm-trace* nil)
(present-open 64 64 2)
(let ((gfx (make-gfx)))
  (setf (gs pass width) +w+ (gs pass height) +h+ (gs color-target count) 1
        (gs color-target 0 format) #x1F100 (gs attachment 0 address) +at+ (gs attachment 0 pitch) (* 4 +w+))
  (gfx-clear gfx 1 0 1.0 0.0 0.0 1.0 0.0 0 0 0 +w+ +h+)
  (present-sw-clear gfx)
  (gfx-clear gfx 1 0 0.0 0.0 1.0 1.0 0.0 0 2 1 3 2)
  (present-sw-clear gfx)
  (format t "clears ~D, batches ~D, fills ~D~%" *sw-clears* *i9-batches* *i9-fills*)
  (format t "the surface: ~8,'0X outside the rectangle, ~8,'0X in it~%" (present-sw-surface-pixel +at+ 0 0)
          (present-sw-surface-pixel +at+ 2 1))
  (format t "guest memory before the write-back: ~A~%" (row-text 1))
  (format t "written back ~D~%" (present-sw-write-back +at+))
  (dotimes (y +h+) (format t "  ~A~%" (row-text y)))
  (unless (= *i9-batches* 0) (error "a clear sent ~D batches" *i9-batches*)))
(present-close)
