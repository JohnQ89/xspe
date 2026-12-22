;;;; share.lisp - memory and fences the i915 host shares: the CPU's own pages, a buffer of another device, a batch after another's.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; One program for the reference kernel (the test i915_share) and the device (the target i915_sharedev). Two
;;;; contexts of their own, each with its file of the node, as two devices have.
;;;;
;;;;   pages    guest memory's page as a buffer: a batch stores in it, the CPU reads it there. No copy is made
;;;;   dma-buf  a buffer of the first context imported by the second, whose batch stores in it; read in the first's map
;;;;   fence    a long batch on the render engine, its last store a mark; then a batch on the blitter, of other buffers,
;;;;            waited for by its own sync file: when it had the first's to wait for, the mark is there, always. Without
;;;;            it the two engines run at once (said, not required: on the reference kernel a batch is over when given)

(in-package :isa.i915)

(defconstant +share-page+ #x20000)
(defvar *sh1* (make-i915-drm))
(defvar *sh2* (make-i915-drm))
(declaim (type i915-drm *sh1* *sh2*) (type u32 *share-bad* *share-stores*))
(defparameter *share-bad* 0)
(defparameter *share-stores* 200000 "the long batch: MI_STORE_DATA_IMM commands of 4 dwords")

(defun share-batch (d bo addr n v)
  "buffer BO of D := N stores at ADDR of 1 .. N - 1, then V -> its dwords"
  (declare (type i915-drm d) (type u8 bo) (type u64 addr) (type u32 n v))
  (let ((m (aref (drm-map d) bo)))
    (declare (type u32 m))
    (dotimes (k n)
      (let ((at (* 16 k)))
        (declare (type u32 at))
        (host-dev-map-write32 m at (i915-cmd-header "MI_STORE_DATA_IMM"))
        (host-dev-map-write32 m (+ at 4) (ldb (byte 32 0) addr))
        (host-dev-map-write32 m (+ at 8) (ldb (byte 32 32) addr))
        (host-dev-map-write32 m (+ at 12) (if (= k (- n 1)) v (+ k 1)))))
    (host-dev-map-write32 m (* 16 n) (i915-cmd-header "MI_BATCH_BUFFER_END"))
    (host-dev-map-write32 m (+ (* 16 n) 4) (i915-cmd-header "MI_NOOP"))
    (+ (* 4 n) 2)))

(defun share-check (what got want)
  (declare (type string what) (type u32 got want))
  (host-write-string "share: ")
  (host-write-string what)
  (host-write-string ": ")
  (host-write-hex got 8)
  (host-write-string (if (= got want) " right" " WRONG"))
  (host-newline)
  (unless (= got want) (setq *share-bad* (+ *share-bad* 1)))
  nil)

(defun share-open (d)
  "the device, a context, a batch buffer (0) of the long batch's size and a data page (1)"
  (declare (type i915-drm d))
  (if (and (= (i915-drm-open d) 1) (= (i915-drm-check-chip d) 1) (= (i915-drm-context d) 1)
           (= (i915-drm-alloc d (* 4096 (ceiling (+ (* 16 *share-stores*) 64) 4096))) 0)
           (= (i915-drm-alloc-shared d 4096) 1))
      1 0))

(defun share-store (d bo to n v engine fence-in)
  "a batch of N stores in buffer TO, the last V, on ENGINE after FENCE-IN -> its sync file, or -1"
  (declare (type i915-drm d) (type u8 bo to) (type u32 n v engine) (type s32 fence-in))
  (i915-drm-uses-none d)
  (i915-drm-uses d to +drm-written+)
  (i915-drm-exec-fenced d bo (share-batch d bo (aref (drm-gpu d) to) n v) engine fence-in))

(defun share-wait (f)
  "the CPU waits for the sync file F and closes it"
  (declare (type s32 f))
  (if (< f 0)
      (setq *share-bad* (+ *share-bad* 1))
      (progn (when (= (i915-drm-fence-wait f) 0) (setq *share-bad* (+ *share-bad* 1)))
             (host-dev-close f)))
  nil)

(defun share-pages ()
  (mem-write 32 +share-page+ #x11111111 :le)
  (let ((bo (i915-drm-import-user *sh1* (host-dev-guest-addr +share-page+ 4096) 4096)))
    (declare (type s32 bo))
    (when (< bo 0) (setq *share-bad* (+ *share-bad* 1)) (return-from share-pages nil))
    (let ((f (share-store *sh1* 0 (wrap 8 bo) 1 #x22222222 (i915-kmd-const "I915_EXEC_RENDER") -1)))
      (declare (type s32 f))
      (share-wait f)
      (share-check "the CPU's page after the GPU's store" (mem-read 32 +share-page+ :le) #x22222222)))
  nil)

(defun share-dmabuf ()
  (let ((fd (i915-drm-export *sh1* 1)))
    (declare (type s32 fd))
    (when (< fd 0) (setq *share-bad* (+ *share-bad* 1)) (return-from share-dmabuf nil))
    (let ((bo (i915-drm-import *sh2* fd 4096)))
      (declare (type s32 bo))
      ;; the same buffer again, and the first context's own: each device has it once, under one number
      (share-check "the buffer imported again has the number it had, plus" (wrap 32 (- (i915-drm-import *sh2* fd 4096) bo)) 0)
      (share-check "imported by the context that made it, its number" (wrap 32 (i915-drm-import *sh1* fd 4096)) 1)
      (share-check "taken for a page larger, refused" (wrap 32 (i915-drm-import *sh2* fd 8192)) #xFFFFFFFF)
      (host-dev-close fd)
      (when (< bo 0) (setq *share-bad* (+ *share-bad* 1)) (return-from share-dmabuf nil))
      (let ((f (share-store *sh2* 0 (wrap 8 bo) 1 #x33333333 (i915-kmd-const "I915_EXEC_RENDER") -1)))
        (declare (type s32 f))
        (share-wait f)
        (share-check "the first context's buffer after the second's store"
                     (host-dev-map-read32 (aref (drm-map *sh1*) 1) 0) #x33333333))))
  nil)

(defun share-fence (with mark)
  "the long batch ending with MARK, then the blitter's; the first's word once the second is over"
  (declare (type u32 with mark))
  (host-dev-map-write32 (aref (drm-map *sh1*) 1) 0 0)
  (let ((f1 (share-store *sh1* 0 1 *share-stores* mark (i915-kmd-const "I915_EXEC_RENDER") -1)) (f2 -1) (seen 0))
    (declare (type s32 f1 f2) (type u32 seen))
    (setq f2 (share-store *sh2* 0 1 1 1 (i915-kmd-const "I915_EXEC_BLT") (if (= with 1) f1 -1)))
    (share-wait f2)
    (setq seen (host-dev-map-read32 (aref (drm-map *sh1*) 1) 0))
    (share-wait f1)
    (if (= with 1)
        (share-check "the mark once the batch that waits for it is over" seen mark)
        (progn (host-write-string "share: with no fence, stores of the long batch done by then: ")
               (host-write-udec (if (= seen mark) *share-stores* seen))
               (host-write-string " of ")
               (host-write-udec *share-stores*)
               (host-newline))))
  nil)

(defun share-merge ()
  "a batch of each context, their sync files merged: the CPU waits for the one, then both words are there"
  (let ((f1 (share-store *sh1* 0 1 *share-stores* #xC0FFEE02 (i915-kmd-const "I915_EXEC_RENDER") -1))
        (f2 (share-store *sh2* 0 1 1 #xC0FFEE03 (i915-kmd-const "I915_EXEC_BLT") -1)) (f -1))
    (declare (type s32 f1 f2 f))
    (when (and (>= f1 0) (>= f2 0)) (setq f (i915-drm-fence-merge f1 f2)))
    (share-wait f)
    (share-check "the long batch's word after the merged sync file" (host-dev-map-read32 (aref (drm-map *sh1*) 1) 0) #xC0FFEE02)
    (share-check "the short one's" (host-dev-map-read32 (aref (drm-map *sh2*) 1) 0) #xC0FFEE03)
    (when (>= f1 0) (host-dev-close f1))
    (when (>= f2 0) (host-dev-close f2)))
  nil)

(define-entry main "main" ()
  (when (and (= (share-open *sh1*) 1) (= (share-open *sh2*) 1))
    (share-pages)
    (share-dmabuf)
    (share-fence 0 #xC0FFEE00)
    (share-fence 1 #xC0FFEE01)
    (share-merge)
    (host-write-string (if (= *share-bad* 0) "i915: share PASS" "i915: share FAIL"))
    (host-newline))
  (i915-drm-close *sh2*)
  (i915-drm-close *sh1*))
