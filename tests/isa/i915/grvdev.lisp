;;;; grvdev.lisp - grvk.lisp's kernels on the device (the target i915_grvdev): each size only when the one before held.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The same steps as the test i915_grv (the EU guest), on the GPU through the render node: kernel 1 (SX)
;;;; and kernel 2 (grv's loops and a divergent if) over 37, 4096 and 1000000 lanes, kernel 3 (images through
;;;; the binding table: typed messages) of 23 x 9 and 1280 x 720 texels, kernel 4 (a load, a store to its word
;;;; and a load again) over 37 and 1000000 lanes, each word against Lisp.

(in-package :present)

(defvar *grvd* (isa.i915:make-i915-drm))

(define-entry main "main" ()
  (let ((d *grvd*) (ok 0))
    (declare (type u32 ok))
    (when (and (= (isa.i915:i915-drm-open d) 1) (= (isa.i915:i915-drm-check-chip d) 1)
               (= (isa.i915:i915-drm-context d) 1)
               (= (isa.i915:i915-drm-alloc d #x10000) 0) (= (isa.i915:i915-drm-alloc d #x10000) 1)
               (= (isa.i915:i915-drm-alloc d #x1000000) 2))
      (setq ok (if (and (= (grvk-step d 1 37 5 #x1000 #x4000 #x8000) 1)
                        (= (grvk-step d 2 37 3 #x1000 #x4000 #x8000) 1)
                        (= (grvk-step d 1 4096 7 #x1000 #x10000 #x20000) 1)
                        (= (grvk-step d 2 4096 5 #x1000 #x10000 #x20000) 1)
                        (= (grvk-step d 1 1000000 13 #x1000 #x10000 #x800000) 1)
                        (= (grvk-step d 2 1000000 4 #x1000 #x10000 #x800000) 1)
                        (= (grvk-step d 3 (* 23 9) 23 #x1000 #x10000 #x20000) 1)
                        (= (grvk-step d 3 (* 1280 720) 1280 #x1000 #x400000 #x800000) 1)
                        (= (grvk-step d 4 37 1 #x1000 #x4000 #x8000) 1)
                        (= (grvk-step d 4 1000000 1 #x1000 #x400000 #x800000) 1)
                        (= (grvk-step d 5 37 #xC000 #x1000 #x4000 #x8000) 1)
                        (= (grvk-step d 5 1000000 #xC00000 #x1000 #x400000 #x800000) 1)
                        (= (grvk-bind-step d #x9000) 1))
                   1 0)))
    (host-write-string (if (= ok 1) "i915: grv PASS" "i915: grv FAIL"))
    (host-newline)
    (isa.i915:i915-drm-close d)))
