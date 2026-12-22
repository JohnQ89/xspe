;;;; exec.lisp - the Xtensa guest role: the executor, decoder, fetch and length, step with the zero-overhead loop, delivery of exceptions and interrupts, run, start and reset.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Loaded after every file with DEFXTs.
;;;;
;;;; A step [XTISA] 4.4.1, 4.4.4, 4.3.2.4:
;;;;
;;;;   1. stop 3 (refused): nothing.
;;;;   2. An interrupt the processor takes is taken (TAKE-INTERRUPT), and the
;;;;      step ends; it also ends WAITI's wait (stop 1).
;;;;   3. stop 1 (WAITI waits): nothing.
;;;;   4. The word at the PC is read (FETCH, three bytes in the
;;;;      configuration's order), its length is 2 when its op0 is 8 to 13
;;;;      and the configuration has the Code Density Option, else 3
;;;;      ([XTISA] 3.5.4; [QEMUXT] xtensa-modules.c.inc length_table: op0
;;;;      14 and 15 have no length, no instruction decodes them, and they
;;;;      are illegal), npc is the next instruction (core's step-begin),
;;;;      taken is 0, and the instruction runs.
;;;;   5. With no exception: the Loop Option's loop-back, then pc <- npc.
;;;;      "if LCOUNT /= 0 and CLOOPENABLE and nextPC = LEND then LCOUNT <-
;;;;      LCOUNT - 1; nextPC <- LBEG" [XTISA] 4.3.2.4, with CLOOPENABLE
;;;;      PS.EXCM = 0; nextPC is the fall-through, so a taken branch to LEND
;;;;      does not loop back (taken, state.lisp; [QEMUXT] translate.c,
;;;;      gen_check_loop_end is on the fall-through only).
;;;;   6. With an exception: delivered (DELIVER), pc <- its vector.
;;;;
;;;; The delivery, XEA2 [XTISA] 4.4.1.5, [QEMUXT] exc_helper.c
;;;; exception_cause, win_helper.c window_check and test_underflow_retw:
;;;;
;;;;   a general exception of cause C: with PS.EXCM 0, EPC1 <- PC, to the
;;;;     user vector (PS.UM 1) or the kernel vector; with PS.EXCM 1 (a
;;;;     double exception), DEPC <- PC (EPC1 without DEPC), to the double
;;;;     exception vector. Then EXCCAUSE <- C, PS.EXCM <- 1; a load or
;;;;     store's alignment exception also writes EXCVADDR.
;;;;   a window overflow: n is the distance to the nearest set bit of
;;;;     WindowStart above WindowBase; PS.OWB <- WindowBase, the window
;;;;     moves by n, PS.EXCM <- 1, EPC1 <- PC, to OF4, OF8 or OF12 as
;;;;     WindowStart[WindowBase+1], [+2] or neither is set
;;;;   a window underflow (RETW): n = a0[31:30]; PS.OWB <- WindowBase, the
;;;;     window moves back by n, PS.EXCM <- 1, EPC1 <- PC, to UF4, UF8 or
;;;;     UF12
;;;;
;;;; A configuration without the Exception Option cannot deliver one: the
;;;; step is refused (+refused-delivery+).
;;;;
;;;; The interrupts [XTISA] 4.4.4, [QEMUXT] exc_helper.c handle_interrupt:
;;;; the highest level L of the pending and enabled interrupts (INTERRUPT
;;;; and INTENABLE) is taken when L is above CINTLEVEL = max(PS.INTLEVEL,
;;;; PS.EXCM ? EXCMLEVEL : 0), or L is the NMI's level. Level 1 is a
;;;; general exception of cause 4 (Level1InterruptCause); a level L above
;;;; 1 writes EPC[L] <- PC, EPS[L] <- PS, PS.INTLEVEL <- L, PS.EXCM <- 1, to
;;;; the level's vector. An NMI is edge-triggered: its pending bit is
;;;; cleared when it is taken.
;;;;
;;;; stop: 0 running, 1 WAITI waits for an interrupt, 3 refused.

(in-package :isa.xtensa)

(defun xtensa-illegal (cpu insn)
  (declare (type xtensa cpu) (type (unsigned-byte 24) insn) (ignore insn))
  (with-isa (xtensa)
    (block xt-sem (raise :illegal) 0)))

(define-unsourced)

;; (xtensa-execute cpu insn) and (xtensa-decode insn) -> the instruction's
;; index or -1, decision trees made from the DEFXT encodings (core's isa.lisp)
(define-executor xtensa-execute xtensa :illegal xtensa-illegal)
(define-decoder xtensa-decode xtensa)

;; the function of the build's configuration: (defxtfn (name type) (args) body)
(defmacro defxtfn (name-and-type args &body body)
  (destructuring-bind (name &optional (type '(unsigned-byte 32))) (if (consp name-and-type) name-and-type
                                                                       (list name-and-type))
    `(defun ,name (cpu ,@(mapcar #'first args))
       (declare (type xtensa cpu) ,@(mapcar (lambda (a) `(type ,(second a) ,(first a))) args))
       (with-isa (xtensa)
         (the ,type (block xt-sem ,@body))))))

