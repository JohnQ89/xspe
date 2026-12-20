;;;; i9clear.lisp - mirror colour clears to guest memory on the render engine.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :present)

(defun present-sw-gpu-clear (gfx)
  (declare (type gfx gfx))
  ;; The shared draw and flip paths also need their cached colour and depth surfaces updated.
  (when (= *i9-gpu* 1) (present-clear *present* gfx))
  0)
