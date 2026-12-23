;;;; m68k.lisp - shared 68000 recompiler glue for machines using the auto pair.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#1283): a block's time, one price an instruction. Wanted: DEFINE-ACCESS-COSTS in src/core.
;;;;
;;;; Loaded automatically by src/rec/files.cmake for every machine naming
;;;; XSPE_MACHINE_REC m68k. Keeps the shared bus-cycle accounting, prefix-exit
;;;; run loop, Work RAM self-modifying-code invalidation, interrupt guard, and
;;;; summary in one place; each machine's src/rec/<machine>.lisp calls
;;;; DEFINE-REC-M68K-MACHINE with its address map and loop hooks.
;;;;
;;;; Does not redefine any shared src/rec/emit.lisp offset functions
;;;; (rec-gpr-off, rec-fpr-off, rec-pc-off, rec-npc-off): guest layout flows
;;;; solely through the rec context.

(in-package :rec)

(define-rec-auto-guest :m68k :x86)

(declaim (type u8 *rec-enabled*)
         (type u32 *rec-blk-native* *rec-charged*)
         (type u64 *rec-code-resets*))
(defparameter *rec-enabled* 1 "0: the machine interprets, as without src/rec (--interp)")
(defparameter *rec-blk-native* 0 "leading native instructions in the running block")
(defparameter *rec-charged* 0 "native instructions already charged to *NOW* in the running block")
(defparameter *rec-code-resets* 0 "code cache resets caused by a write to translated RAM or bank/vector switch")

(defun rec-irq-pending-p (cpu)
  "true when an interrupt will be taken before the next instruction (exec.lisp)"
  (declare (type isa.m68k::m68k cpu))
  (let ((lvl (isa.m68k::m68k-irq cpu))
        (ipl (ldb (byte 3 8) (isa.m68k::m68k-sr cpu))))
    (declare (type u8 lvl ipl))
    (and (> lvl 0) (or (> lvl ipl) (and (= lvl 7) (/= (isa.m68k::m68k-irqlast cpu) 7))))))

(defhost host-code-run-upto ((entry u32) (cpu isa.m68k::m68k) (fit u32)) u32
  (rec-reference-run entry cpu fit))

(defun rec-reference-run (entry cpu fit)
  (let* ((slot (rec-slot (isa.m68k::m68k-pc cpu)))
         (len (min fit (aref *rec-len* slot))) (n 0))
    (unless (= (aref *rec-entry* slot) entry)
      (error "no block at ~X has entry ~D" (isa.m68k::m68k-pc cpu) entry))
    (loop
      (when (>= n len) (return n))
      (setq n (+ n 1))
      (isa.m68k::m68000-step cpu)
      (when (or (/= (isa.m68k::m68k-exc cpu) 0) (/= (isa.m68k::m68k-stop cpu) 0))
        (return n)))))

