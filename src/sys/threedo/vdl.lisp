;;;; vdl.lisp - 3DO Video Display List (VDL) parser, CLUT and 320x240 RGB555 scan-out.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Supports:
;;;; - Direct 320x240 linear 16-bit RGB555 (0RRRRRGGGGGBBBBB) from VRAM ($00200000) or VDLPTR
;;;; - VDL chain mode (DISPCTL bit 1 = 1 or MCTL bit 5 = 1 with VDLPTR != 0):
;;;;     word 0 (DMA_CTRL): bits 8..0 = line count, bits 14..9 = extra command words,
;;;;                        bit 17 = use current FB, bit 23 = LRFORM (2-row interleaved)
;;;;     word 1 (CUR_FB):   framebuffer physical address in DRAM/VRAM
;;;;     word 2 (PREV_FB):  previous framebuffer address
;;;;     word 3 (NEXT_VDL): next VDL physical address (0 terminates)
;;;;     command words:
;;;;       bit 31 = 0:         CLUT load (bits 28..24 index, 23..16 R, 15..8 G, 7..0 B)
;;;;       bits 31..29 = #b110: background colour (#x00RRGGBB in bits 23..0)

(in-package :sys.threedo)

(declaim (type (simple-array u8 (32)) *vdl-clut-r* *vdl-clut-g* *vdl-clut-b*)
         (type u32 *vdl-bg-rgb*))

