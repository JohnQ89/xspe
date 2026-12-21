;;;; mtlplan.lisp - the Metal buffer plan: guest memory imported in place where it is one pinned flat range.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The plan's facts are declared for core's solver (src/core/gfx/bufplan.lisp). A guest buffer
;;;; upload is by CPU copy today; where the run's :guest-import fact holds (the host reports guest
;;;; memory as one flat, unaliased mapping) the plan takes the import option and the pair binds the
;;;; guest memory's own Metal GPU address. A range that is not importable falls back to the copy.

(in-package :present)

(defconstant +mtl-guest-window+ #x100000000
  "the 32-bit guest address window")

;; :guest is guest memory imported in place; 4096 is the least host page, and 268435456 is the [MTLFST]
;; maxBufferLength baseline of Apple7 and later.
(define-buffer-host :mtl
  :memories ((:host-cached :where :host :cpu :cached :gpu :remote)
             (:system :where :host :cpu :cached :gpu :none)
             (:guest :where :host :cpu :cached :gpu :remote :from :system
                     :align 4096 :limit 268435456 :when :guest-import))
  ;; rates are not measured on Metal; the import option's terms are a strict subset of the copy's, so the
  ;; solver takes it by dominance where the fact holds
  :rates (((:cpu :read :system) nil) ((:cpu :write :host-cached) nil) ((:call :ffi) nil)
          ((:gpu :read :guest) nil))
  :classes (:guest-import)
  :engines ((:cpu-copy) (:gpu-compute))
  :in-flight 3)

(define-buffer :mtl guest :memory :system :writer :cpu :ring 1 :size 268435456 :align 4096)
(define-buffer :mtl upload :memory :host-cached :writer :cpu :ring 3 :size 16777216)
(define-buffer-copy :mtl guest-up :from guest :to upload :bytes (1 16777216)
  :options ((:copy :engine :cpu-copy
                   :terms (((:cpu :read :src) :bytes 1) ((:cpu :write :dst) :bytes 1) ((:call :ffi) :n 1)))
            (:import :engine :gpu-compute :import :src
                     :terms (((:call :ffi) :n 1))))
  :today :copy)

(defun present-guest-pinned ()
  "Set the Metal plan's :guest-import fact from the host: 1 for one flat, unaliased guest mapping"
  (bufplan-set-class :mtl :guest-import (host-mtlp-guest-pinned))
  nil)

(defun present-guest-address (ea bytes)
  "The Metal GPU address of guest memory EA..EA+BYTES imported in place, or 0 when the host cannot
   import that range (not one flat pinned mapping, out of range, over the limit, or no buffer)"
  (declare (type u32 ea bytes))
  (let ((addr 0))
    (declare (type u64 addr))
    (when (and (> bytes 0) (<= (+ (wrap 64 ea) bytes) +mtl-guest-window+))
      (let* ((pg (host-mtlp-guest-page))
             (mask (- pg 1))
             (base 0) (end 0) (len 0) (ptr 0))
        (declare (type u32 pg mask) (type u64 base end len ptr))
        (when (and (>= pg (bufplan-memory-align (:mtl :guest))) (= (logand pg mask) 0))
          (setq base (logand (wrap 64 ea) (lognot (wrap 64 mask)))
                end (logand (+ (wrap 64 ea) (wrap 64 bytes) (wrap 64 mask)) (lognot (wrap 64 mask)))
                len (- end base))
          (when (and (<= end +mtl-guest-window+) (<= len (bufplan-memory-limit (:mtl :guest))))
            (setq ptr (host-mtlp-guest-flat (wrap 32 base) (wrap 32 len)))
            (when (/= ptr 0)
              (setq addr (host-mtlp-guest-import ptr (wrap 32 len)
                                                 (wrap 32 (- (wrap 64 ea) base))
                                                 (host-mtlp-guest-gen))))))))
    addr))

(defun present-guest-window-address ()
  "The Metal GPU address of the whole guest memory window imported in place, or 0 when it is not one
   flat unaliased mapping or the window is past the import limit"
  (let ((bytes (host-mtlp-guest-size)))
    (declare (type u32 bytes))
    (if (> bytes 0) (present-guest-import-address 0 bytes) 0)))

(defun present-guest-import-address (ea bytes)
  "The Metal GPU address of guest memory EA..EA+BYTES when the plan takes the import option and the
   host imports it in place, else 0 (the pair falls back to the upload copy)"
  (declare (type u32 ea bytes))
  (let ((addr 0))
    (declare (type u64 addr))
    (bufplan-copy-case (:mtl guest-up bytes)
      (:import (setq addr (present-guest-address ea bytes)))
      (:copy nil))
    addr))
