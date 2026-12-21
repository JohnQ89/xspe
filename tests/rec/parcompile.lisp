;;;; parcompile.lisp - concurrent multi-threaded JIT compilation, linking, and reset stress test.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Lowered to C with threads.c (8 host threads: 4 PPU + 4 SPU concurrently):
;;;;   Phase 1: 4 PPU threads compile 4 disjoint 64-block programs (256 distinct PPU blocks)
;;;;            while 4 SPU threads compile 4 distinct SPU programs concurrently — exercising
;;;;            lock-free parallel Pass 1 + Pass 2 + vector placement + emit across both
;;;;            address-table and content-addressed (lcode) guests at once.
;;;;   Phase 2: All 4 PPU threads race on the same cold 128-block program plus a 4-call-site
;;;;            indirect-return loop (exercising deduplication under rec-lock, concurrent
;;;;            rec-probe-stub-ensure, and lock-free host-code-link CAS), while all 4 SPU
;;;;            threads race on a shared self-modifying-page SPU job concurrently.
;;;;   Phase 3: Cache reset (rec-reset), guest code rewrite at the same addresses (PPU + SPU),
;;;;            and full 8-thread concurrent recompilation, linking, and execution verifying
;;;;            every PPU and SPU state against the interpreter and exact block counts.

(in-package :rec)

(defun lv2-syscall (cpu)
  (declare (type ppu cpu))
  (setf (aref (ppu-gpr cpu) 3) (wrap 64 (+ (aref (ppu-gpr cpu) 3) 1000))))
