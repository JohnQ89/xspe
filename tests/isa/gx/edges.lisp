;;;; edges.lisp - GX edge cases: texgen source rows 1-4/12/13/31 and huge/non-finite texel coordinates.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Covers #3620:
;;;;   1. Texture coordinate generator source row 12 (the last valid vertex texcoord 7),
;;;;      rows 13 and 31 (must not read past ts[16] and must count +gap-texgen+),
;;;;      rows 1-4 with the regular kind (must count +gap-texgen+), and row 2 with
;;;;      colour kinds 2 and 3 (must not count a gap).
;;;;   2. Huge and non-finite texel coordinates (1e19, -1e19, +Inf, -Inf, NaN) under
;;;;      both nearest and linear filtering with clamped wrap mode, evaluated and lowered.

(in-package :isa.gx)

(declaim (type flipper *g*) (type u32 *bad*))
(defvar *g* (make-flipper))
(defparameter *bad* 0)

(defun want (what got value)
  (declare (type string what) (type u64 got value))
  (host-write-string (if (= got value) "ok " "FAIL "))
  (host-write-string what)
  (host-write-string " ")
  (host-write-hex got 1)
  (unless (= got value)
    (setq *bad* (wrap 32 (+ *bad* 1)))
    (host-write-string ", want ")
    (host-write-hex value 1))
  (host-newline)
  nil)

(defun f32w (f)
  (declare (type single-float f))
  (f32-bits f))

(defun push8 (b) (declare (type u32 b)) (gx-fifo-push *g* 1 b) nil)
(defun push16 (h) (declare (type u32 h)) (gx-fifo-push *g* 2 h) nil)
(defun push32 (w) (declare (type u32 w)) (gx-fifo-push *g* 4 w) nil)

