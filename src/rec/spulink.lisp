;;;; spulink.lisp - a machine's unit (core/unit.lisp) run by an SPU that takes jobs, for a kit on LV2.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; For a kit whose recompiler writes the unit's code for an SPU too (the switch rec-spu, spuunit.lisp): the functions of that
;;;; writer are called by the names that they have from it (GLUE). There is one unit in a kit, and no name of it here: what is its
;;;; own is the declaration's (ITS, UNIT-OWN), or derived from it by the writer.
;;;;
;;;; This defines <NAME>-UNIT-OPEN, -STEPS, -HOME and -CLOSE, which the machine calls where it runs the unit. It is so by itself in
;;;; such a kit; --no-<name>-spu leaves the unit to the PPU (run/unit.lisp). Where LV2 gives no SPU, that is said and the PPU runs it.
;;;;
;;;; A job: the unit's state goes to a page of guest memory, the SPU fetches it and :MEMORY, runs at most as many instructions as
;;;; the unit may, stops before one that is the PPU's and writes both back. The words of the devices' registers that an instruction
;;;; only reads or keeps (UNIT-WORDS) lie behind the state; every other access is the PPU's, by :STEP. A register file that no
;;;; such instruction names stays on the page until one of the PPU's does, or the unit's run ends.
;;;;
;;;; The programs: one for each content of the unit's code, which one the SPU has, and what of it is still to be written.
;;;;
;;;; --<name>-spu-check: the PPU runs each job's instructions again by :STEP from the same start and compares the state, the memory
;;;; and the registers; its own result stands. The first that differ are said, with where they began.
;;;;
;;;; Who sees what when: the caller writes the pages, then SYNC, then the job's word, which the SPU watches; the SPU writes the
;;;; pages, then its answer, which a fence keeps behind them; the caller reads the answer, then SYNC, then the pages.
;;;;
;;;; The account: a job costs the PPU what +SPU-JOB-COSTS+ of the unit's instructions cost it, so where the unit only waits, in a
;;;; small loop or in turns of a few instructions, the PPU is the better one. No job goes out when not one block of it fits into the
;;;; turn. A job pays in what it ran beyond its cost, an instruction of the caller's takes one. When it is empty the
;;;; caller's processor runs the unit by its own blocks for a while, as if there were no SPU, twice as long each time until jobs
;;;; pay again. It counts instructions and asks no clock, so a run is the same each time.
;;;;
;;;; A page is a machine's guest memory, which a save state has whole; a kit on LV2 has no save states. One that gets them ends
;;;; the thread before a load, as the job's line would come back with an old job.

(defpackage :spulink
  (:use :cl :core :lib))
(in-package :spulink)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun written (name) "what the unit's writer has at NAME" (symbol-value (intern name :rec-spu)))
  (defun the-unit () "its name" (funcall (intern "SPU-UNIT-NAME" :rec-spu)))
  (defun unit-text (text) "TEXT with the unit's name for each ~A or ~(~A~) in it" (apply #'format nil text (make-list 4 :initial-element (symbol-name (the-unit))))))

(defmacro its (key) "what the unit's declaration has for KEY, a form" (unit-get (the-unit) key))
(defmacro its-own (fmt) "the unit's variable FMT, with its name for ~A" (unit-symbol (the-unit) fmt))
(defmacro runner () '(its-own "*~A-RUNNER*"))
(defmacro define-its (fmt args &body body) "its function FMT, which the machine calls" `(defun ,(unit-symbol (the-unit) fmt) ,args ,@body))
(defmacro on-cpu (cpu &body body)
  "BODY with the unit's state as CPU"
  `(let ((,cpu (its :cpu))) (declare (type ,(isa-state (find-isa (unit-get (the-unit) :isa))) ,cpu)) ,@body))
(defmacro control (key cpu) "the place KEY of its DEFCONTROL in CPU" `(,(first (getf (find-control (unit-get (the-unit) :isa)) key)) ,cpu))
(defmacro in-slot (cpu) "and the one that is 0 but in a branch's slot" `(,(first (getf (getf (find-control (unit-get (the-unit) :isa)) :delay-state) :flag)) ,cpu))
(defmacro glue (name &rest args) "the function or macro NAME of the unit's writer (spuunit.lisp)" `(,(intern (format nil "SPU-UNIT-~A" name) :rec-spu) ,@args))
(defmacro glue-n (name) "its constant NAME" (intern (format nil "+SPU-UNIT-~A+" name) :rec-spu))
(defmacro spu-n (name) "the constant NAME of every program on an SPU (genspu.lisp)" (intern (format nil "+~A+" name) :rec-spu))
(defmacro head (program name) "what PROGRAM's head has at NAME" `(mem-read 32 (+ ,program (glue-n ,name))))
(defmacro what () "the thread, for LV2's errors" (unit-text "the ~A's SPU"))
(defmacro tell (level &rest items)
  "SAY, the line the unit's; a text has its name for each ~A"
  `(say ,level ,(unit-text "~(~A~): ") ,@(mapcar (lambda (i) (if (stringp i) (unit-text i) i)) items)))

;;; ---- the pages -----------------------------------------------------------------------------------------------
;;; In the unit's :PAGES, one after the other from multiples of 4 KiB, or of 64 KiB what is larger than that. A program has the
;;; writer's head and the image of the local store from where programs begin up to the shuffle tables; as many as there is room for.

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun up (at n) (* n (ceiling at n)))
  (defun pages ()
    "((name value) ...)"
    (destructuring-bind (at to) (unit-get (the-unit) :pages)
      (let* ((memory (second (first (unit-get (the-unit) :memory)))) (tables (written "+SPU-UNIT-TABLES+")) (out nil)
             (room (up (+ (written "+SPU-UNIT-HEAD+") (- tables (written "+SPU-PROGRAM+"))) 4096)))
        (loop for (name bytes) in `((+line+ 4096) (+state+ 4096) (+again+ 4096) (+start+ ,memory) (+theirs+ ,memory) (+jobs+ ,(- (written "+SPU-UNIT-JOBS-OWN+") (written "+SPU-UNIT-JOBS+")))
                                    (+tables+ ,(- (written "+SPU-UNIT-JOBS+") tables)) (+programs+ ,room))
              do (setq at (up at (if (> bytes 65536) 65536 4096))) (push (list name at) out) (incf at bytes))
        (let ((most (floor (- to (second (first out))) room)))
          (append (nreverse out) (list (list '+room+ room) (list '+most+ most) (list '+memory+ (first (first (unit-get (the-unit) :memory)))) (list '+memory-bytes+ memory))))))))
