;;;; grv.lisp - grvk.lisp's kernels against the reference kernel: grv lowered by src/isel/grvi915.lisp, the batch checked, run on the EU guest.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :present)

(defvar *grvd* (isa.i915:make-i915-drm))

(let ((d *grvd*))
  (when (and (= (isa.i915:i915-drm-open d) 1) (= (isa.i915:i915-drm-context d) 1)
             (= (isa.i915:i915-drm-alloc d #x10000) 0) (= (isa.i915:i915-drm-alloc d #x10000) 1)
             (= (isa.i915:i915-drm-alloc d #x10000) 2))
    (grvk-step d 1 37 5 #x1000 #x4000 #x8000)
    (grvk-step d 2 37 3 #x1000 #x4000 #x8000)
    (grvk-step d 3 (* 23 9) 23 #x1000 #x4000 #x8000)
    (grvk-step d 4 37 1 #x1000 #x4000 #x8000)
    (grvk-step d 5 37 #xC000 #x1000 #x4000 #x8000)
    (grvk-bind-step d #x9000))
  (isa.i915:i915-drm-close d))