(defmacro define-rec-m68k-machine (&key step step-block peek16 cycles bus-clocks
                                        now next-event insns insn-limit
                                        code-dirty code-lines
                                        rom-size rom-max
                                        ram-base ram-end
                                        extra-code-p)
  "wire a 68000 machine with 64 KiB Work RAM and fixed bus-cycle cost to the shared recompiler"
  `(progn
     (defun rec-code-p (pc)
       "true when PC is an even address in executable ROM or Work RAM with room for a full block"
       (declare (type u32 pc))
       (let ((a (logand pc #xFFFFFF))
             (margin (* 2 +rec-max-insns+)))
         (declare (type u32 a margin))
         (and (= (logand a 1) 0)
              (or (let ((span ,(if rom-max `(min ,rom-size ,rom-max) rom-size)))
                    (declare (type u32 span))
                    (and (> span margin) (< a (- span margin))))
                  (and (>= a ,ram-base)
                       (< a ,ram-end)
                       (< (logand a #xFFFF) (- #x10000 margin)))
                  ,@(when extra-code-p (list extra-code-p))))))

     (defun rec-fetch (addr)
       "the 32-bit decoder word (w0 << 16 | w1) at 68000 address ADDR; marks
        WRAM code lines for self-modifying code invalidation"
       (declare (type u64 addr))
       (let ((a (logand addr #xFFFFFF)))
         (declare (type u32 a))
         (when (and (>= a ,ram-base) (< a ,ram-end))
           (setf (aref ,code-lines (ash (logand a #xFFFF) -8)) 1))
         (logior (ash (,peek16 a) 16)
                 (,peek16 (logand (+ a 2) #xFFFFFF)))))

     (defun rec-account (upto)
       "charge the running block's native instructions from *REC-CHARGED* to UPTO"
       (declare (type u32 upto))
       (when (> upto *rec-charged*)
         (let ((n (- upto *rec-charged*)))
           (declare (type u32 n))
           (setq *rec-charged* upto)
           (,cycles (* n ,bus-clocks))))
       nil)

     (define-entry rec-step "rec_step" (cpu insn)
       (declare (type isa.m68k::m68k cpu) (type u32 insn) (ignore insn))
       (rec-account *rec-blk-native*)
       (isa.m68k::m68000-step cpu)
       t)

     (defun rec-step-address (insn)
       (declare (type u32 insn) (ignore insn))
       (entry-address rec-step))

     (define-rec-prefix-exit isa.m68k::m68k :cost ,bus-clocks)

     (defun rec-code-check ()
       "drop the code cache if a Work RAM write or mapping change invalidated translated code"
       (when (/= ,code-dirty 0)
         (rec-reset)
         (dotimes (i 256) (setf (aref ,code-lines i) 0))
         (setq ,code-dirty 0
               *rec-code-resets* (+ *rec-code-resets* 1)))
       nil)

     (defun ,step-block (cpu)
       "run a recompiled block at CPU's pc when possible, else one interpreted step"
       (declare (type isa.m68k::m68k cpu))
       (let* ((pc (isa.m68k::m68k-pc cpu))
              (a (logand pc #xFFFFFF)))
         (declare (type u32 pc a))
         (if (or (= *rec-enabled* 0)
                 (/= (isa.m68k::m68k-stop cpu) 0)
                 (/= (ldb (byte 1 15) (isa.m68k::m68k-sr cpu)) 0)  ; SR.T1 trace
                 (rec-irq-pending-p cpu)
                 (not (rec-code-p a))
                 ;; Only enter a block when a plan takes the first instruction
                 (not (rec-native-p (logior (ash (,peek16 a) 16)
                                            (,peek16 (logand (+ a 2) #xFFFFFF))))))
             (,step cpu)
             (progn
               (rec-code-check)
               (let* ((slot (rec-lookup pc))
                      (len (aref *rec-len* slot))
                      (mask (aref *rec-mask* slot))
                      (k (logcount mask))
                      (budget (if (> ,next-event ,now)
                                  (- ,next-event ,now)
                                  0))
                      ;; the native instructions that end before the next event: all of the block when its native ones
                      ;; all do, else those (its prefix exit), and no more than the run's limit leaves
                      (natives (rec-fit budget))
                      (room (cond ((= ,insn-limit 0) len)
                                  ((> ,insn-limit ,insns)
                                   (min len (- ,insn-limit ,insns)))
                                  (t 0)))
                      (fit (min room (if (>= natives k) len natives))))
                 (declare (type u32 slot len k natives room fit) (type u64 mask budget))
                 (if (and (> k 0) (> fit 0))
                     (progn
                       (setq *rec-blk-native* k *rec-charged* 0
                             *rec-entered* (+ *rec-entered* 1))
                       (let ((ran (host-code-run-upto (aref *rec-entry* slot) cpu fit)))
                         (declare (type u32 ran))
                         (rec-account (min ran k))
                         (rec-count-run slot ran)
                         (setq ,insns (wrap 64 (+ ,insns ran)))
                         (when (= (isa.m68k::m68k-stop cpu) 1)
                           (,cycles (max ,bus-clocks (- ,next-event ,now))))))
                     (,step cpu))))))
       nil)

     (defun rec-summary ()
       "the recompiler's counts, after the run's summary"
       (let ((ran (rec-ran)) (nat (rec-ran-native)))
         (declare (type u64 ran nat))
         (rec-say-blocks)
         (host-write-string " (wram ") (host-write-udec *rec-code-resets*) (host-write-string ")")
         (host-write-string "; ran ") (host-write-udec *rec-entered*) (host-write-string " blocks, ")
         (host-write-udec ran) (host-write-string " instructions (") (host-write-udec nat)
         (host-write-string " native), stepped ") (host-write-udec (- ,insns ran))
         (host-newline))
       nil)))
