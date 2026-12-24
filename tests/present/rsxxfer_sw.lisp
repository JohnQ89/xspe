;;;; rsxxfer_sw.lisp - GPU-free test (present_rsx_xfer_sw): RSX clear + transfer + flip on swraster (#4446).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.ps3.present)

(defvar *fb* (make-array 64 :element-type 'u32 :initial-element 0))
(defparameter *bad* 0)

;; Capture the pixels that PRESENT-PICTURE-PUT writes to the screen (0xAABBGGRR).
(defun present:present-picture-put (i rgba)
  (declare (type u32 i rgba))
  (when (< i 64) (setf (aref *fb* i) rgba))
  nil)

(defun want (label got expected)
  (unless (equal got expected) (incf *bad*))
  (format t "~:[WRONG~;ok   ~] ~A: ~A~@[, not ~A~]~%"
          (equal got expected) label got (and (not (equal got expected)) expected)))

(defun fill-src (argb)
  (dotimes (i (* rsxxfer:+w+ rsxxfer:+h+))
    (mem-write 32 (+ rsxxfer:+src+ (* 4 i)) argb)))

(defun px (x y)
  (format nil "~8,'0X" (aref *fb* (+ (* y rsxxfer:+w+) x))))

(present:present-open rsxxfer:+w+ rsxxfer:+h+ 2)
(let ((r (make-rsx)))
  (rsxxfer:xfer-setup-rsx r)
  ;; 1. Full NV0039 transfer after black clear, repeated across two buffers (4 frames, identical picture):
  ;;    every flip must show guest memory (ARGB #xFF112233 -> ABGR #xFF332211), never black.
  (fill-src #xFF112233)
  (dotimes (frame 4)
    (let* ((buf (logand frame 1))
           (off (if (= buf 0) #x10000 #x20000)))
      (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear off #xFF000000)
                            ,@(rsxxfer:xfer-nv0039 #x30000 off rsxxfer:+h+)
                            (GCM_FLIP_COMMAND ,buf)))
      (want (format nil "nv0039 frame ~D buf ~D pixel (0,0)" frame buf) (px 0 0) "FF332211")
      (want (format nil "nv0039 frame ~D guest mem intact" frame)
            (format nil "~8,'0X" (mem-read 32 (+ #xC0000000 off))) "FF112233")))
  (want "nv0039 all 4 flips shown from guest memory" *ps3sw-shown-guest* 4)

  ;; 2. Partial NV0039 transfer (row 0 only) after RED clear (#xFFFF0000 -> ABGR #xFF0000FF):
  ;;    row 0 must be GREEN (#xFF00FF00) and row 1 must keep the RED clear.
  (fill-src #xFF00FF00)
  (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFFFF0000)
                        ,@(rsxxfer:xfer-nv0039 #x30000 #x10000 1)
                        (GCM_FLIP_COMMAND 0)))
  (want "partial nv0039 row 0 (transferred green)" (px 0 0) "FF00FF00")
  (want "partial nv0039 row 1 (preserved red clear)" (px 0 1) "FF0000FF")

  ;; 3. NV3089 blit after black clear: row 0 transferred BLUE (#xFF0000FF -> ABGR #xFFFF0000).
  (fill-src #xFF0000FF)
  (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFF000000)
                        ,@(rsxxfer:xfer-nv3089 #x30000 #x10000 rsxxfer:+h+)
                        (GCM_FLIP_COMMAND 0)))
  (want "nv3089 pixel (0,0)" (px 0 0) "FFFF0000")

  ;; 4. NV308A CPU upload after RED clear: row 0 uploaded YELLOW (#xFFFFFF00 -> ABGR #xFF00FFFF), row 1 stays RED.
  (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFFFF0000)
                        ,@(rsxxfer:xfer-nv308a #x10000 #xFFFFFF00)
                        (GCM_FLIP_COMMAND 0)))
  (want "nv308a row 0 (uploaded yellow)" (px 0 0) "FF00FFFF")
  (want "nv308a row 1 (preserved red clear)" (px 0 1) "FF0000FF")
  (want "total flips shown from guest memory" *ps3sw-shown-guest* 7))

(present:present-close)
(format t "~D wrong~%" *bad*)
(when (> *bad* 0) (error "present_rsx_xfer_sw: ~D wrong" *bad*))
