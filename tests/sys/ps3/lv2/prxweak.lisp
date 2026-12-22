;; a PPU program exercising the weakened (:lock :weak) sysPrxForUser calls
;; (prx4user.lisp): sys_spinlock_{initialize,lock,trylock,unlock},
;; sys_ppu_thread_once, sys_time_get_system_time, sys_process_is_stack,
;; _sys_memset, _sys_memcpy, and _sys_strlen. Four threads run N rounds
;; incrementing one shared word twice per round under the spinlock (once via
;; lock, once via trylock), all four call sys_ppu_thread_once on one control
;; word (init runs exactly once), and each thread verifies memset/memcpy/strlen
;; on its own scratch buffer. On host threads with :weak-locks, every one of
;; these calls completes without taking the machine lock (zero upgrades).
(in-package :sys.ps3.lv2)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun prx-rounds (who)
    "the spinlock rounds and libc check of a thread (r28 = rounds, r27 = bufA); WHO names its labels"
    (flet ((label (name) (intern (format nil "~A-~A" who name) :sys.ps3.lv2))
           (inc () '((lwz 5 #x304 30) (addi 5 5 1) (stw 5 #x304 30)))
           (unlock () `((addi 3 30 #x300) ,@(hcall "sys_spinlock_unlock"))))
      `(;; all four threads race on sys_ppu_thread_once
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
      ;; start three workers with buffer offsets 64, 128, 192
      (addi 3 30 #x330) (addi 4 30 #x348) (li 5 64)  (li 6 500) (lis 7 1) (li 8 1) (addi 9 30 #x360)
      ,@(hcall "sys_ppu_thread_create")
      (addi 3 30 #x338) (addi 4 30 #x348) (li 5 128) (li 6 500) (lis 7 1) (li 8 1) (addi 9 30 #x360)
      ,@(hcall "sys_ppu_thread_create")
      (addi 3 30 #x340) (addi 4 30 #x348) (li 5 192) (li 6 500) (lis 7 1) (li 8 1) (addi 9 30 #x360)
      ,@(hcall "sys_ppu_thread_create")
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
      ,@(prx-rounds "WORKER")
      (li 3 0) (mtlr 31) (blr)

      once-init-pw
      (lis 5 4)
      (lwz 6 #x310 5) (addi 6 6 1) (stw 6 #x310 5)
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
  (sched-run cpu max)
  (mem-read 32 (+ prog-data #x304)))

(defun prxweak-weak-calls ()
  "the calls done without the machine lock since the reset (dispatch.lisp)"
  (let ((n 0))
    (declare (type (unsigned-byte 64) n))
    (dotimes (i (length *hle-weak-calls*) n)
      (setq n (wrap 64 (+ n (- (aref *hle-weak-calls* i) (aref *hle-weak-locked* i))))))))

(defun prxweak-weak-upgrades ()
  "the weak calls that had to upgrade to the machine lock since the reset"
  (let ((n 0))
    (declare (type (unsigned-byte 64) n))
    (dotimes (i (length *hle-weak-locked*) n)
      (setq n (wrap 64 (+ n (aref *hle-weak-locked* i)))))))
