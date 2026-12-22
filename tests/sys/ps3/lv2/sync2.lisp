;; cellSync2: attributes, buffer sizes, mutexes, semaphores, condition variables and queues.

(in-package :sys.ps3.lv2)

(hle-reset)
(defparameter *m* #x00400000)

(defun as-thread (slot) (setq *thr-current* slot) (thr-cpu slot))
(defun retrying (slot obj)
  (and (= (aref *thr-state* slot) thread-waiting) (= (aref *thr-wait* slot) wait-retry)
       (= (aref *thr-wobj* slot) obj)))
(defun poke-u32x4 (ea a b c d)
  (mem-write 32 ea a) (mem-write 32 (+ ea 4) b) (mem-write 32 (+ ea 8) c) (mem-write 32 (+ ea 12) d))
(defun peek-u32x4 (ea)
  (list (mem-read 32 ea) (mem-read 32 (+ ea 4)) (mem-read 32 (+ ea 8)) (mem-read 32 (+ ea 12))))

;;; ---- cellSync2: mutex & semaphore ---------------------------------------------------
(let ((cpu (make-cpu)) (sy (hle-module "cellSync2"))
      (attr (+ *m* #x3000)) (mutex (+ *m* #x3100)) (sema (+ *m* #x3180)) (buf (+ *m* #x3200)) (out (+ *m* #x3F00)))
  (call cpu sy (nid "_cellSync2MutexAttributeInitialize") attr #x00475001)
  (check "mutex attribute" (list (r3 cpu) (mem-read 32 attr) (mem-read 16 (+ attr 6)) (peek-string (+ attr 10) 14))
         (list cell_ok #x00475001 15 "CellSync2Mutex"))
  (call cpu sy (nid "cellSync2MutexEstimateBufferSize") attr out)
  (check "mutex buffer size" (list (r3 cpu) (mem-read 32 out)) (list cell_ok (* 15 128)))
  (call cpu sy (nid "cellSync2MutexInitialize") mutex 0 attr)
  (check "mutex without buffer" (r3 cpu) cell_sync2_error_null_pointer)
  (call cpu sy (nid "cellSync2MutexInitialize") mutex buf attr)
  (check "mutex init" (r3 cpu) cell_ok)
  (call cpu sy (nid "cellSync2MutexLock") mutex 0)
  (check "lock" (r3 cpu) cell_ok)
  (call cpu sy (nid "cellSync2MutexTryLock") mutex 0)
  (check "trylock by the owner" (r3 cpu) cell_sync2_error_deadlk)
  (call cpu sy (nid "cellSync2MutexLock") mutex 0)
  (check "lock by the owner" (r3 cpu) cell_sync2_error_deadlk)
  ;; as another thread (slot 1)
  (setq *thr-current* 1)
  (call cpu sy (nid "cellSync2MutexTryLock") mutex 0)
  (check "trylock held" (r3 cpu) cell_sync2_error_busy)
  (call cpu sy (nid "cellSync2MutexUnlock") mutex 0)
  (check "unlock by another" (r3 cpu) cell_sync2_error_perm)
  (setq *thr-current* 0)
  (call cpu sy (nid "cellSync2MutexFinalize") mutex)
  (check "finalize held" (r3 cpu) cell_sync2_error_busy)
  (call cpu sy (nid "cellSync2MutexUnlock") mutex 0)
  (check "unlock" (r3 cpu) cell_ok)
  (call cpu sy (nid "cellSync2MutexUnlock") mutex 0)
  (check "unlock free" (r3 cpu) cell_sync2_error_perm)
  (call cpu sy (nid "cellSync2MutexFinalize") mutex)
  (check "finalize" (r3 cpu) cell_ok)
  (call cpu sy (nid "cellSync2MutexLock") mutex 0)
  (check "lock finalized" (r3 cpu) cell_sync2_error_stat)
  (call cpu sy (nid "_cellSync2SemaphoreAttributeInitialize") attr #x00475001)
  (check "semaphore attribute" (list (r3 cpu) (mem-read 16 (+ attr 6))) (list cell_ok 1))
  (call cpu sy (nid "cellSync2SemaphoreInitialize") sema 0 2 attr)
  (check "semaphore init" (r3 cpu) cell_ok)
  (call cpu sy (nid "cellSync2SemaphoreAcquire") sema 1 0)
  (check "acquire" (r3 cpu) cell_ok)
  (call cpu sy (nid "cellSync2SemaphoreTryAcquire") sema 2 0)
  (check "tryacquire short" (r3 cpu) cell_sync2_error_busy)
  (call cpu sy (nid "cellSync2SemaphoreRelease") sema 3 0)
  (call cpu sy (nid "cellSync2SemaphoreGetCount") sema out)
  (check "count" (list (r3 cpu) (mem-read 32 out)) (list cell_ok 4))
  ;; short: the thread gives its slice up to call again, r3 (the
  ;; semaphore) left alone
  (setq sys.ps3.lv2::*sched-switch* 0)
  (setf (ppu-pc cpu) #x10000)
  (call cpu sy (nid "cellSync2SemaphoreAcquire") sema 5 0)
  (check "acquire waits" (list (ldb (byte 32 0) (aref (ppu-gpr cpu) 3)) (ppu-npc cpu) sys.ps3.lv2::*sched-switch*
                               sys.ps3.lv2::*hle-retry*)
         (list sema #x10000 1 0))
  (setq sys.ps3.lv2::*sched-switch* 0)
  (call cpu sy (nid "cellSync2SemaphoreFinalize") sema)
  (check "semaphore finalize" (r3 cpu) cell_ok))

;;; ---- cellSync2: cond ----------------------------------------------------------------
(let ((sy (hle-module "cellSync2"))
      (attr (+ *m* #x3000)) (out (+ *m* #x3F00))
      (cv (+ *m* #x4000)) (cmutex (+ *m* #x4080))
      (mbuf (+ *m* #x4100)) (cbuf (+ *m* #x4900)))
  (dotimes (s 3)
    (setf (aref *thr-state* s) thread-ready
          (aref *thr-wait* s) wait-none
          (aref *thr-wobj* s) 0
          (ppu-pc (thr-cpu s)) #x10000
          (ppu-lr (thr-cpu s)) #x20000))
  (setq *sched-switch* 0)

  ;; attribute init & buffer size estimate
  (call (as-thread 0) sy (nid "_cellSync2CondAttributeInitialize") attr #x00475001)
  (check "cond attribute"
         (list (r3 (thr-cpu 0)) (guest-ref cell-sync2-cond-attribute sdk-version attr)
               (guest-ref cell-sync2-cond-attribute max-waiters attr)
               (peek-string (+ attr (guest-offset cell-sync2-cond-attribute name)) 13))
         (list cell_ok #x00475001 15 "CellSync2Cond"))
  (call (as-thread 0) sy (nid "cellSync2CondEstimateBufferSize") attr out)
  (check "cond buffer size" (list (r3 (thr-cpu 0)) (mem-read 32 out)) (list cell_ok (* 15 128)))

  ;; init error checks (null, align, uninitialized mutex, invalid max-waiters)
  (mem-write 32 cmutex 0)
  (call (as-thread 0) sy (nid "cellSync2CondInitialize") 0 cmutex cbuf attr)
  (check "cond init null cond" (r3 (thr-cpu 0)) cell_sync2_error_null_pointer)
  (call (as-thread 0) sy (nid "cellSync2CondInitialize") cv 0 cbuf attr)
  (check "cond init null mutex" (r3 (thr-cpu 0)) cell_sync2_error_null_pointer)
  (call (as-thread 0) sy (nid "cellSync2CondInitialize") cv cmutex cbuf 0)
  (check "cond init null attr" (r3 (thr-cpu 0)) cell_sync2_error_null_pointer)
  (call (as-thread 0) sy (nid "cellSync2CondInitialize") cv cmutex 0 attr)
  (check "cond init null buffer" (r3 (thr-cpu 0)) cell_sync2_error_null_pointer)
  (call (as-thread 0) sy (nid "cellSync2CondInitialize") (+ cv 4) cmutex cbuf attr)
  (check "cond init align cond" (r3 (thr-cpu 0)) cell_sync2_error_align)
  (call (as-thread 0) sy (nid "cellSync2CondInitialize") cv (+ cmutex 4) cbuf attr)
  (check "cond init align mutex" (r3 (thr-cpu 0)) cell_sync2_error_align)
  (call (as-thread 0) sy (nid "cellSync2CondInitialize") cv cmutex cbuf attr)
  (check "cond init bad mutex" (r3 (thr-cpu 0)) cell_sync2_error_stat)

  ;; initialize recursive mutex for cond tests
  (call (as-thread 0) sy (nid "_cellSync2MutexAttributeInitialize") attr #x00475001)
  (guest-set cell-sync2-mutex-attribute recursive attr 1)
  (call (as-thread 0) sy (nid "cellSync2MutexInitialize") cmutex mbuf attr)
  (check "cond mutex init" (r3 (thr-cpu 0)) cell_ok)

  (call (as-thread 0) sy (nid "_cellSync2CondAttributeInitialize") attr #x00475001)
  (guest-set cell-sync2-cond-attribute max-waiters attr 0)
  (call (as-thread 0) sy (nid "cellSync2CondEstimateBufferSize") attr out)
  (check "cond estimate zero waiters" (r3 (thr-cpu 0)) cell_sync2_error_inval)
  (call (as-thread 0) sy (nid "cellSync2CondInitialize") cv cmutex cbuf attr)
  (check "cond init zero waiters" (r3 (thr-cpu 0)) cell_sync2_error_inval)
  (guest-set cell-sync2-cond-attribute max-waiters attr #x8001)
  (call (as-thread 0) sy (nid "cellSync2CondInitialize") cv cmutex cbuf attr)
  (check "cond init max waiters" (r3 (thr-cpu 0)) cell_sync2_error_inval)
  (guest-set cell-sync2-cond-attribute max-waiters attr 15)
  (call (as-thread 0) sy (nid "cellSync2CondInitialize") cv cmutex cbuf attr)
  (check "cond init" (r3 (thr-cpu 0)) cell_ok)

  ;; wait without holding mutex -> perm
  (call (as-thread 1) sy (nid "cellSync2CondWait") cv 0)
  (check "cond wait unlocked" (r3 (thr-cpu 1)) cell_sync2_error_perm)
  (call (as-thread 0) sy (nid "cellSync2MutexLock") cmutex 0)
  (call (as-thread 1) sy (nid "cellSync2CondWait") cv 0)
  (check "cond wait wrong owner" (r3 (thr-cpu 1)) cell_sync2_error_perm)
  (call (as-thread 0) sy (nid "cellSync2MutexUnlock") cmutex 0)

  ;; thread 1 acquires recursive mutex twice (depth 2) and waits on cond
  (call (as-thread 1) sy (nid "cellSync2MutexLock") cmutex 0)
  (call (as-thread 1) sy (nid "cellSync2MutexLock") cmutex 0)
  (check "cond recursive lock depth" (mem-read 32 (+ cmutex 4)) 2)
  (call (as-thread 1) sy (nid "cellSync2CondWait") cv 0)
  (check "cond wait releases mutex and retries"
         (list (retrying 1 cv) (r3 (thr-cpu 1)) (ppu-npc (thr-cpu 1))
               (mem-read 32 (+ cmutex 4)) (mem-read 32 (+ cmutex 12)) (mem-read 32 (+ cv 16)))
         (list t cv #x10000 0 0 1))

  ;; spurious retry while still waiting keeps waiting on cv with 1 waiter
  (setf (aref *thr-state* 1) thread-ready)
  (call (as-thread 1) sy (nid "cellSync2CondWait") cv 0)
  (check "cond wait spurious retry"
         (list (retrying 1 cv) (mem-read 32 (+ cv 16)))
         (list t 1))

  ;; finalize while waiter registered -> busy
  (call (as-thread 0) sy (nid "cellSync2CondFinalize") cv)
  (check "cond finalize busy waiting" (r3 (thr-cpu 0)) cell_sync2_error_busy)

  ;; thread 0 locks mutex and signals cond
  (call (as-thread 0) sy (nid "cellSync2MutexLock") cmutex 0)
  (check "cond signaler locks mutex" (r3 (thr-cpu 0)) cell_ok)
  (call (as-thread 0) sy (nid "cellSync2CondSignal") cv 0)
  (check "cond signal wakes waiter"
         (list (r3 (thr-cpu 0)) (aref *thr-state* 1))
         (list cell_ok thread-ready))

  ;; thread 1 retries while thread 0 still holds mutex -> retries on mutex
  (call (as-thread 1) sy (nid "cellSync2CondWait") cv 0)
  (check "cond signaled waits for mutex" (retrying 1 cmutex) t)
  (call (as-thread 0) sy (nid "cellSync2CondFinalize") cv)
  (check "cond finalize busy signaled" (r3 (thr-cpu 0)) cell_sync2_error_busy)

  ;; thread 0 unlocks mutex -> wakes thread 1, which re-acquires with depth 2
  (call (as-thread 0) sy (nid "cellSync2MutexUnlock") cmutex 0)
  (check "cond mutex unlock wakes waiter" (aref *thr-state* 1) thread-ready)
  (call (as-thread 1) sy (nid "cellSync2CondWait") cv 0)
  (check "cond wait completes with recursive depth"
         (list (r3 (thr-cpu 1)) (aref *thr-state* 1) (ppu-npc (thr-cpu 1))
               (mem-read 32 (+ cmutex 4)) (mem-read 32 (+ cmutex 12)) (mem-read 32 (+ cv 16)))
         (list cell_ok thread-ready #x20000 2 (ppu-thread-id 1) 0))
  (call (as-thread 1) sy (nid "cellSync2MutexUnlock") cmutex 0)
  (call (as-thread 0) sy (nid "cellSync2MutexTryLock") cmutex 0)
  (check "cond depth still held after 1 unlock" (r3 (thr-cpu 0)) cell_sync2_error_busy)
  (call (as-thread 1) sy (nid "cellSync2MutexUnlock") cmutex 0)
  (check "cond mutex released after 2nd unlock" (mem-read 32 (+ cmutex 4)) 0)

  ;; two waiters: CondSignal wakes oldest (FIFO) only, leaving second waiting
  (call (as-thread 1) sy (nid "cellSync2MutexLock") cmutex 0)
  (call (as-thread 1) sy (nid "cellSync2CondWait") cv 0)
  (call (as-thread 2) sy (nid "cellSync2MutexLock") cmutex 0)
  (call (as-thread 2) sy (nid "cellSync2CondWait") cv 0)
  (call (as-thread 0) sy (nid "cellSync2CondSignal") cv 0)
  (call (as-thread 2) sy (nid "cellSync2CondWait") cv 0)
  (check "cond signal fifo second stays waiting"
         (list (retrying 2 cv) (mem-read 32 (+ cv 16)))
         (list t 2))
  (call (as-thread 1) sy (nid "cellSync2CondWait") cv 0)
  (check "cond signal fifo first wakes"
         (list (r3 (thr-cpu 1)) (mem-read 32 (+ cv 16)))
         (list cell_ok 1))
  (call (as-thread 1) sy (nid "cellSync2MutexUnlock") cmutex 0)
  (call (as-thread 0) sy (nid "cellSync2CondSignal") cv 0)
  (call (as-thread 2) sy (nid "cellSync2CondWait") cv 0)
  (check "cond signal fifo second wakes next"
         (list (r3 (thr-cpu 2)) (mem-read 32 (+ cv 16)))
         (list cell_ok 0))
  (call (as-thread 2) sy (nid "cellSync2MutexUnlock") cmutex 0)

  ;; two waiters: CondSignalAll wakes both together
  (call (as-thread 1) sy (nid "cellSync2MutexLock") cmutex 0)
  (call (as-thread 1) sy (nid "cellSync2CondWait") cv 0)
  (call (as-thread 2) sy (nid "cellSync2MutexLock") cmutex 0)
  (call (as-thread 2) sy (nid "cellSync2CondWait") cv 0)
  (check "cond two waiters queued"
         (list (retrying 1 cv) (retrying 2 cv) (mem-read 32 (+ cv 16)))
         (list t t 2))
  (call (as-thread 0) sy (nid "cellSync2CondSignalAll") cv 0)
  (check "cond signal all wakes both"
         (list (r3 (thr-cpu 0)) (aref *thr-state* 1) (aref *thr-state* 2))
         (list cell_ok thread-ready thread-ready))
  (call (as-thread 1) sy (nid "cellSync2CondWait") cv 0)
  (check "cond signal all waiter 1 acquires" (r3 (thr-cpu 1)) cell_ok)
  (call (as-thread 2) sy (nid "cellSync2CondWait") cv 0)
  (check "cond signal all waiter 2 retries on mutex" (retrying 2 cmutex) t)
  (call (as-thread 1) sy (nid "cellSync2MutexUnlock") cmutex 0)
  (call (as-thread 2) sy (nid "cellSync2CondWait") cv 0)
  (check "cond signal all waiter 2 acquires"
         (list (r3 (thr-cpu 2)) (mem-read 32 (+ cv 16)))
         (list cell_ok 0))
  (call (as-thread 2) sy (nid "cellSync2MutexUnlock") cmutex 0)

  ;; finalize ok after all waiters gone, and post-finalize stat errors
  (call (as-thread 0) sy (nid "cellSync2CondFinalize") cv)
  (check "cond finalize" (r3 (thr-cpu 0)) cell_ok)
  (call (as-thread 0) sy (nid "cellSync2CondWait") cv 0)
  (check "cond wait finalized" (r3 (thr-cpu 0)) cell_sync2_error_stat)
  (call (as-thread 0) sy (nid "cellSync2CondSignal") cv 0)
  (check "cond signal finalized" (r3 (thr-cpu 0)) cell_sync2_error_stat)
  (call (as-thread 0) sy (nid "cellSync2CondSignalAll") cv 0)
  (check "cond signal all finalized" (r3 (thr-cpu 0)) cell_sync2_error_stat)
  (call (as-thread 0) sy (nid "cellSync2CondFinalize") cv)
  (check "cond finalize twice" (r3 (thr-cpu 0)) cell_sync2_error_stat)
  (call (as-thread 0) sy (nid "cellSync2MutexFinalize") cmutex)
  (check "cond mutex finalize" (r3 (thr-cpu 0)) cell_ok))

;;; ---- cellSync2: queue ---------------------------------------------------------------
(let ((sy (hle-module "cellSync2"))
      (attr (+ *m* #x3000)) (out (+ *m* #x3F00))
      (queue (+ *m* #x5100)) (qbuf (+ *m* #x5200))
      (qin (+ *m* #x7000)) (qout (+ *m* #x7100)))
  (dotimes (s 3)
    (setf (aref *thr-state* s) thread-ready
          (aref *thr-wait* s) wait-none
          (aref *thr-wobj* s) 0
          (ppu-pc (thr-cpu s)) #x10000
          (ppu-lr (thr-cpu s)) #x20000))
  (setq *sched-switch* 0)

  ;; attribute init & buffer size estimate (data aligned to 128 + waiters)
  (call (as-thread 0) sy (nid "_cellSync2QueueAttributeInitialize") attr #x00475001)
  (check "queue attribute"
         (list (r3 (thr-cpu 0)) (guest-ref cell-sync2-queue-attribute sdk-version attr)
               (guest-ref cell-sync2-queue-attribute element-size attr)
               (guest-ref cell-sync2-queue-attribute depth attr)
               (guest-ref cell-sync2-queue-attribute max-push-waiters attr)
               (guest-ref cell-sync2-queue-attribute max-pop-waiters attr)
               (peek-string (+ attr (guest-offset cell-sync2-queue-attribute name)) 14))
         (list cell_ok #x00475001 16 1024 15 15 "CellSync2Queue"))
  (call (as-thread 0) sy (nid "cellSync2QueueEstimateBufferSize") attr out)
  (check "queue buffer size default"
         (list (r3 (thr-cpu 0)) (mem-read 32 out))
         (list cell_ok (+ (* 16 1024) (* 30 128))))

  ;; non-128-aligned data size rounds up to 128: 16*3=48 -> 128, plus (2+1)*128 = 512
  (guest-set cell-sync2-queue-attribute element-size attr 16)
  (guest-set cell-sync2-queue-attribute depth attr 3)
  (guest-set cell-sync2-queue-attribute max-push-waiters attr 2)
  (guest-set cell-sync2-queue-attribute max-pop-waiters attr 1)
  (call (as-thread 0) sy (nid "cellSync2QueueEstimateBufferSize") attr out)
  (check "queue buffer size rounded" (list (r3 (thr-cpu 0)) (mem-read 32 out)) (list cell_ok 512))

  ;; depth > 32768 and separate 32768 push/pop waiter caps allowed; 32-bit overflow and > #xFFFFFFFC refused
  (guest-set cell-sync2-queue-attribute depth attr 40000)
  (guest-set cell-sync2-queue-attribute max-push-waiters attr #x8000)
  (guest-set cell-sync2-queue-attribute max-pop-waiters attr #x8000)
  (call (as-thread 0) sy (nid "cellSync2QueueEstimateBufferSize") attr out)
  (check "queue buffer size large depth and waiters"
         (list (r3 (thr-cpu 0)) (mem-read 32 out))
         (list cell_ok (+ (* 16 40000) (* #x10000 128))))
  (guest-set cell-sync2-queue-attribute element-size attr 32)
  (guest-set cell-sync2-queue-attribute depth attr #x10000000)
  (call (as-thread 0) sy (nid "cellSync2QueueEstimateBufferSize") attr out)
  (check "queue buffer size u32 overflow" (r3 (thr-cpu 0)) cell_sync2_error_inval)
  (guest-set cell-sync2-queue-attribute element-size attr 16)
  (guest-set cell-sync2-queue-attribute depth attr #xFFFFFFFD)
  (call (as-thread 0) sy (nid "cellSync2QueueEstimateBufferSize") attr out)
  (check "queue buffer size depth past max" (r3 (thr-cpu 0)) cell_sync2_error_inval)
  (guest-set cell-sync2-queue-attribute depth attr 3)
  (guest-set cell-sync2-queue-attribute max-push-waiters attr 2)
  (guest-set cell-sync2-queue-attribute max-pop-waiters attr 1)

  ;; init error checks
  (call (as-thread 0) sy (nid "cellSync2QueueInitialize") 0 qbuf attr)
  (check "queue init null queue" (r3 (thr-cpu 0)) cell_sync2_error_null_pointer)
  (call (as-thread 0) sy (nid "cellSync2QueueInitialize") queue 0 attr)
  (check "queue init null buffer" (r3 (thr-cpu 0)) cell_sync2_error_null_pointer)
  (call (as-thread 0) sy (nid "cellSync2QueueInitialize") queue qbuf 0)
  (check "queue init null attr" (r3 (thr-cpu 0)) cell_sync2_error_null_pointer)
  (call (as-thread 0) sy (nid "cellSync2QueueInitialize") (+ queue 4) qbuf attr)
  (check "queue init align queue" (r3 (thr-cpu 0)) cell_sync2_error_align)
  (call (as-thread 0) sy (nid "cellSync2QueueInitialize") queue (+ qbuf 4) attr)
  (check "queue init align buffer" (r3 (thr-cpu 0)) cell_sync2_error_align)
  (guest-set cell-sync2-queue-attribute element-size attr 24)
  (call (as-thread 0) sy (nid "cellSync2QueueInitialize") queue qbuf attr)
  (check "queue init bad element size" (r3 (thr-cpu 0)) cell_sync2_error_inval)
  (guest-set cell-sync2-queue-attribute element-size attr 16)
  (guest-set cell-sync2-queue-attribute depth attr 0)
  (call (as-thread 0) sy (nid "cellSync2QueueInitialize") queue qbuf attr)
  (check "queue init bad depth" (r3 (thr-cpu 0)) cell_sync2_error_inval)

  ;; initialize with element-size 16, depth 3
  (guest-set cell-sync2-queue-attribute depth attr 3)
  (call (as-thread 0) sy (nid "cellSync2QueueInitialize") queue qbuf attr)
  (check "queue init" (r3 (thr-cpu 0)) cell_ok)

  ;; GetDepth & GetSize
  (call (as-thread 0) sy (nid "cellSync2QueueGetDepth") queue out)
  (check "queue get depth" (list (r3 (thr-cpu 0)) (mem-read 32 out)) (list cell_ok 3))
  (call (as-thread 0) sy (nid "cellSync2QueueGetSize") queue out)
  (check "queue get size empty" (list (r3 (thr-cpu 0)) (mem-read 32 out)) (list cell_ok 0))

  ;; empty queue: TryPop -> busy, Pop -> hle-retry on queue
  (call (as-thread 0) sy (nid "cellSync2QueueTryPop") queue qout 0)
  (check "queue trypop empty" (r3 (thr-cpu 0)) cell_sync2_error_busy)
  (call (as-thread 1) sy (nid "cellSync2QueuePop") queue qout 0)
  (check "queue pop empty retries"
         (list (retrying 1 queue) (r3 (thr-cpu 1)) (ppu-npc (thr-cpu 1)))
         (list t queue #x10000))

  ;; Push / TryPush(queue, data[], numData, config) up to depth 3; first push wakes thread 1
  (let ((qptrs (+ *m* #x7200)) (qin2 (+ *m* #x7020)))
    (poke-u32x4 qin #x11111111 #x22222222 #x33333333 #x44444444)
    (call (as-thread 0) sy (nid "cellSync2QueuePush") queue qin 0)
    (check "queue push 1 wakes popper"
           (list (r3 (thr-cpu 0)) (aref *thr-state* 1))
           (list cell_ok thread-ready))
    (poke-u32x4 qin #x55555555 #x66666666 #x77777777 #x88888888)
    (poke-u32x4 qin2 #x99999999 #xAAAAAAAA #xBBBBBBBB #xCCCCCCCC)
    (mem-write 32 qptrs qin)
    (mem-write 32 (+ qptrs 4) qin2)
    (call (as-thread 0) sy (nid "cellSync2QueueTryPush") queue qptrs 2 0)
    (check "queue trypush batch 2" (r3 (thr-cpu 0)) cell_ok)
    (call (as-thread 0) sy (nid "cellSync2QueueGetSize") queue out)
    (check "queue push 3 full size" (list (r3 (thr-cpu 0)) (mem-read 32 out)) (list cell_ok 3))

    ;; full queue: TryPush -> busy, Push -> hle-retry on (+ queue 4)
    (poke-u32x4 qin #xDDDDDDDD #xEEEEEEEE #xF0F0F0F0 #x12345678)
    (mem-write 32 qptrs qin)
    (call (as-thread 0) sy (nid "cellSync2QueueTryPush") queue qptrs 1 0)
    (check "queue trypush full" (r3 (thr-cpu 0)) cell_sync2_error_busy)
    (call (as-thread 2) sy (nid "cellSync2QueuePush") queue qin 0)
    (check "queue push full retries"
           (list (retrying 2 (+ queue 4)) (r3 (thr-cpu 2)) (ppu-npc (thr-cpu 2)))
           (list t queue #x10000))

    ;; Pop item 1 wakes pusher thread 2; verify partial-fit TryPush returns busy without partial push
    (call (as-thread 1) sy (nid "cellSync2QueuePop") queue qout 0)
    (check "queue pop 1 payload and wakes pusher"
           (list (r3 (thr-cpu 1)) (aref *thr-state* 2) (peek-u32x4 qout))
           (list cell_ok thread-ready (list #x11111111 #x22222222 #x33333333 #x44444444)))
    (mem-write 32 qptrs qin)
    (mem-write 32 (+ qptrs 4) qin2)
    (call (as-thread 0) sy (nid "cellSync2QueueTryPush") queue qptrs 2 0)
    (let ((tr (r3 (thr-cpu 0))))
      (call (as-thread 0) sy (nid "cellSync2QueueGetSize") queue out)
      (check "queue trypush partial fit busy" (list tr (mem-read 32 out)) (list cell_sync2_error_busy 2)))
    (call (as-thread 0) sy (nid "cellSync2QueueTryPush") queue 0 1 0)
    (check "queue trypush null array" (r3 (thr-cpu 0)) cell_sync2_error_null_pointer)
    (mem-write 32 qptrs 0)
    (call (as-thread 0) sy (nid "cellSync2QueueTryPush") queue qptrs 1 0)
    (check "queue trypush null elem" (r3 (thr-cpu 0)) cell_sync2_error_null_pointer)
    (call (as-thread 0) sy (nid "cellSync2QueueTryPush") queue qptrs 0 0)
    (check "queue trypush zero count" (r3 (thr-cpu 0)) cell_ok)
    (call (as-thread 2) sy (nid "cellSync2QueuePush") queue qin 0)
    (check "queue push 4 after wake" (r3 (thr-cpu 2)) cell_ok))

  ;; Pop item 2, push item 5 (ring wrap-around), then pop items 3, 4, 5 in FIFO order
  (call (as-thread 0) sy (nid "cellSync2QueueTryPop") queue qout 0)
  (check "queue trypop 2 payload"
         (list (r3 (thr-cpu 0)) (peek-u32x4 qout))
         (list cell_ok (list #x55555555 #x66666666 #x77777777 #x88888888)))
  (poke-u32x4 qin #xCAFEBABE #xDEADBEEF #x01020304 #x05060708)
  (call (as-thread 0) sy (nid "cellSync2QueuePush") queue qin 0)
  (check "queue push 5 wrap" (r3 (thr-cpu 0)) cell_ok)
  (call (as-thread 0) sy (nid "cellSync2QueuePop") queue qout 0)
  (check "queue pop 3 payload"
         (list (r3 (thr-cpu 0)) (peek-u32x4 qout))
         (list cell_ok (list #x99999999 #xAAAAAAAA #xBBBBBBBB #xCCCCCCCC)))
  (call (as-thread 0) sy (nid "cellSync2QueueTryPop") queue qout 0)
  (check "queue trypop 4 wrapped payload"
         (list (r3 (thr-cpu 0)) (peek-u32x4 qout))
         (list cell_ok (list #xDDDDDDDD #xEEEEEEEE #xF0F0F0F0 #x12345678)))
  (call (as-thread 0) sy (nid "cellSync2QueuePop") queue qout 0)
  (check "queue pop 5 wrapped payload"
         (list (r3 (thr-cpu 0)) (peek-u32x4 qout))
         (list cell_ok (list #xCAFEBABE #xDEADBEEF #x01020304 #x05060708)))
  (call (as-thread 0) sy (nid "cellSync2QueueGetSize") queue out)
  (check "queue drained size 0" (list (r3 (thr-cpu 0)) (mem-read 32 out)) (list cell_ok 0))

  ;; null data & finalize + post-finalize stat
  (call (as-thread 0) sy (nid "cellSync2QueuePush") queue 0 0)
  (check "queue push null data" (r3 (thr-cpu 0)) cell_sync2_error_null_pointer)
  (call (as-thread 0) sy (nid "cellSync2QueuePop") queue 0 0)
  (check "queue pop null data" (r3 (thr-cpu 0)) cell_sync2_error_null_pointer)
  (call (as-thread 0) sy (nid "cellSync2QueueFinalize") queue)
  (check "queue finalize" (r3 (thr-cpu 0)) cell_ok)
  (call (as-thread 0) sy (nid "cellSync2QueuePush") queue qin 0)
  (check "queue push finalized" (r3 (thr-cpu 0)) cell_sync2_error_stat)
  (call (as-thread 0) sy (nid "cellSync2QueuePop") queue qout 0)
  (check "queue pop finalized" (r3 (thr-cpu 0)) cell_sync2_error_stat)
  (call (as-thread 0) sy (nid "cellSync2QueueGetSize") queue out)
  (check "queue size finalized" (r3 (thr-cpu 0)) cell_sync2_error_stat)
  (call (as-thread 0) sy (nid "cellSync2QueueGetDepth") queue out)
  (check "queue depth finalized" (r3 (thr-cpu 0)) cell_sync2_error_stat)
  (call (as-thread 0) sy (nid "cellSync2QueueFinalize") queue)
  (check "queue finalize twice" (r3 (thr-cpu 0)) cell_sync2_error_stat))
