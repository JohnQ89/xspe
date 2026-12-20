;;;; exec.lisp - declarative decoder, uop executor and OpQuad sequencer for AMD RISC86.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Generates decision-tree decoder RISC86-DECODE and executor RISC86-EXEC-UOP
;;;; directly from the 64-bit DEFINSNs of regop.lisp, ldst.lisp and flow.lisp,
;;;; then executes 4-op OpQuads + 32-bit sequence word (struct ucodeops,
;;;; [ZENTOOL] ucode.h & disas.c).

(in-package :isa.risc86)

(defun risc86-illegal (cpu insn)
  "Refuse any undescribed or illegal 64-bit RISC86 micro-op."
  (declare (type risc86-cpu cpu) (type u64 insn))
  (setf (risc86-exc cpu) +exc-illegal+
        (risc86-exc-arg cpu) insn)
  nil)

(define-decoder risc86-decode risc86)
(define-executor risc86-exec-uop risc86 :illegal risc86-illegal)

(defun risc86-step-quad (cpu)
  "Fetch and execute one 4-uop OpQuad + 32-bit sequence word at PC -> 1 ok, 0 stop/exc."
  (declare (type risc86-cpu cpu))
  (when (or (/= (risc86-stop cpu) 0) (/= (risc86-exc cpu) +exc-none+))
    (return-from risc86-step-quad 0))
  (let ((pc (risc86-pc cpu)))
    (declare (type u32 pc))
    (when (>= pc +risc86-max-quads+)
      (setf (risc86-exc cpu) +exc-fault+
            (risc86-exc-arg cpu) pc)
      (return-from risc86-step-quad 0))
    (setf (risc86-branch-taken cpu) 0)
    (let ((base (ash pc 2))
          (ops (risc86-quad-ops cpu)))
      (declare (type u32 base))
      (dotimes (slot 4)
        (when (= (risc86-exc cpu) +exc-none+)
          (risc86-exec-uop cpu (aref ops (+ base slot))))))
    (when (/= (risc86-exc cpu) +exc-none+)
      (return-from risc86-step-quad 0))
    (setf (risc86-cycles cpu) (+ (risc86-cycles cpu) 1))
    (if (/= (risc86-branch-taken cpu) 0)
        (setf (risc86-pc cpu) (risc86-npc cpu))
        (let* ((seq (aref (risc86-quad-seq cpu) pc))
               (target (logand seq #x1FFF))
               (action (logand (ash seq -16) #xF)))
          (declare (type u32 seq target) (type u8 action))
          (cond
            ((or (= seq 0) (= action +seq-halt+))
             (setf (risc86-stop cpu) 1))
            ((= action +seq-relative+)
             (let ((step (if (= target 0) 1 target)))
               (declare (type u32 step))
               (setf (risc86-pc cpu) (+ pc step))))
            ((= action +seq-absolute+)
             (setf (risc86-pc cpu) target))
            (t
             (setf (risc86-exc cpu) +exc-unimplemented+
                   (risc86-exc-arg cpu) seq)
             (return-from risc86-step-quad 0))))))
  1)

(defun risc86-run (cpu max-quads)
  "Execute up to MAX-QUADS OpQuads until sequence halt or exception; returns quad count."
  (declare (type risc86-cpu cpu) (type u64 max-quads))
  (let ((n 0))
    (declare (type u64 n))
    (loop while (and (< n max-quads)
                     (= (risc86-stop cpu) 0)
                     (= (risc86-exc cpu) +exc-none+))
          do (when (= (risc86-step-quad cpu) 0)
               (return n))
             (setq n (+ n 1)))
    n))
