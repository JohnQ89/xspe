;;;; spulink.lisp - a guest's instructions run by an SPU that takes jobs: what of it is no machine's own.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; For a kit on LV2 whose recompiler writes a guest's code for an SPU too (the switch rec-spu). The guest is the one of that
;;;; glue (*SPU-GUEST*): its functions and constants are called by the names that they have from it (GLUE), and the log calls
;;;; it so. There is one in a kit.
;;;;
;;;; Here are: the job's word and its answer, and what is so when none comes; the programs, one for each content of the guest's
;;;; code, which one the SPU has, and what of it is still to be written; the account, which says when the caller's processor is
;;;; the better one; the comparison with the machine's own steps; what the log's end says. The machine has the rest: where the
;;;; pages are, the guest's state to its page and back, and one instruction by itself.
;;;;
;;;; Who sees what when: the caller writes the pages, then SYNC, then the job's word, which the SPU watches; the SPU writes the
;;;; pages, then its answer, which a fence keeps behind them; the caller reads the answer, then SYNC, then the pages.
;;;;
;;;; The account: a job pays in what it ran beyond its cost, an instruction of the caller's takes one. When it is empty the
;;;; caller's processor runs the guest by its own blocks for a while, as if there were no SPU, twice as long each time until jobs
;;;; pay again. It counts instructions and asks no clock, so a run is the same each time.
;;;;
;;;; A page is a machine's guest memory, which a save state has whole; a kit on LV2 has no save states. One that gets them ends
;;;; the thread before a load, as the job's line would come back with an old job.

