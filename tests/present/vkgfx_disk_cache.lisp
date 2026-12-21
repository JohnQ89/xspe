;;;; vkgfx_disk_cache.lisp - end-to-end Vulkan GPU test for persistent on-disk SPIR-V caching in vkgfx/PS3.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Verifies four invariants on a real Vulkan device with an isolated fresh SHADER_CACHE directory:
;;;;   1. Cold run: misses disk, translates VP + FP (with inline FP constant), saves both to disk, renders pixels.
;;;;   2. Warm run (after flushing all in-memory shader modules, pipelines, and FP const slot tables):
;;;;      hits disk for both VP and FP, skips grv/grvspv compilation completely (*GRV-N* stays 0),
;;;;      loads bit-identical SPIR-V words, restores inline FP constant slots, and renders identical pixels.
;;;;   3. Invalidation: changing the fragment shader misses disk for FP (VP still hits), re-translates FP,
;;;;      and renders the updated shader's pixels.
;;;;   4. Disabled (--shader-cache off via host-setting-set): zero disk hits/saves, still compiles and renders.

(in-package :sys.ps3.present)

(defconstant +io+ #x10000000)
(defconstant +control+ #x0FFFF000)
(defconstant +labels+ #x0FF00000)

(defmacro define-words (name form)
  (let ((words (eval form)))
    `(progn
       (declaim (type (simple-array (unsigned-byte 32) (,(length words))) ,name))
       (defparameter ,name (make-array ,(length words) :element-type '(unsigned-byte 32)
                                                       :initial-contents ',words)))))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun vp-words ()
    (loop for i in (list (isa.rsx::vp-assemble :vec 'isa.rsx::vmov :vres t :dst 0 :isrc 0
                                               :src0 (isa.rsx::vp-src-bits :input 0))
                         (isa.rsx::vp-assemble :vec 'isa.rsx::vmov :vres t :dst 1 :isrc 3
                                               :src0 (isa.rsx::vp-src-bits :input 0) :end t))
          append (loop for k below 4 collect (ldb (byte 32 (* 32 (- 3 k))) i))))

  ;; FP with an inline constant: R0 = COL0 + (0, 0, 1, 0) so red (1,0,0,1) -> magenta (1,0,1,1)
  (defun fp-const-words ()
    (isa.rsx::fp-memory-words
      (list (isa.rsx::fp-assemble 'isa.rsx::add :dst 0 :attr 1
                                  :src0 (isa.rsx::fp-src-bits :input 0)
                                  :src1 (isa.rsx::fp-src-bits :const 0) :end t)
            (isa.rsx::fp-constant 0.0 0.0 1.0 0.0))))

  ;; Alternate FP without inline constant: R0 = COL0 so red (1,0,0,1) -> red (1,0,0,1)
  (defun fp-plain-words ()
    (isa.rsx::fp-memory-words
      (list (isa.rsx::fp-assemble 'isa.rsx::mov :dst 0 :attr 1
                                  :src0 (isa.rsx::fp-src-bits :input 0) :end t))))

  (defparameter *frame-source*
    `((NV4097_SET_CONTEXT_DMA_COLOR_A #xFEED0000 #xFEED0000)
      (NV4097_SET_SURFACE_CLIP_HORIZONTAL ,(ash 64 16) ,(ash 32 16) #x148 256 0 #x10000)
      (NV4097_SET_SURFACE_PITCH_Z 256)
      (NV4097_SET_SURFACE_COLOR_TARGET 1)
      (NV4097_SET_VIEWPORT_HORIZONTAL ,(ash 64 16) ,(ash 32 16))
      (NV4097_SET_VIEWPORT_OFFSET 32.0 16.0 0.5 0.0 32.0 16.0 0.5 0.0)
      (NV4097_SET_SCISSOR_HORIZONTAL ,(ash 64 16) ,(ash 32 16))
      (NV4097_SET_COLOR_CLEAR_VALUE #xFF204080)
      (NV4097_SET_ZSTENCIL_CLEAR_VALUE #xFFFFFF00)
      (NV4097_SET_CLEAR_RECT_HORIZONTAL ,(ash 64 16) ,(ash 32 16))
      (NV4097_CLEAR_SURFACE #xF3)
      (NV4097_SET_TRANSFORM_PROGRAM_LOAD 0)
      (NV4097_SET_TRANSFORM_PROGRAM ,@(vp-words))
      (NV4097_SET_TRANSFORM_PROGRAM_START 0)
      (NV4097_SET_VERTEX_ATTRIB_OUTPUT_MASK 3)
      (NV4097_SET_SHADER_CONTROL #x40)
      (NV4097_SET_SHADER_PROGRAM #x20001)
      (NV4097_SET_VERTEX_DATA_ARRAY_OFFSET #x80100000 0 0 #x80100100)
      (NV4097_SET_VERTEX_DATA_ARRAY_FORMAT #x1042 0 0 #x0444)
      (NV4097_SET_BEGIN_END 5) (NV4097_DRAW_ARRAYS ,(ash 2 24)) (NV4097_SET_BEGIN_END 0)
      (GCM_FLIP_COMMAND 0)
      done
      (:jump done)))

  (defun vertex-words ()
    (mapcar #'f32-bits
            '(-1.0 -1.0 0.5 1.0   1.0 -1.0 0.5 1.0   -1.0 1.0 0.5 1.0))))

(define-words *frame* (rsx-assemble #x1000 *frame-source*))
(define-words *positions* (vertex-words))
(define-words *fp-const* (fp-const-words))
(define-words *fp-plain* (fp-plain-words))
(define-words *colours* (list #xFF0000FF #xFF0000FF #xFF0000FF))
(defmacro frame-end () (cdr (assoc 'done (rsx-assemble-labels #x1000 *frame-source*))))

(declaim (type rsx *rsx*))
(defvar *rsx* (make-rsx))

(defun hash-gs-words (nw)
  "FNV-1a 64-bit hash over the first NW SPIR-V words in isel:*gs-words*."
  (declare (type u32 nw))
  (let ((h #xCBF29CE484222325))
    (declare (type u64 h))
    (dotimes (i nw h)
      (setq h (wrap 64 (* (logxor h (aref isel:*gs-words* i)) #x100000001B3))))))

(defun load-scene (r use-const-fp)
  (declare (type rsx r) (type u32 use-const-fp))
  (rsx-reset r)
  (setf (rsx-io-base r) +io+ (rsx-io-size r) #x1000000 (rsx-control r) +control+ (rsx-label-base r) +labels+
        (aref (rsx-display-width r) 0) 64 (aref (rsx-display-height r) 0) 32 (rsx-display-count r) 1)
  (dotimes (i (length *positions*)) (mem-write 32 (+ +io+ #x100000 (* 4 i)) (aref *positions* i)))
  (dotimes (i (length *colours*)) (mem-write 32 (+ +io+ #x100100 (* 4 i)) (aref *colours* i)))
  (if (= use-const-fp 1)
      (dotimes (i (length *fp-const*)) (mem-write 32 (+ #xC0020000 (* 4 i)) (aref *fp-const* i)))
      (dotimes (i (length *fp-plain*)) (mem-write 32 (+ #xC0020000 (* 4 i)) (aref *fp-plain* i))))
  (dotimes (i (length *frame*)) (mem-write 32 (+ +io+ #x1000 (* 4 i)) (aref *frame* i)))
  (mem-write 32 (+ +control+ 4) #x1000)
  (mem-write 32 +control+ (frame-end))
  nil)

(defun flush-in-memory-shader-caches ()
  "Wait for GPU idle and flush all in-memory shader modules, pipelines, and FP constant slot tables."
  (let ((p *present*) (ps *rsx-shaders*))
    (host-vkp-wait)
    (dotimes (i (present::pr-pipe-count p))
      (isa.vk:host-vk-destroy-pipeline (pr-device p) (aref (present::pr-pipe-handle p) i) 0))
    (setf (present::pr-pipe-count p) 0 (present::pr-pipe-next p) 0
          (pr-pipeline p) 0 (pr-kept-valid p) 0)
    (present::present-pipe-ht-reset p)
    (present-vkgfx-reset *vkgfx* (pr-device p))
    (progs-disk-reset)
    (dotimes (i (length (rsh-fs-slots ps)))
      (setf (aref (rsh-fs-slots ps) i) 0)))
  nil)

(defun say-phase (tag hits misses saves made grv-ran px-tri px-clr)
  (declare (type u32 hits misses saves made grv-ran px-tri px-clr))
  (host-write-string tag)
  (host-write-string " hits=") (host-write-udec hits)
  (host-write-string " misses=") (host-write-udec misses)
  (host-write-string " saves=") (host-write-udec saves)
  (host-write-string " made=") (host-write-udec made)
  (host-write-string " grv=") (host-write-udec grv-ran)
  (host-write-string " tri=") (host-write-hex px-tri 8)
  (host-write-string " clr=") (host-write-hex px-clr 8)
  (host-newline)
  nil)

(define-entry main "main" ()
  (when (/= (host-setting-fresh-dir "SHADER_CACHE") 0)
    (host-write-string "FAIL: host-setting-fresh-dir") (host-newline)
    (return-from main nil))
  (when (/= (present-open 64 32 2) 0)
    (host-write-string "SKIP: no Vulkan device") (host-newline)
    (return-from main nil))
  (let ((r *rsx*) (cold-nw 0) (cold-hash 0) (warm-nw 0) (warm-hash 0) (cold-tri 0) (warm-tri 0))
    (declare (type u32 cold-nw warm-nw cold-tri warm-tri) (type u64 cold-hash warm-hash))
    ;; Phase 1: Cold run (empty fresh SHADER_CACHE dir)
    (load-scene r 1)
    (grv-reset)
    (rsx-run r 1000)
    (setq cold-nw isel:*gs-words-n*
          cold-hash (hash-gs-words cold-nw)
          cold-tri (host-vkp-pixel 4 4))
    (say-phase "cold" (pdk-hits *progs-disk-meta*) (pdk-misses *progs-disk-meta*)
               (pdk-saves *progs-disk-meta*) (vgx-made *vkgfx*) (if (> *grv-n* 0) 1 0)
               cold-tri (host-vkp-pixel 40 20))

    ;; Phase 2: Warm run (empty in-memory stage-cache & pipelines, populated SHADER_CACHE dir)
    (flush-in-memory-shader-caches)
    (load-scene r 1)
    (grv-reset)
    (rsx-run r 1000)
    (setq warm-nw isel:*gs-words-n*
          warm-hash (hash-gs-words warm-nw)
          warm-tri (host-vkp-pixel 4 4))
    (say-phase "warm" (pdk-hits *progs-disk-meta*) (pdk-misses *progs-disk-meta*)
               (pdk-saves *progs-disk-meta*) (vgx-made *vkgfx*) (if (> *grv-n* 0) 1 0)
               warm-tri (host-vkp-pixel 40 20))
    (host-write-string "spv-match ")
    (host-write-udec (if (and (> cold-nw 0) (= cold-nw warm-nw) (= cold-hash warm-hash)) 1 0))
    (host-newline)
    (host-write-string "pixel-match ")
    (host-write-udec (if (= cold-tri warm-tri) 1 0))
    (host-newline)

    ;; Phase 3: Invalidation (FP changed -> VP hits disk, FP misses and re-translates)
    (flush-in-memory-shader-caches)
    (load-scene r 0)
    (grv-reset)
    (rsx-run r 1000)
    (say-phase "invalidated" (pdk-hits *progs-disk-meta*) (pdk-misses *progs-disk-meta*)
               (pdk-saves *progs-disk-meta*) (vgx-made *vkgfx*) (if (> *grv-n* 0) 1 0)
               (host-vkp-pixel 4 4) (host-vkp-pixel 40 20))

    ;; Phase 4: Disabled (--shader-cache off via host-setting-set)
    (let ((off-ea (+ +io+ #x200000)))
      (declare (type u32 off-ea))
      (mem-write 8 off-ea 111)        ; 'o'
      (mem-write 8 (+ off-ea 1) 102)  ; 'f'
      (mem-write 8 (+ off-ea 2) 102)  ; 'f'
      (host-setting-set "SHADER_CACHE" off-ea 3))
    (flush-in-memory-shader-caches)
    (load-scene r 1)
    (grv-reset)
    (rsx-run r 1000)
    (say-phase "disabled" (pdk-hits *progs-disk-meta*) (pdk-misses *progs-disk-meta*)
               (pdk-saves *progs-disk-meta*) (vgx-made *vkgfx*) (if (> *grv-n* 0) 1 0)
               (host-vkp-pixel 4 4) (host-vkp-pixel 40 20))
    (present-close)))
