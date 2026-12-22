;; More targets than the presenter's table holds: a target's image is freed when its place goes to another, and the
;; image's number is given to a new one. 300 targets of 16 x 16 A8R8G8B8, each at its own address, are cleared to a
;; colour of their own, sampled over the display's surface and flipped, one after another; each picture must be its
;; target's colour. A view kept by the number of a freed image shows an older target, or reads memory that was
;; given back. Lowered with the vulkan resolute (tests/present/gpu.cmake) the pixels are the device's.
;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.ps3.present)

(defconstant +io+ #x10000000)           ; IO offset 0
(defconstant +control+ #x0FFFF000)
(defconstant +labels+ #x0FF00000)
(defconstant +targets+ 300)
;; what stands in the step's words for the target's local offset and its colour
(defconstant +the-offset+ #x00ABC000)
(defconstant +the-colour+ #xFF5A5B5C)

;; (define-words name words-form): a typed u32 array computed at compile time
(defmacro define-words (name form)
  (let ((words (eval form)))
    `(progn
       (declaim (type (simple-array (unsigned-byte 32) (,(length words))) ,name))
       (defparameter ,name (make-array ,(length words) :element-type '(unsigned-byte 32)
                                                       :initial-contents ',words)))))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun evict-vp-words ()
    "o[0] = v[0], o[1] = v[3]"
    (loop for i in (list (isa.rsx::vp-assemble :vec 'isa.rsx::vmov :vres t :dst 0 :isrc 0
                                               :src0 (isa.rsx::vp-src-bits :input 0))
                         (isa.rsx::vp-assemble :vec 'isa.rsx::vmov :vres t :dst 1 :isrc 3
                                               :src0 (isa.rsx::vp-src-bits :input 0) :end t))
          append (loop for k below 4 collect (ldb (byte 32 (* 32 (- 3 k))) i))))

  (defun evict-fp-words ()
    "local #x20000: R0 = TEX0(WPOS / 16)"
    (isa.rsx::fp-memory-words
     (list (isa.rsx::fp-assemble 'isa.rsx::mul :dst 1 :attr 0 :src0 (isa.rsx::fp-src-bits :input 0)
                                 :src1 (isa.rsx::fp-src-bits :const 0))
           (isa.rsx::fp-constant 0.0625 0.0625 0.0 0.0)
           (isa.rsx::fp-assemble 'isa.rsx::tex :dst 0 :tex 0 :src0 (isa.rsx::fp-src-bits :temp 1) :end t))))

  (defun surface (offset side)
    "the colour surface: A8R8G8B8 at local OFFSET, SIDE x SIDE, packed rows, no depth"
    `((NV4097_SET_SURFACE_CLIP_HORIZONTAL ,(ash side 16) ,(ash side 16) #x108 ,(* 4 side) ,offset)
      (NV4097_SET_VIEWPORT_HORIZONTAL ,(ash side 16) ,(ash side 16))
      (NV4097_SET_VIEWPORT_OFFSET ,(/ side 2.0) ,(/ side 2.0) 0.5 0.0 ,(/ side 2.0) ,(/ side 2.0) 0.5 0.0)
      (NV4097_SET_SCISSOR_HORIZONTAL ,(ash side 16) ,(ash side 16))
      (NV4097_SET_CLEAR_RECT_HORIZONTAL ,(ash side 16) ,(ash side 16))))

  (defun cleared (offset side colour)
    "that surface cleared to COLOUR"
    `(,@(surface offset side) (NV4097_SET_COLOR_CLEAR_VALUE ,colour) (NV4097_CLEAR_SURFACE #xF0)))

  (defun quad (program)
    `((NV4097_SET_SHADER_PROGRAM ,program)
      (NV4097_SET_BEGIN_END 8) (NV4097_DRAW_ARRAYS ,(ash 3 24)) (NV4097_SET_BEGIN_END 0)))

  (defun sampled (offset code side bytes)
    "texture 0: format CODE, linear, at local OFFSET, SIDE x SIDE of BYTES a texel, over the display's surface,
     and a flip"
    `(,@(cleared 0 16 #xFF000000)
      (NV4097_SET_TEXTURE_OFFSET ,offset ,(logior 1 8 (ash 2 4) (ash (logior code #x20) 8) (ash 1 16))
                                 #x00030303 #x80000000 #xAAE4 ,(logior (ash 1 16) (ash 1 24))
                                 ,(logior (ash side 16) side))
      (NV4097_SET_TEXTURE_CONTROL3 ,(* side bytes))
      ,@(quad #x20001)
      (GCM_FLIP_COMMAND 0)))

  (defparameter *evict-start*
    `((NV4097_SET_CONTEXT_DMA_COLOR_A #xFEED0000 #xFEED0000)
      (NV4097_SET_SURFACE_COLOR_TARGET 1)
      (NV4097_SET_TRANSFORM_PROGRAM_LOAD 0)
      (NV4097_SET_TRANSFORM_PROGRAM ,@(evict-vp-words))
      (NV4097_SET_TRANSFORM_PROGRAM_START 0)
      (NV4097_SET_VERTEX_ATTRIB_OUTPUT_MASK 3)
      (NV4097_SET_SHADER_CONTROL #x40)
      (NV4097_SET_VERTEX_DATA_ARRAY_OFFSET #x80100000 0 0 #x80100100)
      (NV4097_SET_VERTEX_DATA_ARRAY_FORMAT #x1042 0 0 #x0444))))

(define-words *start* (rsx-assemble #x1000 *evict-start*))
(define-words *step* (rsx-assemble #x1000 `(,@(cleared +the-offset+ 16 +the-colour+) ,@(sampled +the-offset+ #x85 16 4))))
(define-words *fragment-programs* (evict-fp-words))
(define-words *positions* (mapcar #'f32-bits '(-1.0 -1.0 0.5 1.0  1.0 -1.0 0.5 1.0  1.0 1.0 0.5 1.0  -1.0 1.0 0.5 1.0)))

(declaim (type rsx *rsx*))
(defvar *rsx* (make-rsx))

(defun evict-run (words)
  "run WORDS commands from IO offset #x1000"
  (declare (type (unsigned-byte 32) words))
  (mem-write 32 (+ +control+ 4) #x1000)
  (mem-write 32 +control+ (+ #x1000 (* 4 words)))
  (rsx-run *rsx* 1000)
  (unless (= (rsx-status *rsx*) +rsx-idle+)
    (host-write-string "status ") (host-write-udec (rsx-status *rsx*)) (host-newline))
  nil)

(defun evict-colour (k)
  "target K's colour, R G B"
  (declare (type (unsigned-byte 32) k))
  (logand (+ #x102030 (* k #x010307)) #xFFFFFF))

(defun evict-step (k)
  "target K cleared, sampled and flipped -> the picture's pixel (4, 4), R G B A"
  (declare (type (unsigned-byte 32) k))
  (dotimes (i (length *step*))
    (let ((w (aref *step* i)))
      (mem-write 32 (+ +io+ #x1000 (* 4 i))
                 (cond ((= w +the-offset+) (+ #x100000 (* k #x1000)))
                       ((= w +the-colour+) (logior #xFF000000 (evict-colour k)))
                       (t w)))))
  (evict-run (length *step*))
  (host-vkp-pixel 4 4))

(define-entry main "main" ()
  (let ((r *rsx*) (wrong 0))
    (declare (type (unsigned-byte 32) wrong))
    (setf (rsx-io-base r) +io+ (rsx-io-size r) #x1000000 (rsx-control r) +control+ (rsx-label-base r) +labels+
          (aref (rsx-display-width r) 0) 16 (aref (rsx-display-height r) 0) 16
          (aref (rsx-display-pitch r) 0) 64 (rsx-display-count r) 1)
    (dotimes (i (length *positions*)) (mem-write 32 (+ +io+ #x100000 (* 4 i)) (aref *positions* i)))
    (dotimes (i 4) (mem-write 32 (+ +io+ #x100100 (* 4 i)) #xFFFFFFFF))
    (dotimes (i (length *fragment-programs*)) (mem-write 32 (+ #xC0020000 (* 4 i)) (aref *fragment-programs* i)))
    (dotimes (i (length *start*)) (mem-write 32 (+ +io+ #x1000 (* 4 i)) (aref *start* i)))
    (when (/= (present-open 16 16 2) 0)
      (host-write-string "SKIP: no Vulkan device") (host-newline)
      (return-from main nil))
    (evict-run (length *start*))
    (dotimes (k +targets+)
      (let ((got (evict-step k)) (want (logior (ash (evict-colour k) 8) #xFF)))
        (declare (type (unsigned-byte 32) got want))
        (unless (= got want)
          (when (< wrong 4)
            (host-write-string "target ") (host-write-udec k)
            (host-write-string ": (4,4) ") (host-write-hex got 8)
            (host-write-string ", its colour ") (host-write-hex want 8) (host-newline))
          (setq wrong (+ wrong 1)))))
    (host-write-string "targets ") (host-write-udec +targets+)
    (host-write-string ", wrong pictures ") (host-write-udec wrong)
    (host-write-string ", skipped ") (host-write-udec (pr-skipped *present*))
    (host-newline)
    (host-vkp-dump "present.ppm")
    ;; the other two ways a target's image is freed are counted too: made again with more layers, and forgotten
    (let* ((p *present*) (address (aref (pr-target-address p) 0)))
      (declare (type present p) (type (unsigned-byte 64) address))
      (present::present-target-layers p address (aref (pr-target-width p) 0) (aref (pr-target-height p) 0)
                                      (aref (pr-target-format p) 0) 6)
      (present-target-forget p address)
      (host-write-string "made again with more layers ") (host-write-udec (present::pr-target-relayered p))
      (host-write-string ", forgotten ") (host-write-udec (present::pr-target-forgotten p)) (host-newline))
    (present-close)))
