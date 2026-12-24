;;;; madam.lisp - 3DO MADAM ASIC registers and SPORT VRAM page fill/copy engine.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): a device's registers decoded by a case. Wanted: DEFDEVREG (src/core/devreg.lisp).
;;;;
;;;; Mapped at $03300000-$033FFFFF (word-aligned 32-bit registers):
;;;;   +$0000  MADAM_REV   ($01020000: Green revision)
;;;;   +$0004  MSYSBITS    (memory config; bit 0 = boot ROM overlay at $00000000)
;;;;   +$0008  MCTL        (DMA control: bit 5 = VDL DMA, bit 4 = CEL engine)
;;;;   +$0040  SPORT_SRC   (VRAM source offset for SPORT copy)
;;;;   +$0044  SPORT_COLOR (32-bit colour fill pattern: two RGB555 pixels)
;;;;   +$0048  SPORT_MASK  (32-bit write mask)
;;;;   +$004C  SPORT_CTRL  (write 1 = 2 KiB page fill, 2 = 2 KiB page copy)
;;;;   +$0050  SPORT_DST   (VRAM destination offset)
;;;;   +$0100  CEL_CTRL    (CEL engine control stub)
;;;;   +$0104  CEL_NEXT    (CCB pointer stub)
;;;;   +$0580  VDL_HEAD    (VDL list head pointer, mirrors CLIO VDLPTR)

(in-package :sys.threedo)

(defconstant +madam-rev+ #x01020000)

(declaim (type u32 *madam-sysbits* *madam-mctl* *sport-src* *sport-color*
               *sport-mask* *sport-dst* *cel-ctrl* *cel-next* *vdl-head*))

(defparameter *madam-sysbits* #x00000038) ; 2 MiB DRAM + 1 MiB VRAM
(defparameter *madam-mctl* 0)
(defparameter *sport-src* 0)
(defparameter *sport-color* 0)
(defparameter *sport-mask* #xFFFFFFFF)
(defparameter *sport-dst* 0)
(defparameter *cel-ctrl* 0)
(defparameter *cel-next* 0)
(defparameter *vdl-head* 0)

(defun madam-power-on ()
  (setq *madam-sysbits* (if (> *rom-size* 0) #x00000039 #x00000038)
        *madam-mctl* 0
        *sport-src* 0
        *sport-color* 0
        *sport-mask* #xFFFFFFFF
        *sport-dst* 0
        *cel-ctrl* 0
        *cel-next* 0
        *vdl-head* 0)
  nil)

(defun sport-fill (dst-off color mask)
  "SPORT 2 KiB VRAM page colour fill at VRAM offset DST-OFF with MASK"
  (declare (type u32 dst-off color mask))
  (let ((base (logand dst-off #x000FF800))
        (inv (logxor mask #xFFFFFFFF)))
    (declare (type u32 base inv))
    (dotimes (i 512)
      (let* ((a (+ +vram+ base (* i 4)))
             (old (mem-read 32 a :be))
             (val (logior (logand old inv) (logand color mask))))
        (declare (type u32 a old val))
        (mem-write 32 a val :be))))
  nil)

(defun sport-copy (src-off dst-off mask)
  "SPORT 2 KiB VRAM-to-VRAM page copy from SRC-OFF to DST-OFF with MASK"
  (declare (type u32 src-off dst-off mask))
  (let ((sbase (logand src-off #x000FF800))
        (dbase (logand dst-off #x000FF800))
        (inv (logxor mask #xFFFFFFFF)))
    (declare (type u32 sbase dbase inv))
    (dotimes (i 512)
      (let* ((sa (+ +vram+ sbase (* i 4)))
             (da (+ +vram+ dbase (* i 4)))
             (src (mem-read 32 sa :be))
             (old (mem-read 32 da :be))
             (val (logior (logand old inv) (logand src mask))))
        (declare (type u32 sa da src old val))
        (mem-write 32 da val :be))))
  nil)

(defun madam-read32 (off)
  (declare (type u32 off))
  (case (logand off #xFFFC)
    (#x0000 +madam-rev+)
    (#x0004 *madam-sysbits*)
    (#x0008 *madam-mctl*)
    (#x0040 *sport-src*)
    (#x0044 *sport-color*)
    (#x0048 *sport-mask*)
    (#x0050 *sport-dst*)
    (#x0100 *cel-ctrl*)
    (#x0104 *cel-next*)
    (#x0580 *vdl-head*)
    (t 0)))

(defun madam-write32 (off v)
  (declare (type u32 off v))
  (case (logand off #xFFFC)
    (#x0004
     (setq *madam-sysbits* v
           *rom-overlay* (if (and (> *rom-size* 0) (= (logand v 1) 1)) 1 0)))
    (#x0008 (setq *madam-mctl* v))
    (#x0040 (setq *sport-src* v))
    (#x0044 (setq *sport-color* v))
    (#x0048 (setq *sport-mask* v))
    (#x004C
     (cond ((= v 1) (sport-fill *sport-dst* *sport-color* *sport-mask*))
           ((= v 2) (sport-copy *sport-src* *sport-dst* *sport-mask*))))
    (#x0050 (setq *sport-dst* v))
    (#x0100 (setq *cel-ctrl* v))
    (#x0104 (setq *cel-next* v))
    (#x0580 (setq *vdl-head* v)))
  nil)
