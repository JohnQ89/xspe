;;;; stateget.lisp - the getters of the NVN state objects, which read the fields that state.lisp packs.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;; Copyright 2026 the ScarletNX contributors
;;;; After ScarletNX's src/nx/gpu/nvn/nvn_object.c and nvn.hook ([SCARLETNX]).
;;;;
;;;; Each getter gives back what the setter of state.lisp stored, in the
;;;; same bits: a game that reads a state back gets its own value, not the 0
;;;; of a lookup with no hook. A stencil getter of the back face reads the
;;;; back fields, of any other face the front ones, as ScarletNX does. An
;;;; output through a pointer is an enum (4 bytes), an NVNboolean (1 byte)
;;;; or a ptrdiff_t (8 bytes).

(in-package :sys.nx.nvn)

;;; ---- NVNblendState --------------------------------------------------------------------------------------------

(defun nvn-blend-state-get-blend-target (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 3 0) (nr64 s)))

(defun nvn-blend-state-get-blend-func (s src dst src-a dst-a)
  (declare (type (unsigned-byte 64) s src dst src-a dst-a))
  (let ((w (nr64 s)))
    (declare (type (unsigned-byte 64) w))
    (nw32 src (ldb (byte 7 3) w))
    (nw32 dst (ldb (byte 7 10) w))
    (nw32 src-a (ldb (byte 7 17) w))
    (nw32 dst-a (ldb (byte 7 24) w)))
  nil)

(defun nvn-blend-state-get-blend-equation (s rgb alpha)
  (declare (type (unsigned-byte 64) s rgb alpha))
  (let ((w (nr64 s)))
    (declare (type (unsigned-byte 64) w))
    (nw32 rgb (ldb (byte 3 31) w))
    (nw32 alpha (ldb (byte 3 34) w)))
  nil)

;;; ---- NVNcolorState and NVNchannelMaskState --------------------------------------------------------------------

(defun nvn-color-state-get-blend-enable (s i)
  "target I's blend enable: 0 for I outside 0..7"
  (declare (type (unsigned-byte 64) s) (type (signed-byte 32) i))
  (if (and (>= i 0) (< i 8)) (ldb (byte 1 i) (nr32 s)) 0))

(defun nvn-color-state-get-logic-op (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 4 8) (nr32 s)))

(defun nvn-color-state-get-alpha-test (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 4 12) (nr32 s)))

(defun nvn-channel-mask-state-get-channel-mask (s i r g b a)
  "target I's four channel enables, each an NVNboolean: all 0 for I outside 0..7"
  (declare (type (unsigned-byte 64) s r g b a) (type (signed-byte 32) i))
  (let ((m (if (and (>= i 0) (< i 8)) (ldb (byte 4 (* 4 i)) (nr32 s)) 0)))
    (declare (type (unsigned-byte 32) m))
    (nw8 r (ldb (byte 1 0) m))
    (nw8 g (ldb (byte 1 1) m))
    (nw8 b (ldb (byte 1 2) m))
    (nw8 a (ldb (byte 1 3) m)))
  nil)

;;; ---- NVNdepthStencilState -------------------------------------------------------------------------------------

(defun nvn-depth-stencil-state-get-depth-test-enable (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 1 0) (nr64 s)))

(defun nvn-depth-stencil-state-get-depth-write-enable (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 1 1) (nr64 s)))

(defun nvn-depth-stencil-state-get-depth-func (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 4 2) (nr64 s)))

(defun nvn-depth-stencil-state-get-stencil-test-enable (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 1 6) (nr64 s)))

(defun nvn-depth-stencil-state-get-stencil-func (s face)
  (declare (type (unsigned-byte 64) s) (type (signed-byte 32) face))
  (if (= face +nvn-face-back+) (ldb (byte 4 11) (nr64 s)) (ldb (byte 4 7) (nr64 s))))

(defun nvn-depth-stencil-state-get-stencil-op (s face fail zfail zpass)
  (declare (type (unsigned-byte 64) s fail zfail zpass) (type (signed-byte 32) face))
  (let ((w (nr64 s)))
    (declare (type (unsigned-byte 64) w))
    (if (= face +nvn-face-back+)
        (progn (nw32 fail (ldb (byte 4 27) w)) (nw32 zfail (ldb (byte 4 31) w)) (nw32 zpass (ldb (byte 4 35) w)))
        (progn (nw32 fail (ldb (byte 4 15) w)) (nw32 zfail (ldb (byte 4 19) w)) (nw32 zpass (ldb (byte 4 23) w)))))
  nil)

;;; ---- NVNpolygonState and NVNmultisampleState ------------------------------------------------------------------

(defun nvn-polygon-state-get-cull-face (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 2 0) (nr32 s)))

(defun nvn-polygon-state-get-front-face (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 1 2) (nr32 s)))

(defun nvn-polygon-state-get-polygon-mode (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 2 3) (nr32 s)))

(defun nvn-polygon-state-get-polygon-offset-enables (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 3 5) (nr32 s)))

