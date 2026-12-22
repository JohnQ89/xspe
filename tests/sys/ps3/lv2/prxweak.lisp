;; a PPU program exercising the weakened (:lock :weak) sysPrxForUser calls
;; (prx4user.lisp): sys_spinlock_{initialize,lock,trylock,unlock},
;; sys_ppu_thread_once, sys_time_get_system_time, sys_process_is_stack,
;; _sys_memset, _sys_memcpy, and _sys_strlen.
;;
;; Coverage:
;;  - Guaranteed spinlock contention: main holds lock2 while worker 1 verifies
;;    sys_spinlock_trylock returns CELL_EBUSY and spins in sys_spinlock_lock
;;    until main releases lock2 after 2 ms (exercises the retry path in 100% of
;;    runs).
;;  - Slow + nested sys_ppu_thread_once: all four threads call
;;    sys_ppu_thread_once on a routine that sleeps 3 ms, runs a nested
;;    sys_ppu_thread_once, and writes a sentinel at the end; every thread must
;;    observe the sentinel immediately upon return, then re-calls
;;    sys_ppu_thread_once to exercise the lock-free done fast path.
;;  - Four-thread N-round spinlock mutual exclusion (zero lost increments) and
;;    per-thread _sys_memset/_sys_memcpy/_sys_strlen checks.
(in-package :sys.ps3.lv2)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun prx-rounds (who)
    "once check, spinlock rounds, and libc check of a thread (r28 = rounds, r27 = bufA); WHO names its labels"
    (flet ((label (name) (intern (format nil "~A-~A" who name) :sys.ps3.lv2))
           (inc () '((lwz 5 #x304 30) (addi 5 5 1) (stw 5 #x304 30)))
           (unlock () `((addi 3 30 #x300) ,@(hcall "sys_spinlock_unlock"))))
      `(;; inline guard check (if (word == 0) sys_ppu_thread_once(...)): word stays 0
        ;; while init runs, so concurrent threads enter sys_ppu_thread_once and wait
        (lwz 5 #x30C 30) (cmpwi 5 0) (bne ,(label "ONCE-GUARDED"))
        (addi 3 30 #x30C) (addi 4 30 #x350) ,@(hcall "sys_ppu_thread_once")
        ,(label "ONCE-GUARDED")
        (lwz 5 #x480 30)
        (lis 6 #x5A5A) (ori 6 6 #xCAFE)
        (cmpw 5 6) (bne ,(label "ONCE-SKIP"))
        (addi 3 30 #x300) ,@(hcall "sys_spinlock_lock")
        (lwz 5 #x364 30) (addi 5 5 1) (stw 5 #x364 30)
        ,@(unlock)
        ,(label "ONCE-SKIP")
        ;; second call hits the already-done lock-free fast path
        (addi 3 30 #x30C) (addi 4 30 #x350) ,@(hcall "sys_ppu_thread_once")
        ,(label "ROUND")
        (addi 3 30 #x300) ,@(hcall "sys_spinlock_lock")
        ,@(inc)
        ,@(unlock)
        (b ,(label "TRY"))
        ,(label "BUSY")
        ,@(syscall 43)                                      ; sys_ppu_thread_yield
        ,(label "TRY")
        (addi 3 30 #x300) ,@(hcall "sys_spinlock_trylock") (cmpwi 3 0) (bne ,(label "BUSY"))
        ,@(inc)
        ,@(unlock)
        (addi 28 28 -1) (cmpwi 28 0) (bne ,(label "ROUND"))
        ;; per-thread libc check: memset 16 'A's + NUL word, memcpy 20 bytes, strlen == 16
        (ori 3 27 0) (li 4 #x41) (li 5 16) ,@(hcall "_sys_memset")
        (li 5 0) (stw 5 16 27)
        (addi 3 27 32) (ori 4 27 0) (li 5 20) ,@(hcall "_sys_memcpy")
        (addi 3 27 32) ,@(hcall "_sys_strlen")
        (cmpwi 3 16) (bne ,(label "LIBC-END"))
        (addi 3 30 #x300) ,@(hcall "sys_spinlock_lock")
        (lwz 5 #x314 30) (addi 5 5 1) (stw 5 #x314 30)
        ,@(unlock)
        ,(label "LIBC-END"))))

  (defparameter *prxweak-asm*
    `(main-pw
      (lis 30 4)
      ,@(hcall "sys_time_get_system_time") (std 3 #x320 30)
      (lis 3 #xD000) (ori 3 3 #x1000) ,@(hcall "sys_process_is_stack") (stw 3 #x318 30)
      (lis 3 #x1000) ,@(hcall "sys_process_is_stack") (stw 3 #x31C 30)
      (addi 3 30 #x300) ,@(hcall "sys_spinlock_initialize")
      ;; hold lock2 before starting worker 1 so contention and trylock EBUSY happen every run
      (addi 3 30 #x370) ,@(hcall "sys_spinlock_initialize")
      (addi 3 30 #x370) ,@(hcall "sys_spinlock_lock")
      ;; start three workers with buffer offsets 64, 128, 192
      (addi 3 30 #x330) (addi 4 30 #x348) (li 5 64)  (li 6 500) (lis 7 1) (li 8 1) (addi 9 30 #x360)
      ,@(hcall "sys_ppu_thread_create")
      (addi 3 30 #x338) (addi 4 30 #x348) (li 5 128) (li 6 500) (lis 7 1) (li 8 1) (addi 9 30 #x360)
      ,@(hcall "sys_ppu_thread_create")
      (addi 3 30 #x340) (addi 4 30 #x348) (li 5 192) (li 6 500) (lis 7 1) (li 8 1) (addi 9 30 #x360)
      ,@(hcall "sys_ppu_thread_create")
      ;; wait until worker 1 is about to spin on lock2, hold for 2 ms, then unlock
      wait-spin-pw
      (lwz 5 #x374 30) (cmpwi 5 1) (beq spin-seen-pw)
      (li 3 100) ,@(syscall 141)
      (b wait-spin-pw)
      spin-seen-pw
      (li 3 2000) ,@(syscall 141)
      (addi 3 30 #x370) ,@(hcall "sys_spinlock_unlock")
      (lwz 28 #x308 30)
      (addi 27 30 #x380)
      ,@(prx-rounds "MAIN")
      (ld 3 #x330 30) (addi 4 30 #x358) ,@(syscall 44)
      (ld 3 #x338 30) (addi 4 30 #x358) ,@(syscall 44)
      (ld 3 #x340 30) (addi 4 30 #x358) ,@(syscall 44)
      ,@(hcall "sys_time_get_system_time") (std 3 #x328 30)
      (li 3 0) ,@(syscall 41)

      worker-pw
      (mflr 31) (lis 30 4) (lwz 28 #x308 30)
      (addi 27 3 #x380) (add 27 27 30)
      ;; worker 1 (arg = 64) probes the held lock2 first
      (cmpwi 3 64) (bne worker-go-pw)
      (addi 3 30 #x370) ,@(hcall "sys_spinlock_trylock") (stw 3 #x378 30)
      (li 5 1) (stw 5 #x374 30)
      (addi 3 30 #x370) ,@(hcall "sys_spinlock_lock")
      (li 5 1) (stw 5 #x37C 30)
      (addi 3 30 #x370) ,@(hcall "sys_spinlock_unlock")
      worker-go-pw
      ,@(prx-rounds "WORKER")
      (li 3 0) (mtlr 31) (blr)

      once-init-pw
      (mflr 0) (addi 1 1 -128) (std 0 112 1)
      ;; delay so concurrent callers must wait for completion before returning
      (li 3 3000) ,@(syscall 141)
      ;; verify guest control word stayed 0 while init was running
      (lis 5 4) (lwz 6 #x30C 5) (stw 6 #x484 5)
      ;; nested sys_ppu_thread_once inside the outer init routine
      (lis 5 4) (addi 3 5 #x368) (addi 4 5 #x488) ,@(hcall "sys_ppu_thread_once")
      (lis 5 4)
      (lwz 6 #x310 5) (addi 6 6 1) (stw 6 #x310 5)
      ;; publish sentinel only at the very end of init
      (lis 6 #x5A5A) (ori 6 6 #xCAFE) (stw 6 #x480 5)
      (ld 0 112 1) (addi 1 1 128) (mtlr 0) (blr)

      inner-once-init-pw
      (lis 5 4)
      (lwz 6 #x36C 5) (addi 6 6 1) (stw 6 #x36C 5)
      (blr))))

(defconstant prxweak-org #x26000)

(defmacro define-prxweak-program (name)
  `(define-words ,name ,(ppu-assemble *prxweak-asm* prxweak-org)))

(define-prxweak-program *prxweak-prog*)

(defmacro prxweak-label (label) (asm-label *prxweak-asm* label prxweak-org))

(defun run-program-prxweak (cpu n max)
  "boot the prxweak program as the process, N rounds a thread, run at most MAX instructions -> counter word"
  (declare (type ppu cpu) (type (unsigned-byte 32) n) (type (unsigned-byte 64) max))
  (sched-program cpu (prxweak-label main-pw))
  (dotimes (i (length *prxweak-prog*))
    (mem-write 32 (+ prxweak-org (* 4 i)) (aref *prxweak-prog* i)))
  (mem-write 32 (+ prog-data #x300) #xDEADBEEF)
  (mem-write 32 (+ prog-data #x304) 0)
  (mem-write 32 (+ prog-data #x308) n)
  (mem-write 32 (+ prog-data #x30C) 0)
  (mem-write 32 (+ prog-data #x310) 0)
  (mem-write 32 (+ prog-data #x314) 0)
  (mem-write 32 (+ prog-data #x318) 0)
  (mem-write 32 (+ prog-data #x31C) #xFF)
  (mem-write 64 (+ prog-data #x320) 0)
  (mem-write 64 (+ prog-data #x328) 0)
  (mem-write 32 (+ prog-data #x348) (prxweak-label worker-pw))
  (mem-write 32 (+ prog-data #x34C) 0)
  (mem-write 32 (+ prog-data #x350) (prxweak-label once-init-pw))
  (mem-write 32 (+ prog-data #x354) 0)
  (mem-write 32 (+ prog-data #x360) #x70770000)
  (mem-write 32 (+ prog-data #x364) 0)
  (mem-write 32 (+ prog-data #x368) 0)
  (mem-write 32 (+ prog-data #x36C) 0)
  (mem-write 32 (+ prog-data #x370) #xDEADBEEF)
  (mem-write 32 (+ prog-data #x374) 0)
  (mem-write 32 (+ prog-data #x378) 0)
  (mem-write 32 (+ prog-data #x37C) 0)
  (mem-write 32 (+ prog-data #x480) 0)
  (mem-write 32 (+ prog-data #x484) #xFF)
  (mem-write 32 (+ prog-data #x488) (prxweak-label inner-once-init-pw))
  (mem-write 32 (+ prog-data #x48C) 0)
  (sched-run cpu max)
  (mem-read 32 (+ prog-data #x304)))

(defmacro prxweak-fn-done (name)
  "weak calls completed without the machine lock for sysPrxForUser's NAME (0 if not (:lock :weak))"
  (let* ((weak (remove-if-not #'hfn-weak (hle-fn-list)))
         (j (position (find-hle-fn "sysPrxForUser" name) weak)))
    (if j
        `(wrap 64 (- (hle-weak-sum *hle-weak-calls* ,j) (hle-weak-sum *hle-weak-locked* ,j)))
        0)))

(defmacro prxweak-fn-locked (name)
  "weak-to-strong lock upgrades for sysPrxForUser's NAME (0 if not (:lock :weak))"
  (let* ((weak (remove-if-not #'hfn-weak (hle-fn-list)))
         (j (position (find-hle-fn "sysPrxForUser" name) weak)))
    (if j `(hle-weak-sum *hle-weak-locked* ,j) 0)))

(defmacro prxweak-fn-total (name)
  "total calls (strong + weak) for sysPrxForUser's NAME"
  (let* ((f (find-hle-fn "sysPrxForUser" name))
         (weak (remove-if-not #'hfn-weak (hle-fn-list)))
         (j (position f weak)))
    (if j
        `(wrap 64 (+ (aref *hle-calls* ,(hfn-index f)) (hle-weak-sum *hle-weak-calls* ,j)))
        `(aref *hle-calls* ,(hfn-index f)))))

(defun prxweak-each-weak-count ()
  "how many of the 10 weakened sysPrxForUser functions completed at least one call without the machine lock"
  (let ((n 0))
    (declare (type (unsigned-byte 32) n))
    (when (> (prxweak-fn-done "sys_time_get_system_time") 0) (setq n (+ n 1)))
    (when (> (prxweak-fn-done "sys_process_is_stack") 0) (setq n (+ n 1)))
    (when (> (prxweak-fn-done "sys_spinlock_initialize") 0) (setq n (+ n 1)))
    (when (> (prxweak-fn-done "sys_spinlock_trylock") 0) (setq n (+ n 1)))
    (when (> (prxweak-fn-done "sys_spinlock_lock") 0) (setq n (+ n 1)))
    (when (> (prxweak-fn-done "sys_spinlock_unlock") 0) (setq n (+ n 1)))
    (when (> (prxweak-fn-done "sys_ppu_thread_once") 0) (setq n (+ n 1)))
    (when (> (prxweak-fn-done "_sys_memset") 0) (setq n (+ n 1)))
    (when (> (prxweak-fn-done "_sys_memcpy") 0) (setq n (+ n 1)))
    (when (> (prxweak-fn-done "_sys_strlen") 0) (setq n (+ n 1)))
    n))

(defun prxweak-non-once-upgrades ()
  "weak-to-strong lock upgrades across the 9 non-once weakened sysPrxForUser functions"
  (wrap 64 (+ (prxweak-fn-locked "sys_time_get_system_time")
              (prxweak-fn-locked "sys_process_is_stack")
              (prxweak-fn-locked "sys_spinlock_initialize")
              (prxweak-fn-locked "sys_spinlock_trylock")
              (prxweak-fn-locked "sys_spinlock_lock")
              (prxweak-fn-locked "sys_spinlock_unlock")
              (prxweak-fn-locked "_sys_memset")
              (prxweak-fn-locked "_sys_memcpy")
              (prxweak-fn-locked "_sys_strlen"))))

(defun prxweak-spinlock-retried-p (n)
  "T when sys_spinlock_lock ran more calls than the exact 4*N + 10 acquisitions (contended retry exercised)"
  (declare (type (unsigned-byte 32) n))
  (> (prxweak-fn-total "sys_spinlock_lock") (+ (* 4 n) 10)))
