;; the order the PowerPC's barriers give two threads, each on a host thread of its own (threads.c), lowered to C: the
;; blocks are the host's own code. Each program is a pair with an outcome no order of the two may give, and counts how
;; often it came: 0 is the only right answer, and a wrong one is no error of a single thread's result.
;;
;;   sync      each stores to its own word, does sync and loads the other's: never do both load the old value.
;;   lwsync    one writes a value, does lwsync and writes the flag; the other loads the flag, then the value, with
;;             a branch and isync, with lwsync, or with an address made of the flag between: never a new flag and an old
;;             value.
;;   eieio     the same with eieio between the two stores.
;;   lock      lwarx and stwcx. take a lock, isync after it, lwsync before the store that lets it go: two words
;;             written inside are never seen different, and no turn is lost.
;;
;; A host whose own order is strong (x86) can break the first alone. The threads write what they found to memory of
;; their own and the host compares it when both have ended, so the judge asks for no order. The interpreter runs them
;; too.
(in-package :rec)

(defun lv2-syscall (cpu) (declare (type ppu cpu) (ignore cpu)) nil)
(defun hle-trap (cpu index)
  (declare (type ppu cpu) (ignore index))
  (setf (ppu-npc cpu) (ppu-lr cpu)))

;; r28 turns; r29 the shared words, each a line of its own (80h apart): 0 and 80h the threads' turns, 100h and 180h
;; their words (the value and the flag; the lock's two words), 200h the lock; r30 what this thread found, a word a turn
(defconstant +shared+ #x40000)
(defconstant +found+ #x100000)
(defconstant +turns+ 50000)
(defconstant +code+ #x10000)
(defconstant +programs+ 6)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun order-turn (mine other)
    "the turn R20 begins for both once each has seen the other's number"
    `((addi 20 20 1) (stw 20 ,mine 29) wait (lwz 21 ,other 29) (cmpw 21 20) (blt wait)))

  (defun order-read (between)
    "the reader: the flag, BETWEEN, the value; R22 counts a value older than its flag"
    `((li 22 0)
      next (lwz 21 #x180 29) ,@between
      older (cmpw 23 21) (bge fine) (addi 22 22 1)
      fine (cmpw 21 28) (blt next)
      (stw 22 0 30)))

  (defun order-write (barrier)
    "the writer: the value, BARRIER, the flag"
    `((li 20 0)
      next (addi 20 20 1) (stw 20 #x100 29) ,barrier (stw 20 #x180 29)
      (li 24 20) spin (addi 24 24 -1) (cmpwi 24 0) (bne spin)
      (cmpw 20 28) (blt next)))

  (defparameter *order-lock*
    '((li 20 0) (li 22 0) (li 9 1)
      next (lwarx 3 0 31) (cmpwi 3 0) (bne next) (stwcx. 9 0 31) (bne next) (isync)
      (lwz 4 #x100 29) (lwz 5 #x180 29)
      (cmpw 4 5) (beq same) (addi 22 22 1)
      same (addi 4 4 1) (addi 5 5 1) (stw 4 #x100 29) (stw 5 #x180 29)
      (lwsync) (li 3 0) (stw 3 0 31)
      (addi 20 20 1) (cmpw 20 28) (blt next)
      (stw 22 0 30)))

  (defparameter *order-programs*
    (list
     (list `((li 20 0) next ,@(order-turn 0 #x80) (stw 20 #x100 29) (sync) (lwz 22 #x180 29)
             (stwu 22 4 30) (cmpw 20 28) (blt next))
           `((li 20 0) next ,@(order-turn #x80 0) (stw 20 #x180 29) (sync) (lwz 22 #x100 29)
             (stwu 22 4 30) (cmpw 20 28) (blt next)))
     (list (order-write '(lwsync)) (order-read '((cmpw 21 21) (bne older) (isync) (lwz 23 #x100 29))))
     (list (order-write '(lwsync)) (order-read '((lwsync) (lwz 23 #x100 29))))
     (list (order-write '(lwsync)) (order-read '((xor 24 21 21) (addi 24 24 #x100) (lwzx 23 29 24))))
     (list (order-write '(eieio)) (order-read '((lwsync) (lwz 23 #x100 29))))
     (list *order-lock* *order-lock*)))

  (defun order-words (program at)
    "PROGRAM's words at AT, (lwsync) sync with L = 1, which the assembler does not write"
    (let ((ws (ppu-assemble (append (mapcar (lambda (x) (if (equal x '(lwsync)) '(sync) x)) program)
                                    '(done (b done)))
                            at))
          (n 0))
      (dolist (x program ws)
        (unless (and x (symbolp x))
          (when (equal x '(lwsync)) (setf (elt ws n) #x7C2004AC))
          (incf n))))))

(defmacro define-order-programs ()
  `(progn
     (defun place-program (p)
       "program P's two threads at +CODE+, 1000h apart"
       (declare (type u32 p))
       (case p
         ,@(loop for pair in *order-programs* for p from 0
                 collect `(,p ,@(loop for part in pair for at from #x10000 by #x1000
                                      append (loop for w in (coerce (order-words part at) 'list) for a from at by 4
                                                   collect `(mem-write 32 ,a ,w)))))
         (t nil))
       nil)
     (defun program-end (p i)
       "where thread I of program P ends"
       (declare (type u32 p i))
       (case (+ (* p 2) i)
         ,@(loop for pair in *order-programs* for p from 0
                 append (loop for part in pair for i from 0
                              collect `(,(+ (* p 2) i)
                                        ,(+ #x10000 (* i #x1000)
                                            (* 4 (count-if-not (lambda (x) (and x (symbolp x))) part))))))
         (t 0)))))
(define-order-programs)

(declaim (type u32 *order-program*) (type u8 *order-blocks*))
(defparameter *order-program* 0)
(defparameter *order-blocks* 0 "1: recompiled, 0: the interpreter")
(defvar *o0* (make-ppu))
(defvar *o1* (make-ppu))

(define-entry rec-thread-body "rec_thread_body" (i)
  (declare (type u32 i))
  (let ((cpu (if (= i 0) *o0* *o1*)) (end (program-end *order-program* i)))
    (declare (type u32 end))
    (if (= *order-blocks* 1)
        (rec-run cpu end #xFFFFFFFF)
        (ppu-run cpu end #xFFFFFFFF)))
  nil)

(defhost host-test-threads ((n u32)) nil
  (dotimes (i n) (rec-thread-body i))
  nil)

(defun start (cpu i turns)
  (declare (type ppu cpu) (type u32 i turns))
  (dotimes (r 32) (setf (aref (ppu-gpr cpu) r) 0))
  (setf (aref (ppu-gpr cpu) 28) turns (aref (ppu-gpr cpu) 29) +shared+
        (aref (ppu-gpr cpu) 30) (+ +found+ (* i #x100000)) (aref (ppu-gpr cpu) 31) (+ +shared+ #x200)
        (ppu-pc cpu) (+ +code+ (* i #x1000)) (ppu-npc cpu) (+ +code+ (* i #x1000) 4) (ppu-exc cpu) 0
        (ppu-reserve-valid cpu) 0)
  nil)

(defun broken (p turns)
  "how often program P of TURNS turns gave what it may not"
  (declare (type u32 p turns))
  (let ((n 0))
    (declare (type u32 n))
    (cond ((= p 0)
           (loop for i of-type u32 from 1 to turns
                 do (when (and (< (mem-read 32 (+ +found+ (* 4 i))) i)
                               (< (mem-read 32 (+ +found+ #x100000 (* 4 i))) i))
                      (setq n (+ n 1)))))
          ((< p 5) (setq n (mem-read 32 (+ +found+ #x100000))))
          (t (setq n (wrap 32 (+ (mem-read 32 +found+) (mem-read 32 (+ +found+ #x100000))
                                 (- (* 2 turns) (mem-read 32 (+ +shared+ #x100))))))))
    n))

(defun run-program (p turns)
  (declare (type u32 p turns))
  (loop for a of-type u32 from +shared+ below (+ +shared+ #x400) by 4 do (mem-write 32 a 0))
  (mem-write 32 +found+ 0)
  (mem-write 32 (+ +found+ #x100000) 0)
  (place-program p)
  (rec-reset)
  (start *o0* 0 turns)
  (start *o1* 1 turns)
  (setq *order-program* p)
  (host-test-threads 2)
  (broken p turns))

(defun say-order (p)
  (declare (type u32 p))
  (host-write-string
   (case p
     (0 "store, sync, load, both ways: both found the old value")
     (1 "value, lwsync, flag; flag, branch and isync, value: a new flag and an old value")
     (2 "value, lwsync, flag; flag, lwsync, value: a new flag and an old value")
     (3 "value, lwsync, flag; flag, its address, value: a new flag and an old value")
     (4 "value, eieio, flag; flag, lwsync, value: a new flag and an old value")
     (t "a lock with isync and lwsync: the two words different, or a turn lost")))
  nil)

(define-entry main "main" ()
  (dotimes (b 2)
    (setq *order-blocks* (- 1 b))
    (host-write-string (if (= b 0) "recompiled" "interpreted")) (host-newline)
    (dotimes (p +programs+)
      (host-write-string "  ")
      (say-order p)
      (host-write-string ": ")
      (host-write-udec (run-program p (if (= b 0) +turns+ (floor +turns+ 5))))
      (host-newline)))
  nil)
