;;;; ps3i9.lisp - execute the fragment batches on the offline EU and compare every pixel.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :present-rsx-scene)

(defparameter *submits* 0)
(defun present::i9r-on-submit (batch-dwords)
  (declare (ignore batch-dwords))
  (incf *submits*)
  nil)

(setq isa.i915::*drm-trace* nil)
(present-open +w+ +h+ 2)
(run-scene)
(let ((gpu (snap-pixels)))
  (format t "pipelines ~D, submissions ~D, hash ~8,'0X~%" present::*i9r-npipes* *submits* (hash-pixels gpu))
  (unless (plusp *submits*) (error "no fragment batch submitted"))
  (setq present::*i9-gpu* 0)
  (run-scene)
  (let ((cpu (snap-pixels)))
    (dotimes (i (* +w+ +h+))
      (unless (= (aref gpu i) (aref cpu i)) (error "pixel ~D differs" i)))
    (format t "~D pixels match~%" (length cpu))))
