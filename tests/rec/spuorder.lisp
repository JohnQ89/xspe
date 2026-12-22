;; The order an SPU's DMA has against the PPU, each on a host thread of its own (threads.c): order.lisp's programs with an SPU
;; for one of the two. Each has an outcome that may never come, and counts how often it did: 0 is the only right answer.
;;
;;   both ways  the SPU puts its word, then BARRIER or MFCSYNC, and gets the PPU's; the PPU stores its own, SYNC, and loads
;;              the SPU's: never do both find the old one.
;;   put        the SPU puts a value, then the flag with the fence bit (PUTF), or the value with the barrier bit (PUTB) and
;;              then the flag, in one tag group; the PPU loads the flag, LWSYNC, the value: never a new flag and an old value.
;;   getllar    the PPU stores a value, LWSYNC, the flag; the SPU reads the flag's line with GETLLAR, then gets the value.
;;
;; An x86 host can break the first alone. The SPU is interpreted, since a channel's command is the same function in a block;
;; the PPU runs recompiled, then interpreted.
(in-package :rec)

(defun lv2-syscall (cpu) (declare (type ppu cpu) (ignore cpu)) nil)
(defun hle-trap (cpu index)
  (declare (type ppu cpu) (ignore index))
  (setf (ppu-npc cpu) (ppu-lr cpu)))

