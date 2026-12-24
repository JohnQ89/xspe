;;;; brne.lisp - the recompiler's compare and branch (src/isa/rop) proved on x86-64's CMP and conditional jump.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; BR-NE writes the next pc: its target when two registers differ, else the next operation's address. On x86-64 two
;;;; forms do that, one that writes the flags and a jump that reads them. Both are read from their descriptions
;;;; (X86-CONTROL-FORM). The jump's flag is replaced by the value that the first form gives it, so the pair's next pc
;;;; is one expression over the two registers, and PROVE-SAME compares it with BR-NE's own.
;;;;
;;;; The target and the next address are free 64-bit values. What the proof takes as given:
;;;;   - the reach: the target is the next address plus a signed displacement of 32 bits (*BRNE-REACH*). The assembler
;;;;     finds the displacement and picks the form that holds it (src/core/reloc.lisp, RELOC-REACH);
;;;;   - the code of the next operation begins where the jump ends;
;;;;   - the target is canonical: else the jump raises #GP, which X86-SEMANTICS adds outside the body read here;
;;;;   - the status flags are dead after the branch (*BRNE-DEAD*). Each other place that a pair writes refuses it.
;;;; The wrong pairs are asked under the same reach, so their counterexamples also show that it can hold.

(in-package :isel)

(defparameter *brne-reach* '(= (wrap 64 (+ (:slot next) (sext 32 rel))) (:slot target))
  "the target is REL, 32 signed bits, past the next address")

(defparameter *brne-dead* '(isa.x86::cf isa.x86::pf isa.x86::af isa.x86::zf isa.x86::sf isa.x86::of)
  "the places that a pair may change: x86's status flags")

(defvar *brne-wrong* nil "the cases whose answer is not the expected one")

