;;;; r3kprog.lisp - the programs of the R3000A's differential tests: random ones, loops that rewrite their code, the stack.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Run by the PS1's CPU (r3kdiff.lisp, which says what they are) and by the PS2's IOP (iopdiff.lisp), each on its own
;;;; machine: both have RAM at 80000000h and A0000000h, the scratchpad at 1F800000h and the registers at 1F801000h. A
;;;; test gives the registers their start, r27 the base of the register that the programs read at +70h.
(in-package :rec)

(defconstant +org+ #x10000 "the code's physical address")
(defconstant +data+ #x40000 "the data's physical address (r29: KSEG0 80040000h)")
(defconstant +nrandom+ 24)
(defconstant +rlen+ 48)
(defconstant +steps+ 6000 "instructions each program runs")

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *seed* 20261207)
  (defun lcg (n)
    "a deterministic pseudo-random integer below N (the same in every Lisp)"
    (setq *seed* (ldb (byte 64 0) (+ (* *seed* 6364136223846793005) 1442695040888963407)))
    (mod (ash *seed* -24) n))

  ;; Draw in ISA definition order, independent of the host's plans. RANDOM-BRANCH
  ;; supplies forward control flow. Keep indirect jumps, status changes and
  ;; raw coprocessor encodings out of the straight code.
  (defparameter *straight-insns*
    (loop for insn in (isa-insn-list 'isa.mips::r3000a)
          unless (or (intersection (mapcar #'car (insn-fields insn))
                                   '(isa.mips::offset isa.mips::target isa.mips::cofun))
                     (member (symbol-name (insn-name insn)) '("JR" "JALR" "MTC0" "RFE") :test #'string=))
            collect insn))

  ;; Keep extra draws for ordinary memory accesses, including the LW that can reach I_STAT.
  (defparameter *drawn-insns*
    (let ((memory (loop for name in '(isa.mips::lw isa.mips::lb isa.mips::lbu isa.mips::lh isa.mips::lhu
                                      isa.mips::lwl isa.mips::lwr isa.mips::sw isa.mips::sb isa.mips::sh)
                        collect (find-insn 'isa.mips::r3000a name))))
      (append *straight-insns* memory memory)))

  (defun mem-size (n)
    (cond ((member n '("LB" "LBU" "SB") :test #'string=) 1)
          ((member n '("LH" "LHU" "SH") :test #'string=) 2)
          (t 4)))

  (defun random-insn ()
    (let* ((insn (nth (lcg (length *drawn-insns*)) *drawn-insns*))
           (name (symbol-name (insn-name insn)))
           (flags (fifth (isa.mips::mips-encoding-entry (insn-name insn) :r3000a)))
           (mem (intersection flags '(:lm :cld :sm)))
           ;; the base: RAM mostly, the scratchpad at times, I_STAT for a word load now and then
           (base (cond ((not mem) 0)
                       ((and (string= name "LW") (= (lcg 4) 0)) 27)
                       ((= (lcg 4) 0) 28)
                       (t 29))))
      (apply #'isa-encode 'isa.mips::r3000a (insn-name insn)
             (loop for (f nil w) in (insn-fields insn)
                   for n = (symbol-name f)
                   append (list (intern n :keyword)
                                (cond ((and mem (string= n "RS")) base)
                                      ((and mem (string= n "IMM"))
                                       (if (= base 27)
                                           #x70
                                           (+ (* (mem-size name) (lcg 64)) (if (= (lcg 8) 0) 1 0))))
                                      ((member n '("RS" "RT" "RD") :test #'string=)
                                       (if (= (lcg 6) 0) 0 (1+ (lcg 25))))
                                      (t (lcg (ash 1 w)))))))))

  (defparameter *branch-names* '("BEQ" "BNE" "BLEZ" "BGTZ" "BLTZ" "BGEZ" "BLTZAL" "BGEZAL" "J" "JAL"))

  (defun random-branch (org i)
    "a forward branch or jump at the program's I-th word (the program at ORG), 1 to 4 words past its slot"
    (let* ((insn (find-insn 'isa.mips::r3000a (intern (nth (lcg (length *branch-names*)) *branch-names*) :isa.mips)))
           (off (1+ (lcg 4))))
      (apply #'isa-encode 'isa.mips::r3000a (insn-name insn)
             (loop for (f nil w) in (insn-fields insn)
                   for n = (symbol-name f)
                   append (list (intern n :keyword)
                                (cond ((string= n "OFFSET") off)
                                      ((string= n "TARGET") (ldb (byte 26 0) (ash (+ org (* 4 (+ i 1 off))) -2)))
                                      ((member n '("RS" "RT") :test #'string=)
                                       (if (= (lcg 4) 0) 0 (1+ (lcg 25))))
                                      (t (lcg (ash 1 w)))))))))

  (defun program-org (k)
    "the virtual address of program K: KSEG1 (uncached) for every third, else KSEG0"
    (+ (if (= (mod k 3) 2) #xA0000000 #x80000000) +org+))

  (defun all-programs ()
    "straight code with a branch at times (never in a delay slot), then J back to its start and a NOP"
    (loop for k below +nrandom+
          collect (let ((prev nil) (org (program-org k)))
                    (append
                     (loop for i below (- +rlen+ 2)
                           collect (if (and (not prev) (< i (- +rlen+ 5)) (= (lcg 5) 0))
                                       (progn (setq prev t) (random-branch org i))
                                       (progn (setq prev nil) (random-insn))))
                     (isa.mips::mips-assemble :r3000a (list (list 'j org) '(sll 0 0 0)) (+ org (* 4 (- +rlen+ 2))))))))

  (defparameter *handler*
    (isa.mips::mips-assemble :r3000a '((mfc0 26 14) (sll 0 0 0) (addiu 26 26 4) (jr 26) (rfe)) #x80000080))

  ;; r1 counts the rounds: the word at LOOP is ADDIU r1, r0, n, rewritten each round with n the round's number
  (defparameter *selfmod*
    (isa.mips::mips-assemble
     :r3000a
     '(start (lui 20 #x8001) (ori 20 20 #x2000) (lui 4 #x2401) (addu 3 0 0)
       loop (addiu 1 0 0) (addiu 3 3 1) (addu 5 4 3) (sw 5 #x10 20) (addu 6 6 1) (j loop) (sll 0 0 0))
     #x80012000))

  ;; the same rewrite, made by a block of the next line, FAR (80014100h, which a drop of LOOP's line keeps), whose
  ;; second block goes on into LOOP through its cell
  (defparameter *selfmod-far*
    (isa.mips::mips-assemble
     :r3000a
     (append '(start (lui 20 #x8001) (ori 20 20 #x4000) (lui 4 #x2401) (addu 3 0 0)
               loop (addiu 1 0 0) (addu 6 6 1) (j far) (sll 0 0 0))
             (loop repeat 56 collect 0)
             '(far (addiu 3 3 1) (addu 5 4 3) (sw 5 #x10 20) (addu 7 7 6) (j loop) (sll 0 0 0)))
     #x80014000))

  ;; The direct stack (src/rec/mips.lisp, "The direct guest stack"): a frame made and unmade by ADDIU (direct
  ;; loads and stores of each size), sp copied from fp (no fact: the generic way, and the test before a link), a
  ;; load put in flight to sp (the next instruction still reads the old one), an ADDIU of sp by 2 (no fact), sp
  ;; in KUSEG (another range: every block translated again) and in the scratchpad (none: the generic way), and a
  ;; store through sp into the loop's own code (the interpreter's way, the line's blocks dropped)
  (defparameter *stack*
    (isa.mips::mips-assemble
     :r3000a
     '(start (lui 20 #x8001) (ori 20 20 #x60E8) (addu 3 0 0) (lui 11 #x1F80) (ori 11 11 #x200) (lui 12 #x0004)
       (lui 13 #x8004) (lui 4 #x2401)
       loop (addiu 29 29 -32) (sw 31 28 29) (sw 3 0 29) (sh 3 6 29) (sb 3 9 29) (lw 7 0 29) (lh 8 6 29)
       (lbu 9 9 29) (addu 6 6 7) (addu 30 29 0) (addiu 29 29 -8) (sw 7 4 29) (lw 10 4 29) (addu 29 30 0)
       (lw 10 0 29) (sw 10 12 29) (sw 29 16 29) (lw 29 16 29) (lw 14 0 29) (addu 6 6 14) (addiu 29 29 2)
       (lw 15 2 29) (addiu 29 29 -2)
       ;; a load through the register a load just put in flight to, its old value (the address it reads) not RAM:
       ;; the interpreter's way reads the scratchpad, the old value's
       (sw 6 0 11) (addu 21 11 0) (lw 21 16 29) (lw 22 0 21) (addu 6 6 22)
       (addiu 29 29 32)
       ;; every eighth round, sp in KUSEG; every eighth but four, in the scratchpad; then back
       (andi 16 3 7) (bne 16 0 skip) (sll 0 0 0) (addu 29 12 0) (j kuseg) (sll 0 0 0) kuseg (sw 3 0 29) (lw 17 0 29) (addu 29 13 0)
       skip (addiu 16 16 -4) (bne 16 0 skip2) (sll 0 0 0) (addu 29 11 0) (j spad) (sll 0 0 0) spad (sw 3 0 29) (lw 17 0 29) (addu 29 13 0)
       skip2 (addiu 3 3 1)
       ;; the word at WORD rewritten through sp: ADDIU r1, r0, round
       (addu 18 29 0) (addu 29 20 0) (addu 5 4 3) (sw 5 0 29) (addu 29 18 0)
       (j word) (sll 0 0 0)
       word (addiu 1 0 0) (addu 6 6 1) (j loop) (sll 0 0 0))
     #x80016000))

  ;; A branch taken every other round, all of it native: a run goes on through both sides of one exit, whose blocks
  ;; differ in length and in loads, so a run's time charged along any other way than it took is wrong (REC-ACCOUNT)
  (defparameter *two-ways*
    (isa.mips::mips-assemble
     :r3000a
     '(start (lui 9 #x8004) (addu 1 0 0) (addu 5 0 0)
       loop (xori 1 1 1) (bne 1 0 odd) (sll 0 0 0)
       (lw 2 0 9) (lw 3 4 9) (lw 4 8 9) (sll 0 0 0) (j loop) (sll 0 0 0)
       odd (addiu 5 5 1) (j loop) (sll 0 0 0))
     #x80018000)))

(defmacro define-programs ()
  (let* ((progs (all-programs)) (words (append (apply #'append progs) *selfmod* *selfmod-far* *stack* *two-ways*)))
    `(progn
       (defconstant +nprogs+ ,(length progs))
       (defconstant +selfmod-at+ ,(* +rlen+ (length progs)) "where the self-modifying loop's words are in *WORDS*")
       (defconstant +selfmod-len+ ,(length *selfmod*))
       (defconstant +selfmod-far-at+ ,(+ (* +rlen+ (length progs)) (length *selfmod*)) "and the far one's")
       (defconstant +selfmod-far-len+ ,(length *selfmod-far*))
       (defconstant +stack-at+ ,(+ (* +rlen+ (length progs)) (length *selfmod*) (length *selfmod-far*))
         "and the stack's")
       (defconstant +stack-len+ ,(length *stack*))
       (defconstant +two-ways-at+ ,(- (length words) (length *two-ways*)) "and the alternating loop's")
       (defconstant +two-ways-len+ ,(length *two-ways*))
       (declaim (type (simple-array u32 (,(length words))) *words*)
                (type (simple-array u32 (,(* 32 (length progs)))) *init*)
                (type (simple-array u32 (5)) *handler-words*))
       (defparameter *words* (make-array ,(length words) :element-type '(unsigned-byte 32) :initial-contents ',words))
       (defparameter *init*
         (make-array ,(* 32 (length progs)) :element-type '(unsigned-byte 32)
                     :initial-contents ',(loop repeat (* 32 (length progs)) collect (lcg (ash 1 32)))))
       (defparameter *handler-words* (make-array 5 :element-type '(unsigned-byte 32) :initial-contents ',*handler*)))))

(define-programs)

(defun put-handler ()
  (dotimes (i 5) (isa.mips::mips-bus-write32 (+ #x80000080 (* 4 i)) (aref *handler-words* i))))

(defun put-program (at from n)
  "the N words of *WORDS* from FROM at AT"
  (declare (type u32 at from n))
  (dotimes (i n) (isa.mips::mips-bus-write32 (+ at (* 4 i)) (aref *words* (+ from i)))))