(defpackage :spulink
  (:use :cl :core :lib)
  (:export #:glue #:glue-n #:spu-n #:tell #:spu-timed
           ;; the thread and its jobs
           #:spu-open #:spu-close #:spu-gone #:spu-run #:spu-job-over #:*spu-ready* #:*spu-seq*
           ;; the programs
           #:spu-stopped-p #:spu-find #:spu-has-p #:*spu-inside* #:*spu-jumped* #:*spu-stop*
           ;; the account
           #:spu-account #:spu-while-end #:*spu-whiles* #:*spu-while-ran*
           ;; the comparison
           #:spu-check-end #:spu-keep #:spu-again #:spu-differs #:spu-judge #:*spu-check* #:*spu-checked* #:*spu-bad*
           ;; what is counted
           #:*spu-runs* #:*spu-ran* #:*spu-no-run* #:*spu-own-kept* #:*spu-own-others* #:*spu-us-put* #:*spu-us-take*))
(in-package :spulink)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun guest-name () (symbol-name (symbol-value (intern "*SPU-GUEST*" :rec-spu))))
  (defun guest-text (text) "TEXT with the guest's name for each ~A or ~(~A~) in it" (apply #'format nil text (make-list 4 :initial-element (guest-name)))))

(defmacro glue (name &rest args) "the function or macro NAME of the guest's glue" `(,(intern (format nil "~A-SPU-~A" (guest-name) name) :rec-spu) ,@args))
(defmacro glue-n (name) "its constant NAME" (intern (format nil "+~A-SPU-~A+" (guest-name) name) :rec-spu))
(defmacro spu-n (name) "the constant NAME of every guest's on an SPU (genspu.lisp)" (intern (format nil "+~A+" name) :rec-spu))
(defmacro head (program name) "what PROGRAM's head has at NAME" `(mem-read 32 (+ ,program (glue-n ,name))))
(defmacro what () "the thread, for LV2's errors" (guest-text "the ~A's SPU"))
(defmacro tell (level &rest items)
  "SAY, the line the guest's; a text has its name for each ~A"
  `(say ,level ,(guest-text "~(~A~): ") ,@(mapcar (lambda (i) (if (stringp i) (guest-text i) i)) items)))

;; the line's page: the caller's 128 bytes, the job; the SPU's behind it, its answer (the glue's JOBS-MARK); then
(defconstant +spu-begun+ 256)          ; the SPU's: the last job that began to write its pages back
(defconstant +spu-args+ 512)           ; what LV2 reads of the thread (sputhread.lisp)

;; the account, in the guest's instructions
(defconstant +spu-account-most+ 4096)  ; what it holds: some hundred jobs in a row that do not pay
;; what it begins with after a while of the caller's: a program that pays has jobs that do not, at a DMA's start or a reciprocal,
;; and may begin with some
(defconstant +spu-account-again+ 512)
(defconstant +spu-while-least+ 1024)   ; that while, the first time
(defconstant +spu-while-most+ 32768)   ; and at most: a program that begins to work waits as long for the SPU, and to its turn's end

(declaim (type s32 *spu-account*) (type u32 *spu-while* *spu-line* *spu-programs* *spu-room* *spu-most*)
         (type u64 *spu-whiles* *spu-while-from* *spu-while-ran*)
         (type u8 *spu-check* *spu-ready* *spu-jumped*) (type u64 *spu-until*)
         (type u32 *spu-seq* *spu-loaded* *spu-now* *spu-count* *spu-bad* *spu-stop*)
         (type u64 *spu-inside* *spu-own-kept* *spu-own-others* *spu-runs* *spu-ran* *spu-loads* *spu-checked* *spu-finds* *spu-short* *spu-no-code*
               *spu-dropped* *spu-pieces* *spu-no-run* *spu-us-find* *spu-us-write* *spu-us-load* *spu-us-put* *spu-us-wait* *spu-us-take*))
(defparameter *spu-line* 0 "the line's page")
(defparameter *spu-programs* 0 "the programs, each *SPU-ROOM* bytes and *SPU-MOST* at most; number 0 is none")
(defparameter *spu-room* 0)
(defparameter *spu-most* 0)
(defparameter *spu-check* 0 "1 while the caller's processor runs each job again")
(defparameter *spu-until* 0 "the field up to which it does")
(defparameter *spu-ready* 0 "1: the thread takes jobs")
(defparameter *spu-seq* 0 "the last job's number")
(defparameter *spu-own-kept* 0 "instructions that are the caller's, or run there as too few are left, and that name a register which stays with the SPU")
(defparameter *spu-own-others* 0 "and the others")
(defparameter *spu-jumped* 0 "1: the last job ended where there is no code yet")
(defparameter *spu-inside* 0 "instructions that the caller's processor ran as a turn had ended in the middle of a block")
(defparameter *spu-account* +spu-account-most+ "instructions that the jobs have saved it")
(defparameter *spu-while* +spu-while-least+ "the instructions for which it runs the guest by itself, the next time")
(defparameter *spu-whiles* 0 "how often it did") (defparameter *spu-while-ran* 0 "and the instructions in them")
(defparameter *spu-while-from* 0 "the guest's instructions where the last one began, until it is counted")
(defparameter *spu-count* 0 "the programs")
(defparameter *spu-now* 0 "the program for what is in the guest's code")
(defparameter *spu-loaded* 0 "the program that the SPU has")
(defparameter *spu-bad* 0 "jobs that ended otherwise than the machine's own steps")
(defparameter *spu-stop* #xFFFFFFFF "the guest's pc before the caller's instruction at which the last job stopped, FFFFFFFFh: none")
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
(define-run-variables *spu-line* *spu-programs* *spu-room* *spu-most* *spu-account* *spu-while* *spu-whiles* *spu-while-from* *spu-while-ran*
  *spu-jumped* *spu-inside* *spu-own-kept* *spu-own-others* *spu-check* *spu-until* *spu-ready* *spu-seq* *spu-loaded* *spu-now* *spu-count* *spu-bad*
  *spu-stop* *spu-runs* *spu-ran* *spu-loads* *spu-checked* *spu-finds* *spu-short* *spu-no-code* *spu-dropped* *spu-pieces* *spu-no-run*
  *spu-us-find* *spu-us-write* *spu-us-load* *spu-us-put* *spu-us-wait* *spu-us-take*)

(defmacro spu-timed (sum &body body)
  "BODY, its microseconds added to SUM"
  `(let ((us-before (run:host-real-usec)))
     (declare (type u64 us-before))
     ,@body
     (setq ,sum (+ ,sum (- (run:host-real-usec) us-before)))))

;;; ---- a job ---------------------------------------------------------------------------------------------------

(declaim (notinline spu-gone))
(defun spu-gone (torn)
  "the machine's own when the SPU's thread has ended with a job: from here on nobody asks for it. TORN 1: nobody can say what the
   guest's memory is, and the run ends. Defined again by the machine"
  (declare (type u8 torn) (ignore torn))
  nil)

(defun spu-lost (word)
  "no answer to the job WORD in time. The caller's processor runs the guest from here on, but only once the SPU's thread is gone:
   one that LV2 had only held back would write its job's end over what was done by then -> 1: the job was done after all;
   0: it had written nothing, and the guest is where the last job left it. Where neither is sure the run ends (SPU-GONE)"
  (declare (type u32 word))
  (let ((gone (os.lv2::spu-thread-end (what) (+ *spu-line* +spu-args+))))
    (declare (type u8 gone))
    (setq *spu-ready* 0)
    (tell 0 "the SPU gave no answer to job " (udec *spu-seq*) ", " (hex word 8) ", in two seconds")
    (when (= gone 0) (tell 0 "and LV2 did not end its thread"))
    (cond ((and (= gone 1) (= (mem-read 32 (+ *spu-line* (glue-n "JOBS-MARK"))) word))
           (tell 0 "the job was done all the same: the PPU runs the ~A from its end on")
           (spu-gone 0)
           1)
          ((and (= gone 1) (/= (mem-read 32 (+ *spu-line* +spu-begun+)) word))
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
  (let ((end (+ (run:host-real-usec) 2000000)) (line *spu-line*))
    (declare (type u64 end) (type u32 line))
    (mem-write 32 (+ line 4) a) (mem-write 32 (+ line 8) b) (mem-write 32 (+ line 12) c)
    (os.lv2::host-lv2-sync)
    (mem-write 32 line word)
    (loop until (= (mem-read 32 (+ line (glue-n "JOBS-MARK"))) word)
          do (when (> (run:host-real-usec) end) (return-from spu-job (spu-lost word))))
    (os.lv2::host-lv2-sync)
    1))

(defun spu-next () "the next job's number, never 0" (setq *spu-seq* (+ (logand *spu-seq* #x1FFFFFFF) 1)))
(defmacro spu-give (kind &optional (a 0) (b 0) (c 0))
  "a job of KIND: COPY, B bytes from A to the SPU's local store at C; RUN; END -> 1, or 0 when there was no answer"
  `(spu-job (glue "JOBS-WORD" (spu-next) ,kind) ,a ,b ,c))

(defun spu-run (state max)
  "one run of at most MAX instructions of the program that the SPU has, from the guest's state in the page STATE and back to there
   -> how many ran, and why it stopped (genspu.lisp's +SPU-STOP-...+), 0: the SPU is lost"
  (declare (type u32 state max))
  (let ((line (+ state (- (spu-n "SPU-LINE") (spu-n "SPU-STATE")))) (k 0))
    (declare (type u32 line k))
    (mem-write 32 line max)
    (spu-timed *spu-us-wait* (setq k (spu-give run)))
    (when (= k 0) (return-from spu-run (values 0 0)))
    (setq k (mem-read 32 (+ line 8)))
    (setq *spu-runs* (+ *spu-runs* 1) *spu-ran* (+ *spu-ran* k))
    (when (= k 0) (setq *spu-no-run* (+ *spu-no-run* 1)))
    (values k (mem-read 32 (+ line 4)))))

(defun spu-job-over (pc k why)
  "a run of K instructions has left the guest at PC for the reason WHY"
  (declare (type u32 pc k why))
  ;; the next instruction is the caller's: by what it is, or as its block has more than may run. Where there is no code the guest
  ;; has jumped there
  (when (> k 0) (if (= why (spu-n "SPU-STOP-NO-CODE")) (setq *spu-jumped* 1) (setq *spu-stop* pc)))
  (cond ((= why (spu-n "SPU-STOP-LEFT")) (setq *spu-short* (+ *spu-short* 1)))
        ((= why (spu-n "SPU-STOP-NO-CODE")) (setq *spu-no-code* (+ *spu-no-code* 1))))
  nil)

(defun spu-open (check line state data jobs tables programs room most)
  "the thread that takes the guest's jobs, up to field CHECK with a comparison -> 1, or 0 when LV2 gives none, which is said. The
   pages: LINE and STATE, 4 KiB each, the guest's memory DATA, 2 KiB at JOBS, the shuffle tables' 72 KiB at TABLES, and at
   PROGRAMS the programs, MOST of ROOM bytes"
  (declare (type u32 check line state data jobs tables programs room most))
  (setq *spu-line* line *spu-programs* programs *spu-room* room *spu-most* most
        *spu-until* check *spu-check* (if (> check 0) 1 0) *spu-count* 0 *spu-now* 0 *spu-loaded* 0
        *spu-account* +spu-account-most+ *spu-while* +spu-while-least+ *spu-while-from* 0)
  (dotimes (i 128) (mem-write 32 (+ line (* 4 i)) 0))
  (when (/= (os.lv2::spu-thread-start (what) (+ line +spu-args+) jobs (glue "JOBS-CODE" jobs) (glue-n "JOBS-AT")
                                      (os.lv2::spu-addr data (+ (spu-n "SPU-WINDOW-MASK") 1)) (os.lv2::spu-addr state 4096)
                                      (os.lv2::spu-addr line (+ +spu-begun+ 128)))
            0)
    (tell 0 "LV2 gives it no SPU: the PPU runs it")
    (return-from spu-open 0))
  (setq *spu-ready* 1)
  ;; the shuffle tables of every program, once
  (let ((bytes (glue "TABLES" tables)))
    (declare (type u32 bytes))
    (spu-give copy (os.lv2::spu-addr tables bytes) (logand (+ bytes 15) #xFFFFFFF0) (glue-n "TABLES"))
    (when (= *spu-ready* 0) (return-from spu-open 0)))
  (tell 1 "an SPU runs it, by programs that this kit writes (--no-~(~A~)-spu: the PPU)")
  (when (= *spu-check* 1) (tell 1 "up to field " (udec *spu-until*) " the PPU runs each job again, and its result stands"))
  1)

;;; ---- the account ---------------------------------------------------------------------------------------------

(defun spu-account (n now)
  "N to the account, the guest having run NOW instructions -> 0; when it is empty the instructions that the caller's processor
   runs by itself from here on"
  (declare (type s32 n) (type u64 now))
  (let ((v (+ *spu-account* n)) (turn 0))
    (declare (type s32 v) (type u32 turn))
    (if (< v 0)
        (setq turn *spu-while* *spu-while-from* now *spu-whiles* (+ *spu-whiles* 1)
              *spu-while* (min +spu-while-most+ (* 2 turn)) *spu-account* +spu-account-again+
              *spu-stop* #xFFFFFFFF *spu-jumped* 0)
        (progn (setq *spu-account* (min v +spu-account-most+))
               (when (>= v (ash +spu-account-most+ -1)) (setq *spu-while* +spu-while-least+))))
    turn))

(defun spu-while-end (now)
  "what the caller's processor ran by itself is counted, unless a reset began the count NOW anew in it"
  (declare (type u64 now))
  (when (> *spu-while-from* 0)
    (when (> now *spu-while-from*) (setq *spu-while-ran* (+ *spu-while-ran* (- now *spu-while-from*))))
    (setq *spu-while-from* 0))
  nil)

;;; ---- the comparison ------------------------------------------------------------------------------------------

(defun spu-check-end (field)
  "at FIELD the comparison may be over"
  (declare (type u64 field))
  (when (and (= *spu-check* 1) (>= field *spu-until*))
    (setq *spu-check* 0)
    (tell 1 "field " (udec field) ", compared " (udec *spu-checked*) " instructions in " (udec *spu-runs*) " jobs, jobs that differ " (udec *spu-bad*)
          ": from here on the PPU does not run them again"))
  nil)

(defun spu-keep (from to n)
  "N bytes, a multiple of 8, from FROM to TO"
  (declare (type u32 from to n))
  (dotimes (i (ash n -3)) (mem-write 64 (+ to (* 8 i)) (mem-read 64 (+ from (* 8 i)))))
  nil)

(defun spu-again (data theirs start n)
  "the N bytes at DATA as the SPU left them to THEIRS, and there again what START kept of them"
  (declare (type u32 data theirs start n))
  (spu-keep data theirs n)
  (spu-keep start data n))

(defun spu-differs (a b n)
  "where the N bytes at A and at B begin to differ, a multiple of 8, or FFFFFFFFh"
  (declare (type u32 a b n))
  (dotimes (i (ash n -3) #xFFFFFFFF)
    (when (/= (mem-read 64 (+ a (* 8 i))) (mem-read 64 (+ b (* 8 i)))) (return (* 8 i)))))

(defun spu-judge (pc k state memory others)
  "the job from PC on, K instructions, beside the machine's own steps: STATE and MEMORY as SPU-DIFFERS has it, OTHERS 1 when a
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

(defmacro code-index (pc) "the word of the guest's code at PC, by its number" `(ash (logand ,pc ,(symbol-value (intern "*SPU-PC-MASK*" :rec-spu))) -2))
(eval-when (:compile-toplevel :load-toplevel :execute)
  (defconstant +code-words+ (ash (+ (symbol-value (intern "+SPU-WINDOW-MASK+" :rec-spu)) 1) -2) "the words of the guest's code"))

(defmacro define-spu-own ()
  `(progn
     (declaim (type (simple-array u64 (,+code-words+)) *spu-own*))
     (defparameter *spu-own* (make-array ,+code-words+ :element-type '(unsigned-byte 64) :initial-element 0)
       "for each word of the code, it and the next (a branch's slot) when nothing could be written for them: the caller's as long as they stand there")
     (define-run-variables *spu-own*)))
(define-spu-own)
(defmacro two-words (pc) `(logior (ash (the u64 (glue "WORD" ,pc)) 32) (glue "WORD" (+ ,pc 4))))

(defun program-at (k) (declare (type u32 k)) (wrap 32 (+ *spu-programs* (* *spu-room* (- k 1)))))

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
  "*SPU-NOW* is the program for the guest's code, a new one when none of its words' programs holds"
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
  (when (= *spu-count* *spu-most*) (setq *spu-count* 0 *spu-loaded* 0 *spu-dropped* (+ *spu-dropped* 1)))
  (setq *spu-count* (+ *spu-count* 1) *spu-now* *spu-count*)
  (when (= *spu-loaded* *spu-now*) (setq *spu-loaded* 0))
  (when (= (glue "PROGRAM" (program-at *spu-now*) *spu-room*) 0)
    (tell 0 "no room for a program of the SPU's in " (udec *spu-room*) " bytes"))
  nil)

(defun spu-find () "the guest's code has changed" (spu-timed *spu-us-find* (find-program)) nil)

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
  "has the SPU a block for the guest at PC with no more than MAX instructions? What is still to be written or fetched is, first"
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

;;; ---- the end of the run --------------------------------------------------------------------------------------

(defun spu-close (now)
  "the thread ends, and what it did of the guest's NOW instructions is said"
  (declare (type u64 now))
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
    (tell 1 "an SPU ran " (udec *spu-ran*) " of " (udec now) " instructions in " (udec *spu-runs*) " jobs; compared " (udec *spu-checked*)
          ", jobs that differ " (udec *spu-bad*))
    (tell 1 "jobs in which nothing ran " (udec *spu-no-run*) ", ended with too few left " (udec *spu-short*) ", with no code there " (udec *spu-no-code*)
          "; the PPU's instructions: with vectors " (udec *spu-own-kept*) ", others " (udec *spu-own-others*)
          ", and in the middle of a block " (udec *spu-inside*))
    (tell 1 "where jobs did not pay the PPU ran it by itself " (udec *spu-whiles*) " times, " (udec *spu-while-ran*) " instructions")
    (tell 1 (udec *spu-count*) " programs, " (udec bytes) " bytes: pieces " (udec pieces) ", blocks " (udec blocks) ", instructions " (udec insns)
          ", state quadwords loaded " (udec loads) " and stored " (udec stores) ", blocks left out " (udec full) "; written in all " (udec *spu-pieces*)
          " pieces, all dropped " (udec *spu-dropped*) " times")
    (tell 1 "the PPU's time for it, us: find " (udec *spu-us-find*) " in " (udec *spu-finds*) ", write " (udec *spu-us-write*) ", load " (udec *spu-us-load*)
          " in " (udec *spu-loads*) ", put " (udec *spu-us-put*) ", wait " (udec *spu-us-wait*) ", take " (udec *spu-us-take*)))
  nil)
