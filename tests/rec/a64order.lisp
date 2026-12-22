;; the order A64's barriers give two threads, each on a host thread of its own (threads.c), as order.lisp has it for the
;; PowerPC's: each program is a pair with an outcome its barriers forbid, and counts how often it came. 0 is the only
;; right answer.
;;
;;   both ways  each stores to its own word, does DMB or DSB and loads the other's: never do both load the old value.
;;   a flag     one writes a value, then (DMB ISH, ISHST) the flag; the other loads the flag, then the value, with DMB
;;              ISHLD, with a branch and ISB, or with an address made of the flag between: never a new flag and an old
;;              value.
;;   a lock     LDXR and STXR take it, DMB ISHLD after them, DMB ISH before the store that lets it go: two words written
;;              inside are never seen different, and no turn is lost.
;;
;; Then the three by accesses with an order of their own: STLR and then LDAR of the other's word, which may not pass it; the
;; flag by STLR and LDAR; the lock by LDAXR and STLR.
;;
;; An x86 host can break "both ways" alone. The interpreter runs them too.
(in-package :rec)

;; X28 turns; X29 the shared words, each a line of its own: 0 and 80h the threads' turns, 100h and 180h their words (the
;; value and the flag; the lock's two words), 200h the lock (X27); X30 what this thread found, a word a turn
(defconstant +code+ #x8000000)
(defconstant +shared+ #x9000000)
(defconstant +found+ #x9100000)
(defconstant +turns+ 50000)
(defconstant +none+ #xFFFFFFFFFFFFFFFF "no stop address")

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun ld (rt at) `(ldr-32-uimm :rt ,rt :rn 29 :imm12 ,(floor at 4)))
  (defun st (rt at) `(str-32-uimm :rt ,rt :rn 29 :imm12 ,(floor at 4)))
  (defun add1 (r) `(add-addsub-imm-32 :rd ,r :rn ,r :imm12 1 :sh 0))
  (defun set0 (r) `(movz-32 :rd ,r :imm16 0 :hw 0))
  (defun if-cmp (a cond b to)
    "CMP WA, WB; B.COND TO"
    `((subs-addsub-shift-32 :rd 31 :rn ,a :rm ,b :shift 0 :imm6 0)
      (b-cond :cond ,(ecase cond (:eq 0) (:ge 10) (:lt 11)) :to ,to)))
  (defconstant +ishld+ 9)
  (defconstant +ishst+ 10)
  (defconstant +ish+ 11)
  (defconstant +sy+ 15)

  (defun both-ways (mine other &rest accesses)
    "a turn begins for both once each has seen the other's number; then ACCESSES, a store of W20 and a load to W22"
    `(,(set0 20) next ,(add1 20) ,(st 20 mine) wait ,(ld 21 other) ,@(if-cmp 21 :lt 20 'wait)
      ,@accesses (str-32-post :rt 22 :rn 30 :imm9 4) ,@(if-cmp 20 :lt 28 'next)))
  (defun at (r word) "X<R> the address of WORD" `(add-addsub-imm-64 :rd ,r :rn 29 :imm12 ,word :sh 0))
  (defun writer (&rest flag)
    "the value, then FLAG, which stores W20 to the flag; X26 is its address"
    `(,(set0 20) ,(at 26 #x180) next ,(add1 20) ,(st 20 #x100) ,@flag
      (movz-32 :rd 24 :imm16 20 :hw 0) spin (sub-addsub-imm-32 :rd 24 :rn 24 :imm12 1 :sh 0) (cbnz-32 :rt 24 :to spin)
      ,@(if-cmp 20 :lt 28 'next)))
  (defun reader (flag &rest between)
    "FLAG, which loads the flag to W21, BETWEEN with the load of the value into W23; W22 counts a value older than its
     flag"
    `(,(set0 22) ,(at 26 #x180) next ,flag ,@between ,@(if-cmp 23 :ge 21 'fine) ,(add1 22)
      fine ,@(if-cmp 21 :lt 28 'next) (str-32-uimm :rt 22 :rn 30 :imm12 0)))

  (defun a-lock (load taken free)
    "LOAD reads the lock's word exclusively to W3, TAKEN stands after its store, FREE lets it go"
    `(,(set0 20) ,(set0 22) (movz-32 :rd 9 :imm16 1 :hw 0)
      next (,load :rt 3 :rn 27) (cbnz-32 :rt 3 :to next) (stxr-32 :rs 4 :rt 9 :rn 27) (cbnz-32 :rt 4 :to next)
      ,@taken
      ,(ld 5 #x100) ,(ld 6 #x180) ,@(if-cmp 5 :eq 6 'same) ,(add1 22)
      same ,(add1 5) ,(add1 6) ,(st 5 #x100) ,(st 6 #x180)
      ,@free
      ,(add1 20) ,@(if-cmp 20 :lt 28 'next) (str-32-uimm :rt 22 :rn 30 :imm12 0)))

  ;; (what it is, how it is judged, the two threads)
  (defparameter *programs*
    (flet ((both (barrier)
             (list (both-ways 0 #x80 (st 20 #x100) barrier (ld 22 #x180)) (both-ways #x80 0 (st 20 #x180) barrier (ld 22 #x100))))
           (dmb-flag (option) (list `(dmb :crm ,option) (st 20 #x180))))
      `(("store, dmb ish, load, both ways: both found the old value" :both ,@(both `(dmb :crm ,+ish+)))
        ("store, dsb sy, load, both ways: both found the old value" :both ,@(both `(dsb :crm ,+sy+)))
        ("value, dmb ishst, flag; flag, dmb ishld, value: a new flag and an old value" :reader
         ,(apply #'writer (dmb-flag +ishst+)) ,(reader (ld 21 #x180) `(dmb :crm ,+ishld+) (ld 23 #x100)))
        ("value, dmb ish, flag; flag, branch and isb, value: a new flag and an old value" :reader
         ,(apply #'writer (dmb-flag +ish+)) ,(reader (ld 21 #x180) '(cbz-32 :rt 21 :to over) 'over '(isb :crm 15) (ld 23 #x100)))
        ("value, dmb ish, flag; flag, its address, value: a new flag and an old value" :reader
         ,(apply #'writer (dmb-flag +ish+))
         ,(reader (ld 21 #x180)
                  '(eor-log-shift-32 :rd 24 :rn 21 :rm 21 :shift 0 :imm6 0)
                  '(add-addsub-imm-32 :rd 24 :rn 24 :imm12 #x100 :sh 0)
                  '(ldr-32-reg :rt 23 :rn 29 :rm 24 :option 3 :s 0)))
        ("a lock with dmb ishld and dmb ish: the two words different, or a turn lost" :lock
         ,@(let ((l (a-lock 'ldxr-32 `((dmb :crm ,+ishld+)) `((dmb :crm ,+ish+) (str-32-uimm :rt 31 :rn 27 :imm12 0)))))
             (list l l)))
        ("stlr, ldar of the other's, both ways: both found the old value" :both
         ,(both-ways 0 #x80 (at 25 #x100) (at 26 #x180) '(stlr-32 :rt 20 :rn 25) '(ldar-32 :rt 22 :rn 26))
         ,(both-ways #x80 0 (at 25 #x180) (at 26 #x100) '(stlr-32 :rt 20 :rn 25) '(ldar-32 :rt 22 :rn 26)))
        ("value, stlr of the flag; ldar of it, value: a new flag and an old value" :reader
         ,(writer '(stlr-32 :rt 20 :rn 26)) ,(reader '(ldar-32 :rt 21 :rn 26) (ld 23 #x100)))
        ("a lock with ldaxr and stlr: the two words different, or a turn lost" :lock
         ,@(let ((l (a-lock 'ldaxr-32 nil '((stlr-32 :rt 31 :rn 27))))) (list l l))))))

  (defun words (program)
    "PROGRAM's words: a symbol is a label, :to a branch's; BRK ends it"
    (let ((at nil) (n 0) (out nil))
      (dolist (x program) (if (symbolp x) (push (cons x n) at) (incf n)))
      (setq n 0)
      (dolist (x (append program '((brk :imm16 0))) (nreverse out))
        (unless (symbolp x)
          (let* ((to (getf (cdr x) :to)) (fields (loop for (k v) on (cdr x) by #'cddr unless (eq k :to) append (list k v))))
            (when to
              (setq fields (list* :imm19 (ldb (byte 19 0) (- (or (cdr (assoc to at)) (error "no label ~S" to)) n)) fields)))
            (push (apply #'isa-encode 'isa.a64::a64 (intern (symbol-name (car x)) :isa.a64) fields) out)
            (incf n)))))))

(defmacro define-order-programs ()
  `(progn
     (defconstant +programs+ ,(length *programs*))
     (defun place-program (p)
       "program P's two threads at +CODE+, 1000h apart"
       (declare (type u32 p))
       (case p
         ,@(loop for (nil nil . pair) in *programs* for p from 0
                 collect `(,p ,@(loop for part in pair for at from #x8000000 by #x1000
                                      append (loop for w in (words part) for a from at by 4
                                                   collect `(host-wmem-write32 ,a ,w)))))
         (t nil))
       nil)
     (defun say-program (p)
       (declare (type u32 p))
       (host-write-string (case p ,@(loop for (what) in *programs* for p from 0 collect `(,p ,what)) (t "")))
       nil)
     (defun judged (p)
       "how P is judged: 0 by what both found each turn, 1 by the reader's count, 2 as a lock"
       (declare (type u32 p))
       (case p ,@(loop for (nil how) in *programs* for p from 0
                       collect `(,p ,(ecase how (:both 0) (:reader 1) (:lock 2)))) (t 0)))))
(define-order-programs)

(declaim (type u8 *order-blocks*) (type isa.a64::a64 *o0* *o1*))
(defparameter *order-blocks* 0 "1: recompiled, 0: the interpreter")
(defvar *o0* (isa.a64::make-a64))
(defvar *o1* (isa.a64::make-a64))

(define-entry rec-thread-body "rec_thread_body" (i)
  (declare (type u32 i))
  (let ((cpu (if (= i 0) *o0* *o1*)))
    (if (= *order-blocks* 1)
        (rec-run cpu +none+ #xFFFFFFFF)
        (a64-run cpu +none+ #xFFFFFFFF)))
  nil)

(defhost host-test-threads ((n u32)) nil
  (dotimes (i n) (rec-thread-body i))
  nil)

(defun start (cpu i turns)
  (declare (type isa.a64::a64 cpu) (type u32 i turns))
  (dotimes (r 32) (setf (aref (isa.a64::a64-x cpu) r) 0))
  (setf (aref (isa.a64::a64-x cpu) 27) (+ +shared+ #x200) (aref (isa.a64::a64-x cpu) 28) turns
        (aref (isa.a64::a64-x cpu) 29) +shared+ (aref (isa.a64::a64-x cpu) 30) (+ +found+ (* i #x100000))
        (isa.a64::a64-nzcv cpu) 0 (isa.a64::a64-pc cpu) (+ +code+ (* i #x1000)) (isa.a64::a64-npc cpu) (+ +code+ (* i #x1000))
        (isa.a64::a64-exc cpu) 0 (isa.a64::a64-excl-on cpu) 0)
  nil)

(defun found (i k)
  (declare (type u32 i k))
  (host-wmem-read32 (+ +found+ (* i #x100000) (* 4 k))))

(defun broken (p turns)
  "how often program P of TURNS turns gave what it may not"
  (declare (type u32 p turns))
  (case (judged p)
    (0 (let ((n 0))
         (declare (type u32 n))
         (dotimes (k turns n)
           (when (and (<= (found 0 k) k) (<= (found 1 k) k)) (setq n (+ n 1))))))
    (1 (found 1 0))
    (t (wrap 32 (+ (found 0 0) (found 1 0) (- (* 2 turns) (host-wmem-read32 (+ +shared+ #x100))))))))

(defun run-program (p turns)
  (declare (type u32 p turns))
  (loop for a of-type u32 from +shared+ below (+ +shared+ #x400) by 4 do (host-wmem-write32 a 0))
  (host-wmem-write32 +found+ 0)
  (host-wmem-write32 (+ +found+ #x100000) 0)
  (place-program p)
  (rec-reset)
  (start *o0* 0 turns)
  (start *o1* 1 turns)
  (host-test-threads 2)
  (broken p turns))

(define-entry main "main" ()
  (host-wmem-reserve 32)
  (dotimes (b 2)
    (setq *order-blocks* (- 1 b))
    (host-write-string (if (= b 0) "recompiled" "interpreted")) (host-newline)
    (dotimes (p +programs+)
      (host-write-string "  ")
      (say-program p)
      (host-write-string ": ")
      (host-write-udec (run-program p (if (= b 0) +turns+ (floor +turns+ 5))))
      (host-newline)))
  nil)