(defun nvn-multisample-state-get-multisample-enable (s)
  (declare (type (unsigned-byte 64) s))
  (if (= (nr8 s) 0) 0 1))

(defun nvn-multisample-state-get-samples (s)
  (declare (type (unsigned-byte 64) s))
  (nr8 (+ s 1)))

(defun nvn-multisample-state-get-alpha-to-coverage-enable (s)
  (declare (type (unsigned-byte 64) s))
  (if (= (nr8 (+ s 2)) 0) 0 1))

;;; ---- NVNvertexAttribState and NVNvertexStreamState ------------------------------------------------------------

(defun nvn-vertex-attrib-state-get-format (s format offset)
  "the format (an NVNformat, 4 bytes) and the offset (a ptrdiff_t, 8 bytes)"
  (declare (type (unsigned-byte 64) s format offset))
  (let ((w (nr32 s)))
    (declare (type (unsigned-byte 32) w))
    (nw32 format (ldb (byte 8 0) w))
    (nw64 offset (ldb (byte 19 8) w)))
  nil)

(defun nvn-vertex-attrib-state-get-stream-index (s)
  (declare (type (unsigned-byte 64) s))
  (ldb (byte 5 27) (nr32 s)))

(defun nvn-vertex-stream-state-get-stride (s)
  (declare (type (unsigned-byte 64) s))
  (nr32 s))

(defun nvn-vertex-stream-state-get-divisor (s)
  (declare (type (unsigned-byte 64) s))
  (nr32 (+ s 4)))

;;; ---- the hooks ------------------------------------------------------------------------------------------------

(defhook nvn-blend-state-get-blend-target "nvnBlendStateGetBlendTarget"
  :family state :ret :i32 :args ((s :addr)) :nvn-ret nvn-int :nvn-args (nvn-const-nvnblendstate*)
  (nvn-blend-state-get-blend-target s))
(defhook nvn-blend-state-get-blend-func "nvnBlendStateGetBlendFunc"
  :family state :ret :void :args ((s :addr) (src :addr) (dst :addr) (src-a :addr) (dst-a :addr)) :nvn-ret nvn-void :nvn-args (nvn-const-nvnblendstate* nvn-nvnblendfunc* nvn-nvnblendfunc* nvn-nvnblendfunc* nvn-nvnblendfunc*)
  (nvn-blend-state-get-blend-func s src dst src-a dst-a))
(defhook nvn-blend-state-get-blend-equation "nvnBlendStateGetBlendEquation"
  :family state :ret :void :args ((s :addr) (rgb :addr) (alpha :addr)) :nvn-ret nvn-void :nvn-args (nvn-const-nvnblendstate* nvn-nvnblendequation* nvn-nvnblendequation*)
  (nvn-blend-state-get-blend-equation s rgb alpha))
(defhook nvn-color-state-get-blend-enable "nvnColorStateGetBlendEnable"
  :family state :ret :bool :args ((s :addr) (i :i32)) :nvn-ret nvn-nvnboolean :nvn-args (nvn-const-nvncolorstate* nvn-int)
  (nvn-color-state-get-blend-enable s i))
(defhook nvn-color-state-get-logic-op "nvnColorStateGetLogicOp"
  :family state :ret :i32 :args ((s :addr)) :nvn-ret nvn-nvnlogicop :nvn-args (nvn-const-nvncolorstate*)
  (nvn-color-state-get-logic-op s))
(defhook nvn-color-state-get-alpha-test "nvnColorStateGetAlphaTest"
  :family state :ret :i32 :args ((s :addr)) :nvn-ret nvn-nvnalphafunc :nvn-args (nvn-const-nvncolorstate*)
  (nvn-color-state-get-alpha-test s))
(defhook nvn-channel-mask-state-get-channel-mask "nvnChannelMaskStateGetChannelMask"
  :family state :ret :void :args ((s :addr) (i :i32) (r :addr) (g :addr) (b :addr) (a :addr)) :nvn-ret nvn-void :nvn-args (nvn-const-nvnchannelmaskstate* nvn-int nvn-nvnboolean* nvn-nvnboolean* nvn-nvnboolean* nvn-nvnboolean*)
  (nvn-channel-mask-state-get-channel-mask s i r g b a))
(defhook nvn-depth-stencil-state-get-depth-test-enable "nvnDepthStencilStateGetDepthTestEnable"
  :family state :ret :bool :args ((s :addr)) :nvn-ret nvn-nvnboolean :nvn-args (nvn-const-nvndepthstencilstate*)
  (nvn-depth-stencil-state-get-depth-test-enable s))
(defhook nvn-depth-stencil-state-get-depth-write-enable "nvnDepthStencilStateGetDepthWriteEnable"
  :family state :ret :bool :args ((s :addr)) :nvn-ret nvn-nvnboolean :nvn-args (nvn-const-nvndepthstencilstate*)
  (nvn-depth-stencil-state-get-depth-write-enable s))
(defhook nvn-depth-stencil-state-get-depth-func "nvnDepthStencilStateGetDepthFunc"
  :family state :ret :i32 :args ((s :addr)) :nvn-ret nvn-nvndepthfunc :nvn-args (nvn-const-nvndepthstencilstate*)
  (nvn-depth-stencil-state-get-depth-func s))
