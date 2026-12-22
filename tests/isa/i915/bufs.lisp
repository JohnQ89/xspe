;;;; bufs.lisp - the i915 host's buffers: what a batch is given of them, what it is refused, how many and how large they are.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Against the reference kernel (drm.lisp), which keeps each batch's list of buffers. A batch is given the buffers
;;;; it uses, the written ones marked, so the driver orders two batches only where one writes what the other uses.
;;;; An address in a buffer the batch is not given is refused before the kernel sees it.

(in-package :isa.i915)

(setq *drm-trace* nil)

(defvar *d* (make-i915-drm))

(defun store-batch (bo to v)
  "buffer BO := a store of V at the start of buffer TO -> its dwords"
  (let ((m (aref (drm-map *d*) bo)) (a (aref (drm-gpu *d*) to)))
    (loop for w in (list (i915-cmd-header "MI_STORE_DATA_IMM") (ldb (byte 32 0) a) (ldb (byte 32 32) a) v
                         (i915-cmd-header "MI_BATCH_BUFFER_END") (i915-cmd-header "MI_NOOP"))
          for i from 0 do (host-dev-map-write32 m (* 4 i) w))
    6))

(defun run (bo to v)
  "the store run, the buffers the kernel was given said"
  (setq *drm-ref-objects* nil)
  (let ((ok (i915-drm-exec *d* bo (store-batch bo to v) (i915-kmd-const "I915_EXEC_RENDER"))))
    (format t "  batch ~D, a store to buffer ~D: ~D, given~{ ~A~}~%" bo to ok
            (loop for (h . flags) in *drm-ref-objects*
                  collect (format nil "~D~:[~; written~]" (- h 1) (logtest flags (i915-kmd-const "EXEC_OBJECT_WRITE")))))
    ok))

(let ((d *d*))
  (i915-drm-open d) (i915-drm-check-chip d) (i915-drm-context d)
  (format t "the last-level cache is shared: ~D~%" (drm-llc d))
  (dotimes (i 4) (i915-drm-alloc d 4096))
  (format t "every buffer, as a new one is~%")
  (run 0 2 1)
  (format t "batch 0 writes 2; batch 1 writes 3 and reads 2~%")
  (i915-drm-uses-none d) (i915-drm-uses d 2 +drm-written+)
  (run 0 2 #x11)
  (i915-drm-uses-none d) (i915-drm-uses d 3 +drm-written+) (i915-drm-uses d 2 +drm-read+)
  (run 1 3 #x22)
  (format t "buffers 2 and 3 hold ~X ~X~%" (host-dev-map-read32 (aref (drm-map d) 2) 0) (host-dev-map-read32 (aref (drm-map d) 3) 0))
  (format t "a store to a buffer the batch is not given~%")
  (i915-drm-uses-none d) (i915-drm-uses d 2 +drm-written+)
  (unless (= (run 0 3 #x33) 0) (error "the batch ran"))
  (format t "a buffer of 40 MiB, then one of 4 KiB~%")
  (format t "  ~D ~D" (i915-drm-alloc d #x2800000) (i915-drm-alloc d 4096))
  (format t " at ~X and ~X~%" (aref (drm-gpu d) 4) (aref (drm-gpu d) 5))
  (format t "what does not fit~%")
  (format t "  ~D~%" (i915-drm-alloc d #x100000000))
  (loop while (< (drm-nbos d) +drm-bos+) do (i915-drm-alloc d 4096))
  (format t "  ~D~%" (i915-drm-alloc d 4096))
  (i915-drm-close d)
  ;; a kernel that says there is no shared cache, and one that does not answer
  (dolist (answer '(0 -22))
    (setq *drm-ref-llc* answer)
    (i915-drm-open d) (i915-drm-check-chip d)
    (format t "answer ~D: the last-level cache is shared: ~D~%" answer (drm-llc d))
    (i915-drm-close d)))
