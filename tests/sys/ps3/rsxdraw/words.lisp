;;;; words.lisp - the RSX commands and programs of draw.s, assembled by name: prints them as .long lines.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A 640x480 A8R8G8B8 surface with Z24S8 in local memory: a clear; two overlapping triangles with a colour a vertex,
;;;; the second nearer in part, under a LESS depth test; one translucent triangle blended over both; a flip.
;;;; Vertices are immediate (SET_VERTEX_DATA4F_M), attribute 3 the colour and attribute 0 the position, in clip
;;;; space. The vertex program moves both to its outputs; the fragment program, in main memory at IO offset 80000h,
;;;; moves the colour to R0.

(in-package :isa.rsx)

(defconstant +w+ 640)
(defconstant +h+ 480)
(defconstant +fp-io+ #x80000)

(defun vertex (x y z r g b a)
  `(((NV4097_SET_VERTEX_DATA4F_M 12) ,r ,g ,b ,a)
    ((NV4097_SET_VERTEX_DATA4F_M 0) ,x ,y ,z 1.0)))

(defun triangle (&rest vertices)
  `((NV4097_SET_BEGIN_END 5) ,@(loop for v in vertices append (apply #'vertex v)) (NV4097_SET_BEGIN_END 0)))

(defparameter *vp*
  (list (vp-assemble :vec 'vmov :vres t :dst 0 :src0 (vp-src-bits :input 0) :isrc 0)          ; o[HPOS] = v[0]
        (vp-assemble :vec 'vmov :vres t :dst 1 :src0 (vp-src-bits :input 0) :isrc 3 :end t))) ; o[COL0] = v[3]

(defparameter *fp* (list (fp-assemble 'mov :dst 0 :src0 (fp-src-bits :input 0) :attr 1 :end t)))  ; R0 = f[COL0]

(defparameter *commands*
  (rsx-assemble
   0
   `((NV4097_SET_CONTEXT_DMA_COLOR_A #xFEED0000)
     (NV4097_SET_CONTEXT_DMA_ZETA #xFEED0000)
     (NV4097_SET_SURFACE_CLIP_HORIZONTAL ,(ash +w+ 16) ,(ash +h+ 16) #x148 ,(* 4 +w+) 0 ,(* 4 +w+ +h+))
     (NV4097_SET_SURFACE_PITCH_Z ,(* 4 +w+))
     (NV4097_SET_SURFACE_COLOR_TARGET 1)
     (NV4097_SET_VIEWPORT_HORIZONTAL ,(ash +w+ 16) ,(ash +h+ 16))
     (NV4097_SET_VIEWPORT_OFFSET 320.0 240.0 0.5 0.0 320.0 -240.0 0.5 0.0)
     (NV4097_SET_SCISSOR_HORIZONTAL ,(ash +w+ 16) ,(ash +h+ 16))
     (NV4097_SET_COLOR_MASK #x01010101)
     (NV4097_SET_COLOR_CLEAR_VALUE #xFF102030)
     (NV4097_SET_ZSTENCIL_CLEAR_VALUE #xFFFFFF00)
     (NV4097_CLEAR_SURFACE #xF3)
     (NV4097_SET_DEPTH_FUNC #x201)
     (NV4097_SET_DEPTH_MASK 1)
     (NV4097_SET_DEPTH_TEST_ENABLE 1)
     (NV4097_SET_TRANSFORM_PROGRAM_LOAD 0)
     (NV4097_SET_TRANSFORM_PROGRAM ,@(loop for i in *vp* append (vp-encode-words i)))
     (NV4097_SET_TRANSFORM_PROGRAM_START 0)
     (NV4097_SET_VERTEX_ATTRIB_INPUT_MASK #x9)
     (NV4097_SET_VERTEX_ATTRIB_OUTPUT_MASK #x1)
     (NV4097_SET_SHADER_PROGRAM ,(logior +fp-io+ 2))
     (NV4097_SET_SHADER_CONTROL #x02000440)
     ,@(triangle '(-0.8 -0.7 0.5 1.0 0.0 0.0 1.0) '(0.8 -0.7 0.5 0.0 1.0 0.0 1.0) '(0.0 0.8 0.5 0.0 0.0 1.0 1.0))
     ,@(triangle '(-0.9 0.5 0.2 1.0 1.0 0.0 1.0) '(0.9 0.5 0.8 0.0 1.0 1.0 1.0) '(0.0 -0.9 0.8 1.0 0.0 1.0 1.0))
     (NV4097_SET_DEPTH_TEST_ENABLE 0)
     (NV4097_SET_BLEND_ENABLE 1 #x03020302 #x03030303)
     (NV4097_SET_BLEND_EQUATION #x80068006)
     ,@(triangle '(-0.5 0.9 0.0 1.0 1.0 1.0 0.5) '(0.5 0.9 0.0 1.0 1.0 1.0 0.5) '(0.0 -0.2 0.0 1.0 1.0 1.0 0.5))
     (GCM_FLIP_COMMAND 0))))

(defun say-longs (label words)
  (format t "~A:~%" label)
  (dolist (w words) (format t "        .long 0x~8,'0X~%" w))
  (format t "~A_end:~%" label))

(say-longs "commands" *commands*)
(say-longs "program" (fp-memory-words *fp*))