(defhook nvn-depth-stencil-state-get-stencil-test-enable "nvnDepthStencilStateGetStencilTestEnable"
  :family state :ret :bool :args ((s :addr)) :nvn-ret nvn-nvnboolean :nvn-args (nvn-const-nvndepthstencilstate*)
  (nvn-depth-stencil-state-get-stencil-test-enable s))
(defhook nvn-depth-stencil-state-get-stencil-func "nvnDepthStencilStateGetStencilFunc"
  :family state :ret :i32 :args ((s :addr) (face :i32)) :nvn-ret nvn-nvnstencilfunc :nvn-args (nvn-const-nvndepthstencilstate* nvn-nvnface)
  (nvn-depth-stencil-state-get-stencil-func s face))
(defhook nvn-depth-stencil-state-get-stencil-op "nvnDepthStencilStateGetStencilOp"
  :family state :ret :void :args ((s :addr) (face :i32) (fail :addr) (zfail :addr) (zpass :addr)) :nvn-ret nvn-void :nvn-args (nvn-const-nvndepthstencilstate* nvn-nvnface nvn-nvnstencilop* nvn-nvnstencilop* nvn-nvnstencilop*)
  (nvn-depth-stencil-state-get-stencil-op s face fail zfail zpass))
(defhook nvn-polygon-state-get-cull-face "nvnPolygonStateGetCullFace"
  :family state :ret :i32 :args ((s :addr)) :nvn-ret nvn-nvnface :nvn-args (nvn-const-nvnpolygonstate*)
  (nvn-polygon-state-get-cull-face s))
(defhook nvn-polygon-state-get-front-face "nvnPolygonStateGetFrontFace"
  :family state :ret :i32 :args ((s :addr)) :nvn-ret nvn-nvnfrontface :nvn-args (nvn-const-nvnpolygonstate*)
  (nvn-polygon-state-get-front-face s))
(defhook nvn-polygon-state-get-polygon-mode "nvnPolygonStateGetPolygonMode"
  :family state :ret :i32 :args ((s :addr)) :nvn-ret nvn-nvnpolygonmode :nvn-args (nvn-const-nvnpolygonstate*)
  (nvn-polygon-state-get-polygon-mode s))
(defhook nvn-polygon-state-get-polygon-offset-enables "nvnPolygonStateGetPolygonOffsetEnables"
  :family state :ret :i32 :args ((s :addr)) :nvn-ret nvn-nvnpolygonoffsetenable :nvn-args (nvn-const-nvnpolygonstate*)
  (nvn-polygon-state-get-polygon-offset-enables s))
(defhook nvn-multisample-state-get-multisample-enable "nvnMultisampleStateGetMultisampleEnable"
  :family state :ret :bool :args ((s :addr)) :nvn-ret nvn-nvnboolean :nvn-args (nvn-const-nvnmultisamplestate*)
  (nvn-multisample-state-get-multisample-enable s))
(defhook nvn-multisample-state-get-samples "nvnMultisampleStateGetSamples"
  :family state :ret :i32 :args ((s :addr)) :nvn-ret nvn-int :nvn-args (nvn-const-nvnmultisamplestate*)
  (nvn-multisample-state-get-samples s))
(defhook nvn-multisample-state-get-alpha-to-coverage-enable "nvnMultisampleStateGetAlphaToCoverageEnable"
  :family state :ret :bool :args ((s :addr)) :nvn-ret nvn-nvnboolean :nvn-args (nvn-const-nvnmultisamplestate*)
  (nvn-multisample-state-get-alpha-to-coverage-enable s))
(defhook nvn-vertex-attrib-state-get-format "nvnVertexAttribStateGetFormat"
  :family state :ret :void :args ((s :addr) (format :addr) (offset :addr)) :nvn-ret nvn-void :nvn-args (nvn-const-nvnvertexattribstate* nvn-nvnformat* nvn-ptrdiff_t*)
  (nvn-vertex-attrib-state-get-format s format offset))
(defhook nvn-vertex-attrib-state-get-stream-index "nvnVertexAttribStateGetStreamIndex"
  :family state :ret :i32 :args ((s :addr)) :nvn-ret nvn-int :nvn-args (nvn-const-nvnvertexattribstate*)
  (nvn-vertex-attrib-state-get-stream-index s))
(defhook nvn-vertex-stream-state-get-stride "nvnVertexStreamStateGetStride"
  :family state :ret :isize :args ((s :addr)) :nvn-ret nvn-ptrdiff_t :nvn-args (nvn-const-nvnvertexstreamstate*)
  (nvn-vertex-stream-state-get-stride s))
(defhook nvn-vertex-stream-state-get-divisor "nvnVertexStreamStateGetDivisor"
  :family state :ret :i32 :args ((s :addr)) :nvn-ret nvn-int :nvn-args (nvn-const-nvnvertexstreamstate*)
  (nvn-vertex-stream-state-get-divisor s))
