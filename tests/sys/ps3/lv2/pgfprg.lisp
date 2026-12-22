;; a PPU program of page faults, after schedprg.lisp (its helpers). The main
;; thread asks for the page faults of an address area (327), starts a thread
;; that stores where nothing is mapped, receives the event, asks for the
;; waiting thread's registers (58), maps memory there (334) and lets the
;; thread go on (57): its store and the load after it reach that memory.
;; Then it takes the memory away (335) and starts a thread that loads from
;; the same address: a second event, the memory mapped again, and the load
;; finds what was stored. Each call's result is kept for the test to print.
;; What 327 and 330 refuse is asked first, as a PS3 answers it (tests/lv2/fault.c).
;; Where no access stops (the deterministic scheduler) it ends after 327.
(in-package :sys.ps3.lv2)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *pgf-asm*
    `(main-p
      (lis 30 4)
      ;; an area of 256 MiB with pages of 1 MiB, 1 MiB of memory, a queue of 4 events
      (lis 3 #x1000) (lis 4 1) (ori 4 4 #x40F) (lis 5 #x1000) (addi 6 30 #x100) ,@(syscall 330)
      (stw 3 #x120 30)
      (li 3 -1) (rldicr 3 3 48 15) (lis 4 #x10) (li 5 #x400) (addi 6 30 #x104) ,@(syscall 332)
      (stw 3 #x124 30)
      (addi 3 30 #x108) (addi 4 30 #x110) (li 5 0) (li 6 4) ,@(syscall 128)
      (stw 3 #x128 30)
      ;; an address that is no area's start, a queue that is none, then the call, then a second time
      (lwz 3 #x100 30) (addis 3 3 #x10) (lwz 4 #x108 30) ,@(syscall 327) (stw 3 #x12C 30)
      (lwz 3 #x100 30) (li 4 5) ,@(syscall 327) (stw 3 #x130 30)
      (lwz 3 #x100 30) (lwz 4 #x108 30) ,@(syscall 327) (stw 3 #x134 30)
      (cmpwi 3 0) (bne p-end)
      (lwz 3 #x100 30) (lwz 4 #x108 30) ,@(syscall 327) (stw 3 #x138 30)
      ;; an area that SPUs may enter and that does not say that they may cause faults: a queue that is none is said
      ;; first; and that said with no SPU's right
      (lis 3 #x1000) (li 4 #x40F) (lis 5 #x1000) (addi 6 30 #x1B0) ,@(syscall 330)
      (lwz 3 #x1B0 30) (li 4 5) ,@(syscall 327) (stw 3 #x1A0 30)
      (lwz 3 #x1B0 30) (lwz 4 #x108 30) ,@(syscall 327) (stw 3 #x1A4 30)
      (lis 3 #x1000) (lis 4 1) (ori 4 4 #x400) (lis 5 #x1000) (addi 6 30 #x1B4) ,@(syscall 330) (stw 3 #x1A8 30)
      (lwz 3 #x1BC 30) (cmpwi 3 0) (bne p-end)
      ;; the address: 1 MiB and #x23458 into the area
      (lwz 29 #x100 30) (addis 29 29 #x12) (addi 29 29 #x3458)
      ;; no thread waits yet: 57 and 58 of the main thread itself
      (lis 3 #x100) ,@(syscall 57) (stw 3 #x13C 30)
      (addi 3 30 #x60) (addi 4 30 #x70) (mr 5 29) (li 6 500) (lis 7 1) (li 8 1) (addi 9 30 #x90)
      ,@(hcall "sys_ppu_thread_create")
      (lwz 3 #x108 30) (li 4 0) (li 5 0) ,@(syscall 130)
      (stw 3 #x140 30) (std 4 #x148 30) (std 5 #x150 30) (std 6 #x158 30) (std 7 #x160 30)
      (ld 3 #x60 30) (addi 4 30 #x200) ,@(syscall 58) (stw 3 #x168 30)
      (lwz 3 #x100 30) (addis 3 3 #x10) (lwz 4 #x104 30) (li 5 0) ,@(syscall 334) (stw 3 #x16C 30)
      (ld 3 #x60 30) ,@(syscall 57) (stw 3 #x170 30)
      (ld 3 #x60 30) (addi 4 30 #x178) ,@(syscall 44)
      ;; the memory taken away: the same address faults again
      (lwz 3 #x100 30) (addis 3 3 #x10) (addi 4 30 #x180) ,@(syscall 335) (stw 3 #x184 30)
      (addi 3 30 #x60) (addi 4 30 #x78) (mr 5 29) (li 6 500) (lis 7 1) (li 8 1) (addi 9 30 #x90)
      ,@(hcall "sys_ppu_thread_create")
      (lwz 3 #x108 30) (li 4 0) (li 5 0) ,@(syscall 130)
      (stw 3 #x188 30) (std 5 #x190 30)
      (lwz 3 #x100 30) (addis 3 3 #x10) (lwz 4 #x104 30) (li 5 0) ,@(syscall 334)
      (ld 3 #x60 30) ,@(syscall 57)
      (ld 3 #x60 30) (addi 4 30 #x198) ,@(syscall 44)
      p-end
      (li 3 0) ,@(syscall 41)

      storer
      (mflr 31) (li 28 #x5A) (li 5 #x77) (stw 5 0 3) (lwz 6 0 3) (addi 3 6 1) (mtlr 31) (blr)

      loader
      (lwz 3 0 3) (blr))))

(defconstant pgf-org #x20000)

(defmacro define-pgf-program (name)
  `(define-words ,name ,(ppu-assemble *pgf-asm* pgf-org)))

