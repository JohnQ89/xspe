;;;; int64_refusal.lisp - a shader with 64-bit integers on a device without shaderInt64 is refused, not handed over
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :present)

(defparameter *device-int64* 1)
(setf (symbol-function 'host-vkp-shader-int64) (lambda () *device-int64*))

(defun key-lo () (progs-disk-key-lo 1 (present-vkgfx-disk-limits 2 0 0 1 0 20 0 0 0 0 0) 0 0 7 1))

(dolist (device '(1 0))
  (setq *device-int64* device)
  (dolist (module '(0 1))
    (setq isel:*gs-int64* module)
    (format t "shaderInt64 ~D, a module ~:[without~;with~] 64-bit integers, 9 words: ~D~%" device (= module 1)
            (present-vkgfx-takes 9))))
(format t "again: ~D, one that did not compile: ~D, refused ~D~%" (present-vkgfx-takes 9) (present-vkgfx-takes 0)
        *vkgfx-int64-refused*)
;; a shader kept on disk by a device that takes it is not found by one that does not
(format t "one key for both devices: ~:[no~;yes~]~%"
        (= (progn (setq *device-int64* 1) (key-lo)) (progn (setq *device-int64* 0) (key-lo))))
