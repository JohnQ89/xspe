;;;; z80.lisp - shared Z80 recompiler glue: single-byte 4 T-state blocks, R/cycle accounting, run entry.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#1283): a block's time, one price an instruction. Wanted: DEFINE-ACCESS-COSTS in src/core.
;;;;
;;;; Shared by every machine whose machine.cmake sets XSPE_MACHINE_REC z80.
;;;; Uses the zero-file automatic pair (XSPE_AUTO_PAIR_z80x86 / z80a64 in
;;;; cmake/pairplans.cmake) and DEFINE-REC-BLOCK-GUEST (src/rec/guest.lisp)
;;;; without redefining any shared offset function of emit.lisp (#2987).
;;;;
;;;;  - Code. Eligibility comes from the machine's Z80-REC-CODE-P and reads
;;;;    come from its side-effect-free Z80-REC-PEEK8 (src/isa/z80/bus.lisp).
;;;;    Any bank switch or tracked RAM write calls Z80-REC-INVALIDATE, which
;;;;    drops the block cache before the next block lookup.
;;;;  - Time & R. Every native instruction in the block is a single-byte,
;;;;    4 T-state, side-effect-free register/ALU/flag/exchange instruction
;;;;    (src/isa/z80/ops.lisp). Each increments the 7-bit refresh counter R
;;;;    (preserving bit 7) and consumes exactly 4 T-states. REC-ACCOUNT
;;;;    commits both before any trailing interpreter step (REC-STEP) and on
;;;;    block return. Prefix exits (DEFINE-REC-PREFIX-EXIT :cost 4) keep
;;;;    every block strictly within the board's scanline/event budget.
;;;;  - Interrupts & HALT. A block runs only when no NMI edge, maskable IRQ,
;;;;    EI delay, HALT, or exception is pending. Fallback-only addresses
;;;;    step directly through Z80-STEP-DT without entering the block table.

(in-package :rec)

(define-rec-block-guest :z80)

(defun rec-fetch (addr)
  "side-effect-free opcode byte at 16-bit Z80 address ADDR; returns RST 38h
   (non-native) past eligible code so a block always ends cleanly"
  (declare (type u64 addr))
  (let ((a (logand addr #xFFFF)))
    (declare (type u32 a))
    (if (isa.z80::z80-rec-code-p a)
        (isa.z80::z80-rec-peek8 a)
        #xFF)))

;;; ---- R / T-state accounting, invalidation, and interpreter entry -----------------------------------

(declaim (type u8 *rec-enabled* *rec-z80-dirty*)
         (type u32 *rec-blk-native* *rec-charged*)
         (type u64 *rec-z80-resets*))
(defparameter *rec-enabled* 1 "0: interpret only (--interp)")
(defparameter *rec-z80-dirty* 0 "1: drop the block cache before the next lookup")
(defparameter *rec-blk-native* 0 "leading native instructions in the running block")
(defparameter *rec-charged* 0 "native instructions already accounted in the running block")
(defparameter *rec-z80-resets* 0 "block cache drops requested by Z80-REC-INVALIDATE")

(defun rec-account (cpu upto)
  "charge UPTO - *REC-CHARGED* native 4 T-state instructions (cycles and 7-bit R) on CPU"
  (declare (type isa.z80::z80 cpu) (type u32 upto))
  (when (> upto *rec-charged*)
    (let* ((n (- upto *rec-charged*))
           (r (isa.z80::z80-r cpu)))
      (declare (type u32 n) (type u8 r))
      (setq *rec-charged* upto)
      (setf (isa.z80::z80-r cpu) (logior (logand r #x80) (logand (+ r n) #x7F))
            (isa.z80::z80-cycles cpu) (wrap 64 (+ (isa.z80::z80-cycles cpu) (* 4 n))))))
  nil)

(define-entry rec-step "rec_step" (cpu insn)
  (declare (type isa.z80::z80 cpu) (type u32 insn) (ignore insn))
  (rec-account cpu *rec-blk-native*)
  (isa.z80::z80-step cpu)
  t)

(defun rec-step-address (insn)
  (declare (type u32 insn) (ignore insn))
  (entry-address rec-step))

(define-rec-prefix-exit isa.z80::z80 :cost 4)

(defhost host-code-run-upto ((entry u32) (cpu isa.z80::z80) (fit u32)) u32
  (rec-reference-run entry cpu fit))

(defun rec-reference-run (entry cpu fit)
  (let* ((slot (rec-slot (isa.z80::z80-pc cpu)))
         (len (min fit (aref *rec-len* slot)))
         (n 0))
    (unless (= (aref *rec-entry* slot) entry)
      (error "no block at ~X has entry ~D" (isa.z80::z80-pc cpu) entry))
    (loop
      (when (>= n len)
        (setq *rec-charged* (min n *rec-blk-native*))
        (return n))
      (setq n (+ n 1))
      (isa.z80::z80-step cpu)
      (when (or (/= (isa.z80::z80-exc cpu) 0) (/= (isa.z80::z80-halt cpu) 0))
        (setq *rec-charged* (min n *rec-blk-native*))
        (return n)))))

(defun isa.z80::z80-rec-invalidate ()
  "mark the Z80 block cache dirty (dropped safely before the next lookup)"
  (setq *rec-z80-dirty* 1)
  nil)

(defun rec-z80-check-dirty ()
  (when (/= *rec-z80-dirty* 0)
    (rec-reset)
    (setq *rec-z80-dirty* 0
          *rec-z80-resets* (+ *rec-z80-resets* 1)))
  nil)

(defun rec-z80-pending-event-p (cpu)
  "true when NMI rising edge, maskable IRQ, EI delay, HALT, or exception prevents entering a block"
  (declare (type isa.z80::z80 cpu))
  (or (/= (isa.z80::z80-halt cpu) 0)
      (/= (isa.z80::z80-eidelay cpu) 0)
      (/= (isa.z80::z80-exc cpu) 0)
      (and (= (isa.z80::z80-nmi cpu) 1) (= (isa.z80::z80-nmilast cpu) 0))
      (and (= (isa.z80::z80-irq cpu) 1) (= (isa.z80::z80-iff1 cpu) 1))))

(defun isa.z80::z80-step-block-dt (cpu budget room &optional (min-cycles 0))
  "run a recompiled Z80 block at CPU's PC when eligible, else one interpreted step;
   sets ISA.Z80:*Z80-LAST-RAN* and returns elapsed T-states (clamped below at MIN-CYCLES)"
  (declare (type isa.z80::z80 cpu) (type u32 budget room min-cycles))
  (let* ((pc (isa.z80::z80-pc cpu))
         (a (logand pc #xFFFF)))
    (declare (type u32 pc a))
    (if (or (= *rec-enabled* 0)
            (rec-z80-pending-event-p cpu)
            (not (isa.z80::z80-rec-code-p a))
            (not (rec-native-p (isa.z80::z80-rec-peek8 a))))
        (progn
          (setq isa.z80::*z80-last-ran* 1)
          (isa.z80::z80-step-dt cpu min-cycles))
        (progn
          (rec-z80-check-dirty)
          (let* ((slot (rec-lookup pc))
                 (len (aref *rec-len* slot))
                 (mask (aref *rec-mask* slot))
                 (k (logcount mask))
                 (natives (rec-fit budget))
                 (cap (if (= room 0) len (min len room)))
                 (fit (min cap (if (>= natives k) len natives))))
            (declare (type u32 slot len k natives cap fit) (type u64 mask))
            (if (and (> k 0) (> fit 0))
                (let ((before (isa.z80::z80-cycles cpu)))
                  (declare (type u64 before))
                  (setq *rec-blk-native* k *rec-charged* 0
                        *rec-entered* (+ *rec-entered* 1))
                  (let ((ran (host-code-run-upto (aref *rec-entry* slot) cpu fit)))
                    (declare (type u32 ran))
                    (rec-account cpu (min ran k))
                    (rec-count-run slot ran)
                    (setq isa.z80::*z80-last-ran* (if (= ran 0) 1 ran))
                    (let ((dt (wrap 32 (- (isa.z80::z80-cycles cpu) before))))
                      (declare (type u32 dt))
                      (if (< dt min-cycles) min-cycles dt))))
                (progn
                  (setq isa.z80::*z80-last-ran* 1)
                  (isa.z80::z80-step-dt cpu min-cycles))))))))

(defun rec-summary ()
  "print the Z80 recompiler's block and native-instruction counts"
  (let ((ran (rec-ran)) (nat (rec-ran-native)))
    (declare (type u64 ran nat))
    (rec-say-blocks)
    (host-write-string " (invalidations ") (host-write-udec *rec-z80-resets*) (host-write-string ")")
    (host-write-string "; ran ") (host-write-udec *rec-entered*) (host-write-string " blocks, ")
    (host-write-udec ran) (host-write-string " instructions (") (host-write-udec nat)
    (host-write-string " native)")
    (host-newline))
  nil)
