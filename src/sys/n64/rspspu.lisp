;;;; rspspu.lisp - the RSP's instructions run by one of the PS3's SPUs, for a kit on LV2: what of it is the N64's.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4373): the N64's link to an SPU. Wanted: DEFUNIT.
;;;;
;;;; RSP-RUN-CYCLES (sp.lisp) asks *RSP-RUNNER* who runs the RSP; here that is an SPU's thread, which takes jobs. Its programs
;;;; are the recompiler's (the switch rec-spu, src/rec/rspspu.lisp, "a program"): one for each content of IMEM, which
;;;; grows where the RSP goes. The program that takes the jobs is written from their description there (RSP-SPU-JOBS).
;;;; The thread, the jobs' order, the programs, the account and the comparison are src/rec/spulink.lisp's, which knows no N64.
;;;;
;;;; It is so by itself in such a kit; --no-rsp-spu leaves the RSP to the PPU. Where LV2 gives no SPU, its answer is said and
;;;; the PPU runs the RSP.
;;;;
;;;; A job: the RSP's registers go to a page of guest memory, the SPU fetches it and DMEM, runs at most as many
;;;; instructions as the RSP may, stops before one that is the PPU's (BREAK, a COP0 access that does something) and writes
;;;; both back. All of COP0, DMA and IMEM stays sp.lisp's. COP0's other registers are words behind the state.
;;;;
;;;; A job costs the PPU what 28 instructions of the RSP's cost it (+SPU-JOB-COSTS+), so where the RSP only waits, in a small loop
;;;; or in turns of a few instructions, the PPU is the better one. No job goes out when not one block of it fits into the turn,
;;;; and while jobs do not pay the PPU has the RSP for itself (SPU-ACCOUNT).
;;;;
;;;; --rsp-spu-check: the PPU runs each job's instructions again from the same start and compares registers and DMEM; its
;;;; own result stands. The first that differs is said, with where it began.

(in-package :sys.n64)

(eval-when (:compile-toplevel :load-toplevel :execute) (use-package :spulink :sys.n64))

