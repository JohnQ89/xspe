;;;; gpgpu.lisp - a compute dispatch on gen 9: the state, the interface descriptor, the CURBE and GPGPU_WALKER in a batch.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The steps of a dispatch of one kernel, in the order of Mesa's executor (src/intel/executor/
;;;; executor_genx.c, [MESAINTEL] 26.3.1, gen 9's path): PIPELINE_SELECT GPGPU between two PIPE_CONTROLs,
;;;; STATE_BASE_ADDRESS, a PIPE_CONTROL that invalidates the state, constant, texture and instruction
;;;; caches, MEDIA_VFE_STATE, MEDIA_CURBE_LOAD, MEDIA_INTERFACE_DESCRIPTOR_LOAD, GPGPU_WALKER,
;;;; MEDIA_STATE_FLUSH, a PIPE_CONTROL that flushes the data cache, MI_BATCH_BUFFER_END. The commands
;;;; and their fields are genxml's (gen/cmds.lisp); the batch is checked (bcheck.lisp) as any other.
;;;;
;;;; Three buffers of the device: the batch, the state (64 KiB at least) and the data. The state buffer
;;;; holds the kernel at 0 (*EU-CODE*, at most 32 KiB), the interface descriptor at 8000h and the CURBE at
;;;; 8040h (one GRF, 8 dwords, the same for every thread). It is the base of the dynamic state, the
;;;; instructions, the surface state and the indirect objects. The general state's base is the data
;;;; buffer, so a stateless (A32) access of the kernel is an offset in the data buffer.
;;;;
;;;; A thread group is one thread of SIMD8 or SIMD16 (Thread Width Counter Maximum 0), its channels the
;;;; walker's Right Execution Mask; its payload is r0 (the thread's header, r0.1 the group's X) and r1 (the
;;;; CURBE: Constant URB Entry Read Length 1).
;;;;
;;;;   (i915-cs-run d batch state data ninstr groups curbe simd16 right)   the kernel of NINSTR
;;;;       instructions of *EU-CODE* over GROUPS thread groups (SIMD16 1, or SIMD8; the channels RIGHT),
;;;;       CURBE (8 dwords) in r1: the batch written, run, waited for -> 1, or 0 (said why)

(in-package :isa.i915)

