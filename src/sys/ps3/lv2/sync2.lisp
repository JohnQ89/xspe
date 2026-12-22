;;;; sync2.lisp - cellSync2: mutexes, condition variables, semaphores and queues.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The 128-byte objects hold this implementation's state (big-endian):
;;;;   mutex      +0 magic "SY2M", +4 lock count, +8 recursive (u8), +12 owner tid
;;;;   cond       +0 magic "SY2C", +4 mutex EA, +8 buffer EA, +12 max waiters,
;;;;              +16 active waiter count, +20 next FIFO sequence number
;;;;   semaphore  +0 magic "SY2S", +4 count (s32)
;;;;   queue      +0 magic "SY2Q", +4 buffer EA, +8 element size, +12 depth,
;;;;              +16 head, +20 tail, +24 size
;;;; Contended PPU operations wait through HLE-RETRY and wake through
;;;; HLE-RETRY-WAKE. Condition variables store per-waiter slots (128 bytes
;;;; each) in the caller's waiter buffer for FIFO signaling and recursive
;;;; mutex depth restoration. Queues store ring elements at the start of
;;;; their buffer (128-byte aligned data area plus waiter space).
;;;; TODO: SPURS task/job waiters.

(in-package :sys.ps3.lv2)

(defconstant cell_sync2_error_again #x80410C01)
(defconstant cell_sync2_error_inval #x80410C02)
(defconstant cell_sync2_error_nomem #x80410C04)
(defconstant cell_sync2_error_deadlk #x80410C08)
(defconstant cell_sync2_error_perm #x80410C09)
(defconstant cell_sync2_error_busy #x80410C0A)
(defconstant cell_sync2_error_stat #x80410C0F)
(defconstant cell_sync2_error_align #x80410C10)
(defconstant cell_sync2_error_null_pointer #x80410C11)

;; PPU thread, PPU fiber, SPURS task, SPURS job, SPURS job-queue job
(defconstant sync2-all-thread-types #x010F)
(defconstant sync2-mutex-magic #x5359324D)       ; "SY2M"
(defconstant sync2-cond-magic #x53593243)        ; "SY2C"
(defconstant sync2-sema-magic #x53593253)        ; "SY2S"
(defconstant sync2-queue-magic #x53593251)       ; "SY2Q"
(defconstant sync2-waiter-bytes 128)
(defconstant sync2-waiter-free 0)
(defconstant sync2-waiter-waiting 1)
(defconstant sync2-waiter-signaled 2)

(define-guest-struct cell-sync2-mutex-attribute
  (sdk-version u32) (thread-types u16) (max-waiters u16) (recursive u8) (padding u8)
  (name u8 32) (reserved u8 86))

(define-guest-struct cell-sync2-cond-attribute
  (sdk-version u32) (max-waiters u16) (name u8 32) (reserved u8 90))

(define-guest-struct cell-sync2-semaphore-attribute
  (sdk-version u32) (thread-types u16) (max-waiters u16) (name u8 32) (reserved u8 88))

(define-guest-struct cell-sync2-queue-attribute
  (sdk-version u32) (thread-types u32) (element-size u32) (depth u32)
  (max-push-waiters u16) (max-pop-waiters u16) (name u8 32) (reserved u8 76))


;;; ---- attributes and buffer sizes ------------------------------------------------------

(defhle "cellSync2" "_cellSync2MutexAttributeInitialize" ((attr u32) (sdk-version u32))
  (when (= attr 0) (return-from hle cell_sync2_error_null_pointer))
  (guest-fill attr (guest-sizeof cell-sync2-mutex-attribute) 0)
  (guest-set cell-sync2-mutex-attribute sdk-version attr sdk-version)
  (guest-set cell-sync2-mutex-attribute thread-types attr sync2-all-thread-types)
  (guest-set cell-sync2-mutex-attribute max-waiters attr 15)
  (guest-write-literal (+ attr (guest-offset cell-sync2-mutex-attribute name)) "CellSync2Mutex")
  cell_ok)

(defhle "cellSync2" "_cellSync2CondAttributeInitialize" ((attr u32) (sdk-version u32))
  (when (= attr 0) (return-from hle cell_sync2_error_null_pointer))
  (guest-fill attr (guest-sizeof cell-sync2-cond-attribute) 0)
  (guest-set cell-sync2-cond-attribute sdk-version attr sdk-version)
  (guest-set cell-sync2-cond-attribute max-waiters attr 15)
  (guest-write-literal (+ attr (guest-offset cell-sync2-cond-attribute name)) "CellSync2Cond")
  cell_ok)

(defhle "cellSync2" "_cellSync2SemaphoreAttributeInitialize" ((attr u32) (sdk-version u32))
  (when (= attr 0) (return-from hle cell_sync2_error_null_pointer))
  (guest-fill attr (guest-sizeof cell-sync2-semaphore-attribute) 0)
  (guest-set cell-sync2-semaphore-attribute sdk-version attr sdk-version)
  (guest-set cell-sync2-semaphore-attribute thread-types attr sync2-all-thread-types)
  (guest-set cell-sync2-semaphore-attribute max-waiters attr 1)
  (guest-write-literal (+ attr (guest-offset cell-sync2-semaphore-attribute name)) "CellSync2Semaphore")
  cell_ok)

(defhle "cellSync2" "_cellSync2QueueAttributeInitialize" ((attr u32) (sdk-version u32))
  (when (= attr 0) (return-from hle cell_sync2_error_null_pointer))
  (guest-fill attr (guest-sizeof cell-sync2-queue-attribute) 0)
  (guest-set cell-sync2-queue-attribute sdk-version attr sdk-version)
  (guest-set cell-sync2-queue-attribute thread-types attr sync2-all-thread-types)
  (guest-set cell-sync2-queue-attribute element-size attr 16)
  (guest-set cell-sync2-queue-attribute depth attr 1024)
  (guest-set cell-sync2-queue-attribute max-push-waiters attr 15)
  (guest-set cell-sync2-queue-attribute max-pop-waiters attr 15)
  (guest-write-literal (+ attr (guest-offset cell-sync2-queue-attribute name)) "CellSync2Queue")
  cell_ok)

(defun sync2-estimate (waiters size)
  (declare (type (unsigned-byte 32) waiters size))
  (cond ((= size 0) cell_sync2_error_null_pointer)
        ((> waiters #x8000) cell_sync2_error_inval)
        (t (mem-write 32 size (* waiters sync2-waiter-bytes)) cell_ok)))

(defhle "cellSync2" "cellSync2MutexEstimateBufferSize" ((attr u32) (size u32))
  (if (= attr 0)
      cell_sync2_error_null_pointer
      (sync2-estimate (guest-ref cell-sync2-mutex-attribute max-waiters attr) size)))

(defhle "cellSync2" "cellSync2CondEstimateBufferSize" ((attr u32) (size u32))
  (cond ((or (= attr 0) (= size 0)) cell_sync2_error_null_pointer)
        ((= (guest-ref cell-sync2-cond-attribute max-waiters attr) 0) cell_sync2_error_inval)
        (t (sync2-estimate (guest-ref cell-sync2-cond-attribute max-waiters attr) size))))

(defhle "cellSync2" "cellSync2SemaphoreEstimateBufferSize" ((attr u32) (size u32))
  (if (= attr 0)
      cell_sync2_error_null_pointer
      (sync2-estimate (guest-ref cell-sync2-semaphore-attribute max-waiters attr) size)))

(defun sync2-queue-buffer-size (esize depth max-push max-pop)
  "Required buffer size in bytes for queue attributes, or 0 if invalid or overflowing 32 bits."
  (declare (type (unsigned-byte 32) esize depth max-push max-pop))
  (when (or (= esize 0) (> esize 16384) (/= (logand esize 15) 0)
            (= depth 0) (> depth #xFFFFFFFC)
            (> max-push #x8000) (> max-pop #x8000))
    (return-from sync2-queue-buffer-size 0))
  (let* ((raw (* (the (unsigned-byte 64) esize) (the (unsigned-byte 64) depth)))
         (data-bytes (logand (+ raw 127) #xFFFFFFFFFFFFFF80))
         (waiter-bytes (* (+ (the (unsigned-byte 64) max-push) max-pop) sync2-waiter-bytes))
         (total (+ data-bytes waiter-bytes)))
    (declare (type (unsigned-byte 64) raw data-bytes waiter-bytes total))
    (if (<= total #xFFFFFFFF) total 0)))

(defhle "cellSync2" "cellSync2QueueEstimateBufferSize" ((attr u32) (size u32))
  (when (or (= attr 0) (= size 0)) (return-from hle cell_sync2_error_null_pointer))
  (let* ((esize (guest-ref cell-sync2-queue-attribute element-size attr))
         (depth (guest-ref cell-sync2-queue-attribute depth attr))
         (max-push (guest-ref cell-sync2-queue-attribute max-push-waiters attr))
         (max-pop (guest-ref cell-sync2-queue-attribute max-pop-waiters attr))
         (total (sync2-queue-buffer-size esize depth max-push max-pop)))
    (declare (type (unsigned-byte 64) total))
    (if (> total 0)
        (progn (mem-write 32 size (wrap 32 total)) cell_ok)
        cell_sync2_error_inval)))

;;; ---- mutex ------------------------------------------------------------------------

(defhle "cellSync2" "cellSync2MutexInitialize" ((mutex u32) (buffer u32) (attr u32))
  (cond ((or (= mutex 0) (= attr 0)) cell_sync2_error_null_pointer)
        ((/= (logand mutex 127) 0) cell_sync2_error_align)
        ((and (> (guest-ref cell-sync2-mutex-attribute max-waiters attr) 0) (= buffer 0))
         cell_sync2_error_null_pointer)
        ((> (guest-ref cell-sync2-mutex-attribute max-waiters attr) #x8000) cell_sync2_error_inval)
        (t (guest-fill mutex 128 0)
           (mem-write 32 mutex sync2-mutex-magic)
           (mem-write 8 (+ mutex 8) (if (= (guest-ref cell-sync2-mutex-attribute recursive attr) 0) 0 1))
           cell_ok)))

(defun sync2-mutex-error (mutex)
  (declare (type (unsigned-byte 32) mutex))
  (cond ((= mutex 0) cell_sync2_error_null_pointer)
        ((/= (logand mutex 127) 0) cell_sync2_error_align)
        ((/= (mem-read 32 mutex) sync2-mutex-magic) cell_sync2_error_stat)
        (t cell_ok)))

(defhle "cellSync2" "cellSync2MutexFinalize" ((mutex u32))
  (let ((e (sync2-mutex-error mutex)))
    (cond ((/= e cell_ok) e)
          ((/= (mem-read 32 (+ mutex 4)) 0) cell_sync2_error_busy)
          (t (mem-write 32 mutex 0) cell_ok))))

;; The mutex (128 bytes, ours): the magic at 0, the lock count at 4, 1 at 8
;; when recursive, the owner's thread id at 12.

;; -> CELL_OK and the mutex taken; CELL_SYNC2_ERROR_BUSY when another thread
;; holds it; CELL_SYNC2_ERROR_DEADLK when this thread holds a mutex that is
;; not recursive
(defun sync2-mutex-take (mutex)
  (declare (type (unsigned-byte 32) mutex))
  (let ((n (mem-read 32 (+ mutex 4))) (me (ppu-thread-current-id)))
    (cond ((= n 0) (mem-write 32 (+ mutex 4) 1) (mem-write 32 (+ mutex 12) me) cell_ok)
          ((/= (mem-read 32 (+ mutex 12)) me) cell_sync2_error_busy)
          ((/= (mem-read 8 (+ mutex 8)) 0) (mem-write 32 (+ mutex 4) (wrap 32 (+ n 1))) cell_ok)
          (t cell_sync2_error_deadlk))))

(defhle "cellSync2" "cellSync2MutexLock" ((mutex u32) (config u32))
  (let ((e (sync2-mutex-error mutex)))
    (if (/= e cell_ok)
        e
        (let ((r (sync2-mutex-take mutex)))
          ;; held by another thread: try again when this one next runs
          ;; TODO: SPURS task/job waiters
          (if (= r cell_sync2_error_busy) (hle-retry cpu mutex) r)))))

(defhle "cellSync2" "cellSync2MutexTryLock" ((mutex u32) (config u32))
  (let ((e (sync2-mutex-error mutex)))
    (if (/= e cell_ok) e (sync2-mutex-take mutex))))

(defhle "cellSync2" "cellSync2MutexUnlock" ((mutex u32) (config u32))
  (let ((e (sync2-mutex-error mutex)) (n (mem-read 32 (+ mutex 4))))
    (cond ((/= e cell_ok) e)
          ((or (= n 0) (/= (mem-read 32 (+ mutex 12)) (ppu-thread-current-id))) cell_sync2_error_perm)
          (t (mem-write 32 (+ mutex 4) (- n 1))
             (when (= n 1)
               (mem-write 32 (+ mutex 12) 0)
               (hle-retry-wake mutex))
             cell_ok))))

;;; ---- semaphore ----------------------------------------------------------------------

(defhle "cellSync2" "cellSync2SemaphoreInitialize" ((sema u32) (buffer u32) (initial s32) (attr u32))
  (when (or (= sema 0) (= attr 0)) (return-from hle cell_sync2_error_null_pointer))
  (let ((waiters (guest-ref cell-sync2-semaphore-attribute max-waiters attr)))
    (cond ((and (>= waiters 2) (= buffer 0)) cell_sync2_error_null_pointer)
          ((/= (logand sema 127) 0) cell_sync2_error_align)
          ((or (> initial #x7FFFFF) (< initial -8388608) (= waiters 0) (and (= waiters 1) (/= buffer 0)))
           cell_sync2_error_inval)
          (t (guest-fill sema 128 0)
             (mem-write 32 sema sync2-sema-magic)
             (mem-write 32 (+ sema 4) (wrap 32 initial))
             cell_ok))))

(defun sync2-sema-error (sema count)
  (declare (type (unsigned-byte 32) sema count))
  (cond ((= sema 0) cell_sync2_error_null_pointer)
        ((/= (logand sema 127) 0) cell_sync2_error_align)
        ((> count #x7FFFFF) cell_sync2_error_inval)
        ((/= (mem-read 32 sema) sync2-sema-magic) cell_sync2_error_stat)
        (t cell_ok)))

(defun sync2-sema-count (sema)
  (declare (type (unsigned-byte 32) sema))
  (sext 32 (mem-read 32 (+ sema 4))))

(defhle "cellSync2" "cellSync2SemaphoreFinalize" ((sema u32))
  (let ((e (sync2-sema-error sema 0)))
    (if (/= e cell_ok) e (progn (mem-write 32 sema 0) cell_ok))))

(defhle "cellSync2" "cellSync2SemaphoreAcquire" ((sema u32) (count u32) (config u32))
  (let ((e (sync2-sema-error sema count)))
    (cond ((/= e cell_ok) e)
          ((>= (sync2-sema-count sema) count)
           (mem-write 32 (+ sema 4) (wrap 32 (- (sync2-sema-count sema) count)))
           cell_ok)
          (t (hle-retry cpu sema)))))

(defhle "cellSync2" "cellSync2SemaphoreTryAcquire" ((sema u32) (count u32) (config u32))
  (let ((e (sync2-sema-error sema count)))
    (cond ((/= e cell_ok) e)
          ((>= (sync2-sema-count sema) count)
           (mem-write 32 (+ sema 4) (wrap 32 (- (sync2-sema-count sema) count)))
           cell_ok)
          (t cell_sync2_error_busy))))

(defhle "cellSync2" "cellSync2SemaphoreRelease" ((sema u32) (count u32) (config u32))
  (let ((e (sync2-sema-error sema count)))
    (cond ((/= e cell_ok) e)
          ((> (+ (sync2-sema-count sema) count) #x7FFFFF) cell_sync2_error_inval)
          (t (mem-write 32 (+ sema 4) (wrap 32 (+ (sync2-sema-count sema) count)))
             (hle-retry-wake sema)
             cell_ok))))

(defhle "cellSync2" "cellSync2SemaphoreGetCount" ((sema u32) (count u32))
  (let ((e (sync2-sema-error sema 0)))
    (cond ((/= e cell_ok) e)
          ((= count 0) cell_sync2_error_null_pointer)
          (t (mem-write 32 count (wrap 32 (sync2-sema-count sema))) cell_ok))))

;;; ---- cond --------------------------------------------------------------------------
;; The cond (128 bytes, ours): magic at 0, bound mutex EA at 4, buffer EA at 8,
;; max-waiters at 12, active waiter count at 16, next FIFO sequence at 20.
;; Each waiter slot in the buffer (128 bytes): state at 0 (0 free, 1 waiting,
;; 2 signaled), thread id at 4, saved mutex lock count at 8, FIFO order at 12.

(defhle "cellSync2" "cellSync2CondInitialize" ((cv u32) (mutex u32) (buffer u32) (attr u32))
  (when (or (= cv 0) (= mutex 0) (= attr 0)) (return-from hle cell_sync2_error_null_pointer))
  (let ((max-waiters (guest-ref cell-sync2-cond-attribute max-waiters attr)))
    (cond ((or (/= (logand cv 127) 0) (/= (logand mutex 127) 0)) cell_sync2_error_align)
          ((or (= max-waiters 0) (> max-waiters #x8000)) cell_sync2_error_inval)
          ((= buffer 0) cell_sync2_error_null_pointer)
          ((/= (mem-read 32 mutex) sync2-mutex-magic) cell_sync2_error_stat)
          (t (guest-fill cv 128 0)
             (mem-write 32 cv sync2-cond-magic)
             (mem-write 32 (+ cv 4) mutex)
             (mem-write 32 (+ cv 8) buffer)
             (mem-write 32 (+ cv 12) max-waiters)
             (dotimes (i max-waiters)
               (let ((slot (+ buffer (* i sync2-waiter-bytes))))
                 (mem-write 32 slot sync2-waiter-free)
                 (mem-write 32 (+ slot 4) 0)
                 (mem-write 32 (+ slot 8) 0)
                 (mem-write 32 (+ slot 12) 0)))
             cell_ok))))

(defun sync2-cond-error (cv)
  (declare (type (unsigned-byte 32) cv))
  (cond ((= cv 0) cell_sync2_error_null_pointer)
        ((/= (logand cv 127) 0) cell_sync2_error_align)
        ((/= (mem-read 32 cv) sync2-cond-magic) cell_sync2_error_stat)
        (t cell_ok)))

(defun sync2-cond-find-waiter (buf max-waiters tid)
  (declare (type (unsigned-byte 32) buf max-waiters tid))
  (dotimes (i max-waiters max-waiters)
    (let ((slot (+ buf (* i sync2-waiter-bytes))))
      (when (and (/= (mem-read 32 slot) sync2-waiter-free)
                 (= (mem-read 32 (+ slot 4)) tid))
        (return i)))))

(defun sync2-cond-free-slot (buf max-waiters)
  (declare (type (unsigned-byte 32) buf max-waiters))
  (dotimes (i max-waiters max-waiters)
    (when (= (mem-read 32 (+ buf (* i sync2-waiter-bytes))) sync2-waiter-free)
      (return i))))

(defhle "cellSync2" "cellSync2CondFinalize" ((cv u32))
  (let ((e (sync2-cond-error cv)))
    (cond ((/= e cell_ok) e)
          ((/= (mem-read 32 (+ cv 16)) 0) cell_sync2_error_busy)
          (t (mem-write 32 cv 0) cell_ok))))

(defhle "cellSync2" "cellSync2CondWait" ((cv u32) (config u32))
  (let ((e (sync2-cond-error cv)))
    (when (/= e cell_ok) (return-from hle e)))
  (let* ((mutex (mem-read 32 (+ cv 4)))
         (me-err (sync2-mutex-error mutex)))
    (when (/= me-err cell_ok) (return-from hle me-err))
    (let* ((buf (mem-read 32 (+ cv 8)))
           (max-waiters (mem-read 32 (+ cv 12)))
           (active (mem-read 32 (+ cv 16)))
           (me (ppu-thread-current-id))
           (idx (if (= active 0) max-waiters (sync2-cond-find-waiter buf max-waiters me))))
      (cond
        ((= idx max-waiters)
         ;; first entry: verify mutex ownership, enqueue waiter, release mutex, retry on cv
         (let ((depth (mem-read 32 (+ mutex 4)))
               (owner (mem-read 32 (+ mutex 12))))
           (when (or (= depth 0) (/= owner me))
             (return-from hle cell_sync2_error_perm))
           (let ((free-idx (sync2-cond-free-slot buf max-waiters)))
             (when (= free-idx max-waiters)
               (return-from hle cell_sync2_error_busy))
             (let ((slot (+ buf (* free-idx sync2-waiter-bytes)))
                   (seq (mem-read 32 (+ cv 20))))
               (mem-write 32 (+ cv 20) (wrap 32 (+ seq 1)))
               (mem-write 32 slot sync2-waiter-waiting)
               (mem-write 32 (+ slot 4) me)
               (mem-write 32 (+ slot 8) depth)
               (mem-write 32 (+ slot 12) seq)
               (mem-write 32 (+ cv 16) (wrap 32 (+ (mem-read 32 (+ cv 16)) 1)))
               (mem-write 32 (+ mutex 4) 0)
               (mem-write 32 (+ mutex 12) 0)
               (hle-retry-wake mutex)
               (hle-retry cpu cv)))))
        (t
         (let* ((slot (+ buf (* idx sync2-waiter-bytes)))
                (state (mem-read 32 slot)))
           (cond
             ((= state sync2-waiter-waiting)
              (hle-retry cpu cv))
             (t
              ;; signaled: re-acquire mutex with saved recursive depth, or retry on mutex
              (cond
                ((= (mem-read 32 (+ mutex 4)) 0)
                 (let ((saved-depth (mem-read 32 (+ slot 8)))
                       (waiters (mem-read 32 (+ cv 16))))
                   (mem-write 32 (+ mutex 4) saved-depth)
                   (mem-write 32 (+ mutex 12) me)
                   (mem-write 32 slot sync2-waiter-free)
                   (mem-write 32 (+ slot 4) 0)
                   (mem-write 32 (+ slot 8) 0)
                   (mem-write 32 (+ slot 12) 0)
                   (when (> waiters 0)
                     (mem-write 32 (+ cv 16) (- waiters 1)))
                   cell_ok))
                (t (hle-retry cpu mutex)))))))))))

(defhle "cellSync2" "cellSync2CondSignal" ((cv u32) (config u32))
  (let ((e (sync2-cond-error cv)))
    (when (/= e cell_ok) (return-from hle e)))
  (when (= (mem-read 32 (+ cv 16)) 0) (return-from hle cell_ok))
  (let* ((buf (mem-read 32 (+ cv 8)))
         (max-waiters (mem-read 32 (+ cv 12)))
         (best max-waiters)
         (best-order 0))
    (declare (type (unsigned-byte 32) best best-order))
    (dotimes (i max-waiters)
      (let ((slot (+ buf (* i sync2-waiter-bytes))))
        (when (= (mem-read 32 slot) sync2-waiter-waiting)
          (let ((ord (mem-read 32 (+ slot 12))))
            (when (or (= best max-waiters)
                      (< (sext 32 (wrap 32 (- ord best-order))) 0))
              (setq best i best-order ord))))))
    (when (< best max-waiters)
      (mem-write 32 (+ buf (* best sync2-waiter-bytes)) sync2-waiter-signaled)
      (hle-retry-wake cv))
    cell_ok))

(defhle "cellSync2" "cellSync2CondSignalAll" ((cv u32) (config u32))
  (let ((e (sync2-cond-error cv)))
    (when (/= e cell_ok) (return-from hle e)))
  (when (= (mem-read 32 (+ cv 16)) 0) (return-from hle cell_ok))
  (let ((buf (mem-read 32 (+ cv 8)))
        (max-waiters (mem-read 32 (+ cv 12)))
        (woke 0))
    (declare (type (unsigned-byte 32) woke))
    (dotimes (i max-waiters)
      (let ((slot (+ buf (* i sync2-waiter-bytes))))
        (when (= (mem-read 32 slot) sync2-waiter-waiting)
          (mem-write 32 slot sync2-waiter-signaled)
          (setq woke 1))))
    (when (/= woke 0)
      (hle-retry-wake cv))
    cell_ok))

;;; ---- queue -------------------------------------------------------------------------
;; The queue (128 bytes, ours): magic at 0, buffer EA at 4, element-size at 8,
;; depth at 12, head at 16, tail at 20, size at 24.
;; Pop retries wait on QUEUE; push retries wait on (+ QUEUE 4).

(defhle "cellSync2" "cellSync2QueueInitialize" ((queue u32) (buffer u32) (attr u32))
  (when (or (= queue 0) (= buffer 0) (= attr 0)) (return-from hle cell_sync2_error_null_pointer))
  (when (or (/= (logand queue 127) 0) (/= (logand buffer 127) 0))
    (return-from hle cell_sync2_error_align))
  (let ((esize (guest-ref cell-sync2-queue-attribute element-size attr))
        (depth (guest-ref cell-sync2-queue-attribute depth attr))
        (max-push (guest-ref cell-sync2-queue-attribute max-push-waiters attr))
        (max-pop (guest-ref cell-sync2-queue-attribute max-pop-waiters attr)))
    (when (= (sync2-queue-buffer-size esize depth max-push max-pop) 0)
      (return-from hle cell_sync2_error_inval))
    (guest-fill queue 128 0)
    (mem-write 32 queue sync2-queue-magic)
    (mem-write 32 (+ queue 4) buffer)
    (mem-write 32 (+ queue 8) esize)
    (mem-write 32 (+ queue 12) depth)
    cell_ok))

(defun sync2-queue-error (queue)
  (declare (type (unsigned-byte 32) queue))
  (cond ((= queue 0) cell_sync2_error_null_pointer)
        ((/= (logand queue 127) 0) cell_sync2_error_align)
        ((/= (mem-read 32 queue) sync2-queue-magic) cell_sync2_error_stat)
        (t cell_ok)))

(defhle "cellSync2" "cellSync2QueueFinalize" ((queue u32))
  (let ((e (sync2-queue-error queue)))
    (if (/= e cell_ok) e (progn (mem-write 32 queue 0) cell_ok))))

(defun sync2-queue-try-push (queue data)
  (declare (type (unsigned-byte 32) queue data))
  (let ((size (mem-read 32 (+ queue 24)))
        (depth (mem-read 32 (+ queue 12))))
    (if (< size depth)
        (let ((buf (mem-read 32 (+ queue 4)))
              (esize (mem-read 32 (+ queue 8)))
              (tail (mem-read 32 (+ queue 20))))
          (guest-copy (+ buf (* tail esize)) data esize)
          (mem-write 32 (+ queue 20) (mod (+ tail 1) depth))
          (mem-write 32 (+ queue 24) (+ size 1))
          (hle-retry-wake queue)
          cell_ok)
        cell_sync2_error_busy)))

(defun sync2-queue-try-pop (queue data)
  (declare (type (unsigned-byte 32) queue data))
  (let ((size (mem-read 32 (+ queue 24))))
    (if (> size 0)
        (let ((buf (mem-read 32 (+ queue 4)))
              (esize (mem-read 32 (+ queue 8)))
              (depth (mem-read 32 (+ queue 12)))
              (head (mem-read 32 (+ queue 16))))
          (guest-copy data (+ buf (* head esize)) esize)
          (mem-write 32 (+ queue 16) (mod (+ head 1) depth))
          (mem-write 32 (+ queue 24) (- size 1))
          (hle-retry-wake (+ queue 4))
          cell_ok)
        cell_sync2_error_busy)))

(defhle "cellSync2" "cellSync2QueuePush" ((queue u32) (data u32) (config u32))
  (let ((e (sync2-queue-error queue)))
    (cond ((/= e cell_ok) e)
          ((= data 0) cell_sync2_error_null_pointer)
          (t (let ((r (sync2-queue-try-push queue data)))
               (if (= r cell_sync2_error_busy) (hle-retry cpu (+ queue 4)) r))))))

;; cellSync2QueueTryPush(queue, data[], numData, config): DATA is an array of NUM-DATA u32 element pointers.
;; UNVERIFIED: when 0 < (depth - size) < num-data (partial fit), returns CELL_SYNC2_ERROR_BUSY without a partial push.
(defhle "cellSync2" "cellSync2QueueTryPush" ((queue u32) (data u32) (num-data u32) (config u32))
  (let ((e (sync2-queue-error queue)))
    (when (/= e cell_ok) (return-from hle e)))
  (when (= data 0) (return-from hle cell_sync2_error_null_pointer))
  (when (= num-data 0) (return-from hle cell_ok))
  (let ((size (mem-read 32 (+ queue 24)))
        (depth (mem-read 32 (+ queue 12))))
    (when (< (- depth size) num-data)
      (return-from hle cell_sync2_error_busy))
    (dotimes (i num-data)
      (when (= (mem-read 32 (+ data (* i 4))) 0)
        (return-from hle cell_sync2_error_null_pointer)))
    (dotimes (i num-data)
      (sync2-queue-try-push queue (mem-read 32 (+ data (* i 4)))))
    cell_ok))

(defhle "cellSync2" "cellSync2QueuePop" ((queue u32) (data u32) (config u32))
  (let ((e (sync2-queue-error queue)))
    (cond ((/= e cell_ok) e)
          ((= data 0) cell_sync2_error_null_pointer)
          (t (let ((r (sync2-queue-try-pop queue data)))
               (if (= r cell_sync2_error_busy) (hle-retry cpu queue) r))))))

(defhle "cellSync2" "cellSync2QueueTryPop" ((queue u32) (data u32) (config u32))
  (let ((e (sync2-queue-error queue)))
    (cond ((/= e cell_ok) e)
          ((= data 0) cell_sync2_error_null_pointer)
          (t (sync2-queue-try-pop queue data)))))

(defhle "cellSync2" "cellSync2QueueGetSize" ((queue u32) (size u32))
  (let ((e (sync2-queue-error queue)))
    (cond ((/= e cell_ok) e)
          ((= size 0) cell_sync2_error_null_pointer)
          (t (mem-write 32 size (mem-read 32 (+ queue 24))) cell_ok))))

(defhle "cellSync2" "cellSync2QueueGetDepth" ((queue u32) (depth u32))
  (let ((e (sync2-queue-error queue)))
    (cond ((/= e cell_ok) e)
          ((= depth 0) cell_sync2_error_null_pointer)
          (t (mem-write 32 depth (mem-read 32 (+ queue 12))) cell_ok))))
