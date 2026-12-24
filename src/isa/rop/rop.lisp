;;;; rop.lisp - the recompiler's own operations as an ISA: compare two registers and branch.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A recompiler writes operations of its own around a guest's plans (docs/rec.md, "The host layer"). Here each is
;;;; an instruction like a guest's, so that one body serves the solver, the proof and the tests. Its general
;;;; registers are the host registers that the emitter placed. Nothing encodes an operation at run time: the word
;;;; only names its operands and their widths.
;;;;
;;;; A branch's target is an operation of the same program. The offset names it; where the host's code for it lies
;;;; is the assembler's to know, so a proof takes the host's target and next address as free values
;;;; (tests/isel/brne.lisp).

(in-package :isa.rop)

(defisa rop :width 64 :endian :little :state rop-cpu
  :doc "the recompiler's own operations")

(defstruct (rop-cpu (:conc-name rop-cpu-))
  (r (make-array 32 :element-type 'u64 :initial-element 0) :type (simple-array u64 (32)))
  (pc 0 :type u64)
  (npc 0 :type u64))

(defregs rop-cpu
  (gpr :count 32 :width 64 :role :gpr :slot rop-cpu-r))

(defcontrol rop-cpu :pc (rop-cpu-pc cpu) :npc (rop-cpu-npc cpu)
  :addr-width 64 :insn-bytes 8 :rel-base :pc)

(definsn rop br-ne "00000011 ra:5 rb:5 00000000000000 off:32"
  (:asm "br.ne" ra rb (simm off))
  (:doc "on to the target when the two registers differ, else to the next operation")
  (when (/= (reg gpr ra) (reg gpr rb))
    (branch-to (pc-rel (sext 32 off)))))

(definsn rop br-ne32 "00000100 ra:5 rb:5 00000000000000 off:32"
  (:asm "br.ne32" ra rb (simm off))
  (:doc "on to the target when the low 32 bits of the two registers differ, else to the next operation")
  (when (/= (wrap 32 (reg gpr ra)) (wrap 32 (reg gpr rb)))
    (branch-to (pc-rel (sext 32 off)))))
