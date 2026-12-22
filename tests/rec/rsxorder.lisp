;; The PPU's order against the RSX's command processor (src/isa/rsx/fifo.lisp), each on a host thread of its own
;; (threads.c). The PPU streams commands into a ring and moves PUT after each, LWSYNC between; a command writes the lap's
;; number to a semaphore of its own. At the ring's end the PPU waits until GET is back at its start, does LWSYNC and reads
;; the semaphores: each must have this lap's number. An older one is a command read before the PUT that let it through (the
;; reader caught up with the writer), or a GET seen before the semaphore it follows. Counted: 0 is the only right answer.
;; Only a host of weak order can give another. The PPU recompiled, then interpreted.
(in-package :rec)

(defun lv2-syscall (cpu) (declare (type ppu cpu) (ignore cpu)) nil)
(defun hle-trap (cpu index)
  (declare (type ppu cpu) (ignore index))
  (setf (ppu-npc cpu) (ppu-lr cpu)))

(defconstant +code+ #x10000)
(defconstant +control+ #x40000)         ; PUT, GET, REF, and the word that ends the RSX's thread
(defconstant +labels+ #x50000)          ; the semaphores, 16 bytes apart
(defconstant +ring+ #x100000)           ; IO offset 0: 256 commands of three words, then the jump back
(defconstant +found+ #x200000)
(defconstant +laps+ 250)                ; at most 255: the lap is one byte of the value, one that the RSX does not swap

(eval-when (:compile-toplevel :load-toplevel :execute)
  ;; r28 laps, r29 the control words, r30 what it found, r31 the ring, r27 the semaphores, r25 the command's header; r20 the
  ;; lap, r19 its value, r26 PUT, r24 the semaphore's offset, r18 a wait that changes from command to command
  (defparameter *laps*
    '((li 20 0) (li 23 0) (li 18 0) (lis 25 8) (ori 25 25 #x1D6C)
      lap (addi 20 20 1) (slwi 19 20 8) (li 26 0) (li 24 0)
      next (stwx 25 31 26) (addi 4 26 4) (stwx 24 31 4) (addi 4 26 8) (stwx 19 31 4)     ; SET_SEMAPHORE_OFFSET, BACK_END_..._RELEASE
      (addi 26 26 12) (lwsync) (stw 26 0 29)
      (addi 18 18 7) (clrlwi 5 18 26) spin (addi 5 5 -1) (cmpwi 5 0) (bge spin)
      (addi 24 24 16) (cmpwi 24 4096) (blt next)
      ;; the ring's end: once the reader is there (a full ring looks as an empty one) the jump to 0
      full (lwz 21 4 29) (cmpw 21 26) (bne full)
      (lis 3 #x2000) (stwx 3 31 26) (lwsync) (li 26 0) (stw 26 0 29)
      wait (lwz 21 4 29) (cmpwi 21 0) (bne wait) (lwsync)
      (li 24 0) look (lwzx 22 27 24) (cmpw 22 19) (beq fine) (addi 23 23 1) fine (addi 24 24 16) (cmpwi 24 4096) (blt look)
      (cmpw 20 28) (blt lap)
      (stw 23 0 30) (sync) (li 3 1) (stw 3 12 29)))
  (defun lap-words ()
    (let ((ws (ppu-assemble (append (mapcar (lambda (x) (if (equal x '(lwsync)) '(sync) x)) *laps*) '(done (b done))) #x10000))
          (n 0))
      (dolist (x *laps* (coerce ws 'list))
        (unless (and x (symbolp x)) (when (equal x '(lwsync)) (setf (elt ws n) #x7C2004AC)) (incf n))))))

(defmacro place-laps ()
  `(progn ,@(loop for w in (lap-words) for a from #x10000 by 4 collect `(mem-write 32 ,a ,w))))
(defmacro laps-end () (+ #x10000 (* 4 (count-if-not (lambda (x) (and x (symbolp x))) *laps*))))

(declaim (type u8 *order-blocks*) (type isa.rsx:rsx *rsx*))
(defparameter *order-blocks* 0 "1: the PPU recompiled, 0: interpreted")
(defvar *ppu* (make-ppu))
(defvar *rsx* (isa.rsx:make-rsx))

(define-entry rec-thread-body "rec_thread_body" (i)
  (declare (type u32 i))
  (cond ((= i 1) (loop (when (/= (mem-read 32 (+ +control+ 12)) 0) (return))
                       (isa.rsx:rsx-run *rsx* 1000)))
        ((= *order-blocks* 1) (rec-run *ppu* (laps-end) #xFFFFFFFF))
        (t (ppu-run *ppu* (laps-end) #xFFFFFFFF)))
  nil)

(defhost host-test-threads ((n u32)) nil
  (dotimes (i n) (rec-thread-body i))
  nil)

(define-entry main "main" ()
  (dotimes (b 2)
    (setq *order-blocks* (- 1 b))
    (dotimes (i 4) (mem-write 32 (+ +control+ (* 4 i)) 0))
    (dotimes (i 1024) (mem-write 32 (+ +labels+ (* 4 i)) 0))
    (place-laps)
    (rec-reset)
    (isa.rsx:rsx-reset *rsx*)
    (setf (isa.rsx:rsx-io-base *rsx*) +ring+ (isa.rsx:rsx-io-size *rsx*) #x100000 (isa.rsx:rsx-control *rsx*) +control+
          (isa.rsx:rsx-label-base *rsx*) +labels+)
    ;; the semaphores are labels (CELL_GCM_CONTEXT_DMA_SEMAPHORE_R): NV4097_SET_CONTEXT_DMA_SEMAPHORE
    (isa.rsx:rsx-method *rsx* #x01A4 #x66606660)
    (dotimes (r 32) (setf (aref (ppu-gpr *ppu*) r) 0))
    (setf (aref (ppu-gpr *ppu*) 28) (if (= b 0) +laps+ (floor +laps+ 5)) (aref (ppu-gpr *ppu*) 29) +control+
          (aref (ppu-gpr *ppu*) 30) +found+ (aref (ppu-gpr *ppu*) 31) +ring+ (aref (ppu-gpr *ppu*) 27) +labels+
          (ppu-pc *ppu*) +code+ (ppu-npc *ppu*) (+ +code+ 4) (ppu-exc *ppu*) 0 (ppu-reserve-valid *ppu*) 0)
    (host-test-threads 2)
    (host-write-string (if (= b 0) "the PPU recompiled" "the PPU interpreted"))
    (host-write-string ": commands run ") (host-write-udec (isa.rsx:rsx-commands *rsx*))
    (host-write-string ", semaphores with an older lap ") (host-write-udec (mem-read 32 +found+))
    (host-newline))
  nil)
