;;;; prog.lisp - AMD Zen RISC86 multi-quad microcode program (eval and lowered C99).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.risc86)

(defvar *cpu* (make-risc86-cpu))
(declaim (type risc86-cpu *cpu*))

(defun show-u64 (label v)
  (declare (type u64 v))
  (host-write-string label)
  (host-write-hex (logand (ash v -32) #xFFFFFFFF) 8)
  (host-write-hex (logand v #xFFFFFFFF) 8)
  (host-newline)
  0)

(defun run-patch-demo ()
  "Emulate the [ZENTOOL] docs/reference.md MSR_AMD64_PATCH_LEVEL write + linear/ALU pipeline."
  (risc86-start *cpu* 0)
  (risc86-mem-w64 *cpu* #x100 #x1234567890ABCDEF)
  (let ((nop (risc86-enc-nop)))
    (declare (type u64 nop))
    ;; Quad 0: mov rax, 0x262; mov rbx, 0x41; ld.p ms:[rax], rbx; mov rcx, 0x100 -> seq rel +1
    (risc86-emit-quad *cpu* 0
                      (risc86-enc-regop-imm +op-mov+ +reg-rax+ +reg-rax+ +msr-patch-level+)
                      (risc86-enc-regop-imm +op-mov+ +reg-rbx+ +reg-rbx+ #x41)
                      (risc86-enc-st +seg-ms+ +reg-rax+ +reg-rbx+ 0 0 0 +sz-q+ 1)
                      (risc86-enc-regop-imm +op-mov+ +reg-rcx+ +reg-rcx+ #x100)
                      (risc86-enc-seq 1 +seq-relative+ 1))
    ;; Quad 1: ld.q rdx, ls:[rcx]; bswap.q r8, rdx; popcnt.q r9, rdx; jmp 3
    (risc86-emit-quad *cpu* 1
                      (risc86-enc-ld +reg-rdx+ +seg-ls+ +reg-rcx+ 0 0 0 +sz-q+)
                      (risc86-enc-regop +op-bswap+ +reg-r8+ +reg-rdx+ +reg-rdx+)
                      (risc86-enc-regop +op-popcnt+ +reg-r9+ +reg-rdx+ +reg-rdx+)
                      (risc86-enc-jmp 3)
                      0)
    ;; Quad 3: nadd r10, rdx, r9; ld.q r11, ms:[rax]; ld.pq ls:[rcx+8], r8; nop -> halt
    (risc86-emit-quad *cpu* 3
                      (risc86-enc-regop +op-nadd+ +reg-r10+ +reg-rdx+ +reg-r9+)
                      (risc86-enc-ld +reg-r11+ +seg-ms+ +reg-rax+ 0 0 0 +sz-q+)
                      (risc86-enc-st +seg-ls+ +reg-rcx+ +reg-r8+ 0 8 0 +sz-q+ 1)
                      nop
                      (risc86-enc-seq 0 +seq-halt+ 0)))
  (risc86-run *cpu* 16)
  (show-u64 "msr.262=" (risc86-get-r *cpu* +reg-r11+))
  (show-u64 "bswap.r8=" (risc86-get-r *cpu* +reg-r8+))
  (show-u64 "pop.r9="   (risc86-get-r *cpu* +reg-r9+))
  (show-u64 "nadd.r10=" (risc86-get-r *cpu* +reg-r10+))
  (show-u64 "mem.108="  (risc86-mem-r64 *cpu* #x108))
  (show-u64 "cycles="   (risc86-cycles *cpu*))
  0)

(define-entry main "main" ()
  (run-patch-demo)
  0)
