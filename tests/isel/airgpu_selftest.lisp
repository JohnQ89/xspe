;;;; airgpu_selftest.lisp - the shared AIR GPU harness's own test shaders and cases.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The compute kernel is written with the AIR shade builder's harness mode
;;;; (ais-begin-compute-harness): buffer(0) holds 64 vec4s per invocation, input
;;;; slots 0..31 and output slots 32..63. It bitcasts inputs to v4i32, computes
;;;; add/xor/and/or, and stores four result slots. The reference words are
;;;; computed here with integer operations, so airgpurun.m compares GPU words
;;;; with core semantics bit for bit. The vertex module proves the shared
;;;; validation script's library/function-type check on a second stage.

(in-package :isa.air)

(defconstant +airgpu-selftest-n+ 8)
(defconstant +airgpu-selftest-words+ 2048)       ; 8 invocations * 64 vec4 * 4 words
(defconstant +airgpu-selftest-skipwords+ 512)    ; 8 invocations * 64 words

(defun build-airgpu-selftest-kernel (sh)
  "Build the compute-harness kernel in SH."
  (declare (type air-shader sh))
  (ais-begin-compute-harness sh)
  (let* ((a (ais-harness-load sh 0))
         (b (ais-harness-load sh 1))
         (ai (ais-cast sh +aty-v4i32+ +cast-bitcast+ a))
         (bi (ais-cast sh +aty-v4i32+ +cast-bitcast+ b))
         (vadd (ais-binop sh +aty-v4i32+ +binop-add+ ai bi))
         (vxor (ais-binop sh +aty-v4i32+ +binop-xor+ ai bi))
         (vand (ais-binop sh +aty-v4i32+ +binop-and+ ai bi))
         (vor (ais-binop sh +aty-v4i32+ +binop-or+ ai bi)))
    (ais-harness-store sh 0 (ais-cast sh +aty-v4f32+ +cast-bitcast+ vadd))
    (ais-harness-store sh 1 (ais-cast sh +aty-v4f32+ +cast-bitcast+ vxor))
    (ais-harness-store sh 2 (ais-cast sh +aty-v4f32+ +cast-bitcast+ vand))
    (ais-harness-store sh 3 (ais-cast sh +aty-v4f32+ +cast-bitcast+ vor)))
  (ais-ret sh 0)
  nil)

(defun build-airgpu-selftest-vertex (sh)
  "Build a minimal vertex shader named vs_main in SH."
  (declare (type air-shader sh))
  (let ((iface (make-shade-iface)))
    (shade-iface-reset iface (gfx-code shade-stage vertex))
    (shade-iface-input iface 0 (gfx-code shade-slot attribute) 0 (gfx-code shade-interp smooth))
    (setf (sif-in-used iface) #b1)
    (shade-iface-output iface 0 (gfx-code shade-slot position) 0)
    (setf (sif-out-used iface) #b1)
    (ais-begin-vertex sh iface)
    (ais-out sh 0 (ais-in sh 0))
    nil))

(defun airgpu-selftest-input-a (g c)
  (declare (type u32 g c))
  (if (and (= g 7) (= c 0)) #xAAAAAAAA (wrap 32 (+ (* g 13) (* c 3) 1))))

(defun airgpu-selftest-input-b (g c)
  (declare (type u32 g c))
  (if (and (= g 7) (= c 0)) #x55555555 (wrap 32 (+ (* g 7) (* c 5) 2))))

(defun write-airgpu-selftest-data ()
  "Write selftest and skipcase inputs, references, skips and cases."
  (let ((in (make-array +airgpu-selftest-words+ :element-type '(unsigned-byte 32) :initial-element 0))
        (want (make-array +airgpu-selftest-words+ :element-type '(unsigned-byte 32) :initial-element 0)))
    (dotimes (g +airgpu-selftest-n+)
      (let ((base (* g 256)))
        (dotimes (c 4)
          (let* ((a (airgpu-selftest-input-a g c))
                 (b (airgpu-selftest-input-b g c)))
            (setf (aref in (+ base c)) a
                  (aref in (+ base 4 c)) b)
            (dotimes (k 4)
              (let* ((v (cond ((= k 0) (wrap 32 (+ a b)))
                              ((= k 1) (wrap 32 (logxor a b)))
                              ((= k 2) (wrap 32 (logand a b)))
                              (t (wrap 32 (logior a b))))))
                (setf (aref want (+ base (* (+ 32 k) 4) c)) v)))))))
    (isel::gpu-air-write-u32s "selftest" "in" in +airgpu-selftest-words+)
    (isel::gpu-air-write-u32s "selftest" "want" want +airgpu-selftest-words+))
  (let ((in (make-array +airgpu-selftest-words+ :element-type '(unsigned-byte 32) :initial-element 0))
        (want (make-array +airgpu-selftest-words+ :element-type '(unsigned-byte 32) :initial-element 0))
        (skip (make-array +airgpu-selftest-skipwords+ :element-type '(unsigned-byte 32) :initial-element 0)))
    (dotimes (g +airgpu-selftest-n+)
      (let ((base (* g 256)))
        ;; slot 0: kernel computes integer a + b.
        ;; x: #x3FC00000 + #x40000000 = #x7FC00000 (NaN, tests float-mode non-finite skip).
        ;; y: #x3F800000 + #x00800000 = #x40000000 (2.0f), reference set to 100.0f and
        ;;    marked skipped (bit 1), so ignoring .skip fails this case.
        ;; z: #x40000000 + #x00400000 = #x40400000 (3.0f).
        ;; w: #x40400000 + #x00400000 = #x40800000 (4.0f).
        (setf (aref in base) #x3FC00000
              (aref in (+ base 4)) #x40000000
              (aref want (+ base 128)) #x7FC00000
              (aref in (+ base 1)) #x3F800000
              (aref in (+ base 5)) #x00800000
              (aref want (+ base 129)) #x42C80000
              (aref skip (+ (* g 64) 32)) 2
              (aref in (+ base 2)) #x40000000
              (aref in (+ base 6)) #x00400000
              (aref want (+ base 130)) #x40400000
              (aref in (+ base 3)) #x40400000
              (aref in (+ base 7)) #x00400000
              (aref want (+ base 131)) #x40800000)))
    (isel::gpu-air-write-u32s "skipcase" "in" in +airgpu-selftest-words+)
    (isel::gpu-air-write-u32s "skipcase" "want" want +airgpu-selftest-words+)
    (isel::gpu-air-write-u32s "skipcase" "skip" skip +airgpu-selftest-skipwords+))
  (isel::file-out-text "cases"
                       (format nil "selftest 8 F -1 0~%skipcase 8 1 1e-4 2e-3~%"))
  nil)

(let ((kernel (make-air-shader)))
  (build-airgpu-selftest-kernel kernel)
  (when (= (isel::gpu-air-failed-p kernel) 1) (error "airgpu selftest kernel failed"))
  (isel::gpu-air-write-module "selftest" kernel)
  (isel::gpu-air-write-module "skipcase" kernel))

(let ((vs (make-air-shader)))
  (build-airgpu-selftest-vertex vs)
  (when (= (isel::gpu-air-failed-p vs) 1) (error "airgpu selftest vertex failed"))
  (isel::gpu-air-write-module "selftest_vs" vs))

(write-airgpu-selftest-data)
