;;;; swdraw.lisp - GPU-free test: a depth test, a blend and a texture on the software rasterizer.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Three 8 x 8 pictures with their pixels known beforehand, drawn as quads of two triangles by a program of this file.
;;;; present_sw_draw runs it over the CPU's presenter (XSPE_GPU=sw) and nvrm_present_draw over the NVIDIA one, so both
;;;; are held to the same pixels (#xAABBGGRR).

(in-package :present)

(defconstant +argb+ (texfmt-code isa.rsx::rsx-surf-a8r8g8b8))
(defconstant +z24s8+ (texfmt-code isa.rsx::rsx-surf-z24s8))
(defconstant +tex-argb+ (texfmt-code isa.rsx::rsx-tex-a8r8g8b8))
(defconstant +colour-at+ #x10000)
(defconstant +depth-at+ #x20000)
(defconstant +texture-at+ #x30000)
(defvar *g* (make-gfx))
(defparameter *bad* 0)
(defparameter *quad* nil "the quad drawn: its left and right pixel edges, its depth, its colour")
(defparameter *textured* nil "the quad takes texture 0's colour")

(defun present-sw-program-begin (gfx)
  (declare (ignore gfx))
  (setq *sw-varying-mask* 1 *sw-fs-kills* 0 *sw-fs-writes-depth* 0)
  (setf (aref *sw-varying-interp* 0) (gfx-code shade-interp smooth))
  1)

(defun present-sw-vertex (gfx w v)
  "corner V (two triangles: 0 1 2, 3 4 5) of the quad, over the whole height; its colour, or its place in the texture"
  (declare (ignore gfx))
  (destructuring-bind (x0 x1 z . colour) *quad*
    (let ((right (aref #(0 1 0 0 1 1) v)) (low (aref #(0 0 1 1 0 1) v)))
      (loop for c from 0 for p in (list (- (/ (if (= right 1) x1 x0) 4.0) 1.0) (- (* 2.0 low) 1.0) z 1.0)
            do (setf (sw-vs-out w 0 c) p))
      (loop for c from 0 for p in (if *textured* (list (float right 1.0) (float low 1.0) 0.0 1.0) colour)
            do (setf (sw-vs-out w 1 c) p))))
  nil)

(defun present-sw-fragment (w)
  (if *textured*
      (let ((texel (present-sw-sample 0 (sw-fs-in w 0 0) (sw-fs-in w 0 1) (gfx-code shade-lod explicit) 0
                                      (vec4-bits 0 0 0 0) (vec4-bits 0 0 0 0))))
        (dotimes (c 4) (setf (sw-fs-out w 0 c) (bits-f32 (vec4-ref texel c)))))
      (dotimes (c 4) (setf (sw-fs-out w 0 c) (sw-fs-in w 0 c))))
  1)

(defun begin-picture (r g b)
  "the target and its depth cleared, to R G B and to the far plane; no depth test, blend or texture"
  (let ((gfx *g*))
    (setf (gs pass x) 0 (gs pass y) 0 (gs pass width) 8 (gs pass height) 8 (gs color-target count) 1
          (gs color-target 0 format) +argb+ (gs attachment 0 address) +colour-at+ (gs attachment 0 pitch) 64
          (gs depth-target format) +z24s8+ (gs depth-attachment address) +depth-at+ (gs depth-attachment pitch) 64
          (gs blend 0 write-enable) 1 (gs blend 0 write-mask) 15 (gs blend 0 enable) 0
          (gs depth test) 0 (gs depth write) 0 (gs stencil test) 0 (gs texture 0 enable) 0
          (gs viewport 0 x) 0.0 (gs viewport 0 y) 0.0 (gs viewport 0 width) 8.0 (gs viewport 0 height) 8.0
          (gs viewport 0 min-depth) 0.0 (gs viewport 0 max-depth) 1.0
          (gs scissor 0 x) 0 (gs scissor 0 y) 0 (gs scissor 0 width) 8 (gs scissor 0 height) 8
          (gs primitive topology) (gfx-code topology triangle-list) (gs draw kind) (gfx-code draw-kind direct)
          (gs draw first) 0 (gs draw count) 6 (gs draw instances) 1)
    (gfx-clear gfx 3 0 r g b 1.0 1.0 0 0 0 8 8)
    (present-sw-clear gfx)))

(defun draw-quad (&rest quad)
  (let ((*quad* quad))
    (unless (= (present-sw-draw *g*) 1)
      (incf *bad*)
      (format t "WRONG a draw was skipped~%"))))

(defun blend (src dst)
  (let ((gfx *g*))
    (setf (gs blend 0 enable) 1 (gs blend 0 src-color) src (gs blend 0 dst-color) dst
          (gs blend 0 src-alpha) src (gs blend 0 dst-alpha) dst
          (gs blend 0 color-op) (gfx-code blend-op add) (gs blend 0 alpha-op) (gfx-code blend-op add))))

(defun check-picture (what expected)
  "every pixel against EXPECTED, the colours of the picture's four quarters: top left, top right, low left, low right"
  (let ((wrong 0))
    (dotimes (y 8)
      (dotimes (x 8)
        (unless (= (present-sw-surface-pixel +colour-at+ x y) (nth (+ (* 2 (floor y 4)) (floor x 4)) expected))
          (incf wrong))))
    (incf *bad* wrong)
    (format t "~:[WRONG~;ok   ~] ~A:~{ ~8,'0X~}~%" (= wrong 0) what
            (loop for (x y) in '((0 0) (7 0) (0 7) (7 7)) collect (present-sw-surface-pixel +colour-at+ x y)))))

(defun swdraw-run ()
  (let ((gfx *g*))
    ;; a near quad over the left half, a far one and a middle one over everything after it
    (begin-picture 0.0 0.0 0.0)
    (setf (gs depth test) 1 (gs depth write) 1 (gs depth compare) (gfx-code compare-op less))
    (draw-quad 0 4 0.25 0.0 1.0 0.0 1.0)
    (draw-quad 0 8 0.75 1.0 0.0 0.0 1.0)
    (draw-quad 0 8 0.5 0.0 0.0 1.0 1.0)
    (check-picture "depth test, green near, red far, blue between" '(#xFF00FF00 #xFFFF0000 #xFF00FF00 #xFFFF0000))
    ;; blue + red, then white at 1/5 over it: 255, 51, 255, and an alpha of 1/25 + 4/5
    (begin-picture 0.0 0.0 1.0)
    (blend (gfx-code blend-factor one) (gfx-code blend-factor one))
    (draw-quad 0 8 0.5 1.0 0.0 0.0 1.0)
    (check-picture "blending, red added to blue" '(#xFFFF00FF #xFFFF00FF #xFFFF00FF #xFFFF00FF))
    (blend (gfx-code blend-factor src-alpha) (gfx-code blend-factor one-minus-src-alpha))
    (draw-quad 0 8 0.5 1.0 1.0 1.0 0.2)
    (check-picture "blending, white at a fifth over that" '(#xD6FF33FF #xD6FF33FF #xD6FF33FF #xD6FF33FF))
    ;; 2 x 2 texels, the nearest: red, green, blue, white
    (begin-picture 0.0 0.0 0.0)
    (loop for texel in '(#xFFFF0000 #xFF00FF00 #xFF0000FF #xFFFFFFFF) for k from 0
          do (mem-write 32 (+ +texture-at+ (* 4 k)) texel))
    (setf (gs texture 0 enable) 1 (gs texture 0 kind) (gfx-code texture-kind d2) (gs texture 0 format) +tex-argb+
          (gs texture 0 address) +texture-at+ (gs texture 0 layout) (gfx-code texture-layout linear)
          (gs texture 0 pitch) 8 (gs texture 0 width) 2 (gs texture 0 height) 2
          (gs texture 0 swizzle-r) (gfx-code component-swizzle r) (gs texture 0 swizzle-g) (gfx-code component-swizzle g)
          (gs texture 0 swizzle-b) (gfx-code component-swizzle b) (gs texture 0 swizzle-a) (gfx-code component-swizzle a)
          (gs sampler 0 min-filter) (gfx-code filter nearest) (gs sampler 0 mag-filter) (gfx-code filter nearest)
          (gs sampler 0 mipmap-mode) (gfx-code mipmap-mode none))
    (let ((*textured* t)) (draw-quad 0 8 0.5))
    (check-picture "textured triangles, 2 x 2 texels" '(#xFF0000FF #xFF00FF00 #xFFFF0000 #xFFFFFFFF))
    (let ((shown (present-sw-flip +colour-at+ 8 8)))
      (unless (= shown 1) (incf *bad*))
      (format t "~:[WRONG~;ok   ~] the picture is shown~%" (= shown 1))))
  (when (> *bad* 0) (error "swdraw: ~D wrong" *bad*)))

(present-open 8 8 2)
(swdraw-run)