(defun hle-trap (cpu index)
  (declare (type ppu cpu) (ignore index))
  (setf (ppu-npc cpu) (ppu-lr cpu)))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun pc-label (prefix k) (intern (format nil "~A~D" prefix k) :rec))

  (defun pc-ppu-chain (nblocks salt)
    "r5 turns of NBLOCKS blocks with unique SALT constants; ends at label DONE"
    (append '((mtctr 5) (li 3 0) (li 6 0) (li 8 0))
            (loop for k below nblocks
                  append `(,(pc-label "B" k)
                           (addi 3 3 ,(+ 1 (mod (+ k salt) 127)))
                           (addi 6 6 ,(+ 3 (mod (+ (* k 3) salt) 127)))
                           (xor 7 3 6)
                           (add 8 8 7)
                           ,(if (< k (- nblocks 1))
                                `(b ,(pc-label "B" (+ k 1)))
                                `(bdnz ,(pc-label "B" 0)))))
            '(done (nop))))

  (defun pc-find-label (asm org target)
    (let ((pc org))
      (dolist (x asm (error "label ~S not found" target))
        (cond ((eq x target) (return pc))
              ((and x (symbolp x)))
              (t (incf pc 4))))))

  (defun pc-sublis-spu (x)
    (cond ((and x (symbolp x) (not (keywordp x))) (intern (symbol-name x) :isa.spu))
          ((consp x) (cons (pc-sublis-spu (car x)) (pc-sublis-spu (cdr x))))
          (t x))))

(defconstant +pc-ppu-disj-base+ #x10000)
(defconstant +pc-ppu-disj-stride+ #x2000)
(defconstant +pc-ppu-disj-nblocks+ 64)
(defconstant +pc-ppu-shared-org+ #x20000)
(defconstant +pc-ppu-shared-nblocks+ 128)
(defconstant +pc-ppu-probe-org+ #x30000)
(defconstant +pc-spu-org+ #x4C00)

(defmacro def-ppu-words (name org asm-form)
  (let ((w (ppu-assemble (eval asm-form) (eval org))))
    `(progn
       (declaim (type (simple-array u32 (,(length w))) ,name))
       (defparameter ,name (make-array ,(length w) :element-type '(unsigned-byte 32)
                                                   :initial-contents ',w)))))

(defmacro def-ppu-done (name org asm-form)
  `(defconstant ,name ,(pc-find-label (eval asm-form) (eval org) 'done)))

(def-ppu-words *pc-ppu-d0* (+ +pc-ppu-disj-base+ (* 0 +pc-ppu-disj-stride+)) (pc-ppu-chain +pc-ppu-disj-nblocks+ 1))
(def-ppu-words *pc-ppu-d1* (+ +pc-ppu-disj-base+ (* 1 +pc-ppu-disj-stride+)) (pc-ppu-chain +pc-ppu-disj-nblocks+ 17))
(def-ppu-words *pc-ppu-d2* (+ +pc-ppu-disj-base+ (* 2 +pc-ppu-disj-stride+)) (pc-ppu-chain +pc-ppu-disj-nblocks+ 33))
(def-ppu-words *pc-ppu-d3* (+ +pc-ppu-disj-base+ (* 3 +pc-ppu-disj-stride+)) (pc-ppu-chain +pc-ppu-disj-nblocks+ 49))
(def-ppu-words *pc-ppu-d0-v2* (+ +pc-ppu-disj-base+ (* 0 +pc-ppu-disj-stride+)) (pc-ppu-chain +pc-ppu-disj-nblocks+ 71))
(def-ppu-words *pc-ppu-d1-v2* (+ +pc-ppu-disj-base+ (* 1 +pc-ppu-disj-stride+)) (pc-ppu-chain +pc-ppu-disj-nblocks+ 83))
(def-ppu-words *pc-ppu-d2-v2* (+ +pc-ppu-disj-base+ (* 2 +pc-ppu-disj-stride+)) (pc-ppu-chain +pc-ppu-disj-nblocks+ 97))
(def-ppu-words *pc-ppu-d3-v2* (+ +pc-ppu-disj-base+ (* 3 +pc-ppu-disj-stride+)) (pc-ppu-chain +pc-ppu-disj-nblocks+ 113))
(def-ppu-done +pc-ppu-d-off+ 0 (pc-ppu-chain +pc-ppu-disj-nblocks+ 1))

(def-ppu-words *pc-ppu-shared* +pc-ppu-shared-org+ (pc-ppu-chain +pc-ppu-shared-nblocks+ 5))
(def-ppu-done +pc-ppu-shared-done+ +pc-ppu-shared-org+ (pc-ppu-chain +pc-ppu-shared-nblocks+ 5))

;; 4 call sites of a shared subroutine: overflows the 2-way inline link cache and exercises the table probe
(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *pc-probe-asm*
    '((mtctr 5) (li 3 0) (li 6 0) (li 8 0)
      ploop (bl pf) (addi 6 6 1) (bl pf) (addi 6 6 2) (bl pf) (addi 6 6 3) (bl pf) (addi 6 6 4) (bdnz ploop)
      done (nop)
      pf (addi 3 3 1) (xor 7 3 6) (add 8 8 7) (blr))))

(def-ppu-words *pc-ppu-probe* +pc-ppu-probe-org+ *pc-probe-asm*)
(def-ppu-done +pc-ppu-probe-done+ +pc-ppu-probe-org+ *pc-probe-asm*)

(defmacro def-spu-words (name origin &rest program)
  (let ((w (isa.spu:spu-assemble (pc-sublis-spu program) :origin (eval origin))))
    `(progn
       (declaim (type (simple-array u32 (,(length w))) ,name))
       (defparameter ,name (make-array ,(length w) :element-type '(unsigned-byte 32)
                                                   :initial-contents ',w)))))

;; 4 distinct SPU jobs (different immediates + vector ops) for Phase 1
(def-spu-words *pc-spu-d0* +pc-spu-org+
  (il 3 0) (il 4 1) (il 6 3)
  top (ai 3 3 1) (a 4 4 3) (xor 6 6 4) (ai 5 5 -1) (brnz 5 top)
  (stop #x20))
(def-spu-words *pc-spu-d1* +pc-spu-org+
  (il 3 0) (il 4 2) (il 6 5)
  top (ai 3 3 2) (a 4 4 3) (xor 6 6 4) (ai 5 5 -1) (brnz 5 top)
  (stop #x20))
(def-spu-words *pc-spu-d2* +pc-spu-org+
  (il 3 0) (il 4 3) (il 6 7)
  top (ai 3 3 3) (a 4 4 3) (xor 6 6 4) (ai 5 5 -1) (brnz 5 top)
  (stop #x20))
(def-spu-words *pc-spu-d3* +pc-spu-org+
  (il 3 0) (il 4 4) (il 6 9)
  top (ai 3 3 4) (a 4 4 3) (xor 6 6 4) (ai 5 5 -1) (brnz 5 top)
  (stop #x20))

;; Shared SPU job with self-modifying store into its code subpage (+0x30) for Phase 2
(def-spu-words *pc-spu-shared* +pc-spu-org+
  (il 3 0) (il 4 0) (ila 9 #x4C30)
  top (ai 3 3 1) (a 4 4 3) (stqd 4 0 9) (ai 5 5 -1) (brnz 5 top)
  (stop #x20))

;; Rewritten SPU job for Phase 3 (post-reset)
(def-spu-words *pc-spu-v2* +pc-spu-org+
  (il 3 0) (il 4 11) (il 6 13)
  top (ai 3 3 5) (a 4 4 3) (xor 6 6 4) (ai 5 5 -1) (brnz 5 top)
  (stop #x20))

(defvar *pc-ppu0* (make-ppu))
(defvar *pc-ppu1* (make-ppu))
(defvar *pc-ppu2* (make-ppu))
(defvar *pc-ppu3* (make-ppu))
(defvar *pc-ppu-ref* (make-ppu))

(declaim (type (simple-array isa.spu:spu (4)) *pc-spus*)
         (type isa.spu:spu *pc-spu-ref* *pc-spu-zero*)
         (type (simple-array u64 (4)) *pc-spu-ran*)
         (type u32 *pc-phase*))
(defparameter *pc-spus* (let ((v (make-array 4))) (dotimes (i 4 v) (setf (aref v i) (isa.spu:make-spu)))))
(defparameter *pc-spu-ref* (isa.spu:make-spu))
(defparameter *pc-spu-zero* (isa.spu:make-spu))
(defparameter *pc-spu-ran* (make-array 4 :element-type '(unsigned-byte 64) :initial-element 0))
(defparameter *pc-phase* 1)

(defun pc-ppu-cpu (i)
  (declare (type u32 i))
  (case i (0 *pc-ppu0*) (1 *pc-ppu1*) (2 *pc-ppu2*) (t *pc-ppu3*)))

(defun pc-ppu-init (cpu org turns)
  (declare (type ppu cpu) (type u64 org) (type u32 turns))
  (dotimes (r 32) (setf (aref (ppu-gpr cpu) r) 0))
  (setf (aref (ppu-gpr cpu) 5) turns
        (ppu-pc cpu) org (ppu-npc cpu) (+ org 4) (ppu-exc cpu) 0))

(defmacro pc-load-ppu (org words)
  `(dotimes (i (length ,words))
     (mem-write 32 (+ ,org (* 4 i)) (aref ,words i))))

(defmacro pc-load-spu-words (cpu words turns)
  `(progn
     (spu-mirror-copy ,cpu *pc-spu-zero*)
     (dotimes (k (length ,words))
       (isa.spu:spu-ls-store ,cpu (+ +pc-spu-org+ (* 4 k)) 4 (aref ,words k)))
     (setf (aref (isa.spu:spu-gpr ,cpu) 5) (* ,turns #x00000001000000010000000100000001))
     (isa.spu:spu-start ,cpu +pc-spu-org+)))

(defun pc-load-spu-disj (cpu k turns)
  (declare (type isa.spu:spu cpu) (type u32 k turns))
  (case k
    (0 (pc-load-spu-words cpu *pc-spu-d0* turns))
    (1 (pc-load-spu-words cpu *pc-spu-d1* turns))
    (2 (pc-load-spu-words cpu *pc-spu-d2* turns))
    (t (pc-load-spu-words cpu *pc-spu-d3* turns))))

(defun pc-ppu-turns (i)
  (declare (type u32 i))
  (* 40 (+ i 1)))

(defun pc-spu-turns (i)
  (declare (type u32 i))
  (* 200 (+ i 1)))

(define-entry rec-thread-body "rec_thread_body" (tid)
  (declare (type u32 tid))
  (cond
    ((< tid 4)
     (let ((cpu (pc-ppu-cpu tid)))
       (cond
         ((= *pc-phase* 1)
          (let ((org (+ +pc-ppu-disj-base+ (* tid +pc-ppu-disj-stride+))))
            (declare (type u64 org))
            (rec-run cpu (+ org +pc-ppu-d-off+) #xFFFFFFFF)))
         ((= *pc-phase* 2)
          (rec-run cpu #xFFFFFFFFFFFFFFFF #xFFFFFFFF)
          (pc-ppu-init cpu +pc-ppu-probe-org+ (pc-ppu-turns tid))
          (rec-run cpu #xFFFFFFFFFFFFFFFF #xFFFFFFFF))
         (t
          (rec-run cpu #xFFFFFFFFFFFFFFFF #xFFFFFFFF)))))
    (t
     (let ((inst (- tid 4)))
       (declare (type u32 inst))
       (setf (aref *pc-spu-ran* inst) (spu-rec-run (aref *pc-spus* inst) inst 100000000)))))
  nil)

(defhost host-test-threads ((n u32)) nil
  (dotimes (i n) (rec-thread-body i))
  nil)

(defun pc-check-ppu (phase i org stop)
  (declare (type u32 phase i) (type u64 org stop))
  (let ((cpu (pc-ppu-cpu i)))
    (pc-ppu-init *pc-ppu-ref* org (pc-ppu-turns i))
    (ppu-run *pc-ppu-ref* stop #xFFFFFFFF)
    (let ((ok (and (= (aref (ppu-gpr cpu) 3) (aref (ppu-gpr *pc-ppu-ref*) 3))
                   (= (aref (ppu-gpr cpu) 6) (aref (ppu-gpr *pc-ppu-ref*) 6))
                   (= (aref (ppu-gpr cpu) 8) (aref (ppu-gpr *pc-ppu-ref*) 8))
                   (= (ppu-pc cpu) (ppu-pc *pc-ppu-ref*))
                   (= (ppu-exc cpu) (ppu-exc *pc-ppu-ref*)))))
      (unless ok
        (host-write-string "FAIL phase ") (host-write-udec phase)
        (host-write-string " ppu ") (host-write-udec i)
        (host-write-string ": got r8 ") (host-write-hex (aref (ppu-gpr cpu) 8) 16)
        (host-write-string " want ") (host-write-hex (aref (ppu-gpr *pc-ppu-ref*) 8) 16)
        (host-newline))
      ok)))

(defun pc-check-spu (phase inst mode)
  (declare (type u32 phase inst mode))
  (cond
    ((= mode 1) (pc-load-spu-disj *pc-spu-ref* inst (pc-spu-turns inst)))
    ((= mode 2) (pc-load-spu-words *pc-spu-ref* *pc-spu-shared* (pc-spu-turns inst)))
    (t (pc-load-spu-words *pc-spu-ref* *pc-spu-v2* (pc-spu-turns inst))))
  (let* ((ran (isa.spu:spu-run *pc-spu-ref* 100000000))
         (ok (and (= ran (aref *pc-spu-ran* inst))
                  (spu-mirror-same (aref *pc-spus* inst) *pc-spu-ref*))))
    (unless ok
      (host-write-string "FAIL phase ") (host-write-udec phase)
      (host-write-string " spu ") (host-write-udec inst) (host-newline))
    ok))

(define-entry main "main" ()
  ;; Phase 1: 4 disjoint PPU programs + 4 distinct SPU jobs compiled and run concurrently
  (pc-load-ppu (+ +pc-ppu-disj-base+ (* 0 +pc-ppu-disj-stride+)) *pc-ppu-d0*)
  (pc-load-ppu (+ +pc-ppu-disj-base+ (* 1 +pc-ppu-disj-stride+)) *pc-ppu-d1*)
  (pc-load-ppu (+ +pc-ppu-disj-base+ (* 2 +pc-ppu-disj-stride+)) *pc-ppu-d2*)
  (pc-load-ppu (+ +pc-ppu-disj-base+ (* 3 +pc-ppu-disj-stride+)) *pc-ppu-d3*)
  (dotimes (i 4)
    (pc-ppu-init (pc-ppu-cpu i) (+ +pc-ppu-disj-base+ (* i +pc-ppu-disj-stride+)) (pc-ppu-turns i))
    (pc-load-spu-disj (aref *pc-spus* i) i (pc-spu-turns i))
    (lcode-wrote i 0 #x40000))
  (setq *pc-phase* 1)
  (host-test-threads 8)
  (let ((ok 1))
    (declare (type u8 ok))
    (dotimes (i 4)
      (let ((org (+ +pc-ppu-disj-base+ (* i +pc-ppu-disj-stride+))))
        (declare (type u64 org))
        (unless (pc-check-ppu 1 i org (+ org +pc-ppu-d-off+)) (setq ok 0)))
      (unless (pc-check-spu 1 i 1) (setq ok 0)))
    (host-write-string "phase1: ") (host-write-string (if (= ok 1) "ok" "FAIL"))
    (host-write-string ", ppu blocks ") (host-write-udec *rec-blocks*)
    (host-write-string ", spu blocks ") (host-write-udec *lcode-blocks*)
    (host-newline))

  ;; Phase 2: 4 PPU threads racing on identical 128-block + 4-call-site probe program,
  ;;          and 4 SPU threads racing on identical self-modifying-page job
  (let ((b0 *rec-blocks*) (lb0 *lcode-blocks*) (linked0 (rec-linked)) (probed0 (rec-probed)))
    (declare (type u64 b0 lb0 linked0 probed0))
    (pc-load-ppu +pc-ppu-shared-org+ *pc-ppu-shared*)
    (mem-write 32 +pc-ppu-shared-done+ 0)
    (pc-load-ppu +pc-ppu-probe-org+ *pc-ppu-probe*)
    (mem-write 32 +pc-ppu-probe-done+ 0)
    (dotimes (i 4)
      (pc-ppu-init (pc-ppu-cpu i) +pc-ppu-shared-org+ (pc-ppu-turns i))
      (pc-load-spu-words (aref *pc-spus* i) *pc-spu-shared* (pc-spu-turns i))
      (lcode-wrote i 0 #x40000))
    (setq *pc-phase* 2)
    (host-test-threads 8)
    (let ((ok 1))
      (declare (type u8 ok))
      (dotimes (i 4)
        (unless (pc-check-ppu 2 i +pc-ppu-probe-org+ #xFFFFFFFFFFFFFFFF) (setq ok 0))
        (unless (pc-check-spu 2 i 2) (setq ok 0)))
      (host-write-string "phase2: ") (host-write-string (if (= ok 1) "ok" "FAIL"))
      (host-write-string ", new ppu blocks ") (host-write-udec (- *rec-blocks* b0))
      (host-write-string ", new spu blocks ") (host-write-udec (- *lcode-blocks* lb0))
      (host-write-string ", linked ") (host-write-string (if (> (rec-linked) linked0) "yes" "no"))
      (host-write-string ", probed ") (host-write-string (if (> (rec-probed) probed0) "yes" "no"))
      (host-newline)))

  ;; Phase 3: rec-reset + code rewrite at identical addresses + 8-thread concurrent recompile/run
  (rec-reset)
  (let ((b0 *rec-blocks*) (lb0 *lcode-blocks*))
    (declare (type u64 b0 lb0))
    (pc-load-ppu (+ +pc-ppu-disj-base+ (* 0 +pc-ppu-disj-stride+)) *pc-ppu-d0-v2*)
    (pc-load-ppu (+ +pc-ppu-disj-base+ (* 1 +pc-ppu-disj-stride+)) *pc-ppu-d1-v2*)
    (pc-load-ppu (+ +pc-ppu-disj-base+ (* 2 +pc-ppu-disj-stride+)) *pc-ppu-d2-v2*)
    (pc-load-ppu (+ +pc-ppu-disj-base+ (* 3 +pc-ppu-disj-stride+)) *pc-ppu-d3-v2*)
    (dotimes (i 4)
      (let ((org (+ +pc-ppu-disj-base+ (* i +pc-ppu-disj-stride+))))
        (declare (type u64 org))
        (mem-write 32 (+ org +pc-ppu-d-off+) 0)
        (pc-ppu-init (pc-ppu-cpu i) org (pc-ppu-turns i)))
      (pc-load-spu-words (aref *pc-spus* i) *pc-spu-v2* (pc-spu-turns i))
      (lcode-wrote i 0 #x40000))
    (setq *pc-phase* 3)
    (host-test-threads 8)
    (let ((ok 1))
      (declare (type u8 ok))
      (dotimes (i 4)
        (let ((org (+ +pc-ppu-disj-base+ (* i +pc-ppu-disj-stride+))))
          (declare (type u64 org))
          (unless (pc-check-ppu 3 i org #xFFFFFFFFFFFFFFFF) (setq ok 0)))
        (unless (pc-check-spu 3 i 3) (setq ok 0)))
      (host-write-string "phase3: ") (host-write-string (if (= ok 1) "ok" "FAIL"))
      (host-write-string ", new ppu blocks ") (host-write-udec (- *rec-blocks* b0))
      (host-write-string ", new spu blocks ") (host-write-udec (- *lcode-blocks* lb0))
      (host-newline)))
  0)

#-ctil (main)