;; the 24-bit word at ADDR: three bytes, the first the low byte
;; (little-endian) or the high byte (big-endian) (defxt.lisp)
(defxtfn (xtensa-fetch (unsigned-byte 24)) ((addr (unsigned-byte 32)))
  (let ((b0 (mem 8 addr)) (b1 (mem 8 (wrap 32 (+ addr 1)))) (b2 (mem 8 (wrap 32 (+ addr 2)))))
    (if (eq (mem-order) :be)
        (logior (ash b0 16) (ash b1 8) b2)
        (logior (ash b2 16) (ash b1 8) b0))))

;; the length of the instruction of word W (header, step 4)
(defmacro op0-of (w) (if (xt-big-p) `(bit-field ,w 20 4) `(bit-field ,w 0 4)))
(defun xtensa-insn-length (w)
  (declare (type (unsigned-byte 24) w))
  (with-isa (xtensa)
    (feature-case
      (:density (let ((op0 (op0-of w))) (if (and (>= op0 8) (<= op0 13)) 2 3)))
      (t 3))))

;;; ---- delivery ------------------------------------------------------------------------

;; the vector at OFFSET from VECBASE
(defmacro vector-at (offset) `(wrap 32 (+ (reg vecbase) ,offset)))
;; the window vectors (the model's :window-vecofs: OF4 UF4 OF8 UF8 OF12 UF12)
(defmacro window-vecofs (i) (nth i (xt-prop :window-vecofs)))
;; the vector offset of interrupt level L (2 to 7)
(defmacro level-vecofs (l) `(case ,l ,@(loop for i from 2 to 7 collect `(,i ,(nth (- i 2) (xt-prop :level-vecofs))))
                              (t 0)))

;; the EXCCAUSE of an exception kind [XTISA] table 4-64
(defmacro exc-cause (code)
  `(case ,code (,+exc-illegal+ 0) (,+exc-syscall+ 1) (,+exc-alloca+ 5) (,+exc-divide+ 6) (,+exc-privileged+ 8)
     (,+exc-alignment+ 9) (,+exc-cp0-disabled+ 32) (t 0)))

;; a general exception of CAUSE at the instruction (header)
(defxtfn xtensa-general-exception ((cause (unsigned-byte 32)))
  (let ((pc (insn-pc)))
    (if (= (ps-field excm) 1)
        (progn
          (feature-case (:depc (set-reg depc pc)) (t (set-reg epc 1 pc)))
          (branch-to (vector-at (model-value :double-vecofs))))
        (progn
          (set-reg epc 1 pc)
          (branch-to (vector-at (if (= (ps-field um) 1) (model-value :user-vecofs) (model-value :kernel-vecofs))))))
    (set-reg exccause cause)
    (set-reg-field ps excm 1)
    0))

(defxtfn xtensa-deliver ((code (unsigned-byte 8)))
  (feature-case
    (:exception
     (cond
       ((= code +exc-window-overflow+)
        (let* ((wb (reg windowbase))
               (ws (rotr (nquad) (reg windowstart) (+ wb 1)))
               (n (+ (ctz (nquad) ws) 1))
               (k (ctz (nquad) (ash ws (- n)))))
          (xtensa-rotate cpu (wb-wrap (+ wb n)))
          (set-reg-fields ps owb wb excm 1)
          (set-reg epc 1 (insn-pc))
          (branch-to (vector-at (case k (0 (window-vecofs 0)) (1 (window-vecofs 2)) (t (window-vecofs 4)))))))
       ((= code +exc-window-underflow+)
        (let ((wb (reg windowbase)) (n (bit-field (reg ar 0) 30 2)))
          (xtensa-rotate cpu (wb-wrap (+ wb (- (nquad) n))))
          (set-reg-fields ps owb wb excm 1)
          (set-reg epc 1 (insn-pc))
          (branch-to (vector-at (case n (1 (window-vecofs 1)) (2 (window-vecofs 3)) (t (window-vecofs 5)))))))
       ((= code +exc-debug+)
        (let ((dl (model-value :nlevels)))
          (set-reg epc dl (insn-pc))
          (set-reg eps dl (reg ps))
          (set-reg-fields ps intlevel dl excm 1)
          (branch-to (vector-at (level-vecofs dl)))))
       (t
        (when (= code +exc-alignment+) (set-reg excvaddr (xtensa-faddr cpu)))
        (xtensa-general-exception cpu (exc-cause code))))
     (step-end))
    (t (setf (xtensa-refused cpu) +refused-delivery+ (xtensa-stop cpu) 3)))
  0)

;;; ---- interrupts -------------------------------------------------------------------------

;; the highest level of the interrupts of PENDING, 0 for none
(defmacro highest-level (pending)
  (let ((p (gensym "P")))
    `(let ((,p ,pending))
       (cond ,@(loop for l from 7 downto 1
                     for mask = (xt-level-mask l)
                     unless (= mask 0) collect `((/= 0 (logand ,p ,mask)) ,l))
             (t 0)))))

