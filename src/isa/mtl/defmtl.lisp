;;;; defmtl.lisp - Metal 4 as an ISA: DEFMTL, the reference model, canonical enumerations.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A Metal command is an instruction identified by (PROTO SELECTOR); its
;;;; operands are its parameters and the structs or bridge descriptors they
;;;; point to. DEFMTL gives a command's semantics as effects on the abstract
;;;; graphics state (src/core/gfx.lisp):
;;;;
;;;;   (defmtl ("MTL4RenderCommandEncoder" "setCullMode:") (mode)
;;;;     (setf (gs raster cull-mode) (mtl->gfx cull-mode mode)))
;;;;
;;;; * The parameters name the command's parameters in order (mtlc-params);
;;;;   the receiver object (device, command buffer, encoder, argument table,
;;;;   residency set) is implicit on MTL-MODEL, matching DEFVK's handling of
;;;;   VkCommandBuffer.
;;;; * (mtl-in p i :path) reads member PATH of element I of what parameter P
;;;;   points to (or value struct P), bridging ObjC descriptor classes to
;;;;   their flat LP64 :desc structs via *MTL-DESC-BRIDGE*.
;;;; * Canonical <-> Metal enum tables preserve Metal's reversed conventions
;;;;   for MTLWinding (Clockwise=0, CounterClockwise=1) and MTLColorWriteMask
;;;;   (Red=8, Green=4, Blue=2, Alpha=1).
;;;; * Hardware-aware defmodel feature helpers expose unified memory
;;;;   (MTLStorageModeShared), TBDR compression (MTLStorageModePrivate),
;;;;   memoryless render targets (MTLStorageModeMemoryless), programmable
;;;;   blending / raster order groups, and Metal 3/4 residency sets.

(in-package :isa.mtl)