(define-pgf-program *pgf-prog*)

(defmacro pgf-label (label) (asm-label *pgf-asm* label pgf-org))

(defun show-kept (label off)
  (declare (type (unsigned-byte 32) off))
  (show-word label (mem-read 32 (+ prog-data off))))

(defun run-program-p (cpu max)
  "boot program P as the process, run it for at most MAX instructions and print what its calls answered"
  (declare (type ppu cpu) (type (unsigned-byte 64) max))
  (sched-program cpu (pgf-label main-p))
  (dotimes (i (length *pgf-prog*))
    (mem-write 32 (+ pgf-org (* 4 i)) (aref *pgf-prog* i)))
  (mem-write 32 (+ prog-data #x70) (pgf-label storer))
  (mem-write 32 (+ prog-data #x78) (pgf-label loader))
  (mem-write 32 (+ prog-data #x110) sys_sync_fifo)
  (mem-write 32 (+ prog-data #x114) sys_ppu_queue)
  (mem-write 32 (+ prog-data #x1BC) (if (sched-host-mode-p) 0 1))
  (sched-run cpu max)
  (show-kept "area" #x120)
  (show-kept "memory" #x124)
  (show-kept "queue" #x128)
  (show-kept "watch, not an area's start" #x12C)
  (show-kept "watch, no queue" #x130)
  (show-kept "watch" #x134)
  (show-kept "watch again" #x138)
  (show-kept "an area of SPUs too, no queue" #x1A0)
  (show-kept "an area of SPUs too" #x1A4)
  (show-kept "an area with the flag and no SPU" #x1A8)
  (when (and (= (mem-read 32 (+ prog-data #x134)) 0) (sched-host-mode-p))
    (show-kept "recover, no fault" #x13C)
    (show-kept "receive" #x140)
    (show-kept "source, high" #x148)
    (show-kept "source, low" #x14C)
    (show-word "address in the area" (- (mem-read 64 (+ prog-data #x150)) (mem-read 32 (+ prog-data #x100))))
    (show-word "the thread's" (if (= (mem-read 64 (+ prog-data #x158)) (mem-read 64 (+ prog-data #x60))) 1 0))
    (show-kept "cause" #x164)
    (show-kept "context" #x168)
    (show-word "context pc in the thread's code"
               (let ((pc (mem-read 64 (+ prog-data #x200 288))))
                 (declare (type (unsigned-byte 64) pc))
                 (if (and (>= pc (pgf-label storer)) (< pc (pgf-label loader))) 1 0)))
    (show-word "context r3 in the area" (- (mem-read 64 (+ prog-data #x218)) (mem-read 32 (+ prog-data #x100))))
    (show-kept "map" #x16C)
    (show-kept "recover" #x170)
    (show-kept "the storer's value" #x17C)
    (show-kept "unmap" #x184)
    (show-kept "receive again" #x188)
    (show-word "address in the area" (- (mem-read 64 (+ prog-data #x190)) (mem-read 32 (+ prog-data #x100))))
    (show-kept "the loader's value" #x19C))
  (host-write-string "stop ")
  (host-write-dec *sched-stop*)
  (host-newline))