(defconstant +cs-idd+ #x8000 "the interface descriptor's offset in the state buffer")
(defconstant +cs-curbe+ #x8040 "the CURBE's offset in the state buffer")
(defconstant +cs-ss+ #x9000 "the surface states' offset in the state buffer (64 bytes each, 16 at most)")
(defconstant +cs-bt+ #x9400 "the binding table's: a dword a surface, its state's offset from the state buffer")
(defconstant +cs-surfaces+ 16)
(defconstant +cs-mocs+ 2 "MOCS index 1 (gen 9: LLC/eLLC, the PTE's cacheability, L3 write-back), isl's external")

(defmacro cs-model (key) "a property of the model" (model-prop (i915-model) key))

(declaim (type u32 *cs-map* *cs-at*))
(defparameter *cs-map* 0 "the map being written")
(defparameter *cs-at* 0 "its next byte")

(declaim (type (simple-array u32 (16)) *cs-surf-off* *cs-surf-w* *cs-surf-h* *cs-surf-pitch*)
         (type u32 *cs-nsurf*))
(defvar *cs-surf-off* (make-array 16 :element-type 'u32 :initial-element 0) "a surface's offset in the data buffer")
(defvar *cs-surf-w* (make-array 16 :element-type 'u32 :initial-element 0) "its width in texels")
(defvar *cs-surf-h* (make-array 16 :element-type 'u32 :initial-element 0) "its rows")
(defvar *cs-surf-pitch* (make-array 16 :element-type 'u32 :initial-element 0)
  "its bytes a row, 0: a raw buffer of *CS-SURF-W* bytes")
(defparameter *cs-nsurf* 0 "the surfaces of the next dispatch: binding table indices 0 to n - 1")

(defun i915-cs-surface (k off w h pitch)
  "binding table index K of the next dispatch: a linear 2D R32_UINT surface of W x H texels at byte OFF of the
   data buffer, PITCH bytes a row (a multiple of 4) -> 1, or 0 (no such index)"
  (declare (type u32 k off w h pitch))
  (when (or (>= k +cs-surfaces+) (= w 0) (= h 0) (> w 16384) (> h 16384) (< pitch (* 4 w)) (/= (logand pitch 3) 0))
    (return-from i915-cs-surface 0))
  (setf (aref *cs-surf-off* k) off (aref *cs-surf-w* k) w (aref *cs-surf-h* k) h (aref *cs-surf-pitch* k) pitch)
  (setq *cs-nsurf* (max *cs-nsurf* (+ k 1)))
  1)

(defun i915-cs-buffer (k off bytes)
  "binding table index K of the next dispatch: the BYTES bytes at byte OFF of the data buffer (multiples of 4), for
   untyped messages -> 1, or 0 (no such index or size)"
  (declare (type u32 k off bytes))
  (when (or (>= k +cs-surfaces+) (= bytes 0) (/= (logand (logior off bytes) 3) 0))
    (return-from i915-cs-buffer 0))
  (setf (aref *cs-surf-off* k) off (aref *cs-surf-w* k) bytes (aref *cs-surf-h* k) 1 (aref *cs-surf-pitch* k) 0)
  (setq *cs-nsurf* (max *cs-nsurf* (+ k 1)))
  1)

(defun i915-cs-no-surfaces () "the next dispatch has none" (setq *cs-nsurf* 0) nil)

(defun cs-put (w)
  "dword W at the cursor"
  (declare (type u32 w))
  (host-dev-map-write32 *cs-map* *cs-at* w)
  (setq *cs-at* (+ *cs-at* 4))
  nil)

(defmacro cs-cmd (name &rest values) `(i915-emit cs-put :cmd ,name ,@values))

(defun i915-raw-surface (map at address bytes)
  "the RENDER_SURFACE_STATE at byte AT of MAP := a buffer of BYTES bytes (a multiple of 4) at the GPU's ADDRESS, format
   RAW. An untyped access past its end reads 0 or is dropped ([KBLPRM7] page 173). The size less one lies in Width
   (bits 0-6), Height (7-20) and Depth (21-31), the pitch is a byte ([KBLPRM2D] pages 476-479)"
  (declare (type u32 map at bytes) (type u64 address))
  (setq *cs-map* map *cs-at* at)
  (let ((last (- bytes 1)))
    (declare (type u32 last))
    (i915-emit cs-put :struct "RENDER_SURFACE_STATE" ("Surface Type" "SURFTYPE_BUFFER") ("Surface Format" +surf-raw+)
               ("Tile Mode" 0) ("Surface Horizontal Alignment" 1) ("Surface Vertical Alignment" 1)
               ("MOCS" +cs-mocs+) ("Width" (ldb (byte 7 0) last)) ("Height" (ldb (byte 14 7) last))
               ("Depth" (ldb (byte 11 21) last)) ("Surface Pitch" 0)
               ("Shader Channel Select Red" 4) ("Shader Channel Select Green" 5)
               ("Shader Channel Select Blue" 6) ("Shader Channel Select Alpha" 7)
               ("Surface Base Address" address)))
  nil)

(defun cs-pipe-control (flush)
  "PIPE_CONTROL that stalls the command streamer; FLUSH 1: and flushes the data cache, 2: and invalidates
   the caches that state reads go through"
  (declare (type u32 flush))
  (cond ((= flush 2)
         (cs-cmd "PIPE_CONTROL" ("Command Streamer Stall Enable" 1) ("Texture Cache Invalidation Enable" 1)
                 ("Constant Cache Invalidation Enable" 1) ("State Cache Invalidation Enable" 1)
                 ("Instruction Cache Invalidate Enable" 1)))
        ((= flush 1)
         (cs-cmd "PIPE_CONTROL" ("Command Streamer Stall Enable" 1) ("Pipe Control Flush Enable" 1)
                 ("DC Flush Enable" 1)))
        (t (cs-cmd "PIPE_CONTROL" ("Command Streamer Stall Enable" 1) ("Pipe Control Flush Enable" 1)))))

(defun i915-cs-state (d state data ninstr curbe)
  "the kernel, the interface descriptor and the CURBE into buffer STATE"
  (declare (type i915-drm d) (type u8 state data) (type u32 ninstr) (type (simple-array u32 (8)) curbe)
           )
  (let ((m (aref (drm-map d) state)))
    (dotimes (k ninstr)
      (host-dev-map-write32 m (* 16 k) (ldb (byte 32 0) (eu-code-lo k)))
      (host-dev-map-write32 m (+ 4 (* 16 k)) (ldb (byte 32 32) (eu-code-lo k)))
      (host-dev-map-write32 m (+ 8 (* 16 k)) (ldb (byte 32 0) (eu-code-hi k)))
      (host-dev-map-write32 m (+ 12 (* 16 k)) (ldb (byte 32 32) (eu-code-hi k))))
    (setq *cs-map* m *cs-at* +cs-idd+)
    (i915-emit cs-put :struct "INTERFACE_DESCRIPTOR_DATA" ("Kernel Start Pointer" 0)
               ("Constant URB Entry Read Length" 1) ("Constant URB Entry Read Offset" 0)
               ("Number of Threads in GPGPU Thread Group" 1)
               ("Binding Table Pointer" (if (= *cs-nsurf* 0) 0 +cs-bt+)) ("Binding Table Entry Count" *cs-nsurf*))
    ;; the surfaces: RENDER_SURFACE_STATE (isl_surface_fill_state's fields for a linear 2D surface: HALIGN_4,
    ;; VALIGN_4, the channels selected as they are) and the binding table of their offsets
    (dotimes (k *cs-nsurf*)
      (setq *cs-at* (+ +cs-ss+ (* 64 k)))
      (if (= (aref *cs-surf-pitch* k) 0)
          (i915-raw-surface m *cs-at* (+ (aref (drm-gpu d) data) (aref *cs-surf-off* k)) (aref *cs-surf-w* k))
          (i915-emit cs-put :struct "RENDER_SURFACE_STATE" ("Surface Type" 1) ("Surface Format" +surf-r32-uint+)
                     ("Tile Mode" 0) ("Surface Horizontal Alignment" 1) ("Surface Vertical Alignment" 1)
                     ("MOCS" +cs-mocs+) ("Width" (- (aref *cs-surf-w* k) 1)) ("Height" (- (aref *cs-surf-h* k) 1))
                     ("Surface Pitch" (- (aref *cs-surf-pitch* k) 1)) ("Depth" 0)
                     ("Shader Channel Select Red" 4) ("Shader Channel Select Green" 5)
                     ("Shader Channel Select Blue" 6) ("Shader Channel Select Alpha" 7)
                     ("Surface Base Address" (+ (aref (drm-gpu d) data) (aref *cs-surf-off* k)))))
      (host-dev-map-write32 m (+ +cs-bt+ (* 4 k)) (+ +cs-ss+ (* 64 k))))
    (dotimes (i 8) (host-dev-map-write32 m (+ +cs-curbe+ (* 4 i)) (aref curbe i)))
    ;; the CURBE is read as 64 bytes (executor: one GRF a thread, aligned to 64)
    (dotimes (i 8) (host-dev-map-write32 m (+ +cs-curbe+ 32 (* 4 i)) 0))
    nil))

(defun i915-cs-batch-2d (d batch state data gx gy simd16 right)
  "the batch in buffer BATCH: a 2D dispatch of GX x GY thread groups of the kernel in STATE, each one thread of
   SIMD16 (SIMD16 1) or SIMD8, its channels RIGHT -> its dwords"
  (declare (type i915-drm d) (type u8 batch state data) (type u32 gx gy simd16 right))
  (let ((sb (aref (drm-gpu d) state)) (db (aref (drm-gpu d) data))
        (spages (floor (aref (drm-bytes d) state) 4096)) (dpages (floor (aref (drm-bytes d) data) 4096))
        (threads (* (cs-model :max-cs-threads) (drm-subslices d))))
    (declare (type u64 sb db) (type u32 spages dpages threads))
    (setq *cs-map* (aref (drm-map d) batch) *cs-at* 0)
    (cs-pipe-control 0)
    (cs-cmd "PIPELINE_SELECT" ("Pipeline Selection" "GPGPU") ("Mask Bits" 3))
    (cs-pipe-control 0)
    (cs-cmd "STATE_BASE_ADDRESS"
            ("General State Base Address" db) ("General State Base Address Modify Enable" 1)
            ("General State MOCS" +cs-mocs+) ("General State Buffer Size" dpages)
            ("General State Buffer Size Modify Enable" 1) ("Stateless Data Port Access MOCS" +cs-mocs+)
            ("Surface State Base Address" sb) ("Surface State Base Address Modify Enable" 1)
            ("Surface State MOCS" +cs-mocs+)
            ("Dynamic State Base Address" sb) ("Dynamic State Base Address Modify Enable" 1)
            ("Dynamic State MOCS" +cs-mocs+) ("Dynamic State Buffer Size" spages)
            ("Dynamic State Buffer Size Modify Enable" 1)
            ("Indirect Object Base Address" sb) ("Indirect Object Base Address Modify Enable" 1)
            ("Indirect Object MOCS" +cs-mocs+) ("Indirect Object Buffer Size" spages)
            ("Indirect Object Buffer Size Modify Enable" 1)
            ("Instruction Base Address" sb) ("Instruction Base Address Modify Enable" 1)
            ("Instruction MOCS" +cs-mocs+) ("Instruction Buffer Size" spages)
            ("Instruction Buffer size Modify Enable" 1))
    (cs-pipe-control 2)
    (cs-cmd "MEDIA_VFE_STATE" ("Maximum Number of Threads" (- threads 1)) ("Number of URB Entries" 2)
            ("CURBE Allocation Size" 2))
    (cs-pipe-control 0)
    (cs-cmd "MEDIA_CURBE_LOAD" ("CURBE Total Data Length" 64) ("CURBE Data Start Address" +cs-curbe+))
    (cs-cmd "MEDIA_INTERFACE_DESCRIPTOR_LOAD" ("Interface Descriptor Total Length" 32)
            ("Interface Descriptor Data Start Address" +cs-idd+))
    (cs-cmd "GPGPU_WALKER" ("SIMD Size" simd16) ("Thread Width Counter Maximum" 0)
            ("Thread Group ID X Dimension" gx) ("Thread Group ID Y Dimension" gy)
            ("Thread Group ID Z Dimension" 1) ("Right Execution Mask" right) ("Bottom Execution Mask" #xFFFFFFFF))
    (cs-cmd "MEDIA_STATE_FLUSH")
    (cs-pipe-control 1)
    (cs-cmd "MI_BATCH_BUFFER_END")
    (when (= (logand *cs-at* 7) 4) (cs-cmd "MI_NOOP"))
    (floor *cs-at* 4)))

(defun i915-cs-batch (d batch state data groups simd16 right)
  "the batch in buffer BATCH: a dispatch of GROUPS thread groups of the kernel in STATE, each one thread of
   SIMD16 (SIMD16 1) or SIMD8, its channels RIGHT -> its dwords"
  (declare (type i915-drm d) (type u8 batch state data) (type u32 groups simd16 right))
  (i915-cs-batch-2d d batch state data groups 1 simd16 right))

(defun i915-cs-run-2d (d batch state data ninstr gx gy curbe simd16 right)
  "the kernel of NINSTR instructions of *EU-CODE* over GX x GY thread groups of one thread, SIMD16 (SIMD16 1)
   or SIMD8, of the channels RIGHT, CURBE in r1: written, run on the render engine and waited for -> 1, or 0
   (said why)"
  (declare (type i915-drm d) (type u8 batch state data) (type u32 ninstr gx gy simd16 right)
           (type (simple-array u32 (8)) curbe))
  (when (or (> (* 16 ninstr) +cs-idd+) (< (aref (drm-bytes d) state) #x10000))
    (host-write-string "i915: a kernel past 32 KiB, or a state buffer under 64 KiB")
    (host-newline)
    (return-from i915-cs-run-2d 0))
  (i915-cs-state d state data ninstr curbe)
  ;; the kernel writes the data buffer and nothing else
  (i915-drm-uses-none d)
  (i915-drm-uses d state +drm-read+)
  (i915-drm-uses d data +drm-written+)
  (let ((n (i915-cs-batch-2d d batch state data gx gy simd16 right)))
    (declare (type u32 n))
    (if (and (= (i915-drm-exec d batch n (i915-kmd-const "I915_EXEC_RENDER")) 1) (= (i915-drm-wait d batch) 1))
        1
        0)))

(defun i915-cs-run (d batch state data ninstr groups curbe simd16 right)
  "the kernel of NINSTR instructions of *EU-CODE* over GROUPS thread groups of one thread, SIMD16 (SIMD16 1)
   or SIMD8, of the channels RIGHT, CURBE in r1: written, run on the render engine and waited for -> 1, or 0
   (said why)"
  (declare (type i915-drm d) (type u8 batch state data) (type u32 ninstr groups simd16 right)
           (type (simple-array u32 (8)) curbe))
  (i915-cs-run-2d d batch state data ninstr groups 1 curbe simd16 right))
