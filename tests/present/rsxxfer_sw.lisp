;;;; rsxxfer_sw.lisp - GPU-free test (present_rsx_xfer_sw): RSX clear + transfer + flip on swraster (#4446, #4472).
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
  ;;    every flip must show guest memory (ARGB #xFF112233 -> ABGR #xFF332211), with 0 wasted write-backs.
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
  (want "full overwrite performs 0 write-backs" present::*sw-written-back* 0)

  ;; 2. Partial NV0039 transfer (row 0 only) after RED clear (#xFFFF0000 -> ABGR #xFF0000FF):
  ;;    row 0 must be GREEN (#xFF00FF00) and row 1 must keep the RED clear.
  (fill-src #xFF00FF00)
  (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFFFF0000)
                        ,@(rsxxfer:xfer-nv0039 #x30000 #x10000 1)
                        (GCM_FLIP_COMMAND 0)))
  (want "partial nv0039 row 0 (transferred green)" (px 0 0) "FF00FF00")
  (want "partial nv0039 row 1 (preserved red clear)" (px 0 1) "FF0000FF")

  ;; 3. NV3089 blit after black clear: BLUE (#xFF0000FF -> ABGR #xFFFF0000), wholly overwritten (0 extra write-back).
  (let ((wb-before present::*sw-written-back*))
    (fill-src #xFF0000FF)
    (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFF000000)
                          ,@(rsxxfer:xfer-nv3089 #x30000 #x10000 rsxxfer:+h+)
                          (GCM_FLIP_COMMAND 0)))
    (want "nv3089 pixel (0,0)" (px 0 0) "FFFF0000")
    (want "nv3089 full overwrite 0 write-backs" (- present::*sw-written-back* wb-before) 0))

  ;; 4. NV308A CPU upload after RED clear: row 0 uploaded YELLOW (#xFFFFFF00 -> ABGR #xFF00FFFF), row 1 stays RED.
  (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFFFF0000)
                        ,@(rsxxfer:xfer-nv308a #x10000 #xFFFFFF00)
                        (GCM_FLIP_COMMAND 0)))
  (want "nv308a row 0 (uploaded yellow)" (px 0 0) "FF00FFFF")
  (want "nv308a row 1 (preserved red clear)" (px 0 1) "FF0000FF")

  ;; 5. #4472 case A: two surfaces A (+00h) and B (+20h) side by side in pitch 64; transfer into A only.
  ;;    B's cleared colour (BLUE -> ABGR #xFFFF0000) must stay untouched and still be shown from its surface.
  (dotimes (i 64) (mem-write 32 (+ rsxxfer:+side-a+ (* 4 i)) 0))
  (fill-src #xFF00FF00)
  (let ((guest-before *ps3sw-shown-guest*))
    (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x40000 #xFFFF0000 rsxxfer:+wide-pitch+)
                          ,@(rsxxfer:xfer-clear #x40020 #xFF0000FF rsxxfer:+wide-pitch+)
                          ,@(rsxxfer:xfer-nv0039 #x30000 #x40000 rsxxfer:+h+ rsxxfer:+wide-pitch+ rsxxfer:+pitch+)
                          (GCM_FLIP_COMMAND 3)))
    (want "side-by-side B pixel (0,0) kept blue" (px 0 0) "FFFF0000")
    (want "side-by-side B pixel (7,3) kept blue" (px 7 3) "FFFF0000")
    (want "side-by-side B flipped from surface (not guest)" (- *ps3sw-shown-guest* guest-before) 0))

  ;; 6. #4472 case B: transfer starting 2 rows before surface B (#x50080, pitch 64) and covering B's first 2 rows.
  ;;    Rows 0..1 of B show the transfer (GREEN); rows 2..3 preserve B's RED clear.
  (dotimes (i 128) (mem-write 32 (+ #xC0050000 (* 4 i)) 0))
  (fill-src #xFF00FF00)
  (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x50080 #xFFFF0000 rsxxfer:+wide-pitch+)
                        ,@(rsxxfer:xfer-nv0039 #x30000 #x50000 4 rsxxfer:+wide-pitch+ rsxxfer:+pitch+)
                        (GCM_FLIP_COMMAND 4)))
  (want "pre-surface row 0 (transferred green)" (px 0 0) "FF00FF00")
  (want "pre-surface row 1 (transferred green)" (px 0 1) "FF00FF00")
  (want "pre-surface row 2 (preserved red clear)" (px 0 2) "FF0000FF")
  (want "pre-surface row 3 (preserved red clear)" (px 0 3) "FF0000FF")

  ;; 7. Sparse / pitch-0 / keyed / partial-swizzle destination writes must preserve untouched pixels:
  (flet ((count-red ()
           (let ((n 0))
             (dotimes (i (* rsxxfer:+w+ rsxxfer:+h+) n)
               (when (= (aref *fb* i) #xFF0000FF) (incf n))))))
    ;; 7a. NV0039 pitch-out 0, 4 lines on surface row 0: only row 0 overwritten -> 24 red pixels remain.
    (dotimes (i 32) (mem-write 32 (+ rsxxfer:+buf0+ (* 4 i)) 0))
    (fill-src #xFF00FF00)
    (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFFFF0000)
                          ,@(rsxxfer:xfer-nv0039 #x30000 #x10000 4 0 rsxxfer:+pitch+)
                          (GCM_FLIP_COMMAND 0)))
    (want "nv0039 pitch-out 0 on row 0 keeps 24 red" (count-red) 24)

    ;; 7b. NV0039 pitch-out 0, 8 lines on row before surface (#x0FFE0): disjoint -> all 32 red remain.
    (dotimes (i 32) (mem-write 32 (+ rsxxfer:+buf0+ (* 4 i)) 0))
    (fill-src #xFF00FF00)
    (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFFFF0000)
                          ,@(rsxxfer:xfer-nv0039 #x30000 #x0FFE0 8 0 rsxxfer:+pitch+)
                          (GCM_FLIP_COMMAND 0)))
    (want "nv0039 pitch-out 0 before surface keeps 32 red" (count-red) 32)

    ;; 7c. NV0039 output step 2 bytes (#x0201) over whole surface: odd bytes of red (#xFF,#xFF,#x00,#x00)
    ;;     stay intact (green src #xFF00FF00 writes bytes 0,2 = #xFF,#xFF; bytes 1,3 stay #xFF,#x00 -> #xFFFFFF00 -> ABGR #xFF00FFFF).
    (dotimes (i 32) (mem-write 32 (+ rsxxfer:+buf0+ (* 4 i)) 0))
    (fill-src #xFF00FF00)
    (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFFFF0000)
                          ,@(rsxxfer:xfer-nv0039 #x30000 #x10000 rsxxfer:+h+ rsxxfer:+pitch+ 16 #x0201)
                          (GCM_FLIP_COMMAND 0)))
    (want "nv0039 out-inc 2 preserves untouched byte 1 of red" (format nil "~2,'0X" (mem-read 8 (+ rsxxfer:+buf0+ 1))) "FF")

    ;; 7d. NV3089 operation 1 with every second source pixel 0: 16 red pixels remain.
    (dotimes (i 32) (mem-write 32 (+ rsxxfer:+buf0+ (* 4 i)) 0))
    (dotimes (i 32) (mem-write 32 (+ rsxxfer:+src+ (* 4 i)) (if (= (logand i 1) 0) 0 #xFF00FF00)))
    (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFFFF0000)
                          ,@(rsxxfer:xfer-nv3089 #x30000 #x10000 rsxxfer:+h+ rsxxfer:+pitch+ 1)
                          (GCM_FLIP_COMMAND 0)))
    (want "nv3089 op 1 keeps 16 red" (count-red) 16)

    ;; 7e. NV3089 into swizzled 8x4 destination writing only 2x2: 28 red pixels remain.
    (dotimes (i 32) (mem-write 32 (+ rsxxfer:+buf0+ (* 4 i)) 0))
    (fill-src #xFF00FF00)
    (rsxxfer:xfer-run r `(,@(rsxxfer:xfer-clear #x10000 #xFFFF0000)
                          ,@(rsxxfer:xfer-nv3089-swz #x30000 #x10000 3 2 2 2)
                          (GCM_FLIP_COMMAND 0)))
    (want "nv3089 swizzled 2x2 of 8x4 keeps 28 red" (count-red) 28)))

(present:present-close)
(format t "~D wrong~%" *bad*)
(when (> *bad* 0) (error "present_rsx_xfer_sw: ~D wrong" *bad*))
