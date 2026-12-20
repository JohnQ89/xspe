;; GPU-resident render targets (src/sys/nx/gpudraw.lisp, src/sys/nx/nvn/mem.lisp):
;;
;;   1. Registering [0x100000, 0x120000) via mx-gpu-resident-add keeps a dirty Vulkan target
;;      resident across mx-flush-targets (dirty stays 1, guest RAM keeps sentinel A5A5A5A5).
;;   2. Explicit mx-before-read on an overlapping range writes the GPU-resident target back
;;      to guest RAM (dirty -> 0, pixel = FF0000FF).
;;   3. mx-flush-all-targets (used by software compute) writes back a dirty GPU-resident target.
;;   4. mx-gpu-resident-remove restores normal mx-flush-targets writeback behavior.

(defpackage :present-mxresident-test
  (:use :cl :core :lib :dev.gpu.nvgpu :isa.nvsass)
  (:import-from :dev.gpu.nvgpu #:mx-method-index)
  (:export #:main))

(in-package :present-mxresident-test)

(defmacro mxi (name &rest idx) (apply #'mx-method-index :3d name idx))
(defun mxm (m v) (mx-3d-method 0 m v 1))

(defun show (label x)
  (declare (type (unsigned-byte 32) x))
  (host-write-string label) (host-write-string " ") (host-write-hex x 8) (host-newline))

(defun show-u64 (label x)
  (declare (type (unsigned-byte 64) x))
  (host-write-string label) (host-write-string " ") (host-write-udec x) (host-newline))

(defun gget (gva)
  (declare (type (unsigned-byte 64) gva))
  (wmem-read 32 (gmmu-translate gva)))

(defun gfill (gva words val)
  (declare (type (unsigned-byte 64) gva) (type (unsigned-byte 32) words val))
  (let ((pa (gmmu-translate gva)))
    (declare (type (unsigned-byte 64) pa))
    (dotimes (i words)
      (wmem-write 32 (+ pa (* 4 i)) val)))
  nil)

(defun clear-target (gva w h fmt mem pitch-or-w r g b a)
  (declare (type (unsigned-byte 64) gva) (type (unsigned-byte 32) w h fmt mem pitch-or-w)
           (type single-float r g b a))
  (mxm (mxi set-ct-select) 1)
  (mxm #x200 (ldb (byte 8 32) gva))
  (mxm #x201 (ldb (byte 32 0) gva))
  (mxm #x202 pitch-or-w)
  (mxm #x203 h)
  (mxm #x204 fmt)
  (mxm #x205 mem)
  (mxm #x206 1)
  (mxm #x3F8 0) (mxm #x3F9 0) (mxm #x3FA 0) (mxm #x3FB 0)
  (mxm #x48A w) (mxm #x48B h) (mxm #x48C 1) (mxm #x54E 0)
  (mxm #x3FD (ash w 16))
  (mxm #x3FE (ash h 16))
  (mxm #x360 (f32-bits r))
  (mxm #x361 (f32-bits g))
  (mxm #x362 (f32-bits b))
  (mxm #x363 (f32-bits a))
  (mxm #x43E 0)
  (mxm #x674 #x3C)
  nil)

(define-entry main "main" ()
  (host-wmem-reserve 39)
  (maxwell-reset)
  (mx-3d-reset 0)
  (gmmu-map #x100000 #x2000100000 #x20000 0)
  (if (/= (present:present-open 64 32 2) 0)
      (progn (host-write-string "SKIP: no Vulkan device") (host-newline))
      (progn
        ;; 1. GPU-resident range stays on GPU across mx-flush-targets
        (mx-gpu-resident-add #x100000 #x20000)
        (gfill #x100000 256 #xA5A5A5A5)
        (clear-target #x100000 16 16 #xD5 (ash 1 12) 64 1.0 0.0 0.0 1.0)
        (mx-flush-targets)
        (show-u64 "dirty after sync flush" (present:rtcache-dirty-p))
        (show "ram after sync flush" (gget #x100000))

        ;; 2. Explicit mx-before-read writes back the GPU-resident target
        (mx-before-read #x100000 #x400)
        (show-u64 "dirty after before-read" (present:rtcache-dirty-p))
        (show "ram after before-read" (gget #x100000))

        ;; 3. mx-flush-all-targets flushes even GPU-resident targets (for software compute)
        (gfill #x100000 256 #xA5A5A5A5)
        (clear-target #x100000 16 16 #xD5 (ash 1 12) 64 0.0 1.0 0.0 1.0)
        (mx-flush-all-targets)
        (show-u64 "dirty after flush-all" (present:rtcache-dirty-p))
        (show "ram after flush-all" (gget #x100000))

        ;; 4. Removing GPU-resident range restores normal mx-flush-targets writeback
        (mx-gpu-resident-remove #x100000 #x20000)
        (gfill #x100000 256 #xA5A5A5A5)
        (clear-target #x100000 16 16 #xD5 (ash 1 12) 64 0.0 0.0 1.0 1.0)
        (mx-flush-targets)
        (show-u64 "dirty after remove+flush" (present:rtcache-dirty-p))
        (show "ram after remove+flush" (gget #x100000))
        (present:present-close))))