(defparameter *vdl-clut-r* (make-array 32 :element-type 'u8 :initial-element 0))
(defparameter *vdl-clut-g* (make-array 32 :element-type 'u8 :initial-element 0))
(defparameter *vdl-clut-b* (make-array 32 :element-type 'u8 :initial-element 0))
(defparameter *vdl-bg-rgb* 0)

(defun vdl-reset-clut ()
  "load linear 5-bit-to-8-bit identity ramp into VDL CLUT"
  (dotimes (i 32)
    (let ((v (logior (ash i 3) (ash i -2))))
      (declare (type u8 v))
      (setf (aref *vdl-clut-r* i) v
            (aref *vdl-clut-g* i) v
            (aref *vdl-clut-b* i) v)))
  (setq *vdl-bg-rgb* 0)
  nil)

(defun vdl-power-on ()
  (vdl-reset-clut)
  (dotimes (i (* +screen-w+ +screen-h+))
    (mem-write 32 (+ +screen+ (* 4 i)) 0 :le))
  nil)

(defun vdl-rgb555 (p)
  "convert 16-bit RGB555 (0RRRRRGGGGGBBBBB) through the VDL CLUT to #x00RRGGBB"
  (declare (type u16 p))
  (let* ((ri (logand (ash p -10) 31))
         (gi (logand (ash p -5) 31))
         (bi (logand p 31))
         (r (aref *vdl-clut-r* ri))
         (g (aref *vdl-clut-g* gi))
         (b (aref *vdl-clut-b* bi)))
    (declare (type u8 ri gi bi r g b))
    (logior (ash r 16) (ash g 8) b)))

(defun vdl-mem-read16 (addr)
  "DMA 16-bit big-endian read from DRAM ($00000000) or VRAM ($00200000)"
  (declare (type u32 addr))
  (let ((a (logand addr #xFFFFFFFE)))
    (declare (type u32 a))
    (cond
      ((< (+ a 1) +dram-size+) (mem-read 16 (+ +dram+ a) :be))
      ((and (>= a #x00200000) (< (+ a 1) #x00300000))
       (mem-read 16 (+ +vram+ (- a #x00200000)) :be))
      (t 0))))

(defun vdl-mem-read32 (addr)
  "DMA 32-bit big-endian read from DRAM or VRAM"
  (declare (type u32 addr))
  (let ((a (logand addr #xFFFFFFFC)))
    (declare (type u32 a))
    (cond
      ((< (+ a 3) +dram-size+) (mem-read 32 (+ +dram+ a) :be))
      ((and (>= a #x00200000) (< (+ a 3) #x00300000))
       (mem-read 32 (+ +vram+ (- a #x00200000)) :be))
      (t 0))))

(defun vdl-put-pixel (x y rgb)
  (declare (type u32 x y rgb))
  (mem-write 32 (+ +screen+ (* 4 (+ x (* +screen-w+ y)))) rgb :le)
  nil)

(defun vdl-render-linear-row (y src-addr)
  "render 320 linear RGB555 pixels at row Y from SRC-ADDR"
  (declare (type u32 y src-addr))
  (dotimes (x +screen-w+)
    (let ((p (vdl-mem-read16 (+ src-addr (* x 2)))))
      (declare (type u16 p))
      (vdl-put-pixel x y (vdl-rgb555 p))))
  nil)

(defun vdl-render-lrform-row (y src-addr bottom-p)
  "render one row of 3DO LRFORM two-row interleaved RGB555 (stride 1280B per pair)"
  (declare (type u32 y src-addr) (type u8 bottom-p))
  (dotimes (x +screen-w+)
    (let* ((w (vdl-mem-read32 (+ src-addr (* x 4))))
           (p (if (= bottom-p 0) (logand (ash w -16) #xFFFF) (logand w #xFFFF))))
      (declare (type u32 w) (type u16 p))
      (vdl-put-pixel x y (vdl-rgb555 p))))
  nil)

(defun vdl-render-fill-row (y rgb)
  (declare (type u32 y rgb))
  (dotimes (x +screen-w+)
    (vdl-put-pixel x y rgb))
  nil)

(defun vdl-render-frame ()
  "scan out the 320x240 frame from VDL chain or direct VRAM framebuffer"
  (if (= (logand *clio-dispctl* 1) 0)
      (dotimes (y +screen-h+) (vdl-render-fill-row y 0))
      (let ((head (if (/= *clio-vdlptr* 0) *clio-vdlptr* *vdl-head*))
            (vdl-on (or (/= (logand *clio-dispctl* 2) 0)
                        (/= (logand *madam-mctl* #x20) 0))))
        (declare (type u32 head))
        (if (and vdl-on (/= head 0))
            ;; Walk VDL chain up to 240 lines (max 64 VDL nodes safety cap)
            (let ((ptr head) (y 0) (nodes 0))
              (declare (type u32 ptr y nodes))
              (loop while (and (/= ptr 0) (< y +screen-h+) (< nodes 64)) do
                (setq nodes (+ nodes 1))
                (let* ((dma (vdl-mem-read32 ptr))
                       (cur-fb (vdl-mem-read32 (+ ptr 4)))
                       (next-vdl (vdl-mem-read32 (+ ptr 12)))
                       (lines (logand dma #x1FF))
                       (extra (logand (ash dma -9) #x3F))
                       (use-fb (logand (ash dma -17) 1))
                       (lrform (logand (ash dma -23) 1)))
                  (declare (type u32 dma cur-fb next-vdl lines extra)
                           (type u8 use-fb lrform))
                  ;; Apply CLUT and display control command words
                  (dotimes (k extra)
                    (let ((cmd (vdl-mem-read32 (+ ptr 16 (* k 4)))))
                      (declare (type u32 cmd))
                      (cond
                        ((= (logand (ash cmd -31) 1) 0)
                         (let ((idx (logand (ash cmd -24) 31)))
                           (declare (type u8 idx))
                           (setf (aref *vdl-clut-r* idx) (logand (ash cmd -16) #xFF)
                                 (aref *vdl-clut-g* idx) (logand (ash cmd -8) #xFF)
                                 (aref *vdl-clut-b* idx) (logand cmd #xFF))))
                        ((= (logand (ash cmd -29) 7) 6)
                         (setq *vdl-bg-rgb* (logand cmd #xFFFFFF))))))
                  (when (= lines 0) (setq lines (- +screen-h+ y)))
                  (let ((row 0))
                    (declare (type u32 row))
                    (loop while (and (< row lines) (< y +screen-h+)) do
                      (if (= use-fb 1)
                          (if (= lrform 1)
                              (vdl-render-lrform-row y (+ cur-fb (* (ash row -1) 1280)) (logand row 1))
                              (vdl-render-linear-row y (+ cur-fb (* row 640))))
                          (vdl-render-fill-row y *vdl-bg-rgb*))
                      (setq row (+ row 1) y (+ y 1))))
                  (setq ptr next-vdl)))
              (loop while (< y +screen-h+) do
                (vdl-render-fill-row y *vdl-bg-rgb*)
                (setq y (+ y 1))))
            ;; Direct linear 320x240 RGB555 scan-out from HEAD (or VRAM $00200000)
            (let ((fb (if (/= head 0) head #x00200000)))
              (declare (type u32 fb))
              (dotimes (y +screen-h+)
                (vdl-render-linear-row y (+ fb (* y 640))))))))
  nil)