;; the INTERRUPT bits of the NMI
(defmacro nmi-mask () (xt-level-mask (xt-prop :nmi-level)))

;; take the interrupt the processor accepts, if one (header); -> 1 when one was taken
(defxtfn take-interrupt ()
  (feature-case
    (:interrupt
     (let* ((l (highest-level (logand (reg interrupt) (reg intenable))))
            (cint (max (ps-field intlevel) (if (= (ps-field excm) 1) (model-value :excm-level) 0))))
       (if (or (= l 0) (and (<= l cint) (/= l (model-value :nmi-level))))
           0
           (progn
             (setf (xtensa-stop cpu) 0)
             (setf (xtensa-npc cpu) (xtensa-pc cpu))
             (if (= l 1)
                 (xtensa-general-exception cpu 4)
                 (progn
                   (set-reg epc l (insn-pc))
                   (set-reg eps l (reg ps))
                   (set-reg-fields ps intlevel l excm 1)
                   (branch-to (vector-at (level-vecofs l)))))
             (when (= l (model-value :nmi-level))
               (set-reg interrupt (logandc2 (reg interrupt) (nmi-mask))))
             (step-end)
             1))))
    (t 0)))

;;; ---- the step ----------------------------------------------------------------------------

;; the Loop Option's loop-back (header, step 5)
(defmacro loop-back ()
  (when (xt-model-has :loop)
    `(when (and (= (reg taken) 0) (/= (reg lcount) 0) (= (ps-field excm) 0) (= (xtensa-npc cpu) (reg lend)))
       (set-reg lcount (wrap 32 (- (reg lcount) 1)))
       (setf (xtensa-npc cpu) (reg lbeg)))))

(defxtfn xtensa-step ()
  (cond
    ((>= (xtensa-stop cpu) 2) 0)
    ((= (take-interrupt cpu) 1) 0)
    ((= (xtensa-stop cpu) 1) 0)
    (t
     (let* ((w (xtensa-fetch cpu (insn-pc))) (len (xtensa-insn-length w)))
       (set-reg taken 0)
       (step-begin len)
       (xtensa-execute cpu w)
       (let ((code (xtensa-exc cpu)))
         (cond
           ((= code 0) (loop-back) (step-end))
           (t (setf (xtensa-exc cpu) 0)
              (xtensa-deliver cpu code))))
       (feature-case
         (:timer (set-reg ccount (wrap 32 (+ (reg ccount) 1))))
         (t nil)))
     0)))

;; up to N steps; -> the steps made (fewer when refused)
(defxtfn xtensa-run ((n (unsigned-byte 32)))
  (let ((k 0))
    (declare (type (unsigned-byte 32) k))
    (loop while (and (< k n) (< (xtensa-stop cpu) 2))
          do (xtensa-step cpu) (setq k (+ k 1)))
    k))

;;; ---- start and reset ---------------------------------------------------------------------

;; nothing pending, the window at 0 with its WindowStart bit, VECBASE its reset value
(defmacro clear-state ()
  `(progn
     (setf (xtensa-exc cpu) 0 (xtensa-stop cpu) 0 (xtensa-refused cpu) 0)
     (dotimes (i 16) (set-reg ar i 0))
     (dotimes (i 64) (set-reg phys i 0))
     (set-reg windowbase 0)
     (set-reg windowstart 1)
     (set-reg lcount 0)
     (set-reg interrupt 0)
     (set-reg intenable 0)
     (set-reg litbase 0)
     (set-reg rasid #x04030201)
     (set-reg cpenable 0)
     (set-reg atomctl #x28)               ; [XTISA] table 5-186
     ;; "cache bypass (4'h2) after reset" [XTISA] 4.6.3
     (feature-case
       (:region-protection (dotimes (i 8) (set-reg itlb-p i 2) (set-reg dtlb-p i 2)))
       (t nil))
     (set-reg ccount 0)
     (set-reg threadptr 0)
     (dotimes (i 16) (set-reg fr i 0))
     (set-reg fcr 0)
     (set-reg fsr 0)
     (set-reg debugcause 0)
     (set-reg vecbase (model-value :vecbase-reset))))

;; start CPU at PC with a1 = SP in ring 0, PS.EXCM 0, PS.INTLEVEL 0, PS.UM 1
;; and, with windows, PS.WOE 1: a test program's start (the processor's
;; own is XTENSA-RESET)
(defxtfn xtensa-start ((pc (unsigned-byte 32)) (sp (unsigned-byte 32)))
  (clear-state)
  (set-reg ps (feature-case (:windowed #x40020) (t #x20)))
  (set-reg ar 1 sp)
  (setf (xtensa-pc cpu) pc (xtensa-npc cpu) pc)
  0)

;; the reset [XTISA] 4.4.1.8 and 5.3: PS <- 0x1F (PS.INTLEVEL 15, PS.EXCM 1),
;; to the reset vector
(defxtfn xtensa-reset ()
  (clear-state)
  (set-reg ps #x1F)
  (setf (xtensa-pc cpu) (model-value :reset-pc) (xtensa-npc cpu) (model-value :reset-pc))
  0)