;; the shared words, each a line of its own: 0 the SPU's turn, 80h the PPU's; 100h the SPU's word or the value, 180h the
;; PPU's or the flag. What the PPU found is a word a turn at +FOUND+, the SPU's a quadword a turn from +LS-FOUND+
(defconstant +shared+ #x30000)
(defconstant +found+ #x100000)
(defconstant +turns+ 8000)
(defconstant +code+ #x10000)
(defconstant +ls-found+ #x10000)

(eval-when (:compile-toplevel :load-toplevel :execute)
  ;; ---- the PPU: r28 turns, r29 the shared words, r30 what it found
  (defun lwsync-words (program at)
    "PROGRAM's words at AT, (lwsync) sync with L = 1, which the assembler does not write"
    (let ((ws (ppu-assemble (append (mapcar (lambda (x) (if (equal x '(lwsync)) '(sync) x)) program) '(done (b done))) at)) (n 0))
      (dolist (x program ws)
        (unless (and x (symbolp x)) (when (equal x '(lwsync)) (setf (elt ws n) #x7C2004AC)) (incf n)))))
  (defparameter *ppu-both*
    '((li 20 0) next (addi 20 20 1) (stw 20 #x80 29) wait (lwz 21 0 29) (cmpw 21 20) (blt wait)
      (stw 20 #x180 29) (sync) (lwz 22 #x100 29) (stwu 22 4 30) (cmpw 20 28) (blt next)))
  (defparameter *ppu-read*
    '((li 22 0) next (lwz 21 #x180 29) (lwsync) (lwz 23 #x100 29) (cmpw 23 21) (bge fine) (addi 22 22 1)
      fine (cmpw 21 28) (blt next) (stw 22 0 30)))
  (defparameter *ppu-write*
    '((li 20 0) next (addi 20 20 1) (stw 20 #x100 29) (lwsync) (stw 20 #x180 29)
      (li 24 60) spin (addi 24 24 -1) (cmpwi 24 0) (bne spin) (cmpw 20 28) (blt next)))

  ;; ---- the SPU: r28 turns, r29 the shared words, r30 where it stores what it found; tag group 1
  (defun dma (cmd ls at)
    "CMD of a word between LS and the shared word AT; r2 to r4 are lost"
    `((il 2 ,ls) (wrch 16 2) (ai 3 29 ,at) (wrch 18 3) (il 4 4) (wrch 19 4) (il 4 1) (wrch 20 4) (il 4 ,cmd) (wrch 21 4)))
  (defparameter *group* '((il 2 2) (wrch 23 2) (rdch 2 24)) "waits for the tag group: a get's data is in the local store")
  (defparameter *spu-start* '((il 2 0) (wrch 17 2) (il 2 2) (wrch 22 2) (il 20 0) (il 22 0)))
  (defun spu-both (barrier)
    `(,@*spu-start*
      next (ai 20 20 1) (stqa 20 #x1000) ,@(dma #x20 #x1000 0)
      wait ,@(dma #x40 #x1010 #x80) ,@*group* (lqa 21 #x1010) (cgt 5 20 21) (brnz 5 wait)
      ,@(dma #x20 #x1000 #x100) (il 4 1) (wrch 20 4) (il 4 ,barrier) (wrch 21 4) ,@(dma #x40 #x1020 #x180) ,@*group*
      (lqa 22 #x1020) (stqd 22 0 30) (ai 30 30 16) (cgt 5 28 20) (brnz 5 next) (stop #x20)))
  (defun spu-write (value flag)
    "the value by the command VALUE, the flag by FLAG"
    `(,@*spu-start*
      next (ai 20 20 1) (stqa 20 #x1000) ,@(dma value #x1000 #x100) ,@(dma flag #x1000 #x180) ,@*group*
      (cgt 5 28 20) (brnz 5 next) (stop #x20)))
  (defparameter *spu-read*
    `(,@*spu-start*
      next (il 2 #x1080) (wrch 16 2) (ai 3 29 #x180) (wrch 18 3) (il 4 #xD0) (wrch 21 4) (rdch 2 27) (lqa 21 #x1080)
      ,@(dma #x40 #x1020 #x100) ,@*group* (lqa 23 #x1020)
      (cgt 5 21 23) (sf 22 5 22) (cgt 5 28 21) (brnz 5 next) (stqd 22 0 30) (stop #x20)))

  (defun spu-sym (x)
    (cond ((and x (symbolp x) (not (keywordp x))) (intern (symbol-name x) :isa.spu))
          ((consp x) (cons (spu-sym (car x)) (spu-sym (cdr x)))) (t x)))
  ;; (what it is, how it is judged, the PPU's, the SPU's)
  (defparameter *programs*
    `(("put, barrier, get; store, sync, load: both found the old value" :both ,*ppu-both* ,(spu-both #xC0))
      ("put, mfcsync, get; store, sync, load: both found the old value" :both ,*ppu-both* ,(spu-both #xCC))
      ("put of a value, putf of its flag; flag, lwsync, value: a new flag and an old value" :ppu ,*ppu-read* ,(spu-write #x20 #x22))
      ("putb of a value, put of its flag; flag, lwsync, value: a new flag and an old value" :ppu ,*ppu-read* ,(spu-write #x21 #x20))
      ("value, lwsync, flag; getllar of the flag, get of the value: a new flag and an old value" :spu ,*ppu-write* ,*spu-read*))))

(defmacro define-order-programs ()
  `(progn
     (defconstant +programs+ ,(length *programs*))
     (defun place-program (p cpu)
       (declare (type u32 p) (type isa.spu:spu cpu))
       (case p
         ,@(loop for (nil nil ppu spu) in *programs* for p from 0
                 collect `(,p ,@(loop for w in (coerce (lwsync-words ppu #x10000) 'list) for a from #x10000 by 4
                                      collect `(mem-write 32 ,a ,w))
                              ,@(loop for w in (coerce (isa.spu:spu-assemble (spu-sym spu) :origin 0) 'list) for a from 0 by 4
                                      collect `(isa.spu:spu-ls-store cpu ,a 4 ,w))))
         (t nil))
       nil)
     (defun program-end (p)
       "where the PPU's part of P ends"
       (declare (type u32 p))
       (case p ,@(loop for (nil nil ppu) in *programs* for p from 0
                       collect `(,p ,(+ #x10000 (* 4 (count-if-not (lambda (x) (and x (symbolp x))) ppu))))) (t 0)))
     (defun judged (p)
       (declare (type u32 p))
       (case p ,@(loop for (nil how) in *programs* for p from 0 collect `(,p ,(ecase how (:both 0) (:ppu 1) (:spu 2)))) (t 0)))
     (defun say-program (p)
       (declare (type u32 p))
       (host-write-string (case p ,@(loop for (what) in *programs* for p from 0 collect `(,p ,what)) (t "")))
       nil)))
(define-order-programs)

(declaim (type u32 *order-program* *order-spu*) (type u8 *order-blocks*) (type (simple-array isa.spu:spu (10)) *spus*))
(defparameter *order-program* 0)
(defparameter *order-spu* 0 "the run's SPU: each run has a new one")
(defparameter *order-blocks* 0 "1: the PPU recompiled, 0: interpreted")
(defvar *ppu* (make-ppu))
(defparameter *spus* (let ((v (make-array 10))) (dotimes (i 10 v) (setf (aref v i) (isa.spu:make-spu)))))

(define-entry rec-thread-body "rec_thread_body" (i)
  (declare (type u32 i))
  (cond ((= i 1) (isa.spu:spu-run (aref *spus* *order-spu*) #xFFFFFFFFFFFF))
        ((= *order-blocks* 1) (rec-run *ppu* (program-end *order-program*) #xFFFFFFFF))
        (t (ppu-run *ppu* (program-end *order-program*) #xFFFFFFFF)))
  nil)

(defhost host-test-threads ((n u32)) nil
  (dotimes (i n) (rec-thread-body i))
  nil)

(defmacro spu-word (v) "V in each word of a quadword" `(wrap 128 (* ,v #x00000001000000010000000100000001)))

(defun run-program (p turns)
  "how often program P of TURNS turns gave what it may not"
  (declare (type u32 p turns))
  (loop for a of-type u32 from +shared+ below (+ +shared+ #x200) by 4 do (mem-write 32 a 0))
  (mem-write 32 +found+ 0)
  (rec-reset)
  (dotimes (r 32) (setf (aref (ppu-gpr *ppu*) r) 0))
  (setf (aref (ppu-gpr *ppu*) 28) turns (aref (ppu-gpr *ppu*) 29) +shared+ (aref (ppu-gpr *ppu*) 30) +found+
        (ppu-pc *ppu*) +code+ (ppu-npc *ppu*) (+ +code+ 4) (ppu-exc *ppu*) 0 (ppu-reserve-valid *ppu*) 0)
  (setq *order-program* p)
  (let ((spu (aref *spus* *order-spu*)))
    (declare (type isa.spu:spu spu))
    (place-program p spu)
    (setf (aref (isa.spu:spu-gpr spu) 28) (spu-word turns) (aref (isa.spu:spu-gpr spu) 29) (spu-word +shared+)
          (aref (isa.spu:spu-gpr spu) 30) (spu-word +ls-found+))
    (isa.spu:spu-start spu 0)
    (host-test-threads 2)
    (when (/= (isa.spu::spu-mfc-error spu) 0) (host-write-string " (an MFC command was refused)"))
    (case (judged p)
      (0 (let ((n 0))
           (declare (type u32 n))
           (loop for i of-type u32 from 1 to turns
                 do (when (and (< (mem-read 32 (+ +found+ (* 4 i))) i)
                               (< (the u32 (isa.spu:spu-ls-load spu (+ +ls-found+ (* 16 (- i 1))) 4)) i))
                      (setq n (+ n 1))))
           n))
      (1 (mem-read 32 +found+))
      (t (the u32 (isa.spu:spu-ls-load spu +ls-found+ 4))))))

(define-entry main "main" ()
  (dotimes (b 2)
    (setq *order-blocks* (- 1 b))
    (host-write-string (if (= b 0) "the PPU recompiled" "the PPU interpreted")) (host-newline)
    (dotimes (p +programs+)
      (setq *order-spu* (+ (* b +programs+) p))
      (host-write-string "  ")
      (say-program p)
      (host-write-string ": ")
      (host-write-udec (run-program p +turns+))
      (host-newline)))
  nil)
