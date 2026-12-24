;;;; hostdraw.lisp - declarative RSX host FIFO command builder, ordered at compile time by RSX-PLAN-ORDER (#3422).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Emits NV40/RSX FIFO command words into a caller-supplied u32 buffer for initializing the 3D class,
;;;; clearing colour/depth targets, drawing shaded/textured geometry, and copying surfaces back to main
;;;; memory. Every method emission order and cache invalidation/flush placement is derived at compile
;;;; time by RSX-PLAN-ORDER / RSX-PLAN-STAGES (src/isa/rsx/effects.lisp, powered by src/core/cmdplan.lisp)
;;;; from the declared RSX method effects and NV47 cache costs; no method order is written by hand.
;;;;
;;;; Every runtime emitter runs in the static subset (fixed-width integers and typed arrays, zero heap
;;;; allocation), so both host tests (isa.rsx + swraster) and the freestanding LV2 presenter (XSPE_GPU=rsx)
;;;; share the exact same command builder.

(in-package :isa.rsx)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(+rsx-hd-max-va+ +rsx-hd-max-vp-words+ +rsx-hd-max-vp-consts+
            *rsx-hd-surf-off* *rsx-hd-surf-pitch* *rsx-hd-surf-w* *rsx-hd-surf-h* *rsx-hd-surf-fmt*
            *rsx-hd-depth-off* *rsx-hd-depth-pitch* *rsx-hd-depth-fmt*
            *rsx-hd-vp-x* *rsx-hd-vp-y* *rsx-hd-vp-w* *rsx-hd-vp-h*
            *rsx-hd-vp-ox* *rsx-hd-vp-oy* *rsx-hd-vp-oz* *rsx-hd-vp-sx* *rsx-hd-vp-sy* *rsx-hd-vp-sz*
            *rsx-hd-sc-x* *rsx-hd-sc-y* *rsx-hd-sc-w* *rsx-hd-sc-h*
            *rsx-hd-color-mask* *rsx-hd-depth-en* *rsx-hd-depth-write* *rsx-hd-depth-func*
            *rsx-hd-blend-en* *rsx-hd-blend-sf* *rsx-hd-blend-df* *rsx-hd-blend-eq*
            *rsx-hd-shade-mode* *rsx-hd-cull-en* *rsx-hd-front-face*
            *rsx-hd-clear-color* *rsx-hd-clear-zstencil* *rsx-hd-clear-mask*
            *rsx-hd-tex-en* *rsx-hd-tex-off* *rsx-hd-tex-loc* *rsx-hd-tex-fmt*
            *rsx-hd-tex-w* *rsx-hd-tex-h* *rsx-hd-tex-pitch* *rsx-hd-tex-min* *rsx-hd-tex-mag*
            *rsx-hd-tex-wrap-s* *rsx-hd-tex-wrap-t* *rsx-hd-tex-levels* *rsx-hd-tex-border*
            *rsx-hd-tex-dirty* *rsx-hd-tex-remap*
            *rsx-hd-vp-words* *rsx-hd-vp-nwords* *rsx-hd-vp-start* *rsx-hd-vp-in-mask* *rsx-hd-vp-out-mask*
            *rsx-hd-vp-consts* *rsx-hd-vp-nconsts*
            *rsx-hd-fp-off* *rsx-hd-fp-loc* *rsx-hd-fp-control*
            *rsx-hd-va-en* *rsx-hd-va-off* *rsx-hd-va-fmt* *rsx-hd-va-dirty*
            *rsx-hd-topology* *rsx-hd-first* *rsx-hd-count*
            *rsx-hd-plans*
            rsx-hd-reset rsx-hd-set-viewport rsx-hd-set-scissor rsx-hd-set-va
            rsx-hd-emit-init rsx-hd-emit-clear rsx-hd-emit-draw rsx-hd-emit-copy)
          :isa.rsx))

(defconstant +rsx-hd-max-va+ 16)
(defconstant +rsx-hd-max-vp-words+ 2048)
(defconstant +rsx-hd-max-vp-consts+ 256)