(defun brne-goal (op)
  "-> the next pc that operation OP of src/isa/rop writes, over a free target and a free next address, and the
   registers it reads, in their order"
  (let ((f (cdr (assoc op (host-control-forms 'isa.rop::rop)))) (regs nil))
    (unless (eq (first f) :branch) (error "~S is no compare and branch: ~S" op f))
    (labels ((walk (x)
               (cond ((atom x) nil)
                     ((eq (car x) :reg) (pushnew x regs :test #'equal))
                     (t (mapc #'walk x)))))
      (walk (second f)))
    (values `(if ,(second f) (:slot target) (:slot next)) (reverse regs))))

(defun brne-form (name regs)
  "what x86-64 form NAME writes, ((place . value) ...): its register operands are REGS in their order, each read at
   the operand's width, its displacement the low bits of REL; the next pc is the place :NPC"
  (let* ((f (isa.x86:x86-form-named name))
         (form (x86-control-form f (isa.x86:x86-mode :x86)))
         (binds (list (cons 'next '(:slot next)))))
    (unless form (error "~S: its body is not read" name))
    (dolist (o (isa.x86:x86f-operands f))
      (let ((p (first o)) (w (fourth o)))
        (if (eq (second o) :imm)
            (push (cons p `(wrap ,w rel)) binds)
            (let ((r (pop regs)))
              (push (cons (list :reg p) r) binds)
              (push (cons p (if (< w 64) `(wrap ,w ,r) r)) binds)))))
    (sublis binds (third form) :test #'equal)))

(defun brne-pair (producer jump regs)
  "-> the next pc after PRODUCER and then JUMP, each place that the jump reads as the producer leaves it, and every
   other place that the two write"
  (let ((first-writes (brne-form producer regs)) (jump-writes (brne-form jump nil)))
    (values (sublis first-writes (cdr (assoc :npc jump-writes)) :test #'equal)
            (append (mapcar #'car first-writes) (remove :npc (mapcar #'car jump-writes))))))

(defun brne-case (expect op producer jump &key swap (assume *brne-reach*) (note ""))
  "ask whether PRODUCER and JUMP are operation OP (with SWAP, its target and next address exchanged) where ASSUME
   holds, print the answer, and keep the case when it is not EXPECT: :PROVED, :REFUTED (another next pc), or
   :CHANGES (the right next pc, and a place written that is not dead)"
  (multiple-value-bind (goal regs) (brne-goal op)
    (when swap (setq goal (sublis '((target . next) (next . target)) goal)))
    (multiple-value-bind (npc places) (brne-pair producer jump regs)
      (let* ((r (let ((*prove-poly-enabled* nil))
                  (prove-same goal npc :fields '((rel . 32)) :slots '((target . 64) (next . 64)) :reg-width 64
                                       :assume assume :isa nil)))
             (live (remove-if (lambda (p) (member p *brne-dead*)) places))
             (got (cond ((not (eq (car r) :proved)) (car r)) (live :changes) (t :proved))))
        (format t "~(~A~) by ~(~A~), ~(~A~)~A: ~(~A~)" op producer jump note got)
        (case got
          (:proved (format t " (~A)" (if (core::expr-trivial-same-p goal npc #'simp) "the simplifier" "SAT")))
          (:changes (format t " ~(~S~)" live))
          (t (format t " ~(~S~)" (second r))))
        (terpri)
        (unless (eq got expect) (push (list op producer jump note got) *brne-wrong*))))))

(let ((*print-pretty* nil))
  (dolist (op '(isa.rop::br-ne isa.rop::br-ne32))
    (format t "~(~A~): next pc ~(~S~)~%" op (brne-goal op)))
  (dolist (jump '(isa.x86::jne.rel32 isa.x86::jz.rel32))
    (format t "~(~A~): next pc ~(~S~)~%" jump (cdr (assoc :npc (brne-form jump nil)))))
  (format t "cmp.r/m64.r64, jne.rel32: next pc ~(~S~)~%"
          (brne-pair 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel32 (nth-value 1 (brne-goal 'isa.rop::br-ne))))
  (format t "~%the pairs that are the operation:~%")
  (brne-case :proved 'isa.rop::br-ne 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel32)
  (brne-case :proved 'isa.rop::br-ne 'isa.x86::cmp.r64.r/m64 'isa.x86::jne.rel32)
  (brne-case :proved 'isa.rop::br-ne32 'isa.x86::cmp.r/m32.r32 'isa.x86::jne.rel32)
  (brne-case :proved 'isa.rop::br-ne32 'isa.x86::cmp.r32.r/m32 'isa.x86::jne.rel32)
  (format t "~%the pairs that are not:~%")
  ;; the opposite condition
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::cmp.r/m64.r64 'isa.x86::jz.rel32)
  (brne-case :refuted 'isa.rop::br-ne32 'isa.x86::cmp.r/m32.r32 'isa.x86::jz.rel32)
  ;; the target and the next address exchanged
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel32 :swap t :note ", exchanged")
  (brne-case :refuted 'isa.rop::br-ne32 'isa.x86::cmp.r/m32.r32 'isa.x86::jne.rel32 :swap t :note ", exchanged")
  ;; a comparison of another width
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::cmp.r/m32.r32 'isa.x86::jne.rel32)
  (brne-case :refuted 'isa.rop::br-ne32 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel32)
  ;; TEST compares with 0, not two registers
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::test.r/m64.r64 'isa.x86::jne.rel32)
  ;; the right next pc, but SUB changes the first register
  (brne-case :changes 'isa.rop::br-ne 'isa.x86::sub.r/m64.r64 'isa.x86::jne.rel32)
  ;; the reach: 8 bits of the displacement do not hold 32, and without the assumption 32 do not hold every target
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel8)
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel32 :assume nil :note ", any distance")
  (when *brne-wrong* (error "brne: ~D cases with another answer: ~S" (length *brne-wrong*) *brne-wrong*))
  (format t "~%brne: PASS~%"))
