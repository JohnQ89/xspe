;;;; sharee.lisp - share.lisp's program on the reference kernel, and what the host refuses.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.i915)

(setq *drm-trace* nil)
(setq *share-stores* 100)
(main)
(i915-drm-open *sh1*) (i915-drm-check-chip *sh1*) (i915-drm-context *sh1*)
(dotimes (i 2) (i915-drm-alloc *sh1* 4096))
(format t "a buffer not made to be shared: ~D~%" (i915-drm-export *sh1* 1))
(format t "a page and a half: ~D~%" (i915-drm-import-user *sh1* (host-dev-guest-addr +share-page+ 4096) 6144))
(format t "a descriptor of nothing: ~D~%" (i915-drm-import *sh1* 77 4096))
(let ((fd (i915-drm-export *sh1* (i915-drm-alloc-shared *sh1* 4096))) (d (make-i915-drm)))
  (i915-drm-open d) (i915-drm-check-chip d) (i915-drm-context d)
  (setq *drm-ref-no-size* t)
  (format t "a system that gives no size: ~D" (i915-drm-import d fd 4096))
  (format t ", again ~D~%" (i915-drm-import d fd 4096))
  (setq *drm-ref-no-size* nil)
  (format t "a buffer and a sync file merged: ~D~%" (i915-drm-fence-merge fd fd))
  (i915-drm-close d)
  (format t "the reference's buffers left in that file: ~D~%" (count (drm-fd *sh1*) *drm-ref-files* :key #'cdr :test #'/=)))
(format t "a fence of nothing: ~D~%" (share-store *sh1* 0 1 1 1 (i915-kmd-const "I915_EXEC_RENDER") 77))
;; a dispatch whose writes stay in the data cache: it may run, but no other unit may be told that they are there
(let ((m (aref (drm-map *sh1*) 0)) (n (i915-cmd-length "GPGPU_WALKER")))
  (dolist (flush '(nil t))
    (let ((at 0))
      (labels ((put (w) (host-dev-map-write32 m (* 4 at) w) (incf at))
               (command (name values)
                 (let ((spec (i915-cmd-spec name)))
                   (dotimes (k (getf (second spec) :length)) (put (i915-pack-dword spec k values))))))
        (command "GPGPU_WALKER" '(("Thread Group ID X Dimension" 1) ("Thread Group ID Y Dimension" 1)
                                  ("Thread Group ID Z Dimension" 1)))
        (when flush (command "PIPE_CONTROL" '(("DC Flush Enable" 1) ("Command Streamer Stall Enable" 1))))
        (command "MI_BATCH_BUFFER_END" nil)
        (when (oddp at) (command "MI_NOOP" nil)))
      (format t "a walk of ~D dwords~:[~;, then the flush~]: checked ~D, unflushed ~D~%" n flush
              (i915-batch-check *sh1* 0 at) (drm-unflushed *sh1*))
      (unless flush
        (format t "its sync file: ~D~%" (i915-drm-exec-fenced *sh1* 0 at (i915-kmd-const "I915_EXEC_RENDER") -1))))))
;; a batch in pages the CPU has no map of would run unchecked
(let ((bo (i915-drm-import-user *sh1* (host-dev-guest-addr +share-page+ 4096) 4096)))
  (format t "a batch with no map: ~D~%" (i915-drm-exec *sh1* bo 2 (i915-kmd-const "I915_EXEC_RENDER"))))
(i915-drm-close *sh1*)