(defun bp-load (reg v)
  (declare (type u32 reg v))
  (push8 #x61)
  (push32 (logior (ash reg 24) (logand v #xFFFFFF)))
  nil)

(defun cp-load (reg v)
  (declare (type u32 reg v))
  (push8 #x08) (push8 reg) (push32 v)
  nil)

(defun xf-load1 (addr w0)
  (declare (type u32 addr w0))
  (push8 #x10) (push16 0) (push16 addr) (push32 w0)
  nil)

(defun xf-load-id (addr)
  (declare (type u32 addr))
  (push8 #x10) (push16 11) (push16 addr)
  (push32 (f32w 1.0)) (push32 0) (push32 0) (push32 0)
  (push32 0) (push32 (f32w 1.0)) (push32 0) (push32 0)
  (push32 0) (push32 0) (push32 (f32w 1.0)) (push32 0)
  nil)

(defun pix (x y)
  (declare (type u32 x y))
  (gx-peek-color *g* x y 1))

(defun quad-raw (x0 y0 x1 y1 color sw tw)
  "draw a quad with identical raw IEEE-754 f32 words SW TW on every vertex"
  (declare (type single-float x0 y0 x1 y1) (type u32 color sw tw))
  (push8 #x80) (push16 4)
  (push32 (f32w x0)) (push32 (f32w y0)) (push32 (f32w -2.0)) (push32 color) (push32 sw) (push32 tw)
  (push32 (f32w x1)) (push32 (f32w y0)) (push32 (f32w -2.0)) (push32 color) (push32 sw) (push32 tw)
  (push32 (f32w x1)) (push32 (f32w y1)) (push32 (f32w -2.0)) (push32 color) (push32 sw) (push32 tw)
  (push32 (f32w x0)) (push32 (f32w y1)) (push32 (f32w -2.0)) (push32 color) (push32 sw) (push32 tw)
  nil)

(defun setup-base ()
  (gx-reset *g*)
  ;; 8 x 8 I8 texture at #x10000: texel (x, y) = #x10 + #x10 * y + x
  (dotimes (y 8)
    (dotimes (x 8)
      (mem-write 8 (+ #x10000 (* 32 (ash y -2)) (* 8 (logand y 3)) (logand x 7))
                 (+ #x10 (* #x10 y) x))))
  ;; position XYZ f32, colour 0 RGBA8, and texcoord 7 ST f32 (for row 12)
  (cp-load #x50 (logior (ash 1 9) (ash 1 13)))
  (cp-load #x60 (ash 1 14))
  (cp-load #x70 (logior 1 (ash 4 1) (ash 1 13) (ash 5 14) (ash 1 21) (ash 4 22)))
  (cp-load #x90 (ash (logior 1 (ash 4 1)) 23))
  ;; identity position and texture matrices (index 0 and GX_IDENTITY = 60 at #xF0)
  (xf-load-id 0)
  (xf-load-id #xF0)
  (xf-load1 #x1018 (ash 60 6))
  ;; guOrtho(0, 480, 0, 640, 0, 10) and viewport 640 x 480
  (push8 #x10) (push16 6) (push16 #x1020)
  (push32 (f32w (/ 2.0 640.0))) (push32 (f32w -1.0))
  (push32 (f32w (/ -1.0 240.0))) (push32 (f32w 1.0))
  (push32 (f32w -0.1)) (push32 (f32w -1.0)) (push32 1)
  (push8 #x10) (push16 5) (push16 #x101A)
  (push32 (f32w 320.0)) (push32 (f32w -240.0)) (push32 (f32w 16777215.0))
  (push32 (f32w 662.0)) (push32 (f32w 582.0)) (push32 (f32w 16777215.0))
  ;; two unlit colour channels (0 from vertex, 1 from material = white), one texgen
  (xf-load1 #x1009 2)
  (xf-load1 #x100D #xFFFFFFFF)
  (xf-load1 #x100E 1) (xf-load1 #x1010 1)
  (xf-load1 #x100F 0) (xf-load1 #x1011 0)
  (xf-load1 #x103F 1)
  ;; 1 texcoord, 2 channels, 1 TEV stage outputting texture map 0
  (bp-load #x00 (logior 1 (ash 2 4)))
  (bp-load #x20 (logior 342 (ash 342 12)))
  (bp-load #x21 (logior (+ 479 342) (ash (+ 639 342) 12)))
  (bp-load #x59 (logior 171 (ash 171 10)))
  (bp-load #xF6 4) (bp-load #xF7 (logior 2 (ash 3 2)))
  (bp-load #xF3 (logior (ash 7 16) (ash 7 19)))
  (bp-load #x41 8) (bp-load #x43 (ash 1 6))
  (bp-load #x80 0)                                     ; clamp, nearest
  (bp-load #x88 (logior 7 (ash 7 10) (ash 1 20)))      ; 8 x 8, I8
  (bp-load #x94 (ash #x10000 -5))
  (bp-load #x30 7) (bp-load #x31 7)
  (bp-load #x28 (logior 0 (ash 0 3) (ash 1 6)))
  (bp-load #xC0 (logior 8 (ash 15 4) (ash 15 8) (ash 15 12) (ash 1 19)))
  (bp-load #xC1 (logior (ash 5 4) (ash 7 7) (ash 7 10) (ash 7 13) (ash 1 19)))
  nil)

(defun check-sample-case (label mag sw tw expected)
  (declare (type string label) (type u32 mag sw tw expected))
  (bp-load #x80 (ash mag 4))
  (want label (tex-sample *g* 0 0 (bits-f32 sw) (bits-f32 tw)) expected)
  nil)

(defun check-coord-case (label mag sw tw expected)
  (declare (type string label) (type u32 mag sw tw expected))
  (bp-load #x80 (ash mag 4))
  (quad-raw 40.0 40.0 48.0 48.0 #xFFFFFFFF sw tw)
  (want label (pix 44 44) expected)
  nil)

(define-entry main "main" ()
  (setup-base)
  ;; 1. Source row 12 (texcoord 7, last valid slot ts[14..15]): (0.4375, 0.6875) -> texel (3, 5) = #x63
  (xf-load1 #x1040 (ash 12 7))
  (quad-raw 10.0 10.0 18.0 18.0 #xFFFFFFFF (f32w 0.4375) (f32w 0.6875))
  (want "row 12 pixel" (pix 14 14) #xFF636363)
  (want "row 12 texgen gaps" (gx-gap-count *g* +gap-texgen+) 0)

  ;; 2. Source row 13 (#x680) and row 31 (#xF80): must not read past ts, must count +gap-texgen+
  (let ((g0 (gx-gap-count *g* +gap-texgen+)))
    (declare (type u64 g0))
    (xf-load1 #x1040 #x680)
    (quad-raw 10.0 10.0 18.0 18.0 #xFFFFFFFF (f32w 0.4375) (f32w 0.6875))
    (want "row 13 pixel" (pix 14 14) #xFF101010)
    (want "row 13 texgen gaps" (- (gx-gap-count *g* +gap-texgen+) g0) 4))
  (let ((g0 (gx-gap-count *g* +gap-texgen+)))
    (declare (type u64 g0))
    (xf-load1 #x1040 #xF80)
    (quad-raw 10.0 10.0 18.0 18.0 #xFFFFFFFF (f32w 0.4375) (f32w 0.6875))
    (want "row 31 pixel" (pix 14 14) #xFF101010)
    (want "row 31 texgen gaps" (- (gx-gap-count *g* +gap-texgen+) g0) 4))

  ;; 3. Rows 1..4 with regular kind (kind 0): counted by +gap-texgen+
  (dotimes (i 4)
    (let ((row (+ i 1))
          (g0 (gx-gap-count *g* +gap-texgen+)))
      (declare (type u32 row) (type u64 g0))
      (xf-load1 #x1040 (ash row 7))
      (quad-raw 10.0 10.0 18.0 18.0 #xFFFFFFFF (f32w 0.4375) (f32w 0.6875))
      (want (case row (1 "row 1 regular texgen gaps") (2 "row 2 regular texgen gaps")
                      (3 "row 3 regular texgen gaps") (t "row 4 regular texgen gaps"))
            (- (gx-gap-count *g* +gap-texgen+) g0) 4)))

  ;; 4. Colour kinds (2 and 3) with row 2: do not read source, no gap
  (let ((g0 (gx-gap-count *g* +gap-texgen+)))
    (declare (type u64 g0))
    (xf-load1 #x1040 (logior (ash 2 4) (ash 2 7)))
    (quad-raw 10.0 10.0 18.0 18.0 #x60A000FF 0 0)
    (want "kind 2 row 2 pixel" (pix 14 14) #xFF636363)
    (want "kind 2 row 2 texgen gaps" (- (gx-gap-count *g* +gap-texgen+) g0) 0))
  (let ((g0 (gx-gap-count *g* +gap-texgen+)))
    (declare (type u64 g0))
    (xf-load1 #x1040 (logior (ash 3 4) (ash 2 7)))
    (quad-raw 10.0 10.0 18.0 18.0 #x60A000FF 0 0)
    (want "kind 3 row 2 pixel" (pix 14 14) #xFF878787)
    (want "kind 3 row 2 texgen gaps" (- (gx-gap-count *g* +gap-texgen+) g0) 0))

  ;; 5. Huge and non-finite texel coordinates (direct tex-sample + FIFO rasterizer, clamped wrap)
  ;; IEEE-754 single-float bit patterns: 1e19 = #x5F0AC723, -1e19 = #xDF0AC723,
  ;; +Inf = #x7F800000, -Inf = #xFF800000, qNaN = #x7FC00000
  (check-sample-case "nearest 1e19" 0 #x5F0AC723 #x5F0AC723 #x87878787)
  (check-sample-case "nearest -1e19" 0 #xDF0AC723 #xDF0AC723 #x10101010)
  (check-sample-case "nearest +inf" 0 #x7F800000 #x7F800000 #x87878787)
  (check-sample-case "nearest -inf" 0 #xFF800000 #xFF800000 #x10101010)
  (check-sample-case "nearest nan" 0 #x7FC00000 #x7FC00000 #x10101010)
  (check-sample-case "linear 1e19" 1 #x5F0AC723 #x5F0AC723 #x87878787)
  (check-sample-case "linear -1e19" 1 #xDF0AC723 #xDF0AC723 #x10101010)
  (check-sample-case "linear +inf" 1 #x7F800000 #x7F800000 #x87878787)
  (check-sample-case "linear -inf" 1 #xFF800000 #xFF800000 #x10101010)
  (check-sample-case "linear nan" 1 #x7FC00000 #x7FC00000 #x10101010)

  ;; End-to-end FIFO draw with 1e19 / -1e19 / NaN through vertex transform and rasterizer
  (cp-load #x60 1)
  (xf-load1 #x1040 (ash 5 7))
  (check-coord-case "fifo nearest 1e19" 0 #x5F0AC723 #x5F0AC723 #xFF878787)
  (check-coord-case "fifo linear -1e19" 1 #xDF0AC723 #xDF0AC723 #xFF101010)
  (check-coord-case "fifo linear nan" 1 #x7FC00000 #x7FC00000 #xFF101010)

  ;; 6. NaN-safe round8, round24, and W-NaN clipping in gx-triangle / gx-line / gx-point
  (want "round8 nan" (round8 (bits-f32 #x7FC00000)) 0)
  (want "round8 -inf" (round8 (bits-f32 #xFF800000)) 0)
  (want "round8 +inf" (round8 (bits-f32 #x7F800000)) 255)
  (want "round8 1e19" (round8 (bits-f32 #x5F0AC723)) 255)
  (want "round24 nan" (round24 (bits-f32 #x7FC00000)) 0)
  (want "round24 -inf" (round24 (bits-f32 #xFF800000)) 0)
  (want "round24 +inf" (round24 (bits-f32 #x7F800000)) #xFFFFFF)
  (want "round24 1e19" (round24 (bits-f32 #x5F0AC723)) #xFFFFFF)
  (want "round24 2^23 + 1" (round24 8388609.0) #x800001)
  (let ((c0 (gx-gap-count *g* +gap-clip+))
        (t0 (fl-triangles *g*)))
    (declare (type u64 c0 t0))
    (set-slot *g* 0 10.0 10.0 100.0 (bits-f32 #x7FC00000) #xFFFFFFFF #xFFFFFFFF)
    (set-slot *g* 1 30.0 10.0 100.0 1.0 #xFFFFFFFF #xFFFFFFFF)
    (set-slot *g* 2 30.0 30.0 100.0 1.0 #xFFFFFFFF #xFFFFFFFF)
    (gx-triangle *g* 0 1 2)
    (gx-line *g* 0 1)
    (gx-point *g* 0)
    (want "w-nan clip gaps" (- (gx-gap-count *g* +gap-clip+) c0) 3)
    (want "w-nan triangles drawn" (- (fl-triangles *g*) t0) 0))

  (if (= *bad* 0)
      (host-write-string "all as wanted")
      (progn (host-write-udec *bad*) (host-write-string " wrong")))
  (host-newline)
  nil)