(defmacro define-pages ()
  (when (< (second (assoc '+most+ (pages))) 1)
    (error "defunit ~A: its :pages ~{~X to ~X~} have no room for one program of ~X bytes" (the-unit) (unit-get (the-unit) :pages) (second (assoc '+room+ (pages)))))
  `(progn ,@(loop for (name value) in (pages) collect `(defconstant ,name ,value))))
(define-pages)
;; +LINE+     the job's line, the SPU's answer, what LV2 reads of the thread (below)
;; +STATE+    the unit's state as the programs have it, the devices' words, the job's line of it (genspu.lisp)
;; +AGAIN+    with a comparison: the PPU's state after the same instructions
;; +START+    and the memory before the job
;; +THEIRS+   and as the SPU left it
;; +JOBS+     the program that takes the jobs
;; +TABLES+   the shuffle tables, on their way to the local store
;; +PROGRAMS+ +MOST+ programs of +ROOM+ bytes, number 0 is none
;; and +MEMORY+ is where the unit's :MEMORY is, +MEMORY-BYTES+ of it

;; the line's page: the caller's 128 bytes, the job; the SPU's behind it, its answer (the glue's JOBS-MARK); then
(defconstant +spu-begun+ 256)          ; the SPU's: the last job that began to write its pages back
(defconstant +spu-args+ 512)           ; what LV2 reads of the thread (sputhread.lisp)

;;; BY HAND (#4373): the account's numbers, measured on the console with one unit. Wanted: derived from the prices of a job and of the
;;; unit's plans on each processor.
;; a job without what it runs takes 4.2 microseconds of the PPU's, one of the unit's instructions there 0.15 on the average of a game's
;; pictures
(defconstant +spu-job-costs+ 28)
;; the account, in the unit's instructions
(defconstant +spu-account-most+ 4096)  ; what it holds: some hundred jobs in a row that do not pay
;; what it begins with after a while of the caller's: a program that pays has jobs that do not, at a DMA's start or a reciprocal,
;; and may begin with some
(defconstant +spu-account-again+ 512)
(defconstant +spu-while-least+ 1024)   ; that while, the first time
(defconstant +spu-while-most+ 32768)   ; and at most: a program that begins to work waits as long for the SPU, and to its turn's end

(declaim (type s32 *spu-account*) (type u32 *spu-while*)
         (type u64 *spu-whiles* *spu-while-from* *spu-while-ran*)
         (type u8 *spu-check* *spu-ready* *spu-jumped* *spu-away*) (type u64 *spu-until*)
         (type u32 *spu-seq* *spu-loaded* *spu-now* *spu-count* *spu-bad* *spu-stop*)
         (type u64 *spu-inside* *spu-own-kept* *spu-own-others* *spu-runs* *spu-ran* *spu-loads* *spu-checked* *spu-finds* *spu-short* *spu-no-code*
               *spu-dropped* *spu-pieces* *spu-no-run* *spu-us-find* *spu-us-write* *spu-us-load* *spu-us-put* *spu-us-wait* *spu-us-take*))
(defparameter *spu-check* 0 "1 while the caller's processor runs each job again")
(defparameter *spu-until* 0 "the field up to which it does")
(defparameter *spu-ready* 0 "1: the thread takes jobs")
(defparameter *spu-seq* 0 "the last job's number")
(defparameter *spu-own-kept* 0 "instructions that are the caller's, or run there as too few are left, and that name a register which stays with the SPU")
(defparameter *spu-own-others* 0 "and the others")
(defparameter *spu-away* 0 "1: the registers that stay with the SPU are on the state's page alone, as the last job left them")
(defparameter *spu-jumped* 0 "1: the last job ended where there is no code yet")
(defparameter *spu-inside* 0 "instructions that the caller's processor ran as a turn had ended in the middle of a block")
(defparameter *spu-account* +spu-account-most+ "instructions that the jobs have saved it")
(defparameter *spu-while* +spu-while-least+ "the instructions for which it runs the unit by itself, the next time")
(defparameter *spu-whiles* 0 "how often it did") (defparameter *spu-while-ran* 0 "and the instructions in them")
(defparameter *spu-while-from* 0 "the unit's instructions where the last one began, until it is counted")
(defparameter *spu-count* 0 "the programs")
(defparameter *spu-now* 0 "the program for what is in the unit's code")
(defparameter *spu-loaded* 0 "the program that the SPU has")
(defparameter *spu-bad* 0 "jobs that ended otherwise than the machine's own steps")
(defparameter *spu-stop* #xFFFFFFFF "the unit's pc before the caller's instruction at which the last job stopped, FFFFFFFFh: none")
(defparameter *spu-runs* 0) (defparameter *spu-ran* 0) (defparameter *spu-loads* 0) (defparameter *spu-checked* 0)
(defparameter *spu-finds* 0 "how often the code was looked at") (defparameter *spu-pieces* 0 "pieces written")
(defparameter *spu-dropped* 0 "how often all programs were dropped for want of room")
(defparameter *spu-short* 0 "runs that ended with too few left for a block") (defparameter *spu-no-code* 0 "and with nothing written there yet")
(defparameter *spu-no-run* 0 "jobs in which nothing ran")
;; where the time goes, in microseconds of the caller's
(defparameter *spu-us-find* 0 "looking for the program for a new code")
(defparameter *spu-us-write* 0 "writing programs")
(defparameter *spu-us-load* 0 "the SPU fetching them")
(defparameter *spu-us-put* 0 "the registers to their page")
(defparameter *spu-us-wait* 0 "from the job's word to its answer: the pages in, the run, both back")
(defparameter *spu-us-take* 0 "the page back to the registers")
(define-run-variables *spu-away* *spu-account* *spu-while* *spu-whiles* *spu-while-from* *spu-while-ran*
  *spu-jumped* *spu-inside* *spu-own-kept* *spu-own-others* *spu-check* *spu-until* *spu-ready* *spu-seq* *spu-loaded* *spu-now* *spu-count* *spu-bad*
  *spu-stop* *spu-runs* *spu-ran* *spu-loads* *spu-checked* *spu-finds* *spu-short* *spu-no-code* *spu-dropped* *spu-pieces* *spu-no-run*
  *spu-us-find* *spu-us-write* *spu-us-load* *spu-us-put* *spu-us-wait* *spu-us-take*)

(defmacro spu-timed (sum &body body)
  "BODY, its microseconds added to SUM"
  `(let ((us-before (run:host-real-usec)))
     (declare (type u64 us-before))
     ,@body
     (setq ,sum (+ ,sum (- (run:host-real-usec) us-before)))))

(eval-when (:compile-toplevel :load-toplevel :execute) (defun code-flag () "the variable that is 1 when the unit's code may have changed, nil: it has none" (second (member :new (unit-get (the-unit) :code)))))
(defmacro code-new-p () "may the code have changed? Without a variable for it, it is looked at before each run" (if (code-flag) `(= ,(code-flag) 1) t))
(defmacro code-new-is (v) (when (code-flag) `(setq ,(code-flag) ,v)))

;;; ---- a job ---------------------------------------------------------------------------------------------------

(defun spu-gone (torn)
  "the SPU's thread has ended with a job: from here on nobody asks for it. TORN 1: nobody can say what the unit's memory is"
  (declare (type u8 torn))
  (setf (runner) 0)
  (when (= torn 1) (its :lost))
  nil)

(defun spu-lost (word)
  "no answer to the job WORD in time. The caller's processor runs the unit from here on, but only once the SPU's thread is gone:
   one that LV2 had only held back would write its job's end over what was done by then -> 1: the job was done after all;
   0: it had written nothing, and the unit is where the last job left it. Where neither is sure the run ends (SPU-GONE)"
  (declare (type u32 word))
  (let ((gone (os.lv2::spu-thread-end (what) (+ +line+ +spu-args+))))
    (declare (type u8 gone))
    (setq *spu-ready* 0)
    (tell 0 "the SPU gave no answer to job " (udec *spu-seq*) ", " (hex word 8) ", in two seconds")
    (when (= gone 0) (tell 0 "and LV2 did not end its thread"))
    (cond ((and (= gone 1) (= (mem-read 32 (+ +line+ (glue-n "JOBS-MARK"))) word))
           (tell 0 "the job was done all the same: the PPU runs the ~A from its end on")
           (spu-gone 0)
           1)
          ((and (= gone 1) (/= (mem-read 32 (+ +line+ +spu-begun+)) word))
           (tell 0 "the job had written nothing: the PPU runs the ~A from its start on")
           (spu-gone 0)
           0)
          (t (tell 0 "the job may have written a part of the ~A's memory: the run ends")
             (spu-gone 1)
             0))))

(defun spu-job (word a b c)
  "the job WORD (SPU-GIVE) with its three words -> 1 when it was done, 0 when the SPU is lost (SPU-LOST)"
  (declare (type u32 word a b c))
  (when (= *spu-ready* 0) (return-from spu-job 0))         ; lost with the job before this one
  (let ((end (+ (run:host-real-usec) 2000000)))
    (declare (type u64 end))
    (mem-write 32 (+ +line+ 4) a) (mem-write 32 (+ +line+ 8) b) (mem-write 32 (+ +line+ 12) c)
    (os.lv2::host-lv2-sync)
    (mem-write 32 +line+ word)
    (loop until (= (mem-read 32 (+ +line+ (glue-n "JOBS-MARK"))) word)
          do (when (> (run:host-real-usec) end) (return-from spu-job (spu-lost word))))
    (os.lv2::host-lv2-sync)
    1))

(defun spu-next () "the next job's number, never 0" (setq *spu-seq* (+ (logand *spu-seq* #x1FFFFFFF) 1)))
(defmacro spu-give (kind &optional (a 0) (b 0) (c 0))
  "a job of KIND: COPY, B bytes from A to the SPU's local store at C; RUN; END -> 1, or 0 when there was no answer"
  `(spu-job (glue "JOBS-WORD" (spu-next) ,kind) ,a ,b ,c))

(defun spu-run (max)
  "one run of at most MAX instructions of the program that the SPU has, from the unit's state in its page and back to there
   -> how many ran, and why it stopped (genspu.lisp's +SPU-STOP-...+), 0: the SPU is lost"
  (declare (type u32 max))
  (let ((line (+ +state+ (- (spu-n "SPU-LINE") (spu-n "SPU-STATE")))) (k 0))
    (declare (type u32 line k))
    (mem-write 32 line max)
    (spu-timed *spu-us-wait* (setq k (spu-give run)))
    (when (= k 0) (return-from spu-run (values 0 0)))
    (setq k (mem-read 32 (+ line 8)))
    (setq *spu-runs* (+ *spu-runs* 1) *spu-ran* (+ *spu-ran* k))
    (when (= k 0) (setq *spu-no-run* (+ *spu-no-run* 1)))
    (values k (mem-read 32 (+ line 4)))))

(defun spu-job-over (pc k why)
  "a run of K instructions has left the unit at PC for the reason WHY"
  (declare (type u32 pc k why))
  ;; the next instruction is the caller's: by what it is, or as its block has more than may run. Where there is no code the unit
  ;; has jumped there
  (when (> k 0) (if (= why (spu-n "SPU-STOP-NO-CODE")) (setq *spu-jumped* 1) (setq *spu-stop* pc)))
  (cond ((= why (spu-n "SPU-STOP-LEFT")) (setq *spu-short* (+ *spu-short* 1)))
        ((= why (spu-n "SPU-STOP-NO-CODE")) (setq *spu-no-code* (+ *spu-no-code* 1))))
  nil)

(define-its "~A-UNIT-OPEN" (check)
  "the thread that takes the unit's jobs, up to field CHECK with a comparison -> 1, or 0 when LV2 gives none, which is said"
  (declare (type u32 check))
  (setq *spu-away* 0 *spu-until* check *spu-check* (if (> check 0) 1 0) *spu-count* 0 *spu-now* 0 *spu-loaded* 0
        *spu-account* +spu-account-most+ *spu-while* +spu-while-least+ *spu-while-from* 0)
  (dotimes (i 128) (mem-write 32 (+ +line+ (* 4 i)) 0))
  (cond ((/= (os.lv2::spu-thread-start (what) (+ +line+ +spu-args+) +jobs+ (glue "JOBS-CODE" +jobs+) (glue-n "JOBS-AT")
                                       (os.lv2::spu-addr +memory+ +memory-bytes+) (os.lv2::spu-addr +state+ 4096)
                                       (os.lv2::spu-addr +line+ (+ +spu-begun+ 128)))
             0)
         (tell 0 "LV2 gives it no SPU: the PPU runs it")
         0)
        (t
         (setq *spu-ready* 1)
         ;; the shuffle tables of every program, once
         (let ((bytes (glue "TABLES" +tables+)))
           (declare (type u32 bytes))
           (spu-give copy (os.lv2::spu-addr +tables+ bytes) (logand (+ bytes 15) #xFFFFFFF0) (glue-n "TABLES")))
         (when (= *spu-ready* 1)
           (tell 1 "an SPU runs it, by programs that this kit writes (--no-~(~A~)-spu: the PPU)")
           (when (= *spu-check* 1) (tell 1 "up to field " (udec *spu-until*) " the PPU runs each job again, and its result stands"))
           (setf (runner) 1)
           (code-new-is 1))
         *spu-ready*)))

;;; ---- the account ---------------------------------------------------------------------------------------------

(defun spu-pays (n)
  "N to the account; when it is empty the caller's processor runs the unit by itself for a while (*NAME-RUNNER* 2)"
  (declare (type s32 n))
  (when (= (runner) 1)                                      ; else the SPU was lost with this job, or the while has begun
    (let ((v (+ *spu-account* n)))
      (declare (type s32 v))
      (if (< v 0)
          (let ((turn *spu-while*) (now (its :ran)))
            (declare (type u32 turn) (type u64 now))
            (setq *spu-while-from* now *spu-whiles* (+ *spu-whiles* 1) *spu-while* (min +spu-while-most+ (* 2 turn))
                  *spu-account* +spu-account-again+ *spu-stop* #xFFFFFFFF *spu-jumped* 0)
            (setf (runner) 2 (its-own "*~A-HOST-UNTIL*") (+ now turn)))
          (progn (setq *spu-account* (min v +spu-account-most+))
                 (when (>= v (ash +spu-account-most+ -1)) (setq *spu-while* +spu-while-least+))))))
  nil)

(defun spu-while-over ()
  "a while of the caller's processor has ended, if there was one: what it ran by itself is counted, unless a reset began the
   unit's count anew in it"
  (let ((now (its :ran)))
    (declare (type u64 now))
    (when (> *spu-while-from* 0)
      (when (> now *spu-while-from*) (setq *spu-while-ran* (+ *spu-while-ran* (- now *spu-while-from*))))
      (setq *spu-while-from* 0)))
  nil)

;;; ---- the unit's state and its page ---------------------------------------------------------------------------
;;; By SPU-UNIT-SLOTS (spuunit.lisp). KEPT T: the slots that stay on the page; nil: those that go with every job.

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun slots (kept) (remove-if-not (lambda (s) (eq (eq (fifth s) :kept) kept)) (written "*SPU-UNIT-SLOTS*")))
  (defun of-slot (slot cpu page do)
    "DO called with an element of SLOT in CPU, its address in PAGE and its bytes, for each one"
    (destructuring-bind (accessor at bytes n kind) slot
      (declare (ignore kind))
      (if n
          `(dotimes (i ,n) ,(funcall do `(aref (,accessor ,cpu) i) `(+ ,page ,at (* ,bytes i)) bytes))
          (funcall do (list accessor cpu) `(+ ,page ,at) bytes)))))

(defmacro state-put (cpu page kept)
  `(progn ,@(loop for s in (slots kept)
                  collect (of-slot s cpu page
                                   (lambda (place at bytes)
                                     (if (= bytes 16)
                                         `(let ((v ,place))
                                            (declare (type (unsigned-byte 128) v))
                                            (mem-write 64 ,at (ldb (byte 64 64) v)) (mem-write 64 (+ ,at 8) (ldb (byte 64 0) v)))
                                         `(mem-write ,(* 8 bytes) ,at ,place)))))
          nil))

(defmacro state-take (cpu page kept)
  `(progn ,@(loop for s in (slots kept)
                  collect (of-slot s cpu page
                                   (lambda (place at bytes)
                                     `(setf ,place ,(if (= bytes 16)
                                                        `(logior (ash (the (unsigned-byte 128) (mem-read 64 ,at)) 64) (mem-read 64 (+ ,at 8)))
                                                        `(mem-read ,(* 8 bytes) ,at))))))
          nil))

(defmacro define-state-differs ()
  `(defun state-differs (a b)
     "the offset of the first slot in which the states at A and B differ, or FFFFFFFFh; :NEXT is nobody's between two steps"
     (declare (type u32 a b))
     ,@(loop for (nil at bytes n kind) in (written "*SPU-UNIT-SLOTS*") for w = (min 8 bytes)
             unless (eq kind :next)
               collect `(dotimes (i ,(* (or n 1) (floor bytes w)))
                          (let ((off (+ ,at (* ,w i))))
                            (declare (type u32 off))
                            (when (/= (mem-read ,(* 8 w) (+ a off)) (mem-read ,(* 8 w) (+ b off))) (return-from state-differs off)))))
     #xFFFFFFFF))
(define-state-differs)

;;; the words of the devices' registers behind it (UNIT-WORDS), by the functions that the unit's instructions have for them
(defmacro register-at (n) `(mem-read 32 (+ +state+ (glue-n "REGISTERS") ,(* 4 n))))
(defmacro registers-put ()
  (destructuring-bind (&optional ((read . words)) &rest writes) (written "*SPU-UNIT-REGISTERS*")
    (declare (ignore writes))
    `(progn ,@(loop for (n) in words collect `(mem-write 32 (+ +state+ (glue-n "REGISTERS") ,(* 4 n)) (,read ,n))))))
(defmacro registers-take ()
  (destructuring-bind (&optional reads ((write . words))) (written "*SPU-UNIT-REGISTERS*")
    (declare (ignore reads))
    `(progn ,@(loop for (n) in words collect `(,write ,n (register-at ,n))))))
(defmacro registers-differ-p ()
  (destructuring-bind (&optional ((read . reads)) ((write . words))) (written "*SPU-UNIT-REGISTERS*")
    (declare (ignore reads write))
    `(or ,@(loop for (n mask) in words collect `(/= (logand (register-at ,n) ,mask) (,read ,n))) nil)))

;;; ---- the comparison ------------------------------------------------------------------------------------------

(defun spu-check-end ()
  "the comparison may be over"
  (when (and (= *spu-check* 1) (>= (run:machine-frames) *spu-until*))
    (setq *spu-check* 0)
    (tell 1 "field " (udec (run:machine-frames)) ", compared " (udec *spu-checked*) " instructions in " (udec *spu-runs*) " jobs, jobs that differ " (udec *spu-bad*)
          ": from here on the PPU does not run them again"))
  nil)

(defun spu-keep (from to n)
  "N bytes, a multiple of 8, from FROM to TO"
  (declare (type u32 from to n))
  (dotimes (i (ash n -3)) (mem-write 64 (+ to (* 8 i)) (mem-read 64 (+ from (* 8 i)))))
  nil)

(defun spu-differs (a b n)
  "where the N bytes at A and at B begin to differ, a multiple of 8, or FFFFFFFFh"
  (declare (type u32 a b n))
  (dotimes (i (ash n -3) #xFFFFFFFF)
    (when (/= (mem-read 64 (+ a (* 8 i))) (mem-read 64 (+ b (* 8 i)))) (return (* 8 i)))))

(defun spu-judge (pc k state memory others)
  "the job from PC on, K instructions, beside the machine's own steps: STATE and MEMORY as STATE-DIFFERS and SPU-DIFFERS have it, OTHERS 1 when a
   register of a device's differs. The first four that differ are said"
  (declare (type u32 pc k state memory others))
  (setq *spu-checked* (+ *spu-checked* k))
  (when (or (/= state #xFFFFFFFF) (/= memory #xFFFFFFFF) (/= others 0))
    (when (< *spu-bad* 4)
      (tell 0 "job " (udec *spu-runs*) " DIFFERS: from pc " (hex pc 3) " after " (udec k) " instructions, state at " (hex state 8)
            ", memory at " (hex memory 8) " (FFFFFFFF: the same)"))
    (setq *spu-bad* (+ *spu-bad* 1)))
  nil)

;;; ---- the programs --------------------------------------------------------------------------------------------

(defmacro code-index (pc) "the word of the unit's code at PC, by its number" `(ash (logand ,pc (glue-n "CODE-MASK")) -2))
(eval-when (:compile-toplevel :load-toplevel :execute)
  (defconstant +code-words+ (written "+SPU-UNIT-CODE-WORDS+") "the words of the unit's code"))

(defmacro define-spu-own ()
  `(progn
     (declaim (type (simple-array u64 (,+code-words+)) *spu-own*))
     (defparameter *spu-own* (make-array ,+code-words+ :element-type '(unsigned-byte 64) :initial-element 0)
       "for each word of the code, it and the next (a branch's slot) when nothing could be written for them: the caller's as long as they stand there")
     (define-run-variables *spu-own*)))
(define-spu-own)
(defmacro two-words (pc) `(logior (ash (the u64 (glue "WORD" ,pc)) 32) (glue "WORD" (+ ,pc 4))))

(defun program-at (k) (declare (type u32 k)) (wrap 32 (+ +programs+ (* +room+ (- k 1)))))

(defun too-long-p (pc max)
  "has the block at PC, where there is code, more than MAX instructions? Its other words are inside it; one of the caller's behind
   it counts too"
  (declare (type u32 pc max))
  (and (< max (glue-n "MOST"))
       (dotimes (k max t)
         (unless (glue "INSIDE-P" (program-at *spu-now*) (+ pc (* 4 k) 4)) (return nil)))))

(defun say-nearest ()
  "for a content that no program holds for: the one that differs in the fewest of its words, and where"
  (let ((best 0) (least (+ +code-words+ 1)) (made 0) (a #xFFFFFFFF) (z 0))
    (declare (type u32 best least made a z))
    (dotimes (k *spu-count*)
      (let ((p (program-at (+ k 1))) (n 0) (m 0) (lo #xFFFFFFFF) (hi 0))
        (declare (type u32 p n m lo hi))
        (dotimes (i +code-words+)
          (when (logbitp (logand i 31) (mem-read 32 (+ p (glue-n "MADE-OF") (* 4 (ash i -5)))))
            (setq m (+ m 1))
            (when (/= (mem-read 32 (+ p (glue-n "WORDS") (* 4 i))) (glue "WORD" (* 4 i)))
              (setq n (+ n 1) hi (* 4 i))
              (when (= lo #xFFFFFFFF) (setq lo (* 4 i))))))
        (when (< n least) (setq best (+ k 1) least n made m a lo z hi))))
    (when (/= best 0)
      (tell 1 "a new program " (udec (+ *spu-count* 1)) ": number " (udec best) " differs least, in " (udec least) " of its " (udec made) " words, from "
            (hex a 3) " to " (hex z 3))))
  nil)

(defun find-program ()
  "*SPU-NOW* is the program for the unit's code, a new one when none of its words' programs holds"
  (setq *spu-finds* (+ *spu-finds* 1))
  ;; of those that hold the one with the most instructions: one with few holds for nearly every content, and would grow by the
  ;; words of another than it was made for
  (let ((best 0) (most 0))
    (declare (type u32 best most))
    (dotimes (i *spu-count*)
      (let ((n (+ (head (program-at (+ i 1)) "INSNS") 1)))
        (declare (type u32 n))
        (when (and (> n most) (glue "HOLDS-P" (program-at (+ i 1)))) (setq best (+ i 1) most n))))
    (when (/= best 0)
      (setq *spu-now* best)
      ;; the writer's functions are for the one asked last
      (when (glue "HOLDS-P" (program-at best)) (return-from find-program nil))))
  (say-nearest)
  (when (= *spu-count* +most+) (setq *spu-count* 0 *spu-loaded* 0 *spu-dropped* (+ *spu-dropped* 1)))
  (setq *spu-count* (+ *spu-count* 1) *spu-now* *spu-count*)
  (when (= *spu-loaded* *spu-now*) (setq *spu-loaded* 0))
  (when (= (glue "PROGRAM" (program-at *spu-now*) +room+) 0)
    (tell 0 "no room for a program of the SPU's in " (udec +room+) " bytes"))
  nil)

(defun spu-find () "the unit's code has changed" (spu-timed *spu-us-find* (find-program)) nil)

(defun load-program (from to)
  "the program's image from local store FROM up to TO to the SPU -> 1 when it has it"
  (declare (type u32 from to))
  (let* ((a (logand from #x3FFF0)) (n (- (logand (+ to 15) #xFFFFFFF0) a)))
    (declare (type u32 a n))
    (spu-give copy (os.lv2::spu-addr (+ (program-at *spu-now*) (glue-n "HEAD") (- a (spu-n "SPU-PROGRAM"))) n) n a)))

(defun spu-stopped-p (pc)
  "is the instruction at PC the one before which the last job stopped as the caller's? It is asked once"
  (declare (type u32 pc))
  (let ((stop *spu-stop*))
    (declare (type u32 stop))
    (setq *spu-stop* #xFFFFFFFF)
    (= stop pc)))

(defun spu-has-p (pc max)
  "has the SPU a block for the unit at PC with no more than MAX instructions? What is still to be written or fetched is, first"
  (declare (type u32 pc max))
  (let ((ok 1))
    (declare (type u8 ok))
    ;; a block runs whole or not at all. Where a turn ended in one the caller's processor goes on to its end: a piece from there
    ;; would be the rest of the block once more, for each place where a turn ends
    (when (and (= *spu-jumped* 0) (glue "INSIDE-P" (program-at *spu-now*) pc))
      (setq *spu-inside* (+ *spu-inside* 1))
      (return-from spu-has-p nil))
    (setq *spu-jumped* 0)
    (when (= (glue "CODE" pc) 0)
      (when (= (aref *spu-own* (code-index pc)) (two-words pc)) (return-from spu-has-p nil))
      (let ((from 0) (to 0))
        (declare (type u32 from to))
        (spu-timed *spu-us-write* (multiple-value-setq (from to) (glue "PIECE" (program-at *spu-now*) pc)))
        ;; no room, or the instruction is the caller's
        (when (= to 0) (setf (aref *spu-own* (code-index pc)) (two-words pc)) (return-from spu-has-p nil))
        (setq *spu-pieces* (+ *spu-pieces* 1))
        (when (= *spu-loaded* *spu-now*)
          (spu-timed *spu-us-load* (when (or (= (load-program from to) 0) (= (load-program (spu-n "SPU-PROGRAM") (glue-n "ENTRY")) 0)) (setq ok 0))))))
    (when (too-long-p pc max) (return-from spu-has-p nil))
    (when (and (= ok 1) (/= *spu-loaded* *spu-now*))
      (spu-timed *spu-us-load* (setq ok (wrap 8 (load-program (spu-n "SPU-PROGRAM") (head (program-at *spu-now*) "USED")))))
      (setq *spu-loaded* *spu-now* *spu-loads* (+ *spu-loads* 1)))
    (and (= ok 1) (= *spu-ready* 1))))

;;; ---- the unit's runs ------------------------------------------------------------------------------------------

(defmacro home () `(,(unit-symbol (the-unit) "~A-UNIT-HOME")))
(define-its "~A-UNIT-HOME" ()
  "the registers that stay with the SPU, from the page of the last job, where anything but an SPU looks for them"
  (when (= *spu-away* 1)
    (setq *spu-away* 0)
    (spu-timed *spu-us-take* (on-cpu cpu (state-take cpu +state+ t))))
  nil)

(defmacro own-step (cpu) "one instruction by the machine itself" `(,(unit-get (the-unit) :step) ,cpu))

(defun run-job (max)
  "one run of at most MAX instructions of the program that the SPU has -> how many ran"
  (declare (type u32 max))
  (on-cpu cpu
    (let ((pc (control :pc cpu)) (k 0) (why 0))
      (declare (type u32 pc k why))
      (spu-timed *spu-us-put*
        ;; those that go with every job may have changed since the last one: the PPU ran the instruction at which it stopped. The others
        ;; have not, unless they were brought home for one that names them
        (state-put cpu +state+ nil)
        (when (= *spu-away* 0) (state-put cpu +state+ t))
        (registers-put))
      (when (= *spu-check* 1) (spu-keep +memory+ +start+ +memory-bytes+))
      (multiple-value-setq (k why) (spu-run max))
      (when (= why 0) (return-from run-job 0))
      (if (= *spu-check* 0)
          (spu-timed *spu-us-take*
            (state-take cpu +state+ nil)
            (setq *spu-away* 1)
            (registers-take))
          (let ((at #xFFFFFFFF) (m #xFFFFFFFF))
            (declare (type u32 at m))
            (spu-keep +memory+ +theirs+ +memory-bytes+)     ; the memory as the SPU left it, and as it was before the job
            (spu-keep +start+ +memory+ +memory-bytes+)
            (dotimes (i k) (own-step cpu))
            (state-put cpu +again+ nil)
            (state-put cpu +again+ t)
            (setq at (state-differs +state+ +again+) m (spu-differs +theirs+ +memory+ +memory-bytes+))
            (spu-judge pc k at m (if (registers-differ-p) 1 0))
            ;; the page has what the PPU has: what stays there does as without the comparison, so that it judges that too
            (setq *spu-away* (if (and (= at #xFFFFFFFF) (= m #xFFFFFFFF)) 1 0))))
      (spu-job-over (control :pc cpu) k why)
      ;; last, as a while of the PPU's begins with nothing of it set
      (spu-pays (- (wrap 31 k) +spu-job-costs+))
      k)))

(defun run-steps (max)
  "at most MAX instructions on the SPU -> how many ran, wherever the registers are"
  (declare (type u32 max))
  (on-cpu cpu
    (let* ((pc (control :pc cpu)) (stopped (spu-stopped-p pc)))
      (declare (type u32 pc))
      (spu-check-end)
      ;; a branch's slot is a step, and so is the instruction before which the last job stopped as the PPU's
      (when (or (/= (in-slot cpu) 0) stopped) (return-from run-steps 0))
      (when (code-new-p) (code-new-is 0) (spu-find))
      (if (spu-has-p pc max) (run-job max) 0))))

(define-its "~A-UNIT-STEPS" (max)
  "at most MAX instructions of the unit's on the SPU -> how many ran; 0: the next is the PPU's"
  (declare (type u32 max))
  (spu-while-over)
  (let* ((inside *spu-inside*) (n (run-steps max)) (own (if (= inside *spu-inside*) 1 0)))
    (declare (type u32 n own) (type u64 inside))
    (when (= n 0)
      (spu-pays -1)
      (cond ((glue "KEPT-P" (glue "WORD" (on-cpu cpu (control :pc cpu)))) (setq *spu-own-kept* (+ *spu-own-kept* own)) (home))
            (t (setq *spu-own-others* (+ *spu-own-others* own)))))
    ;; the SPU answers no longer, or the PPU's while begins: from here on nobody asks for them
    (when (/= (runner) 1) (home))
    n))

;;; ---- the end of the run --------------------------------------------------------------------------------------

(defun say-all ()
  "the thread ends, and what it did is said"
  (let ((pieces 0) (blocks 0) (insns 0) (loads 0) (stores 0) (full 0) (bytes 0))
    (declare (type u32 pieces blocks insns loads stores full bytes))
    (dotimes (i *spu-count*)
      (let* ((p (program-at (+ i 1))) (used (head p "USED")) (pc (head p "PIECES")) (in (head p "INSNS")) (out (head p "FULL")))
        (declare (type u32 p used pc in out))
        (tell 1 "program " (udec (+ i 1)) ": used to " (hex used 5) ", may use to " (hex (head p "ROOM") 5) ", pieces " (udec pc)
              ", instructions " (udec in) ", left out " (udec out))
        (setq bytes (+ bytes (- used (spu-n "SPU-PROGRAM"))) pieces (+ pieces pc) blocks (+ blocks (head p "BLOCKS"))
              insns (+ insns in) loads (+ loads (head p "LOADS")) stores (+ stores (head p "STORES")) full (+ full out))))
    (when (= *spu-ready* 1)
      (spu-give end)
      (setq *spu-ready* 0 os.lv2::*spu-group* 0))
    (tell 1 "an SPU ran " (udec *spu-ran*) " of " (udec (its :ran)) " instructions in " (udec *spu-runs*) " jobs; compared " (udec *spu-checked*)
          ", jobs that differ " (udec *spu-bad*))
    (tell 1 "jobs in which nothing ran " (udec *spu-no-run*) ", ended with too few left " (udec *spu-short*) ", with no code there " (udec *spu-no-code*)
          "; the PPU's instructions: on registers that stay there " (udec *spu-own-kept*) ", others " (udec *spu-own-others*)
          ", and in the middle of a block " (udec *spu-inside*))
    (tell 1 "where jobs did not pay the PPU ran it by itself " (udec *spu-whiles*) " times, " (udec *spu-while-ran*) " instructions")
    (tell 1 (udec *spu-count*) " programs, " (udec bytes) " bytes: pieces " (udec pieces) ", blocks " (udec blocks) ", instructions " (udec insns)
          ", state quadwords loaded " (udec loads) " and stored " (udec stores) ", blocks left out " (udec full) "; written in all " (udec *spu-pieces*)
          " pieces, all dropped " (udec *spu-dropped*) " times")
    (tell 1 "the PPU's time for it, us: find " (udec *spu-us-find*) " in " (udec *spu-finds*) ", write " (udec *spu-us-write*) ", load " (udec *spu-us-load*)
          " in " (udec *spu-loads*) ", put " (udec *spu-us-put*) ", wait " (udec *spu-us-wait*) ", take " (udec *spu-us-take*)))
  nil)

(define-its "~A-UNIT-CLOSE" ()
  "the end of the run"
  (when (/= *spu-seq* 0)                                    ; else there was no thread
    (spu-while-over)
    (say-all)
    (setf (runner) 0))
  nil)