;;; ---- Compile-time FIFO header & planned-emission macros -------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *rsx-hd-plans* nil "alist of (name . planned-items) derived at compile time by RSX-PLAN-ORDER")

  (defun rsx-hd-eval-spec (spec)
    "Evaluate compile-time argument forms inside a planned RSX method SPEC."
    (cons (first spec) (mapcar #'eval (rest spec))))

  (defun rsx-hd-spec-key (item)
    "Normalized matching key for a planned RSX item: (head-name index begin-nonzero-p)."
    (let* ((raw (if (core::cmd-tagged-p item) (core::cmd-tagged-item item) item))
           (head (first raw))
           (sym (if (consp head) (first head) head))
           (idx (if (consp head) (second head) 0))
           (args (rest raw))
           (bnz (if (string= (symbol-name sym) "NV4097_SET_BEGIN_END")
                    (if (and (integerp (first args)) (/= (first args) 0)) 1 0)
                    0)))
      (list (symbol-name sym) idx bnz)))

  (defun rsx-hd-emit-literal-item (buf pos item)
    "Generate static-subset code to emit a solver-synthesized barrier or literal item into BUF at POS."
    (let* ((raw (if (core::cmd-tagged-p item) (core::cmd-tagged-item item) item))
           (head (first raw))
           (args (rest raw))
           (off (rsx-item-address head))
           (cnt (length args)))
      `(progn
         (setf (aref ,buf ,pos) ,(rsx-header off cnt nil))
         (incf ,pos)
         ,@(loop for a in args
                 collect `(progn (setf (aref ,buf ,pos) ,(if (floatp a) (f32-bits a) (logand a #xFFFFFFFF)))
                                 (incf ,pos)))))))

(defmacro rsx-hd-dma (space)
  "Compile-time canonical DMA context handle for RSX memory SPACE."
  (rsx-dma-for-space space))

(defmacro rsx-hd-offset (method &optional (idx 0))
  "Compile-time byte offset of RSX method METHOD (element IDX) from DEFMETHOD-RSX."
  (rsx-item-address (if (= idx 0) method (list method idx))))

(defmacro rsx-hd-m1 (buf pos method val &optional (idx 0))
  "Emit a 1-argument RSX method packet into BUF at POS (resolved from DEFMETHOD-RSX at compile time)."
  (let ((off (rsx-item-address (if (= idx 0) method (list method idx)))))
    `(progn
       (setf (aref ,buf ,pos) ,(rsx-header off 1 nil)
             (aref ,buf (+ ,pos 1)) (wrap 32 ,val))
       (incf ,pos 2))))

(defmacro rsx-hd-mn (buf pos method idx &rest vals)
  "Emit an incrementing N-argument RSX method packet into BUF at POS."
  (let ((off (rsx-item-address (if (= idx 0) method (list method idx))))
        (n (length vals)))
    `(progn
       (setf (aref ,buf ,pos) ,(rsx-header off n nil))
       (incf ,pos)
       ,@(loop for v in vals
               collect `(progn (setf (aref ,buf ,pos) (wrap 32 ,v)) (incf ,pos))))))

(defmacro rsx-hd-planned (plan-name buf pos (&key pre-stages context complete-context (insert-barriers t)
                                                 barrier-guards)
                          &body entries)
  "Derive the legal RSX method emission order at compile time via RSX-PLAN-ORDER.
   Optional PRE-STAGES establish the entry context (e.g. external memory writes or a prior draw)
   without emitting the pre-stages themselves. Each entry is (SPEC . RUNTIME-FORMS), where SPEC is an
   RSX method item form whose argument expressions are evaluated at compile time. Any barrier
   synthesized by the solver is emitted automatically at its exact solver-derived position
   (optionally wrapped in a runtime guard from BARRIER-GUARDS)."
  (let* ((specs (mapcar (lambda (e) (rsx-hd-eval-spec (first e))) entries))
         (eval-pre (mapcar (lambda (st)
                             (if (and (consp st) (eq (car st) :external-write))
                                 st
                                 (mapcar #'rsx-hd-eval-spec st)))
                           pre-stages))
         (ctx0 (if context (eval context) (make-cmd-context)))
         (ctx (if eval-pre
                  (multiple-value-bind (_o pre-ctx _r)
                      (rsx-plan-stages eval-pre :context ctx0 :complete-context nil :insert-barriers nil)
                    (declare (ignore _o _r))
                    pre-ctx)
                  ctx0)))
    (multiple-value-bind (ordered final-ctx rep)
        (rsx-plan-order specs :context ctx :complete-context complete-context :insert-barriers insert-barriers)
      (declare (ignore final-ctx rep))
      (setq *rsx-hd-plans* (cons (cons plan-name ordered) (remove plan-name *rsx-hd-plans* :key #'car)))
      (let ((table (make-hash-table :test #'equal))
            (forms nil))
        (loop for e in entries
              for sp in specs do
          (let ((k (rsx-hd-spec-key sp)))
            (when (gethash k table)
              (error "hostdraw ~S: duplicate spec key ~S" plan-name k))
            (setf (gethash k table) (rest e))))
        (dolist (it ordered)
          (let* ((key (rsx-hd-spec-key it))
                 (body (gethash key table)))
            (if body
                (progn
                  (remhash key table)
                  (dolist (f body) (push f forms)))
                ;; Synthesized barrier or initial-state method from the solver
                (let* ((mname (first key))
                       (guard (cdr (assoc mname barrier-guards :test #'string=)))
                       (emit (rsx-hd-emit-literal-item buf pos it)))
                  (push (if guard `(when ,guard ,emit) emit) forms)))))
        (when (> (hash-table-count table) 0)
          (let ((left nil))
            (maphash (lambda (k v) (declare (ignore v)) (push k left)) table)
            (error "hostdraw ~S: unconsumed spec keys ~S" plan-name left)))
        `(progn ,@(nreverse forms))))))

;;; ---- Flat runtime state block (zero heap allocation, C99-lowerable) -------------------------------

(declaim (type u32 *rsx-hd-surf-off* *rsx-hd-surf-pitch* *rsx-hd-surf-w* *rsx-hd-surf-h* *rsx-hd-surf-fmt*
               *rsx-hd-depth-off* *rsx-hd-depth-pitch* *rsx-hd-depth-fmt*
               *rsx-hd-vp-x* *rsx-hd-vp-y* *rsx-hd-vp-w* *rsx-hd-vp-h*
               *rsx-hd-vp-ox* *rsx-hd-vp-oy* *rsx-hd-vp-oz* *rsx-hd-vp-sx* *rsx-hd-vp-sy* *rsx-hd-vp-sz*
               *rsx-hd-sc-x* *rsx-hd-sc-y* *rsx-hd-sc-w* *rsx-hd-sc-h*
               *rsx-hd-color-mask* *rsx-hd-depth-en* *rsx-hd-depth-write* *rsx-hd-depth-func*
               *rsx-hd-blend-en* *rsx-hd-blend-sf* *rsx-hd-blend-df* *rsx-hd-blend-eq*
               *rsx-hd-shade-mode* *rsx-hd-cull-en* *rsx-hd-front-face*
               *rsx-hd-clear-color* *rsx-hd-clear-zstencil* *rsx-hd-clear-mask*
               *rsx-hd-tex-en* *rsx-hd-tex-off* *rsx-hd-tex-loc* *rsx-hd-tex-fmt*
               *rsx-hd-tex-w* *rsx-hd-tex-h* *rsx-hd-tex-pitch* *rsx-hd-tex-min* *rsx-hd-tex-mag*
               *rsx-hd-tex-wrap-s* *rsx-hd-tex-wrap-t* *rsx-hd-tex-levels* *rsx-hd-tex-border*
               *rsx-hd-tex-dirty* *rsx-hd-tex-remap*
               *rsx-hd-vp-nwords* *rsx-hd-vp-start* *rsx-hd-vp-in-mask* *rsx-hd-vp-out-mask*
               *rsx-hd-vp-nconsts* *rsx-hd-fp-off* *rsx-hd-fp-loc* *rsx-hd-fp-control*
               *rsx-hd-va-dirty* *rsx-hd-topology* *rsx-hd-first* *rsx-hd-count*)
         (type (simple-array u32 (2048)) *rsx-hd-vp-words*)
         (type (simple-array u32 (256)) *rsx-hd-vp-consts*)
         (type (simple-array u8 (16)) *rsx-hd-va-en*)
         (type (simple-array u32 (16)) *rsx-hd-va-off* *rsx-hd-va-fmt*))

(defparameter *rsx-hd-surf-off* 0)
(defparameter *rsx-hd-surf-pitch* 256)
(defparameter *rsx-hd-surf-w* 64)
(defparameter *rsx-hd-surf-h* 64)
(defparameter *rsx-hd-surf-fmt* 8 "CELL_GCM_SURFACE_A8R8G8B8")
(defparameter *rsx-hd-depth-off* #x10000)
(defparameter *rsx-hd-depth-pitch* 256)
(defparameter *rsx-hd-depth-fmt* 2 "CELL_GCM_SURFACE_Z24S8")

(defparameter *rsx-hd-vp-x* 0)
(defparameter *rsx-hd-vp-y* 0)
(defparameter *rsx-hd-vp-w* 64)
(defparameter *rsx-hd-vp-h* 64)
(defparameter *rsx-hd-vp-ox* (f32-bits 32.0))
(defparameter *rsx-hd-vp-oy* (f32-bits 32.0))
(defparameter *rsx-hd-vp-oz* (f32-bits 0.5))
(defparameter *rsx-hd-vp-sx* (f32-bits 32.0))
(defparameter *rsx-hd-vp-sy* (f32-bits 32.0))
(defparameter *rsx-hd-vp-sz* (f32-bits 0.5))
(defparameter *rsx-hd-sc-x* 0)
(defparameter *rsx-hd-sc-y* 0)
(defparameter *rsx-hd-sc-w* 64)
(defparameter *rsx-hd-sc-h* 64)

(defparameter *rsx-hd-color-mask* #x01010101)
(defparameter *rsx-hd-depth-en* 0)
(defparameter *rsx-hd-depth-write* 0)
(defparameter *rsx-hd-depth-func* (gfx->rsx compare-op (gfx-code compare-op less)))
(defparameter *rsx-hd-blend-en* 0)
(defparameter *rsx-hd-blend-sf*
  (rsx-word NV4097_SET_BLEND_FUNC_SFACTOR
            :rgb (gfx->rsx blend-factor (gfx-code blend-factor one))
            :alpha (gfx->rsx blend-factor (gfx-code blend-factor one))))
(defparameter *rsx-hd-blend-df* 0)
(defparameter *rsx-hd-blend-eq*
  (rsx-word NV4097_SET_BLEND_EQUATION
            :rgb (gfx->rsx blend-op (gfx-code blend-op add))
            :alpha (gfx->rsx blend-op (gfx-code blend-op add))))
(defparameter *rsx-hd-shade-mode* (gfx->rsx shade-model (gfx-code shade-model smooth)))
(defparameter *rsx-hd-cull-en* 0)
(defparameter *rsx-hd-front-face* (gfx->rsx front-face (gfx-code front-face counter-clockwise)))

(defparameter *rsx-hd-clear-color* #xFF000000)
(defparameter *rsx-hd-clear-zstencil* #xFFFFFF00)
(defparameter *rsx-hd-clear-mask* #xF3)

(defparameter *rsx-hd-tex-en* 0)
(defparameter *rsx-hd-tex-off* 0)
(defparameter *rsx-hd-tex-loc* 1 "1 local VRAM, 2 main RAM")
(defparameter *rsx-hd-tex-fmt* #xA5 "linear A8R8G8B8")
(defparameter *rsx-hd-tex-w* 8)
(defparameter *rsx-hd-tex-h* 8)
(defparameter *rsx-hd-tex-pitch* 32)
(defparameter *rsx-hd-tex-min* 1 "1 nearest, 2 linear")
(defparameter *rsx-hd-tex-mag* 1 "1 nearest, 2 linear")
(defparameter *rsx-hd-tex-wrap-s* (gfx->rsx address-mode (gfx-code address-mode clamp-to-edge)))
(defparameter *rsx-hd-tex-wrap-t* (gfx->rsx address-mode (gfx-code address-mode clamp-to-edge)))
(defparameter *rsx-hd-tex-levels* 1)
(defparameter *rsx-hd-tex-border* 0)
(defparameter *rsx-hd-tex-dirty* 0)
(defparameter *rsx-hd-tex-remap* (rsx-word NV4097_SET_TEXTURE_CONTROL1 :sources #xE4 :choices #xAA))

(defvar *rsx-hd-vp-words* (make-array 2048 :element-type 'u32 :initial-element 0))
(defparameter *rsx-hd-vp-nwords* 0)
(defparameter *rsx-hd-vp-start* 0)
(defparameter *rsx-hd-vp-in-mask* 1)
(defparameter *rsx-hd-vp-out-mask* #x21)
(defvar *rsx-hd-vp-consts* (make-array 256 :element-type 'u32 :initial-element 0))
(defparameter *rsx-hd-vp-nconsts* 0)
(defparameter *rsx-hd-fp-off* #x20000)
(defparameter *rsx-hd-fp-loc* 1 "1 local VRAM, 2 main RAM")
(defparameter *rsx-hd-fp-control* (rsx-word NV4097_SET_SHADER_CONTROL :registers 2 :bit-10 1 :whole 1))

(defvar *rsx-hd-va-en* (make-array 16 :element-type 'u8 :initial-element 0))
(defvar *rsx-hd-va-off* (make-array 16 :element-type 'u32 :initial-element 0))
(defvar *rsx-hd-va-fmt* (make-array 16 :element-type 'u32 :initial-element 2))
(defparameter *rsx-hd-va-dirty* 0)

(defparameter *rsx-hd-topology* (gfx->rsx topology (gfx-code topology triangle-list)))
(defparameter *rsx-hd-first* 0)
(defparameter *rsx-hd-count* 0)

(defun rsx-hd-reset ()
  "Reset hostdraw state to neutral defaults (64x64 A8R8G8B8 + Z24S8, no blend/depth/tex)."
  (setq *rsx-hd-surf-off* 0 *rsx-hd-surf-pitch* 256 *rsx-hd-surf-w* 64 *rsx-hd-surf-h* 64
        *rsx-hd-surf-fmt* 8 *rsx-hd-depth-off* #x10000 *rsx-hd-depth-pitch* 256 *rsx-hd-depth-fmt* 2
        *rsx-hd-color-mask* #x01010101 *rsx-hd-depth-en* 0 *rsx-hd-depth-write* 0
        *rsx-hd-depth-func* (gfx->rsx compare-op (gfx-code compare-op less))
        *rsx-hd-blend-en* 0
        *rsx-hd-blend-sf* (rsx-word NV4097_SET_BLEND_FUNC_SFACTOR
                                    :rgb (gfx->rsx blend-factor (gfx-code blend-factor one))
                                    :alpha (gfx->rsx blend-factor (gfx-code blend-factor one)))
        *rsx-hd-blend-df* 0
        *rsx-hd-blend-eq* (rsx-word NV4097_SET_BLEND_EQUATION
                                    :rgb (gfx->rsx blend-op (gfx-code blend-op add))
                                    :alpha (gfx->rsx blend-op (gfx-code blend-op add)))
        *rsx-hd-shade-mode* (gfx->rsx shade-model (gfx-code shade-model smooth))
        *rsx-hd-cull-en* 0
        *rsx-hd-front-face* (gfx->rsx front-face (gfx-code front-face counter-clockwise))
        *rsx-hd-clear-color* #xFF000000 *rsx-hd-clear-zstencil* #xFFFFFF00 *rsx-hd-clear-mask* #xF3
        *rsx-hd-tex-en* 0 *rsx-hd-tex-dirty* 0 *rsx-hd-va-dirty* 0
        *rsx-hd-vp-nwords* 0 *rsx-hd-vp-nconsts* 0 *rsx-hd-vp-start* 0
        *rsx-hd-topology* (gfx->rsx topology (gfx-code topology triangle-list))
        *rsx-hd-first* 0 *rsx-hd-count* 0)
  (dotimes (i 16)
    (setf (aref *rsx-hd-va-en* i) 0 (aref *rsx-hd-va-off* i) 0 (aref *rsx-hd-va-fmt* i) 2))
  (rsx-hd-set-viewport 0 0 64 64)
  (rsx-hd-set-scissor 0 0 64 64)
  nil)

(defun rsx-hd-set-viewport (x y w h)
  "Configure viewport (X Y W H) for depth in [0, 1] with depth-negative-one (OpenGL/RSX clip)."
  (declare (type u32 x y w h))
  (let* ((hw (* 0.5 (float w 1.0)))
         (hh (* 0.5 (float h 1.0)))
         (ox (+ (float x 1.0) hw))
         (oy (+ (float y 1.0) hh)))
    (declare (type single-float hw hh ox oy))
    (setq *rsx-hd-vp-x* x *rsx-hd-vp-y* y *rsx-hd-vp-w* w *rsx-hd-vp-h* h
          *rsx-hd-vp-ox* (f32-bits ox) *rsx-hd-vp-oy* (f32-bits oy) *rsx-hd-vp-oz* (f32-bits 0.5)
          *rsx-hd-vp-sx* (f32-bits hw) *rsx-hd-vp-sy* (f32-bits hh) *rsx-hd-vp-sz* (f32-bits 0.5)))
  nil)

(defun rsx-hd-set-scissor (x y w h)
  (declare (type u32 x y w h))
  (setq *rsx-hd-sc-x* x *rsx-hd-sc-y* y *rsx-hd-sc-w* w *rsx-hd-sc-h* h)
  nil)

(defun rsx-hd-set-va (idx offset type size stride)
  "Enable vertex attribute array IDX at OFFSET (bit 31: 1 main RAM, 0 VRAM), TYPE/SIZE/STRIDE."
  (declare (type u32 idx offset type size stride))
  (setf (aref *rsx-hd-va-en* idx) 1
        (aref *rsx-hd-va-off* idx) offset
        (aref *rsx-hd-va-fmt* idx) (rsx-word NV4097_SET_VERTEX_DATA_ARRAY_FORMAT
                                             :type type :size size :stride stride))
  nil)

(defun rsx-hd-surface-format-word ()
  "NV4097_SET_SURFACE_FORMAT word for linear colour + depth target."
  (rsx-word NV4097_SET_SURFACE_FORMAT
            :color *rsx-hd-surf-fmt*
            :depth *rsx-hd-depth-fmt*
            :type 1 ; linear pitch surface
            :width (integer-length (if (> *rsx-hd-surf-w* 1) (- *rsx-hd-surf-w* 1) 0))
            :height (integer-length (if (> *rsx-hd-surf-h* 1) (- *rsx-hd-surf-h* 1) 0))))

;;; ---- Compile-time-planned FIFO emitters -----------------------------------------------------------

(defun rsx-hd-emit-init (buf pos local-dma main-dma)
  "Emit RSX 3D class binding, context DMAs, pitches B..D, and 8 neutral window-clip slots -> new POS."
  (declare (type (simple-array u32 (4096)) buf) (type u32 pos local-dma main-dma))
  (rsx-hd-planned :init buf pos (:complete-context nil :insert-barriers nil)
    ((NV4097_SET_OBJECT #x31337000)
     (rsx-hd-m1 buf pos NV4097_SET_OBJECT #x31337000))
    ((NV4097_SET_CONTEXT_DMA_NOTIFIES #x66604200)
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_NOTIFIES #x66604200))
    ((NV4097_SET_CONTEXT_DMA_A (rsx-dma-for-space :gddr3))
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_A local-dma))
    ((NV4097_SET_CONTEXT_DMA_B (rsx-dma-for-space :xdr))
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_B main-dma))
    ((NV4097_SET_CONTEXT_DMA_COLOR_B (rsx-dma-for-space :gddr3))
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_COLOR_B local-dma))
    ((NV4097_SET_CONTEXT_DMA_STATE 0)
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_STATE 0))
    ((NV4097_SET_CONTEXT_DMA_COLOR_A (rsx-dma-for-space :gddr3))
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_COLOR_A local-dma))
    ((NV4097_SET_CONTEXT_DMA_ZETA (rsx-dma-for-space :gddr3))
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_ZETA local-dma))
    ((NV4097_SET_CONTEXT_DMA_VERTEX_A (rsx-dma-for-space :gddr3))
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_VERTEX_A local-dma))
    ((NV4097_SET_CONTEXT_DMA_VERTEX_B (rsx-dma-for-space :xdr))
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_VERTEX_B main-dma))
    ((NV4097_SET_CONTEXT_DMA_SEMAPHORE (rsx-dma-for-space :label))
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_SEMAPHORE (rsx-hd-dma :label)))
    ((NV4097_SET_CONTEXT_DMA_REPORT (rsx-dma-for-space :report))
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_REPORT (rsx-hd-dma :report)))
    ((NV4097_SET_CONTEXT_DMA_CLIP_ID 0)
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_CLIP_ID 0))
    ((NV4097_SET_CONTEXT_DMA_CULL_DATA 0)
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_CULL_DATA 0))
    ((NV4097_SET_CONTEXT_DMA_COLOR_C (rsx-dma-for-space :gddr3))
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_COLOR_C local-dma))
    ((NV4097_SET_CONTEXT_DMA_COLOR_D (rsx-dma-for-space :gddr3))
     (rsx-hd-m1 buf pos NV4097_SET_CONTEXT_DMA_COLOR_D local-dma))
    ((NV4097_SET_SURFACE_COLOR_BOFFSET 0)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_COLOR_BOFFSET 0))
    ((NV4097_SET_SURFACE_COLOR_COFFSET 0)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_COLOR_COFFSET 0))
    ((NV4097_SET_SURFACE_COLOR_DOFFSET 0)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_COLOR_DOFFSET 0))
    ((NV4097_SET_SURFACE_PITCH_B 64)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_PITCH_B 64))
    ((NV4097_SET_SURFACE_PITCH_C 64)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_PITCH_C 64))
    ((NV4097_SET_SURFACE_PITCH_D 64)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_PITCH_D 64))
    ((NV4097_SET_WINDOW_OFFSET 0)
     (rsx-hd-m1 buf pos NV4097_SET_WINDOW_OFFSET 0))
    (((NV4097_SET_WINDOW_CLIP_HORIZONTAL 0) (rsx-word NV4097_SET_WINDOW_CLIP_HORIZONTAL :x 0 :w 4095))
     (dotimes (i 8)
       (let ((off-h (+ (rsx-hd-offset NV4097_SET_WINDOW_CLIP_HORIZONTAL 0) (* i 8)))
             (off-v (+ (rsx-hd-offset NV4097_SET_WINDOW_CLIP_VERTICAL 0) (* i 8))))
         (declare (type u32 off-h off-v))
         (setf (aref buf pos) (rsx-header off-h 1 nil)
               (aref buf (+ pos 1)) (rsx-word NV4097_SET_WINDOW_CLIP_HORIZONTAL :x 0 :w 4095)
               (aref buf (+ pos 2)) (rsx-header off-v 1 nil)
               (aref buf (+ pos 3)) (rsx-word NV4097_SET_WINDOW_CLIP_VERTICAL :y 0 :h 4095))
         (incf pos 4))))
    ((NV4097_SET_ALPHA_TEST_ENABLE 0)
     (rsx-hd-m1 buf pos NV4097_SET_ALPHA_TEST_ENABLE 0))
    ((NV4097_SET_STENCIL_TEST_ENABLE 0)
     (rsx-hd-m1 buf pos NV4097_SET_STENCIL_TEST_ENABLE 0))
    ((NV4097_SET_LOGIC_OP_ENABLE 0)
     (rsx-hd-m1 buf pos NV4097_SET_LOGIC_OP_ENABLE 0))
    ((NV4097_SET_DITHER_ENABLE 0)
     (rsx-hd-m1 buf pos NV4097_SET_DITHER_ENABLE 0))
    ((NV4097_SET_USER_CLIP_PLANE_CONTROL 0)
     (rsx-hd-m1 buf pos NV4097_SET_USER_CLIP_PLANE_CONTROL 0))
    ((NV4097_SET_ZMIN_MAX_CONTROL #x10)
     (rsx-hd-m1 buf pos NV4097_SET_ZMIN_MAX_CONTROL #x10))
    ((NV4097_SET_COLOR_MASK_MRT 0)
     (rsx-hd-m1 buf pos NV4097_SET_COLOR_MASK_MRT 0))
    ((NV4097_SET_VERTEX_DATA_BASE_OFFSET 0)
     (rsx-hd-m1 buf pos NV4097_SET_VERTEX_DATA_BASE_OFFSET 0))
    ((NV4097_SET_VERTEX_DATA_BASE_INDEX 0)
     (rsx-hd-m1 buf pos NV4097_SET_VERTEX_DATA_BASE_INDEX 0))
    ((NV4097_SET_TRANSFORM_TIMEOUT #x0020FFFF)
     (rsx-hd-m1 buf pos NV4097_SET_TRANSFORM_TIMEOUT #x0020FFFF)))
  pos)

(defun rsx-hd-emit-clear (buf pos)
  "Emit surface setup and CLEAR_SURFACE (ordered at compile time by RSX-PLAN-ORDER) -> new POS."
  (declare (type (simple-array u32 (4096)) buf) (type u32 pos))
  (rsx-hd-planned :clear buf pos (:complete-context nil :insert-barriers nil)
    ((NV4097_SET_SURFACE_FORMAT (rsx-word NV4097_SET_SURFACE_FORMAT :color 8 :depth 2 :type 1 :width 6 :height 6))
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_FORMAT (rsx-hd-surface-format-word)))
    ((NV4097_SET_SURFACE_PITCH_A 256)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_PITCH_A *rsx-hd-surf-pitch*))
    ((NV4097_SET_SURFACE_COLOR_AOFFSET 0)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_COLOR_AOFFSET *rsx-hd-surf-off*))
    ((NV4097_SET_SURFACE_PITCH_Z 256)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_PITCH_Z *rsx-hd-depth-pitch*))
    ((NV4097_SET_SURFACE_ZETA_OFFSET #x10000)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_ZETA_OFFSET *rsx-hd-depth-off*))
    ((NV4097_SET_SURFACE_COLOR_TARGET 1)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_COLOR_TARGET 1))
    ((NV4097_SET_SURFACE_CLIP_HORIZONTAL (rsx-word NV4097_SET_SURFACE_CLIP_HORIZONTAL :x 0 :w 64))
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_CLIP_HORIZONTAL
                (rsx-word NV4097_SET_SURFACE_CLIP_HORIZONTAL :x 0 :w *rsx-hd-surf-w*)))
    ((NV4097_SET_SURFACE_CLIP_VERTICAL (rsx-word NV4097_SET_SURFACE_CLIP_VERTICAL :y 0 :h 64))
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_CLIP_VERTICAL
                (rsx-word NV4097_SET_SURFACE_CLIP_VERTICAL :y 0 :h *rsx-hd-surf-h*)))
    ((NV4097_SET_SHADER_WINDOW (rsx-word NV4097_SET_SHADER_WINDOW :height 64 :origin 1))
     (rsx-hd-m1 buf pos NV4097_SET_SHADER_WINDOW
                (rsx-word NV4097_SET_SHADER_WINDOW :height *rsx-hd-surf-h* :origin 1)))
    ((NV4097_SET_COLOR_MASK #x01010101)
     (rsx-hd-m1 buf pos NV4097_SET_COLOR_MASK *rsx-hd-color-mask*))
    ((NV4097_SET_SCISSOR_HORIZONTAL (rsx-word NV4097_SET_SCISSOR_HORIZONTAL :x 0 :w 64))
     (rsx-hd-m1 buf pos NV4097_SET_SCISSOR_HORIZONTAL
                (rsx-word NV4097_SET_SCISSOR_HORIZONTAL :x *rsx-hd-sc-x* :w *rsx-hd-sc-w*)))
    ((NV4097_SET_SCISSOR_VERTICAL (rsx-word NV4097_SET_SCISSOR_VERTICAL :y 0 :h 64))
     (rsx-hd-m1 buf pos NV4097_SET_SCISSOR_VERTICAL
                (rsx-word NV4097_SET_SCISSOR_VERTICAL :y *rsx-hd-sc-y* :h *rsx-hd-sc-h*)))
    ((NV4097_SET_VIEWPORT_HORIZONTAL (rsx-word NV4097_SET_VIEWPORT_HORIZONTAL :x 0 :w 64))
     (rsx-hd-m1 buf pos NV4097_SET_VIEWPORT_HORIZONTAL
                (rsx-word NV4097_SET_VIEWPORT_HORIZONTAL :x *rsx-hd-vp-x* :w *rsx-hd-vp-w*)))
    ((NV4097_SET_VIEWPORT_VERTICAL (rsx-word NV4097_SET_VIEWPORT_VERTICAL :y 0 :h 64))
     (rsx-hd-m1 buf pos NV4097_SET_VIEWPORT_VERTICAL
                (rsx-word NV4097_SET_VIEWPORT_VERTICAL :y *rsx-hd-vp-y* :h *rsx-hd-vp-h*)))
    ((NV4097_SET_COLOR_CLEAR_VALUE #xFF000000)
     (rsx-hd-m1 buf pos NV4097_SET_COLOR_CLEAR_VALUE *rsx-hd-clear-color*))
    ((NV4097_SET_ZSTENCIL_CLEAR_VALUE #xFFFFFF00)
     (rsx-hd-m1 buf pos NV4097_SET_ZSTENCIL_CLEAR_VALUE *rsx-hd-clear-zstencil*))
    ((NV4097_SET_CLEAR_RECT_HORIZONTAL (rsx-word NV4097_SET_CLEAR_RECT_HORIZONTAL :x 0 :w 64))
     (rsx-hd-m1 buf pos NV4097_SET_CLEAR_RECT_HORIZONTAL
                (rsx-word NV4097_SET_CLEAR_RECT_HORIZONTAL :x 0 :w *rsx-hd-surf-w*)))
    ((NV4097_SET_CLEAR_RECT_VERTICAL (rsx-word NV4097_SET_CLEAR_RECT_VERTICAL :y 0 :h 64))
     (rsx-hd-m1 buf pos NV4097_SET_CLEAR_RECT_VERTICAL
                (rsx-word NV4097_SET_CLEAR_RECT_VERTICAL :y 0 :h *rsx-hd-surf-h*)))
    ((NV4097_CLEAR_SURFACE #xF3)
     (rsx-hd-m1 buf pos NV4097_CLEAR_SURFACE *rsx-hd-clear-mask*)))
  pos)

(defun rsx-hd-emit-vp-words (buf pos)
  "Emit *RSX-HD-VP-WORDS*[0..*RSX-HD-VP-NWORDS*-1] in 32-word NV4097_SET_TRANSFORM_PROGRAM chunks -> new POS."
  (declare (type (simple-array u32 (4096)) buf) (type u32 pos))
  (let ((from 0) (base (rsx-hd-offset NV4097_SET_TRANSFORM_PROGRAM 0)))
    (declare (type u32 from base))
    (loop while (< from *rsx-hd-vp-nwords*) do
      (let ((chunk (min 32 (- *rsx-hd-vp-nwords* from))))
        (declare (type u32 chunk))
        (setf (aref buf pos) (rsx-header base chunk nil))
        (incf pos)
        (dotimes (k chunk)
          (setf (aref buf pos) (aref *rsx-hd-vp-words* (+ from k)))
          (incf pos))
        (incf from chunk))))
  pos)

(defun rsx-hd-emit-vp-consts (buf pos)
  "Emit *RSX-HD-VP-CONSTS*[0..*RSX-HD-VP-NCONSTS*-1] in 32-word NV4097_SET_TRANSFORM_CONSTANT chunks,
   advancing NV4097_SET_TRANSFORM_CONSTANT_LOAD before each subsequent chunk -> new POS."
  (declare (type (simple-array u32 (4096)) buf) (type u32 pos))
  (let ((from 0) (base (rsx-hd-offset NV4097_SET_TRANSFORM_CONSTANT 0)))
    (declare (type u32 from base))
    (loop while (< from *rsx-hd-vp-nconsts*) do
      (when (> from 0)
        (rsx-hd-m1 buf pos NV4097_SET_TRANSFORM_CONSTANT_LOAD (ash from -2)))
      (let ((chunk (min 32 (- *rsx-hd-vp-nconsts* from))))
        (declare (type u32 chunk))
        (setf (aref buf pos) (rsx-header base chunk nil))
        (incf pos)
        (dotimes (k chunk)
          (setf (aref buf pos) (aref *rsx-hd-vp-consts* (+ from k)))
          (incf pos))
        (incf from chunk))))
  pos)

(defun rsx-hd-emit-draw (buf pos)
  "Emit a full 3D RSX draw (surface, viewport, scissor, depth/blend, texture 0, VP, FP, vertex arrays,
   synthesized cache invalidations when dirty, SET_BEGIN_END + DRAW_ARRAYS) ordered at compile time by
   RSX-PLAN-STAGES -> new POS."
  (declare (type (simple-array u32 (4096)) buf) (type u32 pos))
  (rsx-hd-planned :draw buf pos
      (:pre-stages ((:external-write :texture-mem :vertex-mem))
       :complete-context nil
       :insert-barriers t
       :barrier-guards (("NV4097_INVALIDATE_L2" . (and (= *rsx-hd-tex-en* 1) (= *rsx-hd-tex-dirty* 1)))
                        ("NV4097_INVALIDATE_VERTEX_CACHE_FILE" . (= *rsx-hd-va-dirty* 1))))
    ;; Surface
    ((NV4097_SET_SURFACE_FORMAT (rsx-word NV4097_SET_SURFACE_FORMAT :color 8 :depth 2 :type 1 :width 6 :height 6))
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_FORMAT (rsx-hd-surface-format-word)))
    ((NV4097_SET_SURFACE_PITCH_A 256)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_PITCH_A *rsx-hd-surf-pitch*))
    ((NV4097_SET_SURFACE_COLOR_AOFFSET 0)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_COLOR_AOFFSET *rsx-hd-surf-off*))
    ((NV4097_SET_SURFACE_PITCH_Z 256)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_PITCH_Z *rsx-hd-depth-pitch*))
    ((NV4097_SET_SURFACE_ZETA_OFFSET #x10000)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_ZETA_OFFSET *rsx-hd-depth-off*))
    ((NV4097_SET_SURFACE_COLOR_TARGET 1)
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_COLOR_TARGET 1))
    ((NV4097_SET_SURFACE_CLIP_HORIZONTAL (rsx-word NV4097_SET_SURFACE_CLIP_HORIZONTAL :x 0 :w 64))
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_CLIP_HORIZONTAL
                (rsx-word NV4097_SET_SURFACE_CLIP_HORIZONTAL :x 0 :w *rsx-hd-surf-w*)))
    ((NV4097_SET_SURFACE_CLIP_VERTICAL (rsx-word NV4097_SET_SURFACE_CLIP_VERTICAL :y 0 :h 64))
     (rsx-hd-m1 buf pos NV4097_SET_SURFACE_CLIP_VERTICAL
                (rsx-word NV4097_SET_SURFACE_CLIP_VERTICAL :y 0 :h *rsx-hd-surf-h*)))
    ((NV4097_SET_SHADER_WINDOW (rsx-word NV4097_SET_SHADER_WINDOW :height 64 :origin 1))
     (rsx-hd-m1 buf pos NV4097_SET_SHADER_WINDOW
                (rsx-word NV4097_SET_SHADER_WINDOW :height *rsx-hd-surf-h* :origin 1)))
    ;; Viewport & scissor
    ((NV4097_SET_VIEWPORT_HORIZONTAL (rsx-word NV4097_SET_VIEWPORT_HORIZONTAL :x 0 :w 64))
     (rsx-hd-m1 buf pos NV4097_SET_VIEWPORT_HORIZONTAL
                (rsx-word NV4097_SET_VIEWPORT_HORIZONTAL :x *rsx-hd-vp-x* :w *rsx-hd-vp-w*)))
    ((NV4097_SET_VIEWPORT_VERTICAL (rsx-word NV4097_SET_VIEWPORT_VERTICAL :y 0 :h 64))
     (rsx-hd-m1 buf pos NV4097_SET_VIEWPORT_VERTICAL
                (rsx-word NV4097_SET_VIEWPORT_VERTICAL :y *rsx-hd-vp-y* :h *rsx-hd-vp-h*)))
    ((NV4097_SET_VIEWPORT_OFFSET (f32-bits 32.0))
     (rsx-hd-mn buf pos NV4097_SET_VIEWPORT_OFFSET 0 *rsx-hd-vp-ox* *rsx-hd-vp-oy* *rsx-hd-vp-oz* 0))
    ((NV4097_SET_VIEWPORT_SCALE (f32-bits 32.0))
     (rsx-hd-mn buf pos NV4097_SET_VIEWPORT_SCALE 0 *rsx-hd-vp-sx* *rsx-hd-vp-sy* *rsx-hd-vp-sz* 0))
    ((NV4097_SET_CLIP_MIN (f32-bits 0.0))
     (rsx-hd-m1 buf pos NV4097_SET_CLIP_MIN (f32-bits 0.0)))
    ((NV4097_SET_CLIP_MAX (f32-bits 1.0))
     (rsx-hd-m1 buf pos NV4097_SET_CLIP_MAX (f32-bits 1.0)))
    ((NV4097_SET_SCISSOR_HORIZONTAL (rsx-word NV4097_SET_SCISSOR_HORIZONTAL :x 0 :w 64))
     (rsx-hd-m1 buf pos NV4097_SET_SCISSOR_HORIZONTAL
                (rsx-word NV4097_SET_SCISSOR_HORIZONTAL :x *rsx-hd-sc-x* :w *rsx-hd-sc-w*)))
    ((NV4097_SET_SCISSOR_VERTICAL (rsx-word NV4097_SET_SCISSOR_VERTICAL :y 0 :h 64))
     (rsx-hd-m1 buf pos NV4097_SET_SCISSOR_VERTICAL
                (rsx-word NV4097_SET_SCISSOR_VERTICAL :y *rsx-hd-sc-y* :h *rsx-hd-sc-h*)))
    ;; Depth / blend / raster state
    ((NV4097_SET_COLOR_MASK #x01010101)
     (rsx-hd-m1 buf pos NV4097_SET_COLOR_MASK *rsx-hd-color-mask*))
    ((NV4097_SET_DEPTH_TEST_ENABLE 1)
     (rsx-hd-m1 buf pos NV4097_SET_DEPTH_TEST_ENABLE *rsx-hd-depth-en*))
    ((NV4097_SET_DEPTH_MASK 1)
     (rsx-hd-m1 buf pos NV4097_SET_DEPTH_MASK *rsx-hd-depth-write*))
    ((NV4097_SET_DEPTH_FUNC (gfx->rsx compare-op (gfx-code compare-op less)))
     (rsx-hd-m1 buf pos NV4097_SET_DEPTH_FUNC *rsx-hd-depth-func*))
    ((NV4097_SET_BLEND_ENABLE 1)
     (rsx-hd-m1 buf pos NV4097_SET_BLEND_ENABLE *rsx-hd-blend-en*))
    ((NV4097_SET_BLEND_FUNC_SFACTOR
      (rsx-word NV4097_SET_BLEND_FUNC_SFACTOR
                :rgb (gfx->rsx blend-factor (gfx-code blend-factor one))
                :alpha (gfx->rsx blend-factor (gfx-code blend-factor one))))
     (rsx-hd-m1 buf pos NV4097_SET_BLEND_FUNC_SFACTOR *rsx-hd-blend-sf*))
    ((NV4097_SET_BLEND_FUNC_DFACTOR 0)
     (rsx-hd-m1 buf pos NV4097_SET_BLEND_FUNC_DFACTOR *rsx-hd-blend-df*))
    ((NV4097_SET_BLEND_EQUATION
      (rsx-word NV4097_SET_BLEND_EQUATION
                :rgb (gfx->rsx blend-op (gfx-code blend-op add))
                :alpha (gfx->rsx blend-op (gfx-code blend-op add))))
     (rsx-hd-m1 buf pos NV4097_SET_BLEND_EQUATION *rsx-hd-blend-eq*))
    ((NV4097_SET_SHADE_MODE (gfx->rsx shade-model (gfx-code shade-model smooth)))
     (rsx-hd-m1 buf pos NV4097_SET_SHADE_MODE *rsx-hd-shade-mode*))
    ((NV4097_SET_CULL_FACE_ENABLE 0)
     (rsx-hd-m1 buf pos NV4097_SET_CULL_FACE_ENABLE *rsx-hd-cull-en*))
    ((NV4097_SET_FRONT_FACE (gfx->rsx front-face (gfx-code front-face counter-clockwise)))
     (rsx-hd-m1 buf pos NV4097_SET_FRONT_FACE *rsx-hd-front-face*))
    ;; Texture unit 0 (disjoint offset in spec; emits enable=0 when *rsx-hd-tex-en* /= 1)
    (((NV4097_SET_TEXTURE_OFFSET 0) #x30000)
     (when (= *rsx-hd-tex-en* 1) (rsx-hd-m1 buf pos NV4097_SET_TEXTURE_OFFSET *rsx-hd-tex-off* 0)))
    (((NV4097_SET_TEXTURE_FORMAT 0)
      (rsx-word NV4097_SET_TEXTURE_FORMAT :location 1 :borderless 1 :dimension 2 :format #xA5 :levels 1))
     (when (= *rsx-hd-tex-en* 1)
       (rsx-hd-m1 buf pos NV4097_SET_TEXTURE_FORMAT
                  (rsx-word NV4097_SET_TEXTURE_FORMAT
                            :location *rsx-hd-tex-loc* :borderless 1 :dimension 2
                            :format *rsx-hd-tex-fmt* :levels *rsx-hd-tex-levels*)
                  0)))
    (((NV4097_SET_TEXTURE_CONTROL1 0) (rsx-word NV4097_SET_TEXTURE_CONTROL1 :sources #xE4 :choices #xAA))
     (when (= *rsx-hd-tex-en* 1) (rsx-hd-m1 buf pos NV4097_SET_TEXTURE_CONTROL1 *rsx-hd-tex-remap* 0)))
    (((NV4097_SET_TEXTURE_IMAGE_RECT 0) (rsx-word NV4097_SET_TEXTURE_IMAGE_RECT :width 8 :height 8))
     (when (= *rsx-hd-tex-en* 1)
       (rsx-hd-m1 buf pos NV4097_SET_TEXTURE_IMAGE_RECT
                  (rsx-word NV4097_SET_TEXTURE_IMAGE_RECT :width *rsx-hd-tex-w* :height *rsx-hd-tex-h*)
                  0)))
    (((NV4097_SET_TEXTURE_CONTROL3 0) (rsx-word NV4097_SET_TEXTURE_CONTROL3 :depth 1 :pitch 32))
     (when (= *rsx-hd-tex-en* 1)
       (rsx-hd-m1 buf pos NV4097_SET_TEXTURE_CONTROL3
                  (rsx-word NV4097_SET_TEXTURE_CONTROL3 :depth 1 :pitch *rsx-hd-tex-pitch*)
                  0)))
    (((NV4097_SET_TEXTURE_CONTROL0 0) (rsx-word NV4097_SET_TEXTURE_CONTROL0 :enable 1))
     (if (= *rsx-hd-tex-en* 1)
         (rsx-hd-m1 buf pos NV4097_SET_TEXTURE_CONTROL0
                    (rsx-word NV4097_SET_TEXTURE_CONTROL0
                              :enable 1
                              :max-lod (if (> *rsx-hd-tex-levels* 1) (ash (- *rsx-hd-tex-levels* 1) 8) 0))
                    0)
         (rsx-hd-m1 buf pos NV4097_SET_TEXTURE_CONTROL0 0 0)))
    (((NV4097_SET_TEXTURE_FILTER 0) (rsx-word NV4097_SET_TEXTURE_FILTER :convolution 1 :min 1 :mag 1))
     (when (= *rsx-hd-tex-en* 1)
       (rsx-hd-m1 buf pos NV4097_SET_TEXTURE_FILTER
                  (rsx-word NV4097_SET_TEXTURE_FILTER :convolution 1 :min *rsx-hd-tex-min* :mag *rsx-hd-tex-mag*)
                  0)))
    (((NV4097_SET_TEXTURE_ADDRESS 0)
      (rsx-word NV4097_SET_TEXTURE_ADDRESS
                :wrap-s (gfx->rsx address-mode (gfx-code address-mode clamp-to-edge))
                :wrap-t (gfx->rsx address-mode (gfx-code address-mode clamp-to-edge))
                :wrap-r (gfx->rsx address-mode (gfx-code address-mode clamp-to-edge))))
     (when (= *rsx-hd-tex-en* 1)
       (rsx-hd-m1 buf pos NV4097_SET_TEXTURE_ADDRESS
                  (rsx-word NV4097_SET_TEXTURE_ADDRESS :wrap-s *rsx-hd-tex-wrap-s*
                            :wrap-t *rsx-hd-tex-wrap-t* :wrap-r *rsx-hd-tex-wrap-s*)
                  0)))
    (((NV4097_SET_TEXTURE_BORDER_COLOR 0) 0)
     (when (= *rsx-hd-tex-en* 1) (rsx-hd-m1 buf pos NV4097_SET_TEXTURE_BORDER_COLOR *rsx-hd-tex-border* 0)))
    ;; Vertex program & constants
    ((NV4097_SET_TRANSFORM_PROGRAM_LOAD 0)
     (when (> *rsx-hd-vp-nwords* 0) (rsx-hd-m1 buf pos NV4097_SET_TRANSFORM_PROGRAM_LOAD *rsx-hd-vp-start*)))
    (((NV4097_SET_TRANSFORM_PROGRAM 0) 0)
     (when (> *rsx-hd-vp-nwords* 0) (setq pos (rsx-hd-emit-vp-words buf pos))))
    ((NV4097_SET_TRANSFORM_PROGRAM_START 0)
     (rsx-hd-m1 buf pos NV4097_SET_TRANSFORM_PROGRAM_START *rsx-hd-vp-start*))
    ((NV4097_SET_TRANSFORM_CONSTANT_LOAD 0)
     (when (> *rsx-hd-vp-nconsts* 0) (rsx-hd-m1 buf pos NV4097_SET_TRANSFORM_CONSTANT_LOAD 0)))
    (((NV4097_SET_TRANSFORM_CONSTANT 0) 0)
     (when (> *rsx-hd-vp-nconsts* 0) (setq pos (rsx-hd-emit-vp-consts buf pos))))
    ((NV4097_SET_VERTEX_ATTRIB_INPUT_MASK 1)
     (rsx-hd-m1 buf pos NV4097_SET_VERTEX_ATTRIB_INPUT_MASK *rsx-hd-vp-in-mask*))
    ((NV4097_SET_VERTEX_ATTRIB_OUTPUT_MASK #x21)
     (rsx-hd-m1 buf pos NV4097_SET_VERTEX_ATTRIB_OUTPUT_MASK *rsx-hd-vp-out-mask*))
    ;; Fragment program
    ((NV4097_SET_SHADER_PROGRAM 1)
     (rsx-hd-m1 buf pos NV4097_SET_SHADER_PROGRAM (logior (logand *rsx-hd-fp-off* #xFFFFFFFC) *rsx-hd-fp-loc*)))
    (((NV4097_SET_TEX_COORD_CONTROL 0) 0)
     (rsx-hd-m1 buf pos NV4097_SET_TEX_COORD_CONTROL 0 0))
    ((NV4097_SET_SHADER_CONTROL (rsx-word NV4097_SET_SHADER_CONTROL :registers 2 :bit-10 1 :whole 1))
     (rsx-hd-m1 buf pos NV4097_SET_SHADER_CONTROL *rsx-hd-fp-control*))
    ;; Vertex arrays (all 16 slots written in bulk: disabled slots carry format=2 / size=0)
    (((NV4097_SET_VERTEX_DATA_ARRAY_OFFSET 0) 0)
     (let ((base (rsx-hd-offset NV4097_SET_VERTEX_DATA_ARRAY_OFFSET 0)))
       (declare (type u32 base))
       (setf (aref buf pos) (rsx-header base 16 nil))
       (incf pos)
       (dotimes (i 16)
         (setf (aref buf pos) (aref *rsx-hd-va-off* i))
         (incf pos))))
    (((NV4097_SET_VERTEX_DATA_ARRAY_FORMAT 0) 0)
     (let ((base (rsx-hd-offset NV4097_SET_VERTEX_DATA_ARRAY_FORMAT 0)))
       (declare (type u32 base))
       (setf (aref buf pos) (rsx-header base 16 nil))
       (incf pos)
       (dotimes (i 16)
         (setf (aref buf pos) (if (= (aref *rsx-hd-va-en* i) 1) (aref *rsx-hd-va-fmt* i) 2))
         (incf pos))))
    ;; Draw bracket (chunks NV4097_DRAW_ARRAYS in <= 256-vertex packets)
    ((NV4097_SET_BEGIN_END (gfx->rsx topology (gfx-code topology triangle-list)))
     (rsx-hd-m1 buf pos NV4097_SET_BEGIN_END *rsx-hd-topology*))
    ((NV4097_DRAW_ARRAYS (rsx-word NV4097_DRAW_ARRAYS :first 0 :count 0))
     (let ((rem *rsx-hd-count*) (cur *rsx-hd-first*))
       (declare (type u32 rem cur))
       (loop while (> rem 0) do
         (let ((chunk (min 256 rem)))
           (declare (type u32 chunk))
           (rsx-hd-m1 buf pos NV4097_DRAW_ARRAYS
                      (rsx-word NV4097_DRAW_ARRAYS :first cur :count (- chunk 1)))
           (incf cur chunk)
           (decf rem chunk)))))
    ((NV4097_SET_BEGIN_END 0)
     (rsx-hd-m1 buf pos NV4097_SET_BEGIN_END 0)))
  (setq *rsx-hd-tex-dirty* 0 *rsx-hd-va-dirty* 0)
  pos)

(defun rsx-hd-emit-copy (buf pos src-dma dst-dma src-off dst-off src-pitch dst-pitch line-bytes lines)
  "Emit a ROP-flushed NV0039 linear copy from VRAM/main to main/VRAM (ordered at compile time by
   RSX-PLAN-ORDER with ROP-color flush synthesized automatically) -> new POS."
  (declare (type (simple-array u32 (4096)) buf)
           (type u32 pos src-dma dst-dma src-off dst-off src-pitch dst-pitch line-bytes lines))
  (rsx-hd-planned :copy buf pos
      (:pre-stages (((NV4097_SET_OBJECT #x31337000)
                     (NV4097_SET_BEGIN_END (gfx->rsx topology (gfx-code topology triangle-list)))
                     (NV4097_DRAW_ARRAYS (rsx-word NV4097_DRAW_ARRAYS :first 0 :count 0))
                     (NV4097_SET_BEGIN_END 0)))
       :complete-context nil
       :insert-barriers t)
    ((NV0039_SET_OBJECT #x31337303)
     (rsx-hd-m1 buf pos NV0039_SET_OBJECT #x31337303))
    ((NV0039_SET_CONTEXT_DMA_BUFFER_IN (rsx-dma-for-space :gddr3))
     (rsx-hd-m1 buf pos NV0039_SET_CONTEXT_DMA_BUFFER_IN src-dma))
    ((NV0039_SET_CONTEXT_DMA_BUFFER_OUT (rsx-dma-for-space :xdr))
     (rsx-hd-m1 buf pos NV0039_SET_CONTEXT_DMA_BUFFER_OUT dst-dma))
    ((NV0039_OFFSET_IN 0)
     (rsx-hd-mn buf pos NV0039_OFFSET_IN 0 src-off dst-off src-pitch dst-pitch line-bytes lines
                (rsx-word NV0039_FORMAT :in-stride 1 :out-stride 1)))
    ((NV0039_BUFFER_NOTIFY 0)
     (rsx-hd-m1 buf pos NV0039_BUFFER_NOTIFY 0)))
  pos)
