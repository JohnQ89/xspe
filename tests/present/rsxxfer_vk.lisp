;;;; rsxxfer_vk.lisp - GPU-free test (present_rsx_xfer_vk): RSX clear + transfer + flip on Vulkan (#4446).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.ps3.present)

(defparameter *bad* 0)

(defun want (label got expected)
  (unless (equal got expected) (incf *bad*))
  (format t "~:[WRONG~;ok   ~] ~A: ~A~@[, not ~A~]~%"
          (equal got expected) label got (and (not (equal got expected)) expected)))

(defun fill-src (argb)
  (dotimes (i (* rsxxfer:+w+ rsxxfer:+h+))
    (mem-write 32 (+ rsxxfer:+src+ (* 4 i)) argb)))

(defvar *model* (isa.vk:make-vk-model))
(setq *present-arena* (isa.vk:vkm-arena *model*)
      isa.vk:*vk-reference-model* *model*)

(present-open rsxxfer:+w+ rsxxfer:+h+ 2)
(let ((r (make-rsx)))
  (rsxxfer:xfer-setup-rsx r)
  ;; Double-buffered static picture across 4 frames (CLEAR -> NV0039 -> FLIP):
  ;; Before #4446 fix, frames 2 and 3 saw identical guest memory hashes and flipped the stale black cleared target.
  (fill-src #xFF112233)
  (dotimes (frame 4)
    (let* ((buf (logand frame 1))
           (off (if (= buf 0) #x10000 #x20000)))
      (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear off #xFF000000)
                            ,@(rsxxfer:xfer-nv0039 #x30000 off rsxxfer:+h+)))
      (setf (rsx-flip-buffer r) buf)
      (want (format nil "nv0039 frame ~D buf ~D target invalidated before flip" frame buf)
            (rsx-display-target *present* r) 0)
      (rsx-flip r buf)))
  (want "nv0039 4 transfers invalidated 4 marked targets" (present-replay-overwritten) 4)

  ;; NV3089 blit after clear invalidates the marked target even when guest memory already holds the same pixels.
  (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFF000000)
                        ,@(rsxxfer:xfer-nv3089 #x30000 #x10000 rsxxfer:+h+)))
  (setf (rsx-flip-buffer r) 0)
  (want "nv3089 target invalidated before flip" (rsx-display-target *present* r) 0)
  (rsx-flip r 0)

  ;; NV308A upload after clear invalidates the marked target.
  (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFF000000)
                        ,@(rsxxfer:xfer-nv308a #x10000 #xFF112233)))
  (setf (rsx-flip-buffer r) 0)
  (want "nv308a target invalidated before flip" (rsx-display-target *present* r) 0)
  (rsx-flip r 0)
  (want "total invalidated targets" (present-replay-overwritten) 6))

(present-close)
(format t "~D wrong~%" *bad*)
(when (> *bad* 0) (error "present_rsx_xfer_vk: ~D wrong" *bad*))