(defconstant +spu-line+ #x04010000)    ; the job's line, the SPU's answer, what LV2 reads of the thread (spulink.lisp)
(defconstant +spu-state+ #x04011000)   ; the RSP's state as the programs have it, COP0's words, the job's line (genspu.lisp)
(defconstant +spu-ppu+ #x04012000)     ; --rsp-spu-check: the PPU's state after the same instructions
(defconstant +spu-start+ #x04013000)   ; DMEM before the job
(defconstant +spu-dmem+ #x04014000)    ; DMEM as the SPU left it
(defconstant +spu-jobs+ #x04016000)    ; the program that takes the jobs, up to 2 KiB
(defconstant +spu-tables+ #x04020000)  ; the shuffle tables, 72 KiB, on their way to the local store
(defconstant +spu-programs+ #x04040000) ; the programs, each +SPU-PROGRAM-ROOM+ bytes, number 0 is none
(defconstant +spu-program-room+ #x2B000)
(defconstant +spu-program-most+ 46)

;; measured on the console: a job without what it runs takes 4.2 microseconds of the PPU's, one of the RSP's instructions there
;; 0.15 on the average of a game's pictures
(defconstant +spu-job-costs+ 28)

(eval-when (:compile-toplevel :load-toplevel :execute)
  ;; the state's slots before and behind those that a program of the RSP's reads or writes, for their offsets
  (defparameter *spu-slots*
    '((gpr 8 32) (:skip 8 32) (:skip 8 4) (:skip 4) (pc 4) (npc 4) (nnpc 4) (bd 1) (jmp 1) (:skip 1) (:skip 8)
      (:skip 4 32) (:skip 4 32) (:skip 4) (:skip 4) (:skip 4 32) (:skip 4 32) (:skip 4 128) (:skip 1) (:skip 1) (:skip 8)
      (:skip 1) (:skip 1) (:skip 4 16) (:skip 4 192) (:skip 4 4) (rspvr 16 32) (rspacch 16) (rspaccm 16) (rspaccl 16)
      (rspvco 2) (rspvcc 2) (rspvce 1) (rspdivin 2) (rspdivout 2) (rspdph 1)))
  (defun spu-slots (emit &optional (which :all))
    "EMIT called with (accessor offset bytes elements) of each slot that counts; WHICH :SCALARS or :VECTORS, those alone"
    (let ((at 0) (out nil))
      (dolist (s *spu-slots* (nreverse out))
        (destructuring-bind (name bytes &optional n) s
          (setq at (* bytes (ceiling at bytes)))
          (unless (or (eq name :skip)
                      (not (eq which (cond ((eq which :all) :all) ((string= (subseq (format nil "~A   " name) 0 3) "RSP") :vectors) (t :scalars)))))
            (push (funcall emit (intern (format nil "MIPS-~A" name) :isa.mips) at bytes n) out))
          (incf at (* bytes (or n 1))))))))

(defmacro spu-state-put (cpu page &optional (which :all))
  "CPU's registers, or WHICH of them (SPU-SLOTS), to the state at PAGE"
  `(progn
     ,@(spu-slots (lambda (f at bytes n)
                    (flet ((put (value off)
                             (if (= bytes 16)
                                 `(let ((v ,value))
                                    (declare (type (unsigned-byte 128) v))
                                    (mem-write 64 ,off (ldb (byte 64 64) v)) (mem-write 64 (+ ,off 8) (ldb (byte 64 0) v)))
                                 `(mem-write ,(* 8 bytes) ,off ,value))))
                      (if n
                          `(dotimes (i ,n) ,(put `(aref (,f ,cpu) i) `(+ ,page ,at (* ,bytes i))))
                          (put `(,f ,cpu) `(+ ,page ,at))))) which)
     nil))

(defmacro spu-state-take (cpu page &optional (which :all))
  "the state at PAGE, or WHICH of it, to CPU's registers"
  `(progn
     ,@(spu-slots (lambda (f at bytes n)
                    (flet ((get-it (off)
                             (if (= bytes 16)
                                 `(logior (ash (the (unsigned-byte 128) (mem-read 64 ,off)) 64) (mem-read 64 (+ ,off 8)))
                                 `(mem-read ,(* 8 bytes) ,off))))
                      (if n
                          `(dotimes (i ,n) (setf (aref (,f ,cpu) i) ,(get-it `(+ ,page ,at (* ,bytes i)))))
                          `(setf (,f ,cpu) ,(get-it `(+ ,page ,at)))))) which)
     nil))

(defmacro spu-state-differs-body ()
  `(progn
     ,@(spu-slots (lambda (f at bytes n)
                    (let ((w (min 64 (* 8 bytes))) (k (* (or n 1) (if (= bytes 16) 2 1))))
                      (if (string= (symbol-name f) "MIPS-NNPC")
                          nil
                          `(dotimes (i ,k)
                             (let ((off (+ ,at (* ,(floor w 8) i))))
                               (declare (type u32 off))
                               (when (/= (mem-read ,w (+ a off)) (mem-read ,w (+ b off))) (return-from spu-state-differs off))))))))
     #xFFFFFFFF))

(defun spu-state-differs (a b)
  "the offset of the first slot in which the states at A and B differ, or FFFFFFFFh; nnpc is nobody's between two steps"
  (declare (type u32 a b))
  (spu-state-differs-body))

(declaim (type u8 *spu-away*))
(defparameter *spu-away* 0 "1: the RSP's vector registers are on the state's page alone, as the last job left them")
(define-run-variables *spu-away*)

(defun spu-gone (torn)
  "the SPU's thread has ended with a job (SPU-LOST): the PPU runs the RSP; TORN 1: the RSP's memory may be anything"
  (declare (type u8 torn))
  (setq *rsp-runner* 0)
  (when (= torn 1) (setq *n64-stop* 4))
  nil)

(defun rsp-spu-open (check)
  "the thread that takes the RSP's jobs, up to field CHECK with the PPU beside it -> 0; where LV2 gives none, that is said and
   the PPU runs the RSP, or with a CHECK, which then compares nothing, -1"
  (declare (type u32 check))
  (setq *spu-away* 0)
  (cond ((= (spu-open check +spu-line+ +spu-state+ +dmem+ +spu-jobs+ +spu-tables+ +spu-programs+ +spu-program-room+ +spu-program-most+) 1)
         (setq *rsp-runner* 1 *rsp-imem-new* 1)
         0)
        ((= check 0) 0)
        (t -1)))

(defun rsp-spu-pays (n)
  "N to the account; when it is empty the PPU runs the RSP for a while (*RSP-RUNNER* 2)"
  (declare (type s32 n))
  (when (= *rsp-runner* 1)                                  ; else the SPU was lost with this job, or the while has begun
    (let ((turn (spu-account n *rsp-insns*)))
      (declare (type u32 turn))
      (when (> turn 0) (setq *rsp-runner* 2 *rsp-host-until* (+ *rsp-insns* turn)))))
  nil)

(defun spu-while-over () "a while of the PPU's has ended, if there was one" (spu-while-end *rsp-insns*))

(defun rsp-spu-run (cpu max)
  "one run of at most MAX instructions of the program that the SPU has -> how many ran"
  (declare (type mips cpu) (type u32 max))
  (let ((pc (mips-pc cpu)) (k 0) (why 0))
    (declare (type u32 pc k why))
    (spu-timed *spu-us-put*
      ;; the scalars may have changed since the last job: the PPU ran the instruction at which it stopped. The vectors have not,
      ;; unless they were brought home for one that names them
      (spu-state-put cpu +spu-state+ :scalars)
      (when (= *spu-away* 0) (spu-state-put cpu +spu-state+ :vectors))
      ;; COP0's registers that a program reads as words: all but the semaphore, whose read takes it
      (dotimes (r 8) (when (/= r 7) (mem-write 32 (+ +spu-state+ #xF00 (* 4 r)) (sp-read (* 4 r)))))
      (dotimes (r 8) (mem-write 32 (+ +spu-state+ #xF20 (* 4 r)) (dpc-read (* 4 r)))))
    (when (= *spu-check* 1) (spu-keep +dmem+ +spu-start+ 4096))
    (multiple-value-setq (k why) (spu-run +spu-state+ max))
    (when (= why 0) (return-from rsp-spu-run 0))
    (if (= *spu-check* 0)
        (spu-timed *spu-us-take*
          (spu-state-take cpu +spu-state+ :scalars)
          (setq *spu-away* 1)
          (sp-write 0 (mem-read 32 (+ +spu-state+ #xF00)))
          (sp-write 4 (mem-read 32 (+ +spu-state+ #xF04))))
        (let ((at #xFFFFFFFF) (dm #xFFFFFFFF))
          (declare (type u32 at dm))
          (spu-again +dmem+ +spu-dmem+ +spu-start+ 4096)
          (dotimes (i k) (rsp-step cpu))
          (spu-state-put cpu +spu-ppu+)
          (setq at (spu-state-differs +spu-state+ +spu-ppu+) dm (spu-differs +spu-dmem+ +dmem+ 4096))
          (spu-judge pc k at dm (if (or (/= (logand (mem-read 32 (+ +spu-state+ #xF00)) #x1FF8) (sp-read 0))
                                        (/= (logand (mem-read 32 (+ +spu-state+ #xF04)) #xFFFFF8) (sp-read 4)))
                                    1 0))
          ;; the page has what the PPU has: the vectors stay there as without the comparison, so that it judges that too
          (setq *spu-away* (if (and (= at #xFFFFFFFF) (= dm #xFFFFFFFF)) 1 0))))
    (spu-job-over (mips-pc cpu) k why)
    ;; last, as a while of the PPU's begins with nothing of it set
    (rsp-spu-pays (- (wrap 31 k) +spu-job-costs+))
    k))

(defun rsp-spu-home (cpu)
  "the RSP's vector registers from the page of the last job to CPU, where anything but an SPU looks for them"
  (declare (type mips cpu))
  (when (= *spu-away* 1)
    (setq *spu-away* 0)
    (spu-timed *spu-us-take* (spu-state-take cpu +spu-state+ :vectors)))
  nil)

(defun rsp-spu-steps (cpu max)
  "at most MAX instructions of the RSP's on the SPU -> how many ran; 0: the next is the PPU's"
  (declare (type mips cpu) (type u32 max))
  (spu-while-over)
  (let* ((inside *spu-inside*) (n (spu-steps cpu max)) (own (if (= inside *spu-inside*) 1 0)))
    (declare (type u32 n own) (type u64 inside))
    ;; COP2, LWC2 and SWC2 alone name a vector
    (when (= n 0)
      (rsp-spu-pays -1)
      (case (ash (mem-read 32 (+ +imem+ (logand (mips-pc cpu) #xFFC))) -26)
        ((18 50 58) (setq *spu-own-kept* (+ *spu-own-kept* own)) (rsp-spu-home cpu))
        (t (setq *spu-own-others* (+ *spu-own-others* own)))))
    ;; the SPU answers no longer, or the PPU's while begins: from here on nobody asks for them
    (when (/= *rsp-runner* 1) (rsp-spu-home cpu))
    n))

(defun spu-steps (cpu max)
  "RSP-SPU-STEPS, wherever the vectors are"
  (declare (type mips cpu) (type u32 max))
  (let* ((pc (mips-pc cpu)) (stopped (spu-stopped-p pc)))
    (declare (type u32 pc))
    (spu-check-end *frames*)
    ;; a branch's slot is a step, and so is the instruction before which the last job stopped as the PPU's
    (when (or (/= (mips-bd cpu) 0) stopped) (return-from spu-steps 0))
    (when (= *rsp-imem-new* 1) (setq *rsp-imem-new* 0) (spu-find))
    (if (spu-has-p pc max) (rsp-spu-run cpu max) 0)))

(defun rsp-spu-close ()
  "the end of the run: the thread ends, and what it did is said"
  (when (= *spu-seq* 0) (return-from rsp-spu-close nil))   ; there was none
  (spu-while-over)
  (spu-close *rsp-insns*)
  (setq *rsp-runner* 0)
  nil)
