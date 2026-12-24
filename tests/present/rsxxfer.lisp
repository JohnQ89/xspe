;;;; rsxxfer.lisp - shared RSX command sequences for #4446 and #4472: clear, transfer, flip.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(defpackage :rsxxfer
  (:use :cl :core :isa.rsx)
  (:export #:+w+ #:+h+ #:+pitch+ #:+wide-pitch+ #:+buf0+ #:+buf1+ #:+src+ #:+side-a+ #:+side-b+ #:+pre-b+
           #:xfer-setup-rsx #:xfer-clear #:xfer-nv0039 #:xfer-nv3089 #:xfer-nv3089-swz #:xfer-nv308a #:xfer-run))

(in-package :rsxxfer)

(defconstant +w+ 8)
(defconstant +h+ 4)
(defconstant +pitch+ 32)
(defconstant +wide-pitch+ 64)           ; two 8x4 A8R8G8B8 surfaces side by side in one pitch (#4472)
(defconstant +io+ #x10000000)
(defconstant +control+ #x0FFFF000)
(defconstant +labels+ #x0FF00000)
(defconstant +buf0+ #xC0010000)         ; display buffer 0: local offset #x10000 (packed pitch 32)
(defconstant +buf1+ #xC0020000)         ; display buffer 1: local offset #x20000 (packed pitch 32)
(defconstant +src+ #xC0030000)          ; transfer source:  local offset #x30000
(defconstant +side-a+ #xC0040000)       ; display buffer 2: local offset #x40000 (pitch 64, left half)
(defconstant +side-b+ #xC0040020)       ; display buffer 3: local offset #x40020 (pitch 64, right half beside A)
(defconstant +pre-b+ #xC0050080)        ; display buffer 4: local offset #x50080 (pitch 64, 2 rows after #x50000)

(defun xfer-setup-rsx (r)
  "configure R with IO, control, labels and five 8x4 A8R8G8B8 display buffers"
  (declare (type rsx r))
  (rsx-reset r)
  (setf (rsx-io-base r) +io+ (rsx-io-size r) #x100000
        (rsx-control r) +control+ (rsx-label-base r) +labels+
        (rsx-display-count r) 5
        (aref (rsx-display-offset r) 0) #x10000 (aref (rsx-display-pitch r) 0) +pitch+
        (aref (rsx-display-width r) 0) +w+ (aref (rsx-display-height r) 0) +h+
        (aref (rsx-display-offset r) 1) #x20000 (aref (rsx-display-pitch r) 1) +pitch+
        (aref (rsx-display-width r) 1) +w+ (aref (rsx-display-height r) 1) +h+
        (aref (rsx-display-offset r) 2) #x40000 (aref (rsx-display-pitch r) 2) +wide-pitch+
        (aref (rsx-display-width r) 2) +w+ (aref (rsx-display-height r) 2) +h+
        (aref (rsx-display-offset r) 3) #x40020 (aref (rsx-display-pitch r) 3) +wide-pitch+
        (aref (rsx-display-width r) 3) +w+ (aref (rsx-display-height r) 3) +h+
        (aref (rsx-display-offset r) 4) #x50080 (aref (rsx-display-pitch r) 4) +wide-pitch+
        (aref (rsx-display-width r) 4) +w+ (aref (rsx-display-height r) 4) +h+)
  (mem-write 32 +control+ 0)
  (mem-write 32 (+ +control+ 4) 0)
  nil)

(defun xfer-run (r items)
  "assemble ITEMS into IO and run R through them"
  (let* ((words (rsx-assemble 0 items))
         (n (length words)))
    (loop for w in words for i from 0 do (mem-write 32 (+ +io+ (* 4 i)) w))
    (mem-write 32 (+ +control+ 4) 0)
    (mem-write 32 +control+ (* 4 n))
    (rsx-run r 10000)))

(defun xfer-clear (offset colour &optional (pitch +pitch+))
  `((NV4097_SET_CONTEXT_DMA_COLOR_A #xFEED0000)
    (NV4097_SET_SURFACE_CLIP_HORIZONTAL ,(ash +w+ 16) ,(ash +h+ 16) #x108 ,pitch ,offset)
    (NV4097_SET_SURFACE_COLOR_TARGET 1)
    (NV4097_SET_VIEWPORT_HORIZONTAL ,(ash +w+ 16) ,(ash +h+ 16))
    (NV4097_SET_SCISSOR_HORIZONTAL ,(ash +w+ 16) ,(ash +h+ 16))
    (NV4097_SET_CLEAR_RECT_HORIZONTAL ,(ash +w+ 16) ,(ash +h+ 16))
    (NV4097_SET_COLOR_MASK #x01010101)
    (NV4097_SET_COLOR_CLEAR_VALUE ,colour)
    (NV4097_CLEAR_SURFACE #xF0)))

(defun xfer-nv0039 (src-off dst-off lines &optional (pitch-out +pitch+) (row-bytes +pitch+) (fmt #x0101))
  `((NV0039_SET_CONTEXT_DMA_BUFFER_IN #xFEED0000)
    (NV0039_SET_CONTEXT_DMA_BUFFER_OUT #xFEED0000)
    (NV0039_OFFSET_IN ,src-off)
    (NV0039_OFFSET_OUT ,dst-off)
    (NV0039_PITCH_IN ,row-bytes)
    (NV0039_PITCH_OUT ,pitch-out)
    (NV0039_LINE_LENGTH_IN ,row-bytes)
    (NV0039_LINE_COUNT ,lines)
    (NV0039_FORMAT ,fmt)
    (NV0039_BUFFER_NOTIFY 0)))

(defun xfer-nv3089 (src-off dst-off rows &optional (out-pitch +pitch+) (op 3))
  `((NV3062_SET_CONTEXT_DMA_IMAGE_DESTIN #xFEED0000)
    (NV3062_SET_COLOR_FORMAT 10 ,(logior (ash out-pitch 16) +pitch+) 0 ,dst-off)
    (NV3089_SET_CONTEXT_DMA_IMAGE #xFEED0000)
    (NV3089_SET_CONTEXT_SURFACE #x313371C3)
    (NV3089_SET_COLOR_CONVERSION 1 3 ,op 0 ,(logior (ash rows 16) +w+) 0 ,(logior (ash rows 16) +w+) #x100000 #x100000)
    (NV3089_IMAGE_IN_SIZE ,(logior (ash rows 16) +w+) ,+pitch+ ,src-off 0)))

(defun xfer-nv3089-swz (src-off dst-off lw lh w h)
  `((NV309E_SET_CONTEXT_DMA_IMAGE #xFEED0000)
    (NV309E_SET_FORMAT ,(logior 10 (ash lw 16) (ash lh 24)))
    (NV309E_SET_OFFSET ,dst-off)
    (NV3089_SET_CONTEXT_DMA_IMAGE #xFEED0000)
    (NV3089_SET_CONTEXT_SURFACE #x31337A73)
    (NV3089_SET_COLOR_CONVERSION 1 3 3 0 ,(logior (ash h 16) w) 0 ,(logior (ash h 16) w) #x100000 #x100000)
    (NV3089_IMAGE_IN_SIZE ,(logior (ash h 16) w) ,+pitch+ ,src-off 0)))

(defun xfer-nv308a (dst-off pixel &optional (out-pitch +pitch+))
  `((NV3062_SET_CONTEXT_DMA_IMAGE_DESTIN #xFEED0000)
    (NV3062_SET_COLOR_FORMAT 10 ,(logior (ash out-pitch 16) +pitch+) 0 ,dst-off)
    (NV308A_SET_CONTEXT_SURFACE #x313371C3)
    (NV308A_SET_OPERATION 3)
    (NV308A_SET_COLOR_FORMAT 3)
    (NV308A_POINT 0)
    (NV308A_SIZE_OUT ,(logior (ash 1 16) +w+))
    (NV308A_SIZE_IN ,(logior (ash 1 16) +w+))
    (NV308A_COLOR ,@(make-list +w+ :initial-element pixel))))
