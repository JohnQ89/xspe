;;;; rsxquad.lisp - end-to-end RSX host draw test (#3422 step 5): grv VP/FP + rsx-plan-order + isa.rsx vs swraster.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Compiles vertex and fragment shaders from grv graphs via grvrsx-vp-compile / grvrsx-fp-compile,
;;;; emits RSX FIFO commands via src/isa/rsx/hostdraw.lisp (whose method order and cache invalidations
;;;; are derived at compile time from src/isa/rsx/effects.lisp by RSX-PLAN-ORDER), runs the FIFO through
;;;; isa.rsx (RSX-RUN -> VP-RUN / FP-RUN -> swraster), and compares all 64x64 pixels bit-for-bit against
;;;; direct swraster evaluation across three scenes:
;;;;   1. Textured quad (8x8 linear A8R8G8B8 texture, nearest filter)
;;;;   2. Scissored + alpha-blended modulated textured quad (tex * tint, SRC_ALPHA / ONE_MINUS_SRC_ALPHA)
;;;;   3. Depth-tested overlapping quads + texture reload (INVALIDATE_L2) + ROP-flushed NV0039 copy

(defpackage :present-rsx-quad
  (:use :cl :core :isa.rsx :isel :present))

(in-package :present-rsx-quad)

(defconstant +w+ 64)
(defconstant +h+ 64)
(defconstant +io+ #x10000000)
(defconstant +control+ #x0FFFF000)
(defconstant +labels+ #x0FF00000)
(defconstant +vram+ #xC0000000)
(defconstant +surf-off+ #x00000)
(defconstant +depth-off+ #x10000)
(defconstant +fp-off-0+ #x20000)
(defconstant +fp-off-1+ #x21000)
(defconstant +tex-off+ #x30000)
(defconstant +vbuf-io+ #x10000)
(defconstant +copy-io+ #x20000)
(defconstant +fifo-io+ #x01000)

(defvar *checks* 0)
(defun rq-assert (cond msg)
  (unless cond (error "present_rsxquad FAIL: ~A" msg))
  (setq *checks* (+ *checks* 1)))

;;; ---- 1. Verify all compile-time-derived hostdraw plans pass RSX-VERIFY-ORDER ----------------------

(defun verify-hostdraw-plans ()
  (dolist (name '(:init :clear :draw :copy))
    (let ((plan (cdr (assoc name *rsx-hd-plans*))))
      (rq-assert (not (null plan)) (format nil "plan ~S recorded" name))))
  ;; Verify the combined :init -> :clear -> :draw -> :copy sequence with :check-known t
  (let* ((combined (append (cdr (assoc :init *rsx-hd-plans*))
                           (cdr (assoc :clear *rsx-hd-plans*))
                           (cdr (assoc :draw *rsx-hd-plans*))
                           (cdr (assoc :copy *rsx-hd-plans*))))
         (ver (rsx-verify-order combined :check-known t)))
    (rq-assert (eq (car ver) :ok)
               (format nil "combined init->clear->draw->copy passes rsx-verify-order: ~S" (second ver))))
  ;; Verify :draw synthesized INVALIDATE_L2 and INVALIDATE_VERTEX_CACHE_FILE BEFORE SET_BEGIN_END
  (let* ((draw-plan (cdr (assoc :draw *rsx-hd-plans*)))
         (pos-l2 (position-if (lambda (it) (string= (symbol-name (core::cmd-item-head it)) "NV4097_INVALIDATE_L2")) draw-plan))
         (pos-vc (position-if (lambda (it) (string= (symbol-name (core::cmd-item-head it)) "NV4097_INVALIDATE_VERTEX_CACHE_FILE")) draw-plan))
         (pos-be (position-if (lambda (it)
                                (and (string= (symbol-name (core::cmd-item-head it)) "NV4097_SET_BEGIN_END")
                                     (/= (first (core::cmd-item-args it)) 0)))
                              draw-plan)))
    (rq-assert (and pos-l2 pos-be (< pos-l2 pos-be)) "draw plan places INVALIDATE_L2 before SET_BEGIN_END")
    (rq-assert (and pos-vc pos-be (< pos-vc pos-be)) "draw plan places INVALIDATE_VERTEX_CACHE_FILE before SET_BEGIN_END"))
  ;; Verify :copy synthesized an actual ROP-flushing barrier before NV0039_BUFFER_NOTIFY
  (let* ((copy-plan (cdr (assoc :copy *rsx-hd-plans*)))
         (pos-not (position-if (lambda (it) (string= (symbol-name (core::cmd-item-head it)) "NV0039_BUFFER_NOTIFY")) copy-plan))
         (pos-flush (position-if (lambda (it)
                                   (let ((nm (symbol-name (core::cmd-item-head it))))
                                     (or (string= nm "NV4097_WAIT_FOR_IDLE")
                                         (string= nm "NV4097_BACK_END_WRITE_SEMAPHORE_RELEASE"))))
                                 copy-plan)))
    (rq-assert (and pos-flush pos-not (< pos-flush pos-not)) "copy plan places ROP flush before NV0039_BUFFER_NOTIFY")))

(defun verify-emitter-edge-cases ()
  "Verify >32-word VP constants, >256-vertex DRAW_ARRAYS chunking, and tex-en 1->0 disabling."
  (let ((fifo (make-array 4096 :element-type 'u32 :initial-element 0)))
    ;; 1. >32-word VP constants advance NV4097_SET_TRANSFORM_CONSTANT_LOAD to slot 8 for chunk 2
    (rsx-hd-reset)
    (setq *rsx-hd-vp-nconsts* 40)
    (dotimes (i 40) (setf (aref *rsx-hd-vp-consts* i) (+ #x1000 i)))
    (let* ((n (rsx-hd-emit-draw fifo 0))
           (load-hdr (isa.rsx::rsx-header (isa.rsx::rsx-item-address 'NV4097_SET_TRANSFORM_CONSTANT_LOAD) 1 nil))
           (load-slots nil))
      (dotimes (i (- n 1))
        (when (= (aref fifo i) load-hdr)
          (push (aref fifo (+ i 1)) load-slots)))
      (rq-assert (equal (nreverse load-slots) '(0 8))
                 (format nil ">32-word VP constants emit LOAD 0 and LOAD 8 (got ~S)" load-slots)))
    ;; 2. >256-vertex DRAW_ARRAYS emits two chunks: 256 vertices at 0, then 44 vertices at 256
    (rsx-hd-reset)
    (setq *rsx-hd-first* 0 *rsx-hd-count* 300)
    (let* ((n (rsx-hd-emit-draw fifo 0))
           (da-hdr (isa.rsx::rsx-header (isa.rsx::rsx-item-address 'NV4097_DRAW_ARRAYS) 1 nil))
           (da-words nil))
      (dotimes (i (- n 1))
        (when (= (aref fifo i) da-hdr)
          (push (aref fifo (+ i 1)) da-words)))
      (rq-assert (equal (nreverse da-words)
                        (list (rsx-word NV4097_DRAW_ARRAYS :first 0 :count 255)
                              (rsx-word NV4097_DRAW_ARRAYS :first 256 :count 43)))
                 (format nil "300-vertex draw emits 256+44 DRAW_ARRAYS chunks (got ~S)" da-words)))
    ;; 3. *rsx-hd-tex-en* = 0 emits NV4097_SET_TEXTURE_CONTROL0 = 0 to disable prior texture unit
    (rsx-hd-reset)
    (setq *rsx-hd-tex-en* 0 *rsx-hd-count* 3)
    (let* ((n (rsx-hd-emit-draw fifo 0))
           (tc0-hdr (isa.rsx::rsx-header (isa.rsx::rsx-item-address '(NV4097_SET_TEXTURE_CONTROL0 0)) 1 nil))
           (tc0-val nil))
      (dotimes (i (- n 1))
        (when (= (aref fifo i) tc0-hdr)
          (setq tc0-val (aref fifo (+ i 1)))))
      (rq-assert (eql tc0-val 0)
                 (format nil "tex-en=0 emits SET_TEXTURE_CONTROL0 = 0 (got ~S)" tc0-val)))))

;;; ---- 2. Build grv VP + FP shaders and compile via grvrsx ------------------------------------------

(defun compile-vp-pos-uv ()
  "grv vertex program: o[0] = input[0..3] (clip pos), o[7] (TEX0) = input[32..35] (attr 8 UV)."
  (grv-reset)
  (let ((s (grv "state0" :imm 0)))
    (dotimes (k 4) (setq s (grv "output" s (grv "input" :imm k) :imm k)))
    (dotimes (k 4) (setq s (grv "output" s (grv "input" :imm (+ 32 k)) :imm (+ (* 4 7) k))))
    (grv-root s))
  ;; output mask bit 0 (HPOS) | bit 7 (TEX0) = #x81
  (let ((n (isel::grvrsx-vp-compile 0 #x81)))
    (rq-assert (and (> n 0) (= isel::*grx-nlits* 0)) "VP pos+uv compiles cleanly with zero extra literals")
    (values (loop for i below (* 4 n) collect (aref isel::*grx-code* i)) n)))

(defun compile-fp-tex0 (mod-r mod-g mod-b mod-a)
  "grv fragment program: sample unit 0 at TEX0 (input 16..19), optionally multiply by (MOD-R..A)."
  (grv-reset)
  (let ((s (grv "state0" :imm 0)))
    (dotimes (k 4) (grv-stage k (grv "input" :imm (+ 16 k))))
    (let* ((smp (grv-sample 0 (gfx-code shade-dim dim-2d) (gfx-code shade-lod implicit) 0 4))
           (mods (list mod-r mod-g mod-b mod-a)))
      (dotimes (k 4)
        (let* ((tx (grv-out smp k +grv-u32+))
               (m (nth k mods))
               (val (if (= m 1.0) tx (grv "fmul" tx (grv "const" :imm (f32-bits m))))))
          (setq s (grv "output" s val :imm k)))))
    (grv-root s))
  (let ((n (isel::grvrsx-fp-compile 1)))
    (rq-assert (> n 0) "FP tex0 compiles cleanly")
    (values (loop for i below (* 4 n) collect (isel::grvrsx-fp-memory-word i))
            n
            (rsx-word NV4097_SET_SHADER_CONTROL :registers (max 2 isel::*grx-registers*) :bit-10 1 :whole 1))))

;;; ---- 3. Memory & RSX fixture helpers --------------------------------------------------------------

(defun setup-rsx ()
  (setf (present:pr-open present:*present*) 1)
  (let ((r (make-rsx)))
    (rsx-reset r)
    (setf (rsx-io-base r) +io+ (rsx-io-size r) #x100000 (rsx-local-base r) +vram+
          (rsx-control r) +control+ (rsx-label-base r) +labels+)
    (rsx-map-io r +io+ 0 #x100000)
    (mem-write 32 +control+ +fifo-io+)
    (mem-write 32 (+ +control+ 4) +fifo-io+)
    r))

(defun write-words-vram (off words)
  (loop for w in words for i from 0 do (mem-write 32 (+ +vram+ off (* 4 i)) w)))

(defun write-texture-8x8 (variant)
  "Write an 8x8 linear A8R8G8B8 texture into VRAM at +TEX-OFF+ (big-endian bytes: A R G B)."
  (dotimes (ty 8)
    (dotimes (tx 8)
      (let* ((r (if (= variant 0) (* tx 32) (* (- 7 tx) 32)))
             (g (if (= variant 0) (* ty 32) (* (- 7 ty) 32)))
             (b (if (= (logand (+ tx ty) 1) 0) #xE0 #x40))
             (a (if (= variant 0) #xFF #x80))
             (argb (logior (ash a 24) (ash r 16) (ash g 8) b)))
        (mem-write 32 (+ +vram+ +tex-off+ (* (+ (* ty 8) tx) 4)) argb)))))

(defun write-quad-verts (io-off x0 y0 x1 y1 z)
  "Write 6 vertices (2 triangles, 32 bytes/vert: float4 pos + float4 uv) into IO memory at IO-OFF."
  (let ((coords (list (list x0 y0 0.0 0.0) (list x1 y0 1.0 0.0) (list x1 y1 1.0 1.0)
                      (list x0 y0 0.0 0.0) (list x1 y1 1.0 1.0) (list x0 y1 0.0 1.0))))
    (loop for (x y u v) in coords for vi from 0 do
      (let ((base (+ +io+ io-off (* vi 32))))
        (mem-write 32 (+ base 0)  (f32-bits x))
        (mem-write 32 (+ base 4)  (f32-bits y))
        (mem-write 32 (+ base 8)  (f32-bits z))
        (mem-write 32 (+ base 12) (f32-bits 1.0))
        (mem-write 32 (+ base 16) (f32-bits u))
        (mem-write 32 (+ base 20) (f32-bits v))
        (mem-write 32 (+ base 24) (f32-bits 0.0))
        (mem-write 32 (+ base 28) (f32-bits 1.0))))))

(defun submit-fifo (r buf nwords)
  "Write NWORDS of FIFO commands at current PUT and run RSX-RUN to completion."
  (let ((put (mem-read 32 +control+)))
    (dotimes (i nwords)
      (mem-write 32 (+ +io+ put (* 4 i)) (aref buf i)))
    (mem-write 32 +control+ (+ put (* 4 nwords)))
    (rsx-run r 10000)
    (rq-assert (= (rsx-status r) +rsx-idle+) (format nil "RSX-RUN finished idle (status=~D)" (rsx-status r)))))

(defun snap-fb ()
  (let ((pix (make-array (* +w+ +h+) :element-type 'u32 :initial-element 0)))
    (dotimes (y +h+)
      (dotimes (x +w+)
        (setf (aref pix (+ (* y +w+) x)) (present-sw-surface-pixel (+ +vram+ +surf-off+) x y))))
    pix))

;;; ---- 4. Direct analytical/swraster pixel reference (independent of isa.rsx & hostdraw) ------------

(defun unorm8 (f)
  (let ((c (min 1.0 (max 0.0 f))))
    (round (* c 255.0))))

(defun pack-abgr (r g b a)
  (logior (ash a 24) (ash b 16) (ash g 8) r))

(defun sample-ref-texel (variant px py x0 y0 x1 y1)
  "Reference nearest-neighbour texel from 8x8 linear texture for pixel centre (px+0.5, py+0.5)."
  (let* ((ndc-x (- (/ (+ (float px 1.0) 0.5) 32.0) 1.0))
         (ndc-y (- (/ (+ (float py 1.0) 0.5) 32.0) 1.0))
         (u (min 1.0 (max 0.0 (/ (- ndc-x x0) (- x1 x0)))))
         (v (min 1.0 (max 0.0 (/ (- ndc-y y0) (- y1 y0)))))
         (tx (min 7 (max 0 (floor (* u 8.0)))))
         (ty (min 7 (max 0 (floor (* v 8.0)))))
         (r (if (= variant 0) (* tx 32) (* (- 7 tx) 32)))
         (g (if (= variant 0) (* ty 32) (* (- 7 ty) 32)))
         (b (if (= (logand (+ tx ty) 1) 0) #xE0 #x40))
         (a (if (= variant 0) #xFF #x80)))
    (values (/ (float r 1.0) 255.0) (/ (float g 1.0) 255.0)
            (/ (float b 1.0) 255.0) (/ (float a 1.0) 255.0))))

(defun ref-inside-quad-p (px py x0 y0 x1 y1)
  (let ((cx (+ (float px 1.0) 0.5))
        (cy (+ (float py 1.0) 0.5))
        (lx (* (+ x0 1.0) 32.0)) (rx (* (+ x1 1.0) 32.0))
        (ty (* (+ y0 1.0) 32.0)) (by (* (+ y1 1.0) 32.0)))
    (and (>= cx lx) (< cx rx) (>= cy ty) (< cy by))))

(defun compare-fb (label actual expected)
  (let ((diff 0))
    (dotimes (i (* +w+ +h+))
      (unless (= (aref actual i) (aref expected i))
        (incf diff)))
    (rq-assert (= diff 0) (format nil "~A: ~D/~D pixels differed" label diff (* +w+ +h+)))
    (format t "~A: ~D/~D pixels exact (corner ~8,'0X, mid ~8,'0X)~%"
            label (* +w+ +h+) (* +w+ +h+)
            (aref actual 0) (aref actual (+ (* 32 +w+) 32)))))

;;; ---- 5. Run all 3 scenes end-to-end ---------------------------------------------------------------

(defun load-vp-into-hd (vp-words)
  (setq *rsx-hd-vp-nwords* (length vp-words))
  (loop for w in vp-words for i from 0 do (setf (aref *rsx-hd-vp-words* i) w)))

(defun run-all-scenes ()
  (multiple-value-bind (vp-words vp-n) (compile-vp-pos-uv)
    (multiple-value-bind (fp0-words fp0-n fp0-ctrl) (compile-fp-tex0 1.0 1.0 1.0 1.0)
      (multiple-value-bind (fp1-words fp1-n fp1-ctrl) (compile-fp-tex0 0.75 0.5 1.0 0.5)
        (format t "compiled grv shaders: VP ~D insns, FP plain ~D slots, FP mod ~D slots~%" vp-n fp0-n fp1-n)
        (let ((r (setup-rsx))
              (fifo (make-array 4096 :element-type 'u32 :initial-element 0)))
          (write-words-vram +fp-off-0+ fp0-words)
          (write-words-vram +fp-off-1+ fp1-words)
          (write-texture-8x8 0)
          ;; Vertex buffers in IO memory:
          ;;   +vbuf-io+ + 0x000: full quad [-0.75, 0.75] x [-0.75, 0.75] at z = 0.4
          ;;   +vbuf-io+ + 0x100: near overlapping quad [-0.25, 0.50] x [-0.25, 0.50] at z = -0.4
          (write-quad-verts (+ +vbuf-io+ #x000) -0.75 -0.75 0.75 0.75 0.4)
          (write-quad-verts (+ +vbuf-io+ #x100) -0.25 -0.25 0.50 0.50 -0.4)

          ;; Init 3D context once
          (rsx-hd-reset)
          (let ((n (rsx-hd-emit-init fifo 0 #xFEED0000 #xFEED0001)))
            (submit-fifo r fifo n))

          ;; === Scene 1: Textured quad (nearest 8x8 linear texture) ===
          (setq *rsx-hd-clear-color* #xFF204060 *rsx-hd-clear-zstencil* #xFFFFFF00 *rsx-hd-clear-mask* #xF3
                *rsx-hd-tex-en* 1 *rsx-hd-tex-off* +tex-off+ *rsx-hd-tex-loc* 1
                *rsx-hd-tex-fmt* #xA5 *rsx-hd-tex-w* 8 *rsx-hd-tex-h* 8 *rsx-hd-tex-pitch* 32
                *rsx-hd-tex-min* 1 *rsx-hd-tex-mag* 1 *rsx-hd-tex-dirty* 1
                *rsx-hd-vp-in-mask* (logior (ash 1 0) (ash 1 8))
                *rsx-hd-vp-out-mask* #x4020
                *rsx-hd-fp-off* +fp-off-0+ *rsx-hd-fp-loc* 1 *rsx-hd-fp-control* fp0-ctrl
                *rsx-hd-va-dirty* 1 *rsx-hd-first* 0 *rsx-hd-count* 6)
          (load-vp-into-hd vp-words)
          (rsx-hd-set-va 0 (logior #x80000000 (+ +vbuf-io+ #x000)) 2 4 32)
          (rsx-hd-set-va 8 (logior #x80000000 (+ +vbuf-io+ #x010)) 2 4 32)
          (let ((pos (rsx-hd-emit-clear fifo 0)))
            (setq pos (rsx-hd-emit-draw fifo pos))
            (submit-fifo r fifo pos))
          (let ((fb1 (snap-fb))
                (ref1 (make-array (* +w+ +h+) :element-type 'u32 :initial-element #xFF604020)))
            (dotimes (y +h+)
              (dotimes (x +w+)
                (when (ref-inside-quad-p x y -0.75 -0.75 0.75 0.75)
                  (multiple-value-bind (tr tg tb ta) (sample-ref-texel 0 x y -0.75 -0.75 0.75 0.75)
                    (setf (aref ref1 (+ (* y +w+) x))
                          (pack-abgr (unorm8 tr) (unorm8 tg) (unorm8 tb) (unorm8 ta)))))))
            (compare-fb "scene 1 (textured quad)" fb1 ref1)

            ;; === Scene 2: Scissored + alpha-blended modulated textured quad over Scene 1 ===
            (rsx-hd-set-scissor 16 16 32 32)
            (setq *rsx-hd-blend-en* 1
                  *rsx-hd-blend-sf* (logior (gfx->rsx blend-factor (gfx-code blend-factor src-alpha))
                                            (ash (gfx->rsx blend-factor (gfx-code blend-factor src-alpha)) 16))
                  *rsx-hd-blend-df* (logior (gfx->rsx blend-factor (gfx-code blend-factor one-minus-src-alpha))
                                            (ash (gfx->rsx blend-factor (gfx-code blend-factor one-minus-src-alpha)) 16))
                  *rsx-hd-fp-off* +fp-off-1+ *rsx-hd-fp-control* fp1-ctrl
                  *rsx-hd-vp-nwords* 0) ; reuse already-uploaded VP
            (let ((pos (rsx-hd-emit-draw fifo 0)))
              (submit-fifo r fifo pos))
            (let ((fb2 (snap-fb))
                  (ref2 (make-array (* +w+ +h+) :element-type 'u32 :initial-element 0)))
              (dotimes (i (* +w+ +h+)) (setf (aref ref2 i) (aref ref1 i)))
              (dotimes (y +h+)
                (dotimes (x +w+)
                  (when (and (>= x 16) (< x 48) (>= y 16) (< y 48)
                             (ref-inside-quad-p x y -0.75 -0.75 0.75 0.75))
                    (multiple-value-bind (tr tg tb ta) (sample-ref-texel 0 x y -0.75 -0.75 0.75 0.75)
                      (let* ((sr (* tr 0.75)) (sg (* tg 0.5)) (sb tb) (sa (* ta 0.5))
                             (dst (aref ref1 (+ (* y +w+) x)))
                             (dr (/ (float (ldb (byte 8 0) dst) 1.0) 255.0))
                             (dg (/ (float (ldb (byte 8 8) dst) 1.0) 255.0))
                             (db (/ (float (ldb (byte 8 16) dst) 1.0) 255.0))
                             (da (/ (float (ldb (byte 8 24) dst) 1.0) 255.0))
                             (inv (- 1.0 sa)))
                        (setf (aref ref2 (+ (* y +w+) x))
                              (pack-abgr (unorm8 (+ (* sr sa) (* dr inv)))
                                         (unorm8 (+ (* sg sa) (* dg inv)))
                                         (unorm8 (+ (* sb sa) (* db inv)))
                                         (unorm8 (+ (* sa sa) (* da inv))))))))))
              (compare-fb "scene 2 (scissored alpha-blended modulated quad)" fb2 ref2)))

          ;; === Scene 3: Depth-tested overlapping quads + texture reload (INVALIDATE_L2) + NV0039 copy ===
          (rsx-hd-set-scissor 0 0 +w+ +h+)
          (setq *rsx-hd-blend-en* 0 *rsx-hd-depth-en* 1 *rsx-hd-depth-write* 1
                *rsx-hd-depth-func* (gfx->rsx compare-op (gfx-code compare-op less))
                *rsx-hd-fp-off* +fp-off-0+ *rsx-hd-fp-control* fp0-ctrl)
          ;; Clear + draw near quad first (z = -0.4, variant 0 texture)
          (rsx-hd-set-va 0 (logior #x80000000 (+ +vbuf-io+ #x100)) 2 4 32)
          (rsx-hd-set-va 8 (logior #x80000000 (+ +vbuf-io+ #x110)) 2 4 32)
          (setq *rsx-hd-va-dirty* 1)
          (let ((pos (rsx-hd-emit-clear fifo 0)))
            (setq pos (rsx-hd-emit-draw fifo pos))
            (submit-fifo r fifo pos))
          ;; Update texture in VRAM to variant 1 and draw far quad (z = 0.4) with tex-dirty=1 (INVALIDATE_L2)
          (write-texture-8x8 1)
          (rsx-hd-set-va 0 (logior #x80000000 (+ +vbuf-io+ #x000)) 2 4 32)
          (rsx-hd-set-va 8 (logior #x80000000 (+ +vbuf-io+ #x010)) 2 4 32)
          (setq *rsx-hd-tex-dirty* 1 *rsx-hd-va-dirty* 1)
          (let ((pos (rsx-hd-emit-draw fifo 0)))
            (submit-fifo r fifo pos))
          (let ((fb3 (snap-fb))
                (ref3 (make-array (* +w+ +h+) :element-type 'u32 :initial-element #xFF604020)))
            (dotimes (y +h+)
              (dotimes (x +w+)
                (cond
                  ((ref-inside-quad-p x y -0.25 -0.25 0.50 0.50)
                   ;; Near quad (variant 0) wins depth LESS test
                   (multiple-value-bind (tr tg tb ta) (sample-ref-texel 0 x y -0.25 -0.25 0.50 0.50)
                     (setf (aref ref3 (+ (* y +w+) x))
                           (pack-abgr (unorm8 tr) (unorm8 tg) (unorm8 tb) (unorm8 ta)))))
                  ((ref-inside-quad-p x y -0.75 -0.75 0.75 0.75)
                   ;; Far quad (variant 1) visible outside near quad
                   (multiple-value-bind (tr tg tb ta) (sample-ref-texel 1 x y -0.75 -0.75 0.75 0.75)
                     (setf (aref ref3 (+ (* y +w+) x))
                           (pack-abgr (unorm8 tr) (unorm8 tg) (unorm8 tb) (unorm8 ta))))))))
            (compare-fb "scene 3 (depth-tested quads + texture reload)" fb3 ref3))

          ;; Write back swraster surface to VRAM and emit ROP-flushed NV0039 copy to IO memory
          (present-sw-write-back (+ +vram+ +surf-off+))
          (let ((pos (rsx-hd-emit-copy fifo 0 #xFEED0000 #xFEED0001 +surf-off+ +copy-io+ (* 4 +w+) (* 4 +w+) (* 4 +w+) +h+)))
            (submit-fifo r fifo pos))
          (let ((copy-diff 0))
            (dotimes (i (* +w+ +h+))
              (unless (= (mem-read 32 (+ +vram+ +surf-off+ (* 4 i)))
                         (mem-read 32 (+ +io+ +copy-io+ (* 4 i))))
                (incf copy-diff)))
            (rq-assert (= copy-diff 0) (format nil "NV0039 copy matched VRAM (~D diffs)" copy-diff)))
          (verify-hostdraw-plans)
          (verify-emitter-edge-cases)
          (format t "present_rsxquad: ~D checks passed, ~D draws, ~D clears, ~D transfers~%"
                  *checks* (rsx-draws r) (rsx-clears r) (rsx-transfers r)))))))

(run-all-scenes)
