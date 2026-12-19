;;;; write_batch.lisp - verify batched mx-wrote in nvgpu blit & upload, sync-point flushes, and reset cleanup.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :dev.gpu.nvgpu)

(host-wmem-reserve 39)

(defparameter *wb-count* 0)
(defparameter *wb-last-gva* 0)
(defparameter *wb-last-bytes* 0)
(defparameter *wb-read-seen-flushed* 0)

(defun mx-wrote (gva bytes)
  (declare (type (unsigned-byte 64) gva bytes))
  (setq *wb-count* (+ *wb-count* 1)
        *wb-last-gva* gva
        *wb-last-bytes* bytes)
  nil)

(defun mx-before-read (gva bytes)
  (declare (type (unsigned-byte 64) gva bytes))
  (mx-i2m-flush-all)
  (setq *wb-read-seen-flushed* (if (= *mx-i2m-pending* 0) 1 0))
  nil)

(defun wb-reset-log ()
  (setq *wb-count* 0 *wb-last-gva* 0 *wb-last-bytes* 0 *wb-read-seen-flushed* 0)
  nil)

(defconstant +guest+ #x1000000000)
(maxwell-reset)
(gmmu-map 0 +guest+ #x40000 0)

;; 1. 2D blit (16x16 RGBA8 = 1024 bytes): must issue ONE mx-wrote, not 1024 per-byte calls
(let ((ch 0)
      (src #x1000)
      (dst #x4000)
      (fmt (mxv :2d set-dst-format v a8b8g8r8))
      (pitch-layout (mxv :2d set-dst-memory-layout v pitch)))
  (dotimes (i 256)
    (wmem-write 32 (gmmu-translate (+ src (* 4 i))) (logior #xFF000000 i)))
  (setf (reg-2d ch set-src-format) fmt
        (reg-2d ch set-dst-format) fmt
        (reg-2d ch set-src-memory-layout) pitch-layout
        (reg-2d ch set-dst-memory-layout) pitch-layout
        (reg-2d ch set-src-offset-upper) 0
        (reg-2d ch set-src-offset-lower) src
        (reg-2d ch set-dst-offset-upper) 0
        (reg-2d ch set-dst-offset-lower) dst
        (reg-2d ch set-src-pitch) 64
        (reg-2d ch set-dst-pitch) 64
        (reg-2d ch set-src-width) 16
        (reg-2d ch set-src-height) 16
        (reg-2d ch set-dst-width) 16
        (reg-2d ch set-dst-height) 16
        (reg-2d ch set-pixels-from-memory-dst-x0) 0
        (reg-2d ch set-pixels-from-memory-dst-y0) 0
        (reg-2d ch set-pixels-from-memory-dst-width) 16
        (reg-2d ch set-pixels-from-memory-dst-height) 16
        (reg-2d ch set-pixels-from-memory-du-dx-int) 1
        (reg-2d ch set-pixels-from-memory-du-dx-frac) 0
        (reg-2d ch set-pixels-from-memory-dv-dy-int) 1
        (reg-2d ch set-pixels-from-memory-dv-dy-frac) 0
        (reg-2d ch set-pixels-from-memory-src-x0-int) 0
        (reg-2d ch set-pixels-from-memory-src-x0-frac) 0
        (reg-2d ch pixels-from-memory-src-y0-int) 0
        (reg-2d ch set-pixels-from-memory-src-y0-frac) 0)
  (wb-reset-log)
  (mx-blit ch)
  (unless (and (= *wb-count* 1) (= *wb-last-gva* dst) (= *wb-last-bytes* 1024))
    (error "blit expected 1 mx-wrote (0x~X, 1024), got count=~D gva=0x~X bytes=~D"
           dst *wb-count* *wb-last-gva* *wb-last-bytes*))
  (unless (and (= (wmem-read 32 (gmmu-translate dst)) #xFF000000)
               (= (wmem-read 32 (gmmu-translate (+ dst 1020))) #xFF0000FF))
    (error "blit destination pixel mismatch")))

;; 2. Complete linear I2M upload (64 bytes = 16 words): 0 mx-wrote while streaming, 1 on completion
(let ((ch 0)
      (dst #x8000)
      (linear (mxv :i2m launch-dma dst-memory-layout pitch)))
  (wb-reset-log)
  (mx-i2m-launch ch 2 64 1 0 dst 64 linear)
  (dotimes (w 15)
    (mx-i2m-data ch (+ #x1000 w)))
  (unless (and (= *wb-count* 0) (= *mx-i2m-pending* 1))
    (error "i2m mid-stream expected 0 writes & pending=1, got count=~D pending=~D" *wb-count* *mx-i2m-pending*))
  (mx-i2m-data ch #x100F)
  (unless (and (= *wb-count* 1) (= *wb-last-gva* dst) (= *wb-last-bytes* 64) (= *mx-i2m-pending* 0))
    (error "i2m completion expected 1 write (0x~X, 64) & pending=0, got count=~D gva=0x~X bytes=~D pending=~D"
           dst *wb-count* *wb-last-gva* *wb-last-bytes* *mx-i2m-pending*))
  (unless (= (wmem-read 32 (gmmu-translate (+ dst 60))) #x100F)
    (error "i2m last word mismatch")))

;; 3. Partial I2M upload flushed before mx-before-read, syncpoint incr, and launch replacement
(let ((ch 0)
      (dst #xA000)
      (linear (mxv :i2m launch-dma dst-memory-layout pitch)))
  (wb-reset-log)
  (mx-i2m-launch ch 2 64 1 0 dst 64 linear)
  (mx-i2m-data ch #xDEADBEEF)
  (unless (and (= *wb-count* 0) (= *mx-i2m-pending* 1))
    (error "partial i2m expected pending=1"))
  (mx-before-read dst 64)
  (unless (and (= *wb-count* 1) (= *wb-last-gva* dst) (= *wb-last-bytes* 4)
               (= *mx-i2m-pending* 0) (= *wb-read-seen-flushed* 1))
    (error "partial i2m before-read flush failed: count=~D gva=0x~X bytes=~D pending=~D"
           *wb-count* *wb-last-gva* *wb-last-bytes* *mx-i2m-pending*))

  ;; Partial I2M flushed before puller syncpoint increment
  (wb-reset-log)
  (mx-i2m-launch ch 2 64 1 0 (+ dst #x100) 64 linear)
  (mx-i2m-data ch #xCAFEBABE)
  (mx-puller-method ch 0 +p-syncpoint-b+ (logior (ash 1 8) 1) 0)
  (unless (and (= *wb-count* 1) (= *wb-last-gva* (+ dst #x100)) (= *wb-last-bytes* 4) (= *mx-i2m-pending* 0))
    (error "partial i2m syncpoint flush failed: count=~D pending=~D" *wb-count* *mx-i2m-pending*))

  ;; Partial I2M flushed when replaced by a new launch on same channel
  (wb-reset-log)
  (mx-i2m-launch ch 2 64 1 0 (+ dst #x200) 64 linear)
  (mx-i2m-data ch #x11223344)
  (mx-i2m-launch ch 2 64 1 0 (+ dst #x300) 64 linear)
  (unless (and (= *wb-count* 1) (= *wb-last-gva* (+ dst #x200)) (= *wb-last-bytes* 4) (= *mx-i2m-pending* 0))
    (error "partial i2m launch-replace flush failed: count=~D pending=~D" *wb-count* *mx-i2m-pending*)))

;; 4. maxwell-reset clears pending I2M state without firing stale mx-wrote after reset
(let ((ch 0)
      (linear (mxv :i2m launch-dma dst-memory-layout pitch)))
  (wb-reset-log)
  (mx-i2m-launch ch 2 64 1 0 #xC000 64 linear)
  (mx-i2m-data ch #x55667788)
  (unless (= *mx-i2m-pending* 1)
    (error "pre-reset expected pending=1"))
  (maxwell-reset)
  (unless (and (= *mx-i2m-pending* 0) (= (aref *mx-i2m-wact* ch) 0))
    (error "maxwell-reset did not clear pending i2m state"))
  (wb-reset-log)
  (mx-i2m-flush-all)
  (unless (= *wb-count* 0)
    (error "post-reset flush emitted stale mx-wrote")))

(format t "maxwell_write_batch: ok~%")
