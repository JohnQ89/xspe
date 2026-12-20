;;;; package.lisp - package definition for AMD Zen RISC86 microcode ISA.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(defpackage :isa.risc86
  (:use :cl :core)
  (:export
   ;; State & models
   #:risc86 #:risc86-cpu #:make-risc86-cpu
   #:risc86-r #:risc86-rflags #:risc86-eflags #:risc86-ymm-upper
   #:risc86-pc #:risc86-npc #:risc86-branch-taken
   #:risc86-quad-ops #:risc86-quad-seq
   #:risc86-mem #:risc86-phys
   #:risc86-ms-addr #:risc86-ms-val #:risc86-ms-count
   #:risc86-exc #:risc86-exc-arg #:risc86-stop #:risc86-cycles
   #:risc86-models

   ;; Register, flag, memory & MSR helpers
   #:risc86-get-r #:risc86-set-r
   #:risc86-mem-r8 #:risc86-mem-w8 #:risc86-mem-r32 #:risc86-mem-w32
   #:risc86-mem-r64 #:risc86-mem-w64
   #:risc86-phys-r32 #:risc86-phys-w32 #:risc86-phys-r64 #:risc86-phys-w64
   #:risc86-ms-read #:risc86-ms-write
   #:risc86-seg-read #:risc86-seg-write
   #:risc86-reset #:risc86-start

   ;; Declarative decoder, executor & OpQuad runner
   #:risc86-decode #:risc86-exec-uop #:risc86-illegal
   #:risc86-step-quad #:risc86-run

   ;; Encoders, unpackers & quad emitters
   #:risc86-enc-regop #:risc86-enc-regop-imm
   #:risc86-enc-ld #:risc86-enc-st
   #:risc86-enc-nop #:risc86-enc-jmp #:risc86-enc-seq
   #:risc86-emit-quad
   #:risc86-op-class #:risc86-reg-type #:risc86-reg-r0 #:risc86-reg-r1 #:risc86-reg-r2
   #:risc86-reg-imm16 #:risc86-reg-mode3 #:risc86-reg-ss #:risc86-reg-cc #:risc86-reg-size
   #:risc86-ldst-seg #:risc86-ldst-imm #:risc86-ldst-ldst #:risc86-ldst-op3
   #:risc86-seq-target #:risc86-seq-action #:risc86-seq-nodelay

   ;; Metadata & disassembly helpers
   #:*risc86-opcodes* #:defrisc86
   #:risc86-reg-name #:risc86-seg-name #:risc86-op-name #:risc86-size-suffix

   ;; True uop-level cost modeling & x86-64 -> RISC86 decomposition
   #:+pipe-none+ #:+pipe-alu+ #:+pipe-alu-rux+ #:+pipe-shift+
   #:+pipe-adc+ #:+pipe-br+ #:+pipe-ld+ #:+pipe-st+ #:+pipe-ms+
   #:+pmask-alu0+ #:+pmask-alu1+ #:+pmask-alu2+ #:+pmask-alu3+
   #:+pmask-alu4+ #:+pmask-alu5+
   #:+pmask-agu0+ #:+pmask-agu1+ #:+pmask-agu2+ #:+pmask-agu3+ #:+pmask-ms+
   #:risc86-cost-report #:make-risc86-cost-report
   #:r86c-quads #:r86c-uops #:r86c-crit-lat #:r86c-rtp-mcyc #:r86c-ss-syncs
   #:r86c-alu-uops #:r86c-rux-uops #:r86c-shift-uops #:r86c-adc-uops
   #:r86c-br-uops #:r86c-ld-uops #:r86c-st-uops #:r86c-ms-uops #:r86c-port-mask
   #:risc86-uop-active-p #:risc86-uop-pipe #:risc86-uop-lat #:risc86-pipe-port-mask
   #:risc86-analyze-quads #:risc86-port-mask-string
   #:*risc86-x86-decomps* #:defx86decomp #:risc86-decomp-find
   #:risc86-decomp-analyze #:risc86-decomp-cost-entry #:risc86-decomp-compare-znver

   ;; Architectural constants
   #:+exc-none+ #:+exc-illegal+ #:+exc-fault+ #:+exc-halt+ #:+exc-unimplemented+
   #:+opclass-spec+ #:+opclass-br+ #:+opclass-ld+
   #:+opclass-stn+ #:+opclass-st+ #:+opclass-regx+ #:+opclass-reg+
   #:+op-nsub+ #:+op-and+ #:+op-shl+ #:+op-bll+ #:+op-rol+ #:+op-rlc+
   #:+op-rrd+ #:+op-src+ #:+op-shr+ #:+op-ror+ #:+op-rrc+ #:+op-srd+
   #:+op-sub+ #:+op-sbb+ #:+op-nadd+ #:+op-add2+ #:+op-adc+ #:+op-add3+ #:+op-add+
   #:+op-vzu-64b+ #:+op-popcnt+ #:+op-sbit+ #:+op-vzu-32b+
   #:+op-mov2+ #:+op-mov+ #:+op-bswap+ #:+op-xor+ #:+op-or+
   #:+op-ld+ #:+op-st+ #:+op-nop+ #:+op-jmp+ #:+op-sreg+
   #:+seg-vs+ #:+seg-ms+ #:+seg-ls+ #:+seg-ps+
   #:+sz-b+ #:+sz-w+ #:+sz-d+ #:+sz-q+
   #:+seq-relative+ #:+seq-absolute+ #:+seq-halt+
   #:+fl-cf+ #:+fl-pf+ #:+fl-af+ #:+fl-zf+ #:+fl-sf+ #:+fl-of+
   #:+reg-rax+ #:+reg-rcx+ #:+reg-rdx+ #:+reg-rbx+
   #:+reg-rsp+ #:+reg-rbp+ #:+reg-rsi+ #:+reg-rdi+
   #:+reg-r8+ #:+reg-r9+ #:+reg-r10+ #:+reg-r11+
   #:+reg-r12+ #:+reg-r13+ #:+reg-r14+ #:+reg-r15+
   #:+msr-patch-level+))
