;;;; cs.lisp - csfill.lisp's kernel and batch against the reference kernel: the batch checked, traced and run on the EU guest.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; What the device is given (the kernel's instructions, the commands of the dispatch with the walker's
;;;; dwords), that the batch check takes it, and the words the kernel leaves in the data buffer when the
;;;; reference runs GPGPU_WALKER's threads on the EU guest (euexec.lisp): 15 words of the value from byte
;;;; 64, the rest 0. Then the limit of threads MEDIA_VFE_STATE gives, by the chip's count of subslices.

(in-package :isa.i915)

(let ((d *csd*))
  (when (and (= (i915-drm-open d) 1) (= (i915-drm-context d) 1) (= (i915-drm-alloc d #x10000) 0)
             (= (i915-drm-alloc d #x10000) 1) (= (i915-drm-alloc d #x10000) 2))
    (let ((n (csfill-kernel)))
      (dotimes (k n)
        (format t "kernel ~2D: ~16,'0X ~16,'0X~%" k (eu-code-hi k) (eu-code-lo k)))
      (setf (aref *csfill-curbe* 0) 64 (aref *csfill-curbe* 1) #xC0FFEE15 (aref *csfill-curbe* 2) 15)
      (format t "run: ~D~%" (i915-cs-run d 0 1 2 n 2 *csfill-curbe* 0 #xFF))
      (let ((m (aref (drm-map d) 2)))
        (format t "data:~{ ~8,'0X~}~%" (loop for i below 34 collect (host-dev-map-read32 m (* 4 i))))))
    ;; the walk's thread limit is of the chip's subslices, not of the model's (cfl: 3)
    (dolist (subslices '(3 2))
      (setf (drm-subslices d) subslices)
      (let* ((n (i915-cs-batch d 0 1 2 1 0 #xFF)) (m (aref (drm-map d) 0))
             (f (i915-field-spec (i915-cmd-spec "MEDIA_VFE_STATE") "Maximum Number of Threads"))
             (at (loop for k below n
                       when (equal (i915-cmd-of (host-dev-map-read32 m (* 4 k)) "render") '("MEDIA_VFE_STATE")) return k)))
        (format t "~D subslices: ~D threads at most~%" subslices
                (+ 1 (ldb (byte (+ 1 (- (third f) (second f))) (mod (second f) 32))
                          (host-dev-map-read32 m (* 4 (+ at (floor (second f) 32))))))))))
  (i915-drm-close d))
