;;;; enc.lisp - encoding, bitfield unpack and DEFINSN decoder tests for AMD RISC86.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.risc86)

;; Model registration
(chk "model.zen2" (not (null (member 'zen2 (risc86-models)))) t)

;; Golden 64-bit encoding checks against [ZENTOOL] test/expected_output.txt & ucode.h
;; mcas "add rax, rbx, rcx" -> 0x382F9C184E200000
(let ((w (risc86-enc-regop +op-add+ +reg-rax+ +reg-rbx+ +reg-rcx+)))
  (chk "gold.add"     w #x382F9C184E200000)
  (chk "add.class"    (risc86-op-class w) +opclass-reg+)
  (chk "add.type"     (risc86-reg-type w) +op-add+)
  (chk "add.r2"       (risc86-reg-r2 w)   +reg-rax+)
  (chk "add.r1"       (risc86-reg-r1 w)   +reg-rbx+)
  (chk "add.r0"       (risc86-reg-r0 w)   +reg-rcx+)
  (chk "add.size"     (risc86-reg-size w) +sz-q+)
  (chk "add.mode3"    (risc86-reg-mode3 w) 0)
  (chk "add.decode"   (>= (risc86-decode w) 0) t))

;; mcas "nop" -> 0x007F9C0000000000
(let ((w (risc86-enc-nop)))
  (chk "gold.nop"     w #x007F9C0000000000)
  (chk "nop.class"    (risc86-op-class w) +opclass-spec+)
  (chk "nop.type"     (risc86-reg-type w) +op-nop+)
  (chk "nop.decode"   (>= (risc86-decode w) 0) t))

;; mcop 382E9C1110E00000 -> adc reg2, reg4, reg7
(let ((w (risc86-enc-regop +op-adc+ 2 4 7)))
  (chk "gold.adc"     w #x382E9C1110E00000)
  (chk "adc.decode"   (>= (risc86-decode w) 0) t))

;; RegOp immediate + ss + rux (.x) encoding
(let ((w (risc86-enc-regop-imm +op-add+ +reg-rax+ +reg-rbx+ #x123 +sz-q+ 1 1 1)))
  (chk "imm.class"    (risc86-op-class w) +opclass-regx+)
  (chk "imm.mode3"    (risc86-reg-mode3 w) 1)
  (chk "imm.imm16"    (risc86-reg-imm16 w) #x123)
  (chk "imm.ss"       (risc86-reg-ss w) 1)
  (chk "imm.cc"       (risc86-reg-cc w) #xF)
  (chk "imm.decode"   (>= (risc86-decode w) 0) t))

;; LdStOp golden encodings ([ZENTOOL] ucode.h / parse.c)
;; ld.q rax, ms:[rbx+0x62] -> 0x286F3C384C009462
(let ((w (risc86-enc-ld +reg-rax+ +seg-ms+ +reg-rbx+ 0 #x62 0 +sz-q+)))
  (chk "gold.ld.ms"   w #x286F3C384C009462)
  (chk "ld.class"     (risc86-op-class w) +opclass-st+)
  (chk "ld.seg"       (risc86-ldst-seg w) +seg-ms+)
  (chk "ld.imm"       (risc86-ldst-imm w) #x62)
  (chk "ld.ldst"      (risc86-ldst-ldst w) 1)
  (chk "ld.op3"       (risc86-ldst-op3 w) 1)
  (chk "ld.decode"    (>= (risc86-decode w) 0) t))

;; ld.pq [rax], rbx -> 0x204BDC39C0009800 (non-faulting OPCLASS_STN)
(let ((w (risc86-enc-st +seg-ls+ +reg-rax+ +reg-rbx+ 0 0 0 +sz-q+ 1)))
  (chk "gold.st.pure" w #x204BDC39C0009800)
  (chk "st.class"     (risc86-op-class w) +opclass-stn+)
  (chk "st.ldst"      (risc86-ldst-ldst w) 0)
  (chk "st.decode"    (>= (risc86-decode w) 0) t))

;; OPCLASS_LD decode check
(let ((w (risc86-enc-ld +reg-rax+ +seg-ls+ +reg-rbp+ 0 8 0 +sz-q+ +opclass-ld+)))
  (chk "ldop.class"   (risc86-op-class w) +opclass-ld+)
  (chk "ldop.decode"  (>= (risc86-decode w) 0) t))

;; BrOp golden encoding: jmp 0x123 -> 0x0802801000000123
(let ((w (risc86-enc-jmp #x123)))
  (chk "gold.jmp"     w #x0802801000000123)
  (chk "jmp.class"    (risc86-op-class w) +opclass-br+)
  (chk "jmp.imm16"    (risc86-reg-imm16 w) #x123)
  (chk "jmp.decode"   (>= (risc86-decode w) 0) t))

;; Sequence word pack/unpack ([ZENTOOL] ucode.h seqword_t)
(let ((s1 (risc86-enc-seq 1 +seq-relative+ 1))
      (s2 (risc86-enc-seq #x42 +seq-absolute+ 0)))
  (chk "seq1.target"  (risc86-seq-target s1) 1)
  (chk "seq1.action"  (risc86-seq-action s1) +seq-relative+)
  (chk "seq1.nodelay" (risc86-seq-nodelay s1) 1)
  (chk "seq2.target"  (risc86-seq-target s2) #x42)
  (chk "seq2.action"  (risc86-seq-action s2) +seq-absolute+)
  (chk "seq2.nodelay" (risc86-seq-nodelay s2) 0))

;; All 28 RegOp opcodes decode cleanly (distinct non-negative indices)
(let ((ops (list +op-nsub+ +op-and+ +op-shl+ +op-bll+ +op-rol+ +op-rlc+
                 +op-rrd+ +op-src+ +op-shr+ +op-ror+ +op-rrc+ +op-srd+
                 +op-sub+ +op-sbb+ +op-nadd+ +op-add2+ +op-adc+ +op-add3+ +op-add+
                 +op-vzu-64b+ +op-popcnt+ +op-sbit+ +op-vzu-32b+
                 +op-mov2+ +op-mov+ +op-bswap+ +op-xor+ +op-or+))
      (ok 0))
  (dolist (op ops)
    (when (and (>= (risc86-decode (risc86-enc-regop op +reg-rax+ +reg-rbx+ +reg-rcx+)) 0)
               (>= (risc86-decode (risc86-enc-regop op +reg-rax+ +reg-rbx+ +reg-rcx+ +sz-q+ 0 1)) 0))
      (incf ok)))
  (chk "all.28.regops" ok 28))

;; Illegal opcode returns -1 from decoder
(chk "decode.illegal" (risc86-decode (risc86-enc-regop #x00 +reg-rax+ +reg-rbx+ +reg-rcx+)) -1)

;; Disassembly symbol helpers ([ZENTOOL] risc86.c)
(chk "dis.rax"  (risc86-reg-name +reg-rax+) "rax")
(chk "dis.r15"  (risc86-reg-name +reg-r15+) "r15")
(chk "dis.reg3" (risc86-reg-name 3) "reg3")
(chk "dis.ms"   (risc86-seg-name +seg-ms+) "ms")
(chk "dis.ls"   (risc86-seg-name +seg-ls+) "ls")
(chk "dis.ps"   (risc86-seg-name +seg-ps+) "ps")
(chk "dis.op"   (risc86-op-name +opclass-reg+ +op-nadd+) "nadd")
(chk "dis.sz"   (risc86-size-suffix +sz-w+) "w")

(summary "risc86_enc")