(defmacro mtl-pipeline-capacity () 16)
(defmacro mtl-ds-capacity () 16)
(defmacro mtl-arg-capacity () 16)
(defmacro mtl-residency-capacity () 32)
(defmacro mtl-arg-handle (s) `(logior #xA800000000 ,s))
(defmacro mtl-arg-index (handle) `(logand ,handle #xF))

(defstruct (mtl-model (:conc-name mtlm-))
  (gfx (make-gfx) :type gfx)
  (arena (make-mtl-arena) :type mtl-arena)
  ;; render pipeline state snapshots (separate from MTLDepthStencilState)
  (pipes (let ((v (make-array (mtl-pipeline-capacity))))
           (dotimes (i (mtl-pipeline-capacity) v) (setf (aref v i) (make-gfx))))
   :type (simple-array gfx (16)))
  (pipe-count 0 :type (unsigned-byte 8))
  ;; depth-stencil state snapshots (switched independently of render pipeline)
  (ds-states (let ((v (make-array (mtl-ds-capacity))))
               (dotimes (i (mtl-ds-capacity) v) (setf (aref v i) (make-gfx))))
   :type (simple-array gfx (16)))
  (ds-count 0 :type (unsigned-byte 8))
  (ds-handle 0 :type (unsigned-byte 64))
  ;; MTL4ArgumentTable storage: 16 tables x 21 bindings
  ;; arg-type: 0 empty, 1 texture, 2 sampler, 3 buffer
  (arg-type (make-array (* 16 21) :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (336)))
  (arg-texture (make-array (* 16 21) :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (336)))
  (arg-sampler (make-array (* 16 21) :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (336)))
  (arg-buffer (make-array (* 16 21) :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (336)))
  (arg-stride (make-array (* 16 21) :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (336)))
  (arg-count 0 :type (unsigned-byte 8))
  (active-arg-table 0 :type (unsigned-byte 8))
  ;; residency tracking: up to 32 residency sets per command buffer/queue ([MTLFST])
  (residency-sets (make-array (mtl-residency-capacity) :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (32)))
  (residency-count 0 :type (unsigned-byte 8))
  (used-resources 0 :type (unsigned-byte 32))
  ;; TBDR attachment store actions and storage modes
  (color-store-actions (make-array 8 :element-type '(unsigned-byte 8) :initial-element 1)
   :type (simple-array (unsigned-byte 8) (8)))
  (depth-store-action 1 :type (unsigned-byte 8))
  (stencil-store-action 1 :type (unsigned-byte 8))
  (color-storage-modes (make-array 8 :element-type '(unsigned-byte 8) :initial-element 2)
   :type (simple-array (unsigned-byte 8) (8)))
  (depth-storage-mode 2 :type (unsigned-byte 8))
  (color-store-options (make-array 8 :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (8)))
  (depth-store-options 0 :type (unsigned-byte 8))
  (stencil-store-options 0 :type (unsigned-byte 8))
  ;; monotonic handle counter and object tracking
  (next-handle 1 :type (unsigned-byte 32))
  (buf-size (make-array 32 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (32)))
  (buf-opts (make-array 32 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (32)))
  (buf-count 0 :type (unsigned-byte 8))
  ;; command allocator & command buffer lifecycle
  (alloc-size 0 :type (unsigned-byte 64))
  (cmd-recording 0 :type (unsigned-byte 8))
  (cmd-enqueued 0 :type (unsigned-byte 32))
  (cmd-committed 0 :type (unsigned-byte 32))
  (cmd-completed 0 :type (unsigned-byte 32))
  (cmd-debug-depth 0 :type (unsigned-byte 32))
  (enc-debug-depth 0 :type (unsigned-byte 32))
  (debug-signpost-count 0 :type (unsigned-byte 32))
  (drawable-presented 0 :type (unsigned-byte 32))
  (drawable-signaled 0 :type (unsigned-byte 64))
  (drawable-waited 0 :type (unsigned-byte 64))
  ;; compute, mesh, tile, indirect command buffers and threadgroup memory
  (compute-pipeline 0 :type (unsigned-byte 64))
  (compute-pipe-count 0 :type (unsigned-byte 8))
  (dispatch-serial 0 :type (unsigned-byte 32))
  (dispatch-x 0 :type (unsigned-byte 32))
  (dispatch-y 0 :type (unsigned-byte 32))
  (dispatch-z 0 :type (unsigned-byte 32))
  (tpt-x 0 :type (unsigned-byte 32))
  (tpt-y 0 :type (unsigned-byte 32))
  (tpt-z 0 :type (unsigned-byte 32))
  (dispatch-indirect-buf 0 :type (unsigned-byte 64))
  (dispatch-indirect-off 0 :type (unsigned-byte 64))
  (mesh-draw-serial 0 :type (unsigned-byte 32))
  (tile-dispatch-serial 0 :type (unsigned-byte 32))
  (icb-exec-count 0 :type (unsigned-byte 32))
  (imageblock-width 0 :type (unsigned-byte 32))
  (imageblock-height 0 :type (unsigned-byte 32))
  (tg-mem-len (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (obj-tg-mem-len (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (stage-in-w 0 :type (unsigned-byte 32))
  (stage-in-h 0 :type (unsigned-byte 32))
  (stage-in-d 0 :type (unsigned-byte 32))
  ;; stage resource bindings (compute, vertex, fragment, tile, object, mesh) + inline bytes
  (comp-buf (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (comp-off (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (comp-tex (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (comp-smp (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (frag-buf (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (frag-off (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (frag-tex (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (frag-smp (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (vtx-tex (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (vtx-smp (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (tile-buf (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (tile-tex (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (tile-smp (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (obj-buf (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (obj-tex (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (obj-smp (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (mesh-buf (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (mesh-tex (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (mesh-smp (make-array 16 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (16)))
  (inline-bytes (make-array 256 :element-type '(unsigned-byte 8) :initial-element 0)
   :type (simple-array (unsigned-byte 8) (256)))
  (func-table-bind 0 :type (unsigned-byte 64))
  (accel-struct-bind 0 :type (unsigned-byte 64))
  ;; render encoder extended state
  (visibility-mode 0 :type (unsigned-byte 32))
  (visibility-offset 0 :type (unsigned-byte 64))
  (tess-factor-buf 0 :type (unsigned-byte 64))
  (tess-factor-off 0 :type (unsigned-byte 64))
  (tess-factor-stride 0 :type (unsigned-byte 64))
  (tess-factor-scale 1.0 :type single-float)
  (vamp-count 1 :type (unsigned-byte 32))
  (color-att-map 0 :type (unsigned-byte 64))
  ;; synchronisation: fences (32), events (32), barriers
  (fence-signaled 0 :type (unsigned-byte 32))
  (fence-count 0 :type (unsigned-byte 8))
  (event-value (make-array 32 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (32)))
  (event-count 0 :type (unsigned-byte 8))
  (barrier-count 0 :type (unsigned-byte 32))
  (last-after-stages 0 :type (unsigned-byte 64))
  (last-before-stages 0 :type (unsigned-byte 64))
  ;; blits, acceleration structures, sparse mappings, counters and timestamps
  (blit-serial 0 :type (unsigned-byte 32))
  (last-src-obj 0 :type (unsigned-byte 64))
  (last-dst-obj 0 :type (unsigned-byte 64))
  (last-blit-size 0 :type (unsigned-byte 64))
  (last-fill-byte 0 :type (unsigned-byte 8))
  (mipgen-count 0 :type (unsigned-byte 32))
  (accel-build-count 0 :type (unsigned-byte 32))
  (sparse-map-count 0 :type (unsigned-byte 32))
  (timestamp-counter 0 :type (unsigned-byte 64))
  (counter-values (make-array 64 :element-type '(unsigned-byte 64) :initial-element 0)
   :type (simple-array (unsigned-byte 64) (64)))
  ;; residency set state
  (residency-active 0 :type (unsigned-byte 8)))

(defmacro mtl-tag-handle (tag idx) `(logior (ash ,tag 32) ,idx))
(defmacro mtl-handle-index (handle) `(logand ,handle #xFFFFFFFF))

(defun mtl-alloc-handle (mtl tag)
  "allocate a fresh tagged Metal object handle"
  (declare (type mtl-model mtl) (type (unsigned-byte 32) tag))
  (let ((id (mtlm-next-handle mtl)))
    (setf (mtlm-next-handle mtl) (+ id 1))
    (mtl-tag-handle tag id)))

(eval-when (:compile-toplevel :load-toplevel :execute)

  (defparameter *mtl-desc-bridge*
    '(("MTL4RenderPassDescriptor" . "MtlRenderPassDesc")
      ("MTLRenderPassDescriptor" . "MtlRenderPassDesc")
      ("MTL4RenderPipelineDescriptor" . "MtlRenderPipelineDesc")
      ("MTLRenderPipelineDescriptor" . "MtlRenderPipelineDesc")
      ("MTLDepthStencilDescriptor" . "MtlDepthStencilDesc")
      ("MTLSamplerDescriptor" . "MtlSamplerDesc")
      ("MTLTextureDescriptor" . "MtlTextureViewDesc")
      ("dispatch_data_t" . "MtlLibraryDataDesc"))
    "ObjC descriptor class -> flat LP64 :desc bridge struct in layout.lisp")

  (defun mtl-bridge-type (type)
    (or (cdr (assoc type *mtl-desc-bridge* :test #'string=)) type))

  (defun mtl-camel-to-lisp (s)
    (let ((out nil))
      (dotimes (i (length s))
        (let ((c (char s i)))
          (when (and (> i 0) (upper-case-p c)
                     (or (lower-case-p (char s (1- i))) (digit-char-p (char s (1- i)))))
            (push #\- out))
          (push (if (char= c #\:) #\- (char-upcase c)) out)))
      (string-right-trim "-" (coerce (nreverse out) 'string))))

  (defun mtl-lisp-name (name)
    "camelCase name -> LISP-CASE"
    (mtl-camel-to-lisp name))

  (defun mtl-cmd-lisp-name (proto selector)
    "(\"MTL4RenderCommandEncoder\" \"setCullMode:\") -> \"4-RENDER-COMMAND-ENCODER-SET-CULL-MODE\""
    (let* ((p (if (and (>= (length proto) 3) (string= (subseq proto 0 3) "MTL"))
                  (subseq proto 3)
                  proto))
           (ps (let ((out nil))
                 (dotimes (i (length p))
                   (let ((c (char p i)))
                     (when (and (> i 0)
                                (or (and (upper-case-p c)
                                         (or (lower-case-p (char p (1- i))) (digit-char-p (char p (1- i)))))
                                    (and (upper-case-p c) (digit-char-p (char p (1- i))))))
                       (push #\- out))
                     (push (char-upcase c) out)))
                 (coerce (nreverse out) 'string)))
           (ss (mtl-camel-to-lisp selector)))
      (concatenate 'string ps "-" ss
                   (if (and (>= (length selector) 3) (string= (subseq selector 0 3) "set")
                            (search "BufferOffset:" selector))
                       "-ONLY" ""))))

  (defun mtl-sem-fn-name (proto selector)
    (intern (concatenate 'string "MTL/" (mtl-cmd-lisp-name proto selector)) :isa.mtl))

  (defun mtl-param-type (m)
    "the Lisp type of a command parameter's value across the host boundary"
    (let* ((raw (mtlm-type m))
           (ty (and (= (mtlm-ptr m) 0) (not (mtlm-array m))
                    (not (string= raw "MTLResourceID"))
                    (mtl-find-type (mtl-bridge-type raw) nil))))
      (if (or (> (mtlm-ptr m) 0) (mtlm-array m)
              (and ty (member (mtlt-kind ty) '(:struct :desc))))
          '(unsigned-byte 64)
          (if (string= raw "MTLResourceID")
              '(unsigned-byte 64)
              (let ((c (mtl-scalar-class raw 0)))
                (cond ((eq c :float) 'single-float)
                      ((eq c :double) 'double-float)
                      ((eq c :struct) '(unsigned-byte 64))
                      ((eq c :ptr) '(unsigned-byte 64))
                      ((third c) `(signed-byte ,(* 8 (second c))))
                      (t `(unsigned-byte ,(* 8 (second c))))))))))

  (defun mtl-rewrite (body params)
    "BODY with (mtl-in p ...) and (mtl-out p ...) given P's bridged registry type"
    (cond ((atom body) body)
          ((and (member (car body) '(mtl-in mtl-out)) (assoc (second body) params))
           (let* ((m (cdr (assoc (second body) params)))
                  (btype (mtl-bridge-type (mtlm-type m)))
                  (args (cddr body)))
             (if (eq (car body) 'mtl-out)
                 `(mtl-set mtl-mem ,btype (mtl-elt ,btype ,(second body) ,(first args))
                           ,(mtl-rewrite (second args) params))
                 (let ((i (if (or (null args) (keywordp (first args))) 0 (first args)))
                       (path (find-if #'keywordp args)))
                   `(mtl-read mtl-mem ,btype (mtl-elt ,btype ,(second body) ,(mtl-rewrite i params))
                              ,@(and path (list path)))))))
          (t (mapcar (lambda (x) (mtl-rewrite x params)) body)))))

(defmacro defmtl (cmd-spec params &body body)
  (destructuring-bind (proto selector) cmd-spec
    (let* ((cmd (mtl-find-command proto selector))
           (regs (mtlc-params cmd))
           (doc (and (stringp (car body)) (cdr body) (pop body)))
           (options (loop while (and (consp (car body)) (member (caar body) '(:cost :inputs))) collect (pop body)))
           (cost (second (assoc :cost options)))
           (inputs (cdr (assoc :inputs options)))
           (fn (mtl-sem-fn-name (mtlc-proto cmd) (mtlc-selector cmd))))
      (unless (= (length params) (length regs))
        (error "~A.~A takes ~D parameters (~{~A~^ ~}), not ~D"
               (mtlc-proto cmd) (mtlc-selector cmd) (length regs)
               (mapcar #'mtlm-name regs) (length params)))
      (let ((pairs (mapcar #'cons params regs)))
        `(progn
           (eval-when (:compile-toplevel :load-toplevel :execute)
             (setf (mtlc-sem (mtl-find-command ,proto ,selector))
                   (list :params ',params :body ',body :cost ',cost :inputs ',inputs :fn ',fn :doc ,doc
                         :writes (gfx-collect-writes ',body))))
           (defun ,fn (mtl ,@params)
             (declare (type mtl-model mtl)
                      ,@(mapcar (lambda (p) `(type ,(mtl-param-type (cdr p)) ,(car p))) pairs)
                      (ignorable ,@params))
             (let ((mtl-mem (mtlm-arena mtl)) (gfx (mtlm-gfx mtl)))
               (declare (ignorable mtl-mem gfx))
               ,@(mtl-rewrite body pairs)))
           ',fn)))))

(defun mtl-sem-body (proto selector)
  "the semantics of command PROTO.SELECTOR as DEFMTL recorded it: (params . body)"
  (let ((s (mtlc-sem (mtl-find-command proto selector))))
    (cons (getf s :params) (getf s :body))))

(defun mtl-writes (proto selector)
  "the (group field) pairs of the graphics state that command PROTO.SELECTOR assigns"
  (getf (mtlc-sem (mtl-find-command proto selector)) :writes))

;;; ---- canonical enumerations <-> Metal values -------------------------------------------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *mtl-enum-maps* nil "((kind . ((metal-value . code) ...)) ...)")

  (defun mtl-enum-map (kind)
    (or (cdr (assoc kind *mtl-enum-maps*)) (error "no Metal map for ~S" kind)))

  (defun mtl-register-enum-map (kind pairs)
    (setq *mtl-enum-maps* (cons (cons kind pairs) (remove kind *mtl-enum-maps* :key #'car)))
    kind))

(defmacro define-mtl-enum-map (kind &rest specs)
  "SPECS: ((canonical-name \"MTLEnumName\") ...)"
  (let ((pairs nil))
    (dolist (sp specs)
      (push (cons (mtl-find-value (second sp)) (gfx-enum-code kind (first sp))) pairs))
    `(eval-when (:compile-toplevel :load-toplevel :execute)
       (mtl-register-enum-map ',kind ',(nreverse pairs)))))

(defmacro mtl->gfx (kind x)
  "the canonical code of Metal value X of enumeration KIND"
  (let ((m (mtl-enum-map kind)))
    (if (every (lambda (p) (= (car p) (cdr p))) m)
        x
        `(case ,x ,@(mapcar (lambda (p) `(,(car p) ,(cdr p))) m) (otherwise 0)))))

(defmacro gfx->mtl (kind x &optional (default 0))
  "the Metal value of canonical code X of enumeration KIND"
  (let ((m (mtl-enum-map kind)))
    (if (every (lambda (p) (= (car p) (cdr p))) m)
        x
        `(case ,x ,@(mapcar (lambda (p) `(,(cdr p) ,(car p))) m) (otherwise ,default)))))

(defmacro mtl-bool (x) `(b2i (/= ,x 0)))

(define-mtl-enum-map topology
  (point-list "MTLPrimitiveTypePoint")
  (line-list "MTLPrimitiveTypeLine")
  (line-strip "MTLPrimitiveTypeLineStrip")
  (triangle-list "MTLPrimitiveTypeTriangle")
  (triangle-strip "MTLPrimitiveTypeTriangleStrip"))

(defun mtl-topology-class (topo)
  "canonical topology code -> MTLPrimitiveTopologyClass"
  (declare (type u8 topo))
  (cond ((= topo (gfx-code topology point-list))
         (mtl-value MTLPrimitiveTopologyClassPoint))
        ((or (= topo (gfx-code topology line-list))
             (= topo (gfx-code topology line-strip))
             (= topo (gfx-code topology line-loop)))
         (mtl-value MTLPrimitiveTopologyClassLine))
        (t (mtl-value MTLPrimitiveTopologyClassTriangle))))

(define-mtl-enum-map cull-mode
  (none "MTLCullModeNone")
  (front "MTLCullModeFront")
  (back "MTLCullModeBack"))

;; Metal's MTLWinding is opposite canonical front-face: Clockwise=0, CounterClockwise=1
(define-mtl-enum-map front-face
  (clockwise "MTLWindingClockwise")
  (counter-clockwise "MTLWindingCounterClockwise"))

(define-mtl-enum-map polygon-mode
  (fill "MTLTriangleFillModeFill")
  (line "MTLTriangleFillModeLines"))

(define-mtl-enum-map compare-op
  (never "MTLCompareFunctionNever")
  (less "MTLCompareFunctionLess")
  (equal "MTLCompareFunctionEqual")
  (less-or-equal "MTLCompareFunctionLessEqual")
  (greater "MTLCompareFunctionGreater")
  (not-equal "MTLCompareFunctionNotEqual")
  (greater-or-equal "MTLCompareFunctionGreaterEqual")
  (always "MTLCompareFunctionAlways"))

(define-mtl-enum-map stencil-op
  (keep "MTLStencilOperationKeep")
  (zero "MTLStencilOperationZero")
  (replace "MTLStencilOperationReplace")
  (increment-and-clamp "MTLStencilOperationIncrementClamp")
  (decrement-and-clamp "MTLStencilOperationDecrementClamp")
  (invert "MTLStencilOperationInvert")
  (increment-and-wrap "MTLStencilOperationIncrementWrap")
  (decrement-and-wrap "MTLStencilOperationDecrementWrap"))

(define-mtl-enum-map blend-factor
  (zero "MTLBlendFactorZero")
  (one "MTLBlendFactorOne")
  (src-color "MTLBlendFactorSourceColor")
  (one-minus-src-color "MTLBlendFactorOneMinusSourceColor")
  (dst-color "MTLBlendFactorDestinationColor")
  (one-minus-dst-color "MTLBlendFactorOneMinusDestinationColor")
  (src-alpha "MTLBlendFactorSourceAlpha")
  (one-minus-src-alpha "MTLBlendFactorOneMinusSourceAlpha")
  (dst-alpha "MTLBlendFactorDestinationAlpha")
  (one-minus-dst-alpha "MTLBlendFactorOneMinusDestinationAlpha")
  (constant-color "MTLBlendFactorBlendColor")
  (one-minus-constant-color "MTLBlendFactorOneMinusBlendColor")
  (constant-alpha "MTLBlendFactorBlendAlpha")
  (one-minus-constant-alpha "MTLBlendFactorOneMinusBlendAlpha")
  (src-alpha-saturate "MTLBlendFactorSourceAlphaSaturated")
  (src1-color "MTLBlendFactorSource1Color")
  (one-minus-src1-color "MTLBlendFactorOneMinusSource1Color")
  (src1-alpha "MTLBlendFactorSource1Alpha")
  (one-minus-src1-alpha "MTLBlendFactorOneMinusSource1Alpha"))

(define-mtl-enum-map blend-op
  (add "MTLBlendOperationAdd")
  (subtract "MTLBlendOperationSubtract")
  (reverse-subtract "MTLBlendOperationReverseSubtract")
  (min "MTLBlendOperationMin")
  (max "MTLBlendOperationMax"))

(define-mtl-enum-map index-type
  (uint16 "MTLIndexTypeUInt16")
  (uint32 "MTLIndexTypeUInt32"))

(define-mtl-enum-map input-rate
  (vertex "MTLVertexStepFunctionPerVertex")
  (instance "MTLVertexStepFunctionPerInstance")
  (constant "MTLVertexStepFunctionConstant"))

(define-mtl-enum-map address-mode
  (repeat "MTLSamplerAddressModeRepeat")
  (mirrored-repeat "MTLSamplerAddressModeMirrorRepeat")
  (clamp-to-edge "MTLSamplerAddressModeClampToEdge")
  (clamp-to-border "MTLSamplerAddressModeClampToBorderColor")
  (mirror-clamp-to-edge "MTLSamplerAddressModeMirrorClampToEdge"))

(define-mtl-enum-map filter
  (nearest "MTLSamplerMinMagFilterNearest")
  (linear "MTLSamplerMinMagFilterLinear"))

(define-mtl-enum-map mipmap-mode
  (nearest "MTLSamplerMipFilterNearest")
  (linear "MTLSamplerMipFilterLinear")
  (none "MTLSamplerMipFilterNotMipmapped"))

(define-mtl-enum-map component-swizzle
  (zero "MTLTextureSwizzleZero")
  (one "MTLTextureSwizzleOne")
  (r "MTLTextureSwizzleRed")
  (g "MTLTextureSwizzleGreen")
  (b "MTLTextureSwizzleBlue")
  (a "MTLTextureSwizzleAlpha"))

;; Metal's MTLColorWriteMask bits are reversed from canonical R=1, G=2, B=4, A=8:
;; Red=#x8, Green=#x4, Blue=#x2, Alpha=#x1.
(defun gfx->mtl-write-mask (m)
  "canonical write mask (R=1 G=2 B=4 A=8) -> MTLColorWriteMask (Red=8 Green=4 Blue=2 Alpha=1)"
  (declare (type (unsigned-byte 4) m))
  (logior (if (logbitp 0 m) 8 0)
          (if (logbitp 1 m) 4 0)
          (if (logbitp 2 m) 2 0)
          (if (logbitp 3 m) 1 0)))

(defun mtl->gfx-write-mask (m)
  "MTLColorWriteMask (Red=8 Green=4 Blue=2 Alpha=1) -> canonical write mask (R=1 G=2 B=4 A=8)"
  (declare (type (unsigned-byte 64) m))
  (logior (if (logbitp 3 m) 1 0)
          (if (logbitp 2 m) 2 0)
          (if (logbitp 1 m) 4 0)
          (if (logbitp 0 m) 8 0)))

;;; ---- hardware-aware defmodel feature helpers -------------------------------------------------------

(defmacro mtl-storage-mode-for-usage (usage)
  "compile-time MTLStorageMode from defmodel features:
   :transient -> Memoryless when :memoryless-render-targets, else Private;
   :gpu-only  -> Private (TBDR lossless compression);
   :cpu-gpu   -> Shared (Apple Silicon zero-copy unified memory)"
  (ecase usage
    (:transient `(with-model (mtl)
                   (if (model-has :memoryless-render-targets)
                       ,(mtl-find-value "MTLStorageModeMemoryless")
                       ,(mtl-find-value "MTLStorageModePrivate"))))
    (:gpu-only (mtl-find-value "MTLStorageModePrivate"))
    (:cpu-gpu `(with-model (mtl)
                 (if (model-has :unified-memory)
                     ,(mtl-find-value "MTLStorageModeShared")
                     ,(mtl-find-value "MTLStorageModePrivate"))))))

(defmacro mtl-programmable-blending-p ()
  "t when the build's Apple GPU family supports TBDR programmable blending and raster order groups"
  `(with-model (mtl)
     (and (model-has :programmable-blending) (model-has :raster-order-groups) t)))

(defmacro mtl-residency-sets-p ()
  "t when the build's Apple GPU family supports Metal 3/4 MTLResidencySet"
  `(with-model (mtl)
     (and (model-has :residency-sets) t)))
