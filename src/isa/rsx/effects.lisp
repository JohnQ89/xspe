;;;; effects.lisp - declarative RSX method effects (state, memory, caches, queue) and derived order/invalidation/init solver.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Describes each RSX method (NV4097, NV406E, NV0039, NV3062, NV309E, NV308A, NV3089, GCM) by its
;;;; hardware effects in core's shared command-effect vocabulary (src/core/cmdplan.lisp):
;;;;
;;;;   - state   : hardware registers/groups read, written, or clobbered, plus neutral initial values;
;;;;   - memory  : memory domains read or written (:color-mem :depth-mem :vertex-mem :index-mem
;;;;               :texture-mem :fp-mem :host-mem :label-mem :report-mem :notify-mem);
;;;;   - caches  : read caches (:vertex-cache :tex-l2 :fp-cache) and write-back caches
;;;;               (:rop-color :rop-depth), priced from RSX-NV47 (:est clocks in cost.lisp);
;;;;   - queue   : engine queue (:3d :channel :dma :2d :display), scoped batches (SET_BEGIN_END),
;;;;               and scope-forbidden waits/invalidations.
;;;;
;;;; Hardware and model facts captured here (src/isa/rsx/README.md, tests/lv2/, [PSL1GHT]):
;;;;   1. NV4097_SET_OBJECT and every NV4097_SET_CONTEXT_DMA_* (notifies, A, B, colour A..D, zeta,
;;;;      state, vertex A/B, semaphore, report, clip-id, cull-data) must be bound before 3D use;
;;;;      omitting CONTEXT_DMA_A/B with a fragment program hung real hardware [README.md].
;;;;   2. No wait, reference, or semaphore may stand between SET_BEGIN_END(>0) and SET_BEGIN_END(0):
;;;;      a console drew the triangle and never reached REF behind vertex 3 [README.md]; cache
;;;;      invalidations are likewise kept outside SET_BEGIN_END.
;;;;   3. A flip (GCM_FLIP_COMMAND / GCM_FLIP_HEAD) clobbers 3D state on console hardware, so the
;;;;      next draw must re-emit its required 3D context state.
;;;;   4. NV0039 / NV3089 reading a drawn surface flushes :rop-color first (xspe model fix c99189e82;
;;;;      console probes sent WAIT_FOR_IDLE before copies).
;;;;   5. Patching fragment program memory (NV308A_COLOR) between 3D draws drains :3d (WAIT_FOR_IDLE)
;;;;      before writing :fp-mem and reloads :fp-cache (SET_SHADER_PROGRAM) after ([PSL1GHT]).
;;;;   6. Updating :vertex-mem or :texture-mem invalidates :vertex-cache / :tex-l2 at :est clock costs
;;;;      from RSX-NV47 (cost.lisp). Cache-cover cost is exact per hazard (not globally across hazards).
;;;;
;;;; BY HAND (#3422): the method effect table below is written beside DEFMETHOD-RSX and RSX-REG-READS
;;;; rather than derived automatically from the method bodies and pass-host barrier table in cost.lisp.
;;;; Wanted: derive method register reads/writes from DEFMETHOD-RSX and share barrier costs with cost.lisp.

(in-package :isa.rsx)

(eval-when (:compile-toplevel :load-toplevel :execute)

  ;;; ---- Costs read directly from declarative RSX-NV47 cost model (cost.lisp) --------------------------

  (defun rsx-clock-cost (class &optional (fallback 1))
    (let ((e (cost-class-entry 'rsx-nv47 class)))
      (if e (round (cost-rtp e)) fallback)))

  ;;; ---- State resource groups ------------------------------------------------------------------------

  (defparameter *rsx-dma-3d-resources*
    '(:dma-notifies :dma-a :dma-b :dma-color-a :dma-color-b :dma-color-c :dma-color-d
      :dma-zeta :dma-state :dma-vertex-a :dma-vertex-b :dma-semaphore :dma-report
      :dma-clip-id :dma-cull-data)
    "All 15 NV4097 DMA context handles required before 3D memory accesses [README.md, PS3GCMSYS].")

  (defparameter *rsx-3d-neutral-state-resources*
    '(:window-offset :window-clip :clip-depth :color-mask :color-mask-mrt
      :depth-test :depth-mask :stencil-test :blend-enable :alpha-test :logic-op
      :cull-enable :front-face :dither :user-clip :shade-mode :zmin-max
      :vp-timeout :tex-coord-control :vertex-arrays)
    "3D state resources that have safe neutral hardware defaults on a fresh or post-flip context.")

  (defparameter *rsx-3d-draw-goal-resources*
    '(:surface-format :surface-pitch-a :surface-offset-a :surface-pitch-b :surface-pitch-c :surface-pitch-d
      :surface-zeta-offset :surface-pitch-z :surface-target :surface-clip-h :surface-clip-v
      :shader-window :viewport-h :viewport-v :viewport-offset :viewport-scale
      :scissor-h :scissor-v :vp-program :vp-start :vp-input-mask :vp-output-mask
      :fp-program :fp-control)
    "3D state resources that a draw reads (surface, viewport, scissor, VP, FP).")

  (defparameter *rsx-3d-state-resources*
    (append (list :object-3d)
            *rsx-dma-3d-resources*
            *rsx-3d-neutral-state-resources*
            *rsx-3d-draw-goal-resources*
            '(:vp-load :vp-const-load :vp-consts :vtx-attr :vertex-arrays-offset :index-array
              :clear-color :clear-zstencil :clear-rect :batch-topology
              :depth-func :blend-func :blend-eq :alpha-func :cull-face
              :tex-0 :tex-1 :tex-2 :tex-3 :tex-4 :tex-5 :tex-6 :tex-7))
    "All 3D state resources clobbered by a display flip on real PS3 hardware [README.md].")

  (defparameter *rsx-draw-base-reads*
    (append (list :object-3d)
            *rsx-dma-3d-resources*
            *rsx-3d-neutral-state-resources*
            *rsx-3d-draw-goal-resources*)
    "Baseline state resources read by every 3D draw.")

  ;;; ---- Argument-dependent effect resolver -----------------------------------------------------------

  (defun rsx-immediate-attr-index (head idx)
    "Attribute index (0..15) targeted by an immediate SET_VERTEX_DATA*_M method."
    (let ((s (symbol-name head)) (i (or idx 0)))
      (cond ((or (string= s "NV4097_SET_VERTEX_DATA4F_M") (string= s "NV4097_SET_VERTEX_DATA3F_M"))
             (ash i -2))
            ((or (string= s "NV4097_SET_VERTEX_DATA2F_M") (string= s "NV4097_SET_VERTEX_DATA4S_M")
                 (string= s "NV4097_SET_VERTEX_DATA_SCALED4S_M"))
             (ash i -1))
            (t i))))

  (defun rsx-tex-unit-key (idx)
    (let ((u (logand (or idx 0) 15)))
      (case u (0 :tex-0) (1 :tex-1) (2 :tex-2) (3 :tex-3) (4 :tex-4) (5 :tex-5) (6 :tex-6) (7 :tex-7)
        (otherwise (intern (format nil "TEX-~D" u) :keyword)))))

  (defun rsx-resolve-method-effect (isa item base)
    "Refine BASE effect plist for RSX methods whose semantics depend on their argument or element index."
    (declare (ignore isa))
    (let* ((head (cmd-item-head item))
           (idx (cmd-item-index item))
           (args (cmd-item-args item))
           (s (and head (symbol-name head))))
      (cond
        ((null s) base)
        ;; SET_BEGIN_END(prim != 0) opens :batch; SET_BEGIN_END(0) closes :batch
        ((string= s "NV4097_SET_BEGIN_END")
         (let ((v (or (first args) 0)))
           (if (and (integerp v) (= v 0))
               (let ((e (copy-list base)))
                 (setf (getf e :opens) nil (getf e :closes) :batch (getf e :writes) nil (getf e :role-rank) 80)
                 e)
               (let ((e (copy-list base)))
                 (setf (getf e :opens) :batch (getf e :closes) nil (getf e :writes) '(:batch-topology) (getf e :role-rank) 60)
                 e))))
        ;; Immediate vertex writes: attr 0 commits a vertex (reads :vtx-attr + draw state, writes :color-mem);
        ;; non-zero attributes write :vtx-attr and must precede the attr-0 commit of their vertex.
        ((and (> (length s) 22) (string= (subseq s 0 22) "NV4097_SET_VERTEX_DATA")
              (search "_M" s :start2 (- (length s) 2)))
         (let ((attr (rsx-immediate-attr-index head idx))
               (e (copy-list base)))
           (if (= attr 0)
               (setf (getf e :reads) *rsx-draw-base-reads*
                     (getf e :writes) nil
                     (getf e :mem-reads) '(:fp-mem)
                     (getf e :mem-writes) '(:color-mem)
                     (getf e :cache-reads) '(:fp-cache)
                     (getf e :cache-dirties) '(:rop-color)
                     (getf e :inside) :batch
                     (getf e :role-rank) 72)
               (setf (getf e :reads) '(:object-3d)
                     (getf e :writes) '(:vtx-attr)
                     (getf e :mem-reads) nil
                     (getf e :mem-writes) nil
                     (getf e :cache-reads) nil
                     (getf e :cache-dirties) nil
                     (getf e :inside) :batch
                     (getf e :role-rank) 68))
           e))
        ;; CLEAR_SURFACE: colour bits (4..7) read :clear-color & dirty :rop-color;
        ;; depth/stencil bits (0..1) read :clear-zstencil & dirty :rop-depth.
        ((string= s "NV4097_CLEAR_SURFACE")
         (let* ((mask (or (first args) #xF0))
                (has-c (and (integerp mask) (/= (logand mask #xF0) 0)))
                (has-z (and (integerp mask) (/= (logand mask #x03) 0)))
                (e (copy-list base))
                (reads (copy-list (getf e :reads)))
                (mw nil) (cd nil))
           (when has-c (pushnew :clear-color reads) (pushnew :color-mem mw) (pushnew :rop-color cd))
           (when has-z (pushnew :clear-zstencil reads) (pushnew :depth-mem mw) (pushnew :rop-depth cd))
           (setf (getf e :reads) reads (getf e :mem-writes) mw (getf e :cache-dirties) cd)
           e))
        ;; Fragment texture unit registers write their per-unit resource (:tex-0 .. :tex-15)
        ((and (> (length s) 18) (string= (subseq s 0 18) "NV4097_SET_TEXTURE"))
         (let ((e (copy-list base))
               (uk (rsx-tex-unit-key idx)))
           (setf (getf e :writes) (list uk))
           e))
        (t base))))

  ;;; ---- Register :rsx command ISA, caches, and method effects ----------------------------------------

  (define-cmd-isa :rsx
    :resolve-op #'rsx-resolve-method-effect
    :doc "RSX (NV47/G71) FIFO command ISA: state, memory, cache, and queue/scope effects.")

  ;; Hardware caches and write-back buffers
  (define-cmd-cache :rsx :vertex-cache :memory (:vertex-mem :index-mem) :kind :read)
  (define-cmd-cache :rsx :tex-l2       :memory (:texture-mem)           :kind :read)
  (define-cmd-cache :rsx :fp-cache     :memory (:fp-mem)                :kind :read)
  (define-cmd-cache :rsx :rop-color    :memory (:color-mem)             :kind :write)
  (define-cmd-cache :rsx :rop-depth    :memory (:depth-mem)             :kind :write)

  (defun rsx-register-effect (name &rest props)
    "Validate NAME exists in *RSX-METHODS* and register its effects in core's :rsx command ISA."
    (rsx-find-method name)
    (apply #'core::register-cmd-effect :rsx name props))

  ;; 1. 3D Object & DMA context bindings (must precede all 3D memory/program/surface use)
  (rsx-register-effect 'NV4097_SET_OBJECT
    :queue :3d :writes '(:object-3d) :forbids '(:batch) :cost 1 :initial '(#x31337000) :role-rank 5)

  (dolist (entry '((NV4097_SET_CONTEXT_DMA_NOTIFIES  :dma-notifies  #x66604200)
                   (NV4097_SET_CONTEXT_DMA_A         :dma-a         #xFEED0000)
                   (NV4097_SET_CONTEXT_DMA_B         :dma-b         #xFEED0001)
                   (NV4097_SET_CONTEXT_DMA_COLOR_B   :dma-color-b   #xFEED0000)
                   (NV4097_SET_CONTEXT_DMA_STATE     :dma-state     0)
                   (NV4097_SET_CONTEXT_DMA_COLOR_A   :dma-color-a   #xFEED0000)
                   (NV4097_SET_CONTEXT_DMA_ZETA      :dma-zeta      #xFEED0000)
                   (NV4097_SET_CONTEXT_DMA_VERTEX_A  :dma-vertex-a  #xFEED0000)
                   (NV4097_SET_CONTEXT_DMA_VERTEX_B  :dma-vertex-b  #xFEED0001)
                   (NV4097_SET_CONTEXT_DMA_SEMAPHORE :dma-semaphore #x66606660)
                   (NV4097_SET_CONTEXT_DMA_REPORT    :dma-report    #x66626660)
                   (NV4097_SET_CONTEXT_DMA_CLIP_ID   :dma-clip-id   0)
                   (NV4097_SET_CONTEXT_DMA_CULL_DATA :dma-cull-data 0)
                   (NV4097_SET_CONTEXT_DMA_COLOR_C   :dma-color-c   #xFEED0000)
                   (NV4097_SET_CONTEXT_DMA_COLOR_D   :dma-color-d   #xFEED0000)))
    (destructuring-bind (m res init) entry
      (rsx-register-effect m
        :queue :3d :reads '(:object-3d) :writes (list res) :forbids '(:batch)
        :cost (rsx-method-cost m) :initial (list init) :role-rank 10)))

  ;; 2. Render-target surface registers (depend on object & DMA contexts)
  (dolist (entry '((NV4097_SET_SURFACE_FORMAT          (:object-3d)              (:surface-format)      nil)
                   (NV4097_SET_SURFACE_PITCH_A         (:object-3d)              (:surface-pitch-a)     nil)
                   (NV4097_SET_SURFACE_PITCH_B         (:object-3d)              (:surface-pitch-b)     (64))
                   (NV4097_SET_SURFACE_PITCH_C         (:object-3d)              (:surface-pitch-c)     (64))
                   (NV4097_SET_SURFACE_PITCH_D         (:object-3d)              (:surface-pitch-d)     (64))
                   (NV4097_SET_SURFACE_PITCH_Z         (:object-3d)              (:surface-pitch-z)     (64))
                   (NV4097_SET_SURFACE_COLOR_AOFFSET   (:object-3d :dma-color-a) (:surface-offset-a)    nil)
                   (NV4097_SET_SURFACE_COLOR_BOFFSET   (:object-3d :dma-color-b) (:surface-offset-b)    nil)
                   (NV4097_SET_SURFACE_COLOR_COFFSET   (:object-3d :dma-color-c) (:surface-offset-c)    nil)
                   (NV4097_SET_SURFACE_COLOR_DOFFSET   (:object-3d :dma-color-d) (:surface-offset-d)    nil)
                   (NV4097_SET_SURFACE_ZETA_OFFSET     (:object-3d :dma-zeta)    (:surface-zeta-offset) (0))
                   (NV4097_SET_SURFACE_COLOR_TARGET    (:object-3d)              (:surface-target)      (1))
                   (NV4097_SET_SURFACE_CLIP_HORIZONTAL (:object-3d)              (:surface-clip-h)      nil)
                   (NV4097_SET_SURFACE_CLIP_VERTICAL   (:object-3d)              (:surface-clip-v)      nil)
                   (NV4097_SET_SHADER_WINDOW           (:object-3d)              (:shader-window)       nil)
                   (NV4097_SET_CONTROL0                (:object-3d)              (:surface-control0)    (0))))
    (destructuring-bind (m rds wrs init) entry
      (if init
          (rsx-register-effect m :queue :3d :reads rds :writes wrs :forbids '(:batch)
                                 :cost (rsx-method-cost m) :initial init :role-rank 20)
          (rsx-register-effect m :queue :3d :reads rds :writes wrs :forbids '(:batch)
                                 :cost (rsx-method-cost m) :role-rank 20))))

  ;; 3. Viewport, scissor, window offset, clip, and window-clip rectangles
  (rsx-register-effect 'NV4097_SET_WINDOW_OFFSET
    :queue :3d :reads '(:object-3d) :writes '(:window-offset) :forbids '(:batch) :cost 1 :initial '(0) :role-rank 22)
  (rsx-register-effect 'NV4097_SET_VIEWPORT_HORIZONTAL
    :queue :3d :reads '(:object-3d) :writes '(:viewport-h) :forbids '(:batch) :cost 1 :role-rank 24)
  (rsx-register-effect 'NV4097_SET_VIEWPORT_VERTICAL
    :queue :3d :reads '(:object-3d) :writes '(:viewport-v) :forbids '(:batch) :cost 1 :role-rank 24)
  (rsx-register-effect 'NV4097_SET_VIEWPORT_OFFSET
    :queue :3d :reads '(:object-3d) :writes '(:viewport-offset) :forbids '(:batch) :cost 1 :role-rank 24)
  (rsx-register-effect 'NV4097_SET_VIEWPORT_SCALE
    :queue :3d :reads '(:object-3d) :writes '(:viewport-scale) :forbids '(:batch) :cost 1 :role-rank 24)
  (rsx-register-effect 'NV4097_SET_SCISSOR_HORIZONTAL
    :queue :3d :reads '(:object-3d) :writes '(:scissor-h) :forbids '(:batch) :cost 1 :role-rank 24)
  (rsx-register-effect 'NV4097_SET_SCISSOR_VERTICAL
    :queue :3d :reads '(:object-3d) :writes '(:scissor-v) :forbids '(:batch) :cost 1 :role-rank 24)
  (rsx-register-effect 'NV4097_SET_CLIP_MIN
    :queue :3d :reads '(:object-3d) :writes '(:clip-depth) :forbids '(:batch) :cost 1
    :initial-items '((NV4097_SET_CLIP_MIN 0.0) (NV4097_SET_CLIP_MAX 1.0)) :role-rank 24)
  (rsx-register-effect 'NV4097_SET_CLIP_MAX
    :queue :3d :reads '(:object-3d) :writes '(:clip-depth) :forbids '(:batch) :cost 1 :role-rank 24)
  (rsx-register-effect 'NV4097_SET_WINDOW_CLIP_HORIZONTAL
    :queue :3d :reads '(:object-3d) :writes '(:window-clip) :forbids '(:batch) :cost 1
    :initial-items (loop for i below 8
                         append (list (list (list 'NV4097_SET_WINDOW_CLIP_HORIZONTAL i) (ash 4095 16))
                                      (list (list 'NV4097_SET_WINDOW_CLIP_VERTICAL i) (ash 4095 16))))
    :role-rank 26)
  (rsx-register-effect 'NV4097_SET_WINDOW_CLIP_VERTICAL
    :queue :3d :reads '(:object-3d) :writes '(:window-clip) :forbids '(:batch) :cost 1 :role-rank 26)

  ;; 4. Fixed-function raster, depth, stencil, blend, alpha, logic-op, colour mask (with neutral defaults)
  (dolist (entry '((NV4097_SET_COLOR_MASK              :color-mask      #x01010101)
                   (NV4097_SET_COLOR_MASK_MRT          :color-mask-mrt  0)
                   (NV4097_SET_DEPTH_TEST_ENABLE       :depth-test      0)
                   (NV4097_SET_DEPTH_MASK              :depth-mask      0)
                   (NV4097_SET_DEPTH_FUNC              :depth-func      #x201)
                   (NV4097_SET_STENCIL_TEST_ENABLE     :stencil-test    0)
                   (NV4097_SET_STENCIL_FUNC            :stencil-func    #x207)
                   (NV4097_SET_STENCIL_FUNC_REF        :stencil-func    0)
                   (NV4097_SET_STENCIL_FUNC_MASK       :stencil-func    #xFF)
                   (NV4097_SET_STENCIL_MASK            :stencil-func    #xFF)
                   (NV4097_SET_STENCIL_OP_FAIL         :stencil-func    #x1E00)
                   (NV4097_SET_STENCIL_OP_ZFAIL        :stencil-func    #x1E00)
                   (NV4097_SET_STENCIL_OP_ZPASS        :stencil-func    #x1E00)
                   (NV4097_SET_POLY_OFFSET_FILL_ENABLE :poly-offset     0)
                   (NV4097_SET_POLYGON_OFFSET_SCALE_FACTOR :poly-offset 0)
                   (NV4097_SET_POLYGON_OFFSET_BIAS     :poly-offset     0)
                   (NV4097_SET_BLEND_ENABLE            :blend-enable    0)
                   (NV4097_SET_BLEND_FUNC_SFACTOR      :blend-func      #x00010001)
                   (NV4097_SET_BLEND_FUNC_DFACTOR      :blend-func      0)
                   (NV4097_SET_BLEND_EQUATION          :blend-eq        #x80068006)
                   (NV4097_SET_BLEND_COLOR             :blend-color     0)
                   (NV4097_SET_ALPHA_TEST_ENABLE       :alpha-test      0)
                   (NV4097_SET_ALPHA_FUNC              :alpha-func      #x207)
                   (NV4097_SET_ALPHA_REF               :alpha-func      0)
                   (NV4097_SET_LOGIC_OP_ENABLE         :logic-op        0)
                   (NV4097_SET_LOGIC_OP                :logic-op        #x1503)
                   (NV4097_SET_CULL_FACE_ENABLE        :cull-enable     0)
                   (NV4097_SET_CULL_FACE               :cull-face       #x405)
                   (NV4097_SET_FRONT_FACE              :front-face      #x901)
                   (NV4097_SET_DITHER_ENABLE           :dither          0)
                   (NV4097_SET_USER_CLIP_PLANE_CONTROL :user-clip       0)
                   (NV4097_SET_SHADE_MODE              :shade-mode      #x1D01)
                   (NV4097_SET_ZMIN_MAX_CONTROL        :zmin-max        #x10)
                   (NV4097_SET_TRANSFORM_TIMEOUT       :vp-timeout      #x0020FFFF)
                   (NV4097_SET_TEX_COORD_CONTROL       :tex-coord-control 0)))
    (destructuring-bind (m res init) entry
      (rsx-register-effect m
        :queue :3d :reads '(:object-3d) :writes (list res) :forbids '(:batch)
        :cost (rsx-method-cost m)
        :initial-items (if (eq m 'NV4097_SET_TEX_COORD_CONTROL)
                           (list (list (list m 0) init))
                           (list (list m init)))
        :role-rank 30)))

  ;; 5. Vertex and fragment programs and constants (explicit cursor dependencies!)
  (rsx-register-effect 'NV4097_SET_TRANSFORM_PROGRAM_LOAD
    :queue :3d :reads '(:object-3d) :writes '(:vp-load) :forbids '(:batch) :cost 1 :initial '(0) :role-rank 34)
  (rsx-register-effect 'NV4097_SET_TRANSFORM_PROGRAM_START
    :queue :3d :reads '(:object-3d) :writes '(:vp-start) :forbids '(:batch) :cost 1 :initial '(0) :role-rank 34)
  (rsx-register-effect 'NV4097_SET_TRANSFORM_PROGRAM
    :queue :3d :reads '(:object-3d :vp-load) :writes '(:vp-load :vp-program) :forbids '(:batch) :cost 8 :role-rank 36)
  (rsx-register-effect 'NV4097_SET_TRANSFORM_CONSTANT_LOAD
    :queue :3d :reads '(:object-3d) :writes '(:vp-const-load) :forbids '(:batch) :cost 1 :initial '(0) :role-rank 34)
  (rsx-register-effect 'NV4097_SET_TRANSFORM_CONSTANT
    :queue :3d :reads '(:object-3d :vp-const-load) :writes '(:vp-consts) :forbids '(:batch) :cost 2 :role-rank 36)
  (rsx-register-effect 'NV4097_SET_VERTEX_ATTRIB_INPUT_MASK
    :queue :3d :reads '(:object-3d) :writes '(:vp-input-mask) :forbids '(:batch) :cost 1 :role-rank 38)
  (rsx-register-effect 'NV4097_SET_VERTEX_ATTRIB_OUTPUT_MASK
    :queue :3d :reads '(:object-3d) :writes '(:vp-output-mask) :forbids '(:batch) :cost 1 :role-rank 38)

  (rsx-register-effect 'NV4097_SET_SHADER_PROGRAM
    :queue :3d :reads '(:object-3d :dma-a :dma-b) :writes '(:fp-program)
    :cache-invalidates '(:fp-cache) :forbids '(:batch)
    :cost (rsx-method-cost 'NV4097_SET_SHADER_PROGRAM)
    :barrier-args '(:rsx-reload-fp) :barrier-p t :role-rank 40)
  (rsx-register-effect 'NV4097_SET_SHADER_CONTROL
    :queue :3d :reads '(:object-3d :fp-program) :writes '(:fp-control) :forbids '(:batch) :cost 1 :role-rank 42)
  (rsx-register-effect 'NV4097_SET_SHADER_PACKER
    :queue :3d :reads '(:object-3d) :writes '(:fp-packer) :forbids '(:batch) :cost 1 :initial '(0) :role-rank 42)

  ;; 6. Vertex arrays, index arrays, and textures
  (rsx-register-effect 'NV4097_SET_VERTEX_DATA_ARRAY_FORMAT
    :queue :3d :reads '(:object-3d) :writes '(:vertex-arrays) :forbids '(:batch) :cost 1
    :initial-items (loop for i below 16 collect (list (list 'NV4097_SET_VERTEX_DATA_ARRAY_FORMAT i) 2))
    :role-rank 44)
  (rsx-register-effect 'NV4097_SET_VERTEX_DATA_ARRAY_OFFSET
    :queue :3d :reads '(:object-3d :dma-vertex-a :dma-vertex-b) :writes '(:vertex-arrays-offset)
    :forbids '(:batch) :cost 2 :role-rank 44)
  (rsx-register-effect 'NV4097_SET_VERTEX_DATA_BASE_OFFSET
    :queue :3d :reads '(:object-3d) :writes '(:vertex-arrays-base) :forbids '(:batch) :cost 1 :initial '(0) :role-rank 44)
  (rsx-register-effect 'NV4097_SET_VERTEX_DATA_BASE_INDEX
    :queue :3d :reads '(:object-3d) :writes '(:vertex-arrays-base-idx) :forbids '(:batch) :cost 1 :initial '(0) :role-rank 44)
  (rsx-register-effect 'NV4097_SET_INDEX_ARRAY_ADDRESS
    :queue :3d :reads '(:object-3d :dma-a :dma-b) :writes '(:index-array) :forbids '(:batch) :cost 2 :role-rank 44)
  (rsx-register-effect 'NV4097_SET_INDEX_ARRAY_DMA
    :queue :3d :reads '(:object-3d :dma-a :dma-b) :writes '(:index-array) :forbids '(:batch) :cost 2 :role-rank 44)

  (dolist (m '(NV4097_SET_TEXTURE_OFFSET NV4097_SET_TEXTURE_FORMAT NV4097_SET_TEXTURE_ADDRESS
               NV4097_SET_TEXTURE_CONTROL0 NV4097_SET_TEXTURE_CONTROL1 NV4097_SET_TEXTURE_FILTER
               NV4097_SET_TEXTURE_IMAGE_RECT NV4097_SET_TEXTURE_BORDER_COLOR
               NV4097_SET_TEXTURE_CONTROL2 NV4097_SET_TEXTURE_CONTROL3))
    (rsx-register-effect m
      :queue :3d :reads '(:object-3d :dma-a :dma-b) :writes '(:tex-0) :forbids '(:batch)
      :cost (rsx-method-cost m) :role-rank 46))

  ;; 7. Cache invalidations, pipeline flushes, and barriers (priced from RSX-NV47!)
  (rsx-register-effect 'NV4097_INVALIDATE_VERTEX_CACHE_FILE
    :queue :3d :reads '(:object-3d) :cache-invalidates '(:vertex-cache) :forbids '(:batch)
    :cost (rsx-clock-cost :vtx-inv 40) :barrier-args '(0) :barrier-p t :role-rank 52)
  (rsx-register-effect 'NV4097_INVALIDATE_VERTEX_FILE
    :queue :3d :reads '(:object-3d) :cache-invalidates '(:vertex-cache) :forbids '(:batch)
    :cost (rsx-clock-cost :vtx-inv 40) :barrier-args '(0) :barrier-p nil :role-rank 52)
  (rsx-register-effect 'NV4097_INVALIDATE_L2
    :queue :3d :reads '(:object-3d) :cache-invalidates '(:tex-l2) :forbids '(:batch)
    :cost (rsx-clock-cost :tex-inv 60) :barrier-args '(1) :barrier-p t :role-rank 52)
  (rsx-register-effect 'NV4097_INVALIDATE_ZCULL
    :queue :3d :reads '(:object-3d) :forbids '(:batch)
    :cost (rsx-clock-cost :zcull-inv 80) :barrier-p nil :role-rank 52)
  (rsx-register-effect 'NV4097_ZCULL_SYNC
    :queue :3d :reads '(:object-3d) :cache-flushes '(:rop-depth) :forbids '(:batch)
    :cost (rsx-clock-cost :zcull-inv 80) :barrier-args '(0) :barrier-p t :role-rank 52)
  (rsx-register-effect 'NV4097_TEXTURE_READ_SEMAPHORE_RELEASE
    :queue :3d :reads '(:object-3d :dma-semaphore :sem-4097-offset) :mem-writes '(:label-mem)
    :forbids '(:batch) :post-op t
    :cost (rsx-clock-cost :sem-release 200) :barrier-p nil :role-rank 85)
  (rsx-register-effect 'NV4097_BACK_END_WRITE_SEMAPHORE_RELEASE
    :queue :3d :reads '(:object-3d :dma-semaphore :sem-4097-offset) :mem-writes '(:label-mem)
    :cache-flushes '(:rop-color :rop-depth) :forbids '(:batch) :post-op t
    :cost (rsx-clock-cost :sem-release 200) :barrier-p nil :role-rank 85)
  (rsx-register-effect 'NV4097_WAIT_FOR_IDLE
    :queue :3d :reads '(:object-3d)
    :cache-flushes '(:rop-color :rop-depth) :drains '(:3d :2d :dma)
    :forbids '(:batch) :cost (rsx-clock-cost :wait-idle 6000) :barrier-args '(0) :barrier-p t :role-rank 86)

  ;; 8. Clears, draws, and immediate vertex methods
  (rsx-register-effect 'NV4097_SET_COLOR_CLEAR_VALUE
    :queue :3d :reads '(:object-3d) :writes '(:clear-color) :forbids '(:batch) :cost 1 :role-rank 48)
  (rsx-register-effect 'NV4097_SET_ZSTENCIL_CLEAR_VALUE
    :queue :3d :reads '(:object-3d) :writes '(:clear-zstencil) :forbids '(:batch) :cost 1 :role-rank 48)
  (rsx-register-effect 'NV4097_SET_CLEAR_RECT_HORIZONTAL
    :queue :3d :reads '(:object-3d) :writes '(:clear-rect) :forbids '(:batch) :cost 1 :role-rank 48)
  (rsx-register-effect 'NV4097_SET_CLEAR_RECT_VERTICAL
    :queue :3d :reads '(:object-3d) :writes '(:clear-rect) :forbids '(:batch) :cost 1 :role-rank 48)
  (rsx-register-effect 'NV4097_CLEAR_SURFACE
    :queue :3d
    :reads (append (list :object-3d :dma-color-a :dma-zeta)
                   '(:surface-format :surface-pitch-a :surface-offset-a :surface-target
                     :surface-clip-h :surface-clip-v :scissor-h :scissor-v))
    :mem-writes '(:color-mem) :cache-dirties '(:rop-color)
    :forbids '(:batch) :cost 4 :role-rank 56)

  (rsx-register-effect 'NV4097_SET_BEGIN_END
    :queue :3d :reads '(:object-3d) :writes '(:batch-topology) :opens :batch :cost 1 :role-rank 60)

  (rsx-register-effect 'NV4097_DRAW_ARRAYS
    :queue :3d
    :reads (append *rsx-draw-base-reads* '(:vertex-arrays-offset))
    :mem-reads '(:vertex-mem :fp-mem) :mem-writes '(:color-mem)
    :cache-reads '(:vertex-cache :fp-cache) :cache-dirties '(:rop-color)
    :inside :batch :cost 4 :role-rank 70)

  (rsx-register-effect 'NV4097_DRAW_INDEX_ARRAY
    :queue :3d
    :reads (append *rsx-draw-base-reads* '(:vertex-arrays-offset :index-array))
    :mem-reads '(:vertex-mem :index-mem :fp-mem) :mem-writes '(:color-mem)
    :cache-reads '(:vertex-cache :fp-cache) :cache-dirties '(:rop-color)
    :inside :batch :cost 4 :role-rank 70)

  (dolist (m '(NV4097_SET_VERTEX_DATA1F_M NV4097_SET_VERTEX_DATA2F_M NV4097_SET_VERTEX_DATA3F_M
               NV4097_SET_VERTEX_DATA4F_M NV4097_SET_VERTEX_DATA2S_M NV4097_SET_VERTEX_DATA4S_M
               NV4097_SET_VERTEX_DATA_SCALED4S_M NV4097_SET_VERTEX_DATA4UB_M))
    (rsx-register-effect m :queue :3d :reads '(:object-3d) :inside :batch :cost 1 :role-rank 70))

  (rsx-register-effect 'NV4097_INLINE_ARRAY
    :queue :3d :reads *rsx-draw-base-reads* :mem-reads '(:fp-mem) :mem-writes '(:color-mem)
    :cache-reads '(:fp-cache) :cache-dirties '(:rop-color) :inside :batch :cost 2 :role-rank 70)
  (rsx-register-effect 'NV4097_ARRAY_ELEMENT16
    :queue :3d :reads (append *rsx-draw-base-reads* '(:vertex-arrays-offset))
    :mem-reads '(:vertex-mem :fp-mem) :mem-writes '(:color-mem)
    :cache-reads '(:vertex-cache :fp-cache) :cache-dirties '(:rop-color) :inside :batch :cost 2 :role-rank 70)
  (rsx-register-effect 'NV4097_ARRAY_ELEMENT32
    :queue :3d :reads (append *rsx-draw-base-reads* '(:vertex-arrays-offset))
    :mem-reads '(:vertex-mem :fp-mem) :mem-writes '(:color-mem)
    :cache-reads '(:vertex-cache :fp-cache) :cache-dirties '(:rop-color) :inside :batch :cost 2 :role-rank 70)

  ;; 9. NV0039 memory-to-memory DMA engine
  (rsx-register-effect 'NV0039_SET_OBJECT
    :queue :dma :writes '(:object-0039) :forbids '(:batch) :cost 1 :initial '(#x31337303) :role-rank 6)
  (rsx-register-effect 'NV0039_SET_CONTEXT_DMA_BUFFER_IN
    :queue :dma :reads '(:object-0039) :writes '(:dma-0039-in) :forbids '(:batch) :cost 2 :role-rank 12)
  (rsx-register-effect 'NV0039_SET_CONTEXT_DMA_BUFFER_OUT
    :queue :dma :reads '(:object-0039) :writes '(:dma-0039-out) :forbids '(:batch) :cost 2 :role-rank 12)
  (dolist (m '(NV0039_OFFSET_IN NV0039_OFFSET_OUT NV0039_PITCH_IN NV0039_PITCH_OUT
               NV0039_LINE_LENGTH_IN NV0039_LINE_COUNT NV0039_FORMAT))
    (rsx-register-effect m
      :queue :dma :reads '(:object-0039 :dma-0039-in :dma-0039-out) :writes '(:dma-0039-cfg)
      :forbids '(:batch) :cost 1 :role-rank 50))
  (rsx-register-effect 'NV0039_BUFFER_NOTIFY
    :queue :dma :reads '(:object-0039 :dma-0039-in :dma-0039-out :dma-0039-cfg)
    :mem-reads '(:color-mem) :mem-writes '(:host-mem)
    :forbids '(:batch) :cost 3 :role-rank 58)

  ;; 10. NV3062 / NV309E / NV308A / NV3089 2D surface & CPU-to-VRAM upload / blit engines
  (rsx-register-effect 'NV3062_SET_OBJECT
    :queue :2d :writes '(:object-3062) :forbids '(:batch) :cost 1 :initial '(#x313371C3) :role-rank 6)
  (dolist (m '(NV3062_SET_CONTEXT_DMA_IMAGE_DESTIN NV3062_SET_OFFSET_DESTIN
               NV3062_SET_COLOR_FORMAT NV3062_SET_PITCH NV309E_SET_CONTEXT_DMA_IMAGE
               NV309E_SET_FORMAT NV309E_SET_OFFSET))
    (rsx-register-effect m :queue :2d :writes '(:surf-2d-dst) :forbids '(:batch) :cost 1 :role-rank 46))
  (dolist (m '(NV308A_POINT NV308A_SIZE_OUT NV308A_SIZE_IN NV308A_SET_COLOR_FORMAT NV308A_SET_OPERATION
               NV308A_SET_CONTEXT_SURFACE))
    (rsx-register-effect m :queue :2d :writes '(:cpu-img-cfg) :forbids '(:batch) :cost 1 :role-rank 48))
  (rsx-register-effect 'NV308A_COLOR
    :queue :2d :reads '(:surf-2d-dst :cpu-img-cfg) :mem-writes '(:fp-mem)
    :forbids '(:batch) :cost 3 :role-rank 58)
  (dolist (m '(NV3089_SET_CONTEXT_DMA_IMAGE NV3089_SET_CONTEXT_SURFACE NV3089_SET_COLOR_FORMAT
               NV3089_SET_OPERATION NV3089_CLIP_POINT NV3089_CLIP_SIZE NV3089_IMAGE_OUT_POINT
               NV3089_IMAGE_OUT_SIZE NV3089_DS_DX NV3089_DT_DY NV3089_IMAGE_IN_SIZE
               NV3089_IMAGE_IN_FORMAT NV3089_IMAGE_IN_OFFSET))
    (rsx-register-effect m :queue :2d :writes '(:blit-2d-cfg) :forbids '(:batch) :cost 1 :role-rank 48))
  (rsx-register-effect 'NV3089_IMAGE_IN
    :queue :2d :reads '(:surf-2d-dst :blit-2d-cfg) :mem-reads '(:color-mem) :mem-writes '(:texture-mem)
    :forbids '(:batch) :cost 3 :role-rank 58)

  ;; 11. NV406E channel sync & GCM display flips (flips clobber 3D state on PS3 hardware!)
  (rsx-register-effect 'NV406E_SET_CONTEXT_DMA_SEMAPHORE
    :queue :channel :writes '(:sem-406e-dma) :forbids '(:batch) :cost 2 :role-rank 12)
  (rsx-register-effect 'NV406E_SEMAPHORE_OFFSET
    :queue :channel :writes '(:sem-406e-offset) :forbids '(:batch) :cost 1 :role-rank 48)
  (rsx-register-effect 'NV406E_SEMAPHORE_ACQUIRE
    :queue :channel :reads '(:sem-406e-dma :sem-406e-offset) :mem-reads '(:label-mem)
    :drains '(:display :channel) :forbids '(:batch) :barrier-p nil :cost 26 :role-rank 88)
  (rsx-register-effect 'NV406E_SEMAPHORE_RELEASE
    :queue :channel :reads '(:sem-406e-dma :sem-406e-offset) :mem-writes '(:label-mem)
    :forbids '(:batch) :post-op t :cost 26 :role-rank 88)
  (rsx-register-effect 'NV406E_SET_REFERENCE
    :queue :channel :mem-writes '(:label-mem) :forbids '(:batch) :post-op t :cost 26 :role-rank 90)
  (rsx-register-effect 'NV4097_SET_SEMAPHORE_OFFSET
    :queue :3d :reads '(:object-3d) :writes '(:sem-4097-offset) :forbids '(:batch) :cost 1 :role-rank 48)

  (dolist (m '(GCM_FLIP_COMMAND GCM_FLIP_HEAD))
    (rsx-register-effect m
      :queue :display :mem-reads '(:color-mem) :forbids '(:batch)
      :clobbers *rsx-3d-state-resources* :cost 50 :role-rank 95))

  ;;; ---- RSX solver helpers over core's cmdplan -------------------------------------------------------

  (defun rsx-method-effects (name)
    "Declared effect specification for RSX method NAME (cmd-effect-spec in :rsx), plus body writes/reg-reads."
    (let ((spec (cmd-effect-of :rsx name))
          (m (rsx-find-method name)))
      (list :name (rmi-name m)
            :spec spec
            :gfx-writes (rmi-writes m)
            :reg-reads (rmi-reg-reads m))))

  (defun rsx-expand-packed-item (item)
    "Expand an incrementing multi-argument RSX-ASSEMBLE item (e.g. (NV4097_SET_CONTEXT_DMA_A v0 v1 ...))
     into individual per-method items so the effect solver can inspect and order each register write.
     Leaves single-word items, arrayed multi-word writes (like SET_TRANSFORM_PROGRAM), :ni, and tagged ops intact."
    (if (or (cmd-tagged-p item) (not (consp item)) (keywordp (car item)))
        (list item)
        (let* ((head (cmd-item-head item))
               (idx (cmd-item-index item))
               (args (cmd-item-args item))
               (m (rsx-find-method head nil)))
          (if (or (null m) (<= (length args) 1) (> (rmi-count m) 1))
              (list item)
              (let ((base (+ (rmi-base m) (* (or idx 0) (rmi-stride m))))
                    (out nil))
                (loop for a in args for k from 0 do
                  (let ((at (+ base (* 4 k))))
                    (multiple-value-bind (m2 i2) (rsx-method-at at)
                      (push (if (and m2 (> (rmi-count m2) 1))
                                (list (list (rmi-name m2) i2) a)
                                (list (if m2 (rmi-name m2) at) a))
                            out))))
                (nreverse out))))))

  (defun rsx-expand-items (items)
    (loop for it in items append (rsx-expand-packed-item it)))

  (defun rsx-fill-fp-reloads (items initial-fp)
    "Replace any synthesized (NV4097_SET_SHADER_PROGRAM :rsx-reload-fp) with the last bound FP word."
    (let ((fp initial-fp) (out nil))
      (dolist (it items (values (nreverse out) fp))
        (let ((head (cmd-item-head it)) (args (cmd-item-args it)))
          (cond
            ((and head (string= (symbol-name head) "NV4097_SET_SHADER_PROGRAM")
                  (eq (first args) :rsx-reload-fp))
             (unless fp
               (error "rsx-plan: cannot reload fragment program cache without a prior NV4097_SET_SHADER_PROGRAM"))
             (push (list 'NV4097_SET_SHADER_PROGRAM fp) out))
            ((and head (string= (symbol-name head) "NV4097_SET_SHADER_PROGRAM"))
             (setq fp (first args))
             (push it out))
            (t (push it out)))))))

  (defun rsx-nv0039-domains (dma-in dma-out)
    "Derive NV0039_BUFFER_NOTIFY memory read/write domains from DMA handles (#xFEED0000 local, #xFEED0001 main).
     -> (values mem-reads mem-writes) or (values nil nil) when unknown."
    (let ((in-local (eql dma-in #xFEED0000))
          (in-main  (eql dma-in #xFEED0001))
          (out-local (eql dma-out #xFEED0000))
          (out-main  (eql dma-out #xFEED0001)))
      (cond
        ((and in-local out-main)  (values '(:color-mem) '(:host-mem)))
        ((and in-main out-local)  (values '(:host-mem) '(:texture-mem :vertex-mem :fp-mem)))
        ((and in-local out-local) (values '(:color-mem :texture-mem) '(:color-mem :texture-mem)))
        ((and in-main out-main)   (values '(:host-mem) '(:host-mem)))
        (t (values nil nil)))))

  (defun rsx-annotate-stage-draws (items ctx)
    "Reflect active cross-stage and in-stage modes (texture units, depth, blend, VP constants,
     optional raster state written in-stage, and NV0039 DMA transfer domains) on untagged items."
    (let* ((props (copy-list (core::cmd-ctx-props ctx)))
           (tex-units (copy-list (getf props :tex-units)))
           (has-vp-c (or (getf props :vp-consts-active)
                         (member :vp-consts (cmd-ctx-known ctx))))
           (has-depth (or (getf props :depth-active) nil))
           (has-blend (or (getf props :blend-active) nil))
           (dma-in (getf props :dma-0039-in-val))
           (dma-out (getf props :dma-0039-out-val))
           (stage-extra-reads nil)
           (has-vtx-attr nil))
      ;; Scan stage items for mode enables, texture units, optional state mutations, and NV0039 DMA handles
      (dolist (it items)
        (let* ((h (cmd-item-head it))
               (nm (and h (symbol-name h)))
               (a (cmd-item-args it))
               (idx (cmd-item-index it)))
          (when nm
            (cond
              ((search "SET_TEXTURE_" nm)
               (pushnew (rsx-tex-unit-key (or idx 0)) tex-units))
              ((string= nm "NV4097_SET_TRANSFORM_CONSTANT")
               (setq has-vp-c t))
              ((or (string= nm "NV4097_SET_DEPTH_TEST_ENABLE") (string= nm "NV4097_SET_DEPTH_MASK"))
               (when (integerp (first a))
                 (if (/= (first a) 0) (setq has-depth t) (setq has-depth nil))))
              ((string= nm "NV4097_SET_BLEND_ENABLE")
               (when (integerp (first a))
                 (if (/= (first a) 0) (setq has-blend t) (setq has-blend nil))))
              ((string= nm "NV0039_SET_CONTEXT_DMA_BUFFER_IN")
               (when (integerp (first a)) (setq dma-in (first a))))
              ((string= nm "NV0039_SET_CONTEXT_DMA_BUFFER_OUT")
               (when (integerp (first a)) (setq dma-out (first a))))
              ((member nm '("NV4097_SET_CULL_FACE" "NV4097_SET_ALPHA_FUNC" "NV4097_SET_ALPHA_REF"
                            "NV4097_SET_BLEND_COLOR" "NV4097_SET_STENCIL_FUNC" "NV4097_SET_STENCIL_FUNC_REF"
                            "NV4097_SET_STENCIL_FUNC_MASK" "NV4097_SET_STENCIL_MASK"
                            "NV4097_SET_STENCIL_OP_FAIL" "NV4097_SET_STENCIL_OP_ZFAIL"
                            "NV4097_SET_STENCIL_OP_ZPASS" "NV4097_SET_POLY_OFFSET_FILL_ENABLE"
                            "NV4097_SET_POLYGON_OFFSET_SCALE_FACTOR" "NV4097_SET_POLYGON_OFFSET_BIAS")
                       :test #'string=)
               (let ((eff (core::cmd-resolve-item (cmd-isa :rsx) it)))
                 (dolist (w (getf eff :writes)) (pushnew w stage-extra-reads))))
              ((and (> (length nm) 22)
                    (string= (subseq nm 0 22) "NV4097_SET_VERTEX_DATA")
                    (search "_M" nm :start2 (- (length nm) 2))
                    (/= (rsx-immediate-attr-index h idx) 0))
               (setq has-vtx-attr t))))))
      (let* ((isa (cmd-isa :rsx))
             (annotated
               (mapcar (lambda (it)
                         (let* ((h (cmd-item-head it))
                                (nm (and h (symbol-name h))))
                           (cond
                             ((and nm (not (cmd-tagged-p it)) (string= nm "NV0039_BUFFER_NOTIFY"))
                              (multiple-value-bind (mr mw) (rsx-nv0039-domains dma-in dma-out)
                                (unless (or mr mw)
                                  (error "rsx-plan: untagged NV0039_BUFFER_NOTIFY with unknown DMA handles (in=~S out=~S); bind NV0039_SET_CONTEXT_DMA_BUFFER_IN/OUT or tag with cmd-tagged"
                                         dma-in dma-out))
                                (cmd-tagged it :mem-reads mr :mem-writes mw)))
                             ((and nm (not (cmd-tagged-p it))
                                   (or tex-units has-vp-c has-depth has-blend has-vtx-attr stage-extra-reads)
                                   (or (string= nm "NV4097_DRAW_ARRAYS")
                                       (string= nm "NV4097_DRAW_INDEX_ARRAY")
                                       (and (search "SET_VERTEX_DATA" nm)
                                            (search "_M" nm)
                                            (= (rsx-immediate-attr-index h (cmd-item-index it)) 0))))
                              (let* ((eff (core::cmd-resolve-item isa it))
                                     (rds (copy-list (getf eff :reads)))
                                     (mr (copy-list (getf eff :mem-reads)))
                                     (mw (copy-list (getf eff :mem-writes)))
                                     (cr (copy-list (getf eff :cache-reads)))
                                     (cd (copy-list (getf eff :cache-dirties))))
                                (dolist (tu tex-units) (pushnew tu rds))
                                (when tex-units (pushnew :texture-mem mr) (pushnew :tex-l2 cr))
                                (when has-vp-c (pushnew :vp-consts rds))
                                (when has-depth
                                  (pushnew :depth-func rds) (pushnew :depth-mem mr)
                                  (pushnew :depth-mem mw) (pushnew :rop-depth cd))
                                (when has-blend
                                  (pushnew :blend-func rds) (pushnew :blend-eq rds))
                                (dolist (er stage-extra-reads) (pushnew er rds))
                                (when (and has-vtx-attr (search "SET_VERTEX_DATA" nm))
                                  (pushnew :vtx-attr rds))
                                (cmd-tagged it :reads rds :mem-reads mr :mem-writes mw
                                               :cache-reads cr :cache-dirties cd)))
                             (t it))))
                       items)))
        ;; Persist tracked mode flags on CTX (clobbered if this stage flips!)
        (let ((flips (some (lambda (it)
                             (let ((h (cmd-item-head it)))
                               (and h (member (symbol-name h) '("GCM_FLIP_COMMAND" "GCM_FLIP_HEAD") :test #'string=))))
                           items)))
          (setf (getf props :dma-0039-in-val) dma-in
                (getf props :dma-0039-out-val) dma-out)
          (if flips
              (setf (getf props :tex-units) nil (getf props :vp-consts-active) nil
                    (getf props :depth-active) nil (getf props :blend-active) nil)
              (setf (getf props :tex-units) tex-units (getf props :vp-consts-active) has-vp-c
                    (getf props :depth-active) has-depth (getf props :blend-active) has-blend))
          (values annotated props)))))

  (defun rsx-initial-state-plan (wanted-items &key context)
    "Derive the missing initial-state RSX methods required before WANTED-ITEMS on CONTEXT."
    (cmdplan-initial-state :rsx (rsx-expand-items wanted-items) :context context))

  (defun rsx-plan-order (items &key context (complete-context nil) (insert-barriers t) allow-barrier last-fp)
    "Solve a valid RSX command order, missing context first state, and per-hazard minimum-cost cache
     invalidations/flushes for ITEMS from declared RSX method effects.
     -> (values ordered-items final-context report)"
    (let ((ctx (if context (copy-cmd-context context) (make-cmd-context))))
      (multiple-value-bind (exp next-props) (rsx-annotate-stage-draws (rsx-expand-items items) ctx)
        (multiple-value-bind (ordered final-ctx rep)
            (cmdplan-solve :rsx exp :context ctx :complete-context complete-context
                           :insert-barriers insert-barriers :allow-barrier allow-barrier)
          (setf (core::cmd-ctx-props final-ctx) next-props)
          (multiple-value-bind (filled fp-out) (rsx-fill-fp-reloads ordered last-fp)
            (values filled final-ctx (append rep (list :last-fp fp-out))))))))

  (defun rsx-plan-stages (stages &key context (complete-context nil) (insert-barriers t) allow-barrier last-fp)
    "Solve a multi-stage RSX command sequence (each stage a list of items, or (:external-write mem ...)),
     threading context state, post-flip re-initialization, fragment program reloads, and cache invalidations.
     -> (values all-items final-context stage-reports)"
    (let ((ctx (if context (copy-cmd-context context) (make-cmd-context)))
          (fp last-fp)
          (all nil)
          (reports nil))
      (dolist (st stages)
        (if (and (consp st) (eq (car st) :external-write))
            (progn
              (apply #'cmd-ctx-mark-mem-written :rsx ctx (cdr st))
              (push (list :external-write (cdr st)) reports))
            (multiple-value-bind (items next-ctx rep)
                (rsx-plan-order st :context ctx :complete-context complete-context
                                :insert-barriers insert-barriers :allow-barrier allow-barrier :last-fp fp)
              (setq all (append all items)
                    ctx next-ctx
                    fp (getf rep :last-fp))
              (push rep reports))))
      (values all ctx (nreverse reports))))

  (defun rsx-verify-order (items &key context (check-known t))
    "Independently verify RSX command list ITEMS against the declared RSX method effect model."
    (cmdplan-verify :rsx (rsx-expand-items items) :context context :check-known check-known)))
