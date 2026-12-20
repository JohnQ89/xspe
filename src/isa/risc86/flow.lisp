;;;; flow.lisp - AMD Zen RISC86 SpecOp (nop) and BrOp (jmp) encodings and semantics.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; SpecOp (#b000) and BrOp (#b001) layouts follow [ZENTOOL] ucode.h and
;;;; risc86.h:
;;;;   - nop (OPCLASS_SPEC #b000, type #xFF): canonical encoding 0x007F9C0000000000
;;;;     with size=3, sizemsb=1 ([ZENTOOL] test/expected_output.txt).
;;;;   - jmp (OPCLASS_BR   #b001, type #x05): branches microcode sequencer NPC to
;;;;     13-bit quad address (imm16 & #x1FFF) ([ZENTOOL] parse.c, disas.c).

(in-package :isa.risc86)

(defrisc86 nop +opclass-spec+ +op-nop+ t
  "No operation (SpecOp #b000, type #xFF; canonical 0x007F9C0000000000, [ZENTOOL])")

(definsn risc86 nop
  ".. 000 .... 11111111 ..............................................."
  (:asm "nop")
  (:doc "SpecOp NOP ([ZENTOOL] ucode.h, test/expected_output.txt)")
  nil)

(defrisc86 jmp +opclass-br+ +op-jmp+ t
  "Microcode branch to quad address imm16 (BrOp #b001, type #x05; [ZENTOOL])")

(definsn risc86 jmp
  ".. 001 .... 00000101 ............................... imm16:16"
  (:asm "jmp" imm16)
  (:doc "Microcode branch to target quad address imm16 ([ZENTOOL] parse.c, disas.c)")
  (setf (risc86-npc cpu) (logand imm16 #x1FFF)
        (risc86-branch-taken cpu) 1))
