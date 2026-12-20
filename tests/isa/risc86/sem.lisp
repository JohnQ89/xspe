;;;; sem.lisp - silicon-verified semantic tests for AMD Zen RISC86 ([ZENTOOL] regop.sh & stop.sh).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.risc86)

;; 1. ADD (.q, .w, .b, imm) - vectors directly from [ZENTOOL] test/regop.sh
(let ((cpu (mkcpu)))
  (risc86-set-r cpu +reg-rax+ #x4141414141414141)
  (run-uop cpu (risc86-enc-regop-imm +op-add+ +reg-rax+ +reg-rax+ #x123))
  (chk "add.imm" (risc86-get-r cpu +reg-rax+) #x4141414141414264)

  (risc86-set-r cpu +reg-rax+ #xFFFFFFFFFFFFFFFE)
  (risc86-set-r cpu +reg-rbx+ 2)
  (run-uop cpu (risc86-enc-regop +op-add+ +reg-rax+ +reg-rax+ +reg-rbx+ +sz-q+))
  (chk "add.q.wrap" (risc86-get-r cpu +reg-rax+) 0)

  ;; Sub-width .w and .b preserve upper destination bits ([ZENTOOL] test/regop.sh)
  (risc86-set-r cpu +reg-rax+ #xFFFFFFFFFFFFFFFE)
  (risc86-set-r cpu +reg-rbx+ 2)
  (run-uop cpu (risc86-enc-regop +op-add+ +reg-rax+ +reg-rax+ +reg-rbx+ +sz-w+))
  (chk "add.w.keephi" (risc86-get-r cpu +reg-rax+) #xFFFFFFFFFFFF0000)

  (risc86-set-r cpu +reg-rax+ #xFFFFFFFFFFFFFFFE)
  (risc86-set-r cpu +reg-rbx+ 2)
  (run-uop cpu (risc86-enc-regop +op-add+ +reg-rax+ +reg-rax+ +reg-rbx+ +sz-b+))
  (chk "add.b.keephi" (risc86-get-r cpu +reg-rax+) #xFFFFFFFFFFFFFF00)

  (risc86-set-r cpu +reg-rax+ #x4141414141414141)
  (run-uop cpu (risc86-enc-regop-imm +op-add+ +reg-rax+ +reg-rax+ #xAA +sz-b+))
  (chk "add.b.imm" (risc86-get-r cpu +reg-rax+) #x41414141414141EB))

;; 2. SUB, NADD (~arg1 + arg2), NSUB (~(arg2 - arg1)) - [ZENTOOL] test/regop.sh
(let ((cpu (mkcpu)))
  (risc86-set-r cpu +reg-rax+ #x5555555555555555)
  (risc86-set-r cpu +reg-rbx+ #xAAAAAAAAAAAAAAAA)
  (run-uop cpu (risc86-enc-regop +op-sub+ +reg-rax+ +reg-rax+ +reg-rbx+))
  (chk "sub.q" (risc86-get-r cpu +reg-rax+) #xAAAAAAAAAAAAAAAB)

  (risc86-set-r cpu +reg-rax+ #x4141414141414141)
  (risc86-set-r cpu +reg-rbx+ #x12345678)
  (run-uop cpu (risc86-enc-regop +op-nadd+ +reg-rax+ +reg-rax+ +reg-rbx+))
  (chk "nadd.ab" (risc86-get-r cpu +reg-rax+) #xBEBEBEBED0F31536)

  (risc86-set-r cpu +reg-rax+ #x4141414141414141)
  (risc86-set-r cpu +reg-rbx+ #x12345678)
  (run-uop cpu (risc86-enc-regop +op-nadd+ +reg-rax+ +reg-rbx+ +reg-rax+))
  (chk "nadd.ba" (risc86-get-r cpu +reg-rax+) #x414141412F0CEAC8)

  (risc86-set-r cpu +reg-rax+ #x4141414141414141)
  (run-uop cpu (risc86-enc-regop-imm +op-nadd+ +reg-rax+ +reg-rax+ #xAA +sz-b+))
  (chk "nadd.b.imm" (risc86-get-r cpu +reg-rax+) #x4141414141414168)

  (risc86-set-r cpu +reg-rax+ 10)
  (risc86-set-r cpu +reg-rbx+ 15)
  (run-uop cpu (risc86-enc-regop +op-nsub+ +reg-rax+ +reg-rax+ +reg-rbx+))
  (chk "nsub.10.15" (risc86-get-r cpu +reg-rax+) #xFFFFFFFFFFFFFFFA)

  (risc86-set-r cpu +reg-rax+ #xFFFFFFFFFFFFFFFB)
  (risc86-set-r cpu +reg-rbx+ 6)
  (run-uop cpu (risc86-enc-regop +op-nsub+ +reg-rax+ +reg-rbx+ +reg-rax+))
  (chk "nsub.ba" (risc86-get-r cpu +reg-rax+) #x0A))

;; 3. POPCNT, BSWAP, SHL, ROL, ROR, AND/OR/XOR, MOV, SBIT - [ZENTOOL] test/regop.sh
(let ((cpu (mkcpu)))
  (risc86-set-r cpu +reg-rax+ #x0123456789ABCDEF)
  (run-uop cpu (risc86-enc-regop +op-popcnt+ +reg-rax+ +reg-rax+ +reg-rax+))
  (chk "popcnt.q" (risc86-get-r cpu +reg-rax+) #x20)

  (risc86-set-r cpu +reg-rax+ #xFFFFFFFFFFFFFFFF)
  (run-uop cpu (risc86-enc-regop +op-popcnt+ +reg-rax+ +reg-rax+ +reg-rax+ +sz-w+))
  (chk "popcnt.w" (risc86-get-r cpu +reg-rax+) #xFFFFFFFFFFFF0010)

  (risc86-set-r cpu +reg-rax+ #x1234567890ABCDEF)
  (run-uop cpu (risc86-enc-regop +op-bswap+ +reg-rax+ +reg-rax+ +reg-rax+))
  (chk "bswap.q" (risc86-get-r cpu +reg-rax+) #xEFCDAB9078563412)

  (risc86-set-r cpu +reg-rax+ #xFF)
  (risc86-set-r cpu +reg-rbx+ 1)
  (run-uop cpu (risc86-enc-regop +op-shl+ +reg-rax+ +reg-rax+ +reg-rbx+))
  (chk "shl.q" (risc86-get-r cpu +reg-rax+) #x1FE)

  (risc86-set-r cpu +reg-rax+ 1)
  (run-uop cpu (risc86-enc-regop-imm +op-ror+ +reg-rax+ +reg-rax+ 1 +sz-q+ 1))
  (chk "ror.1" (risc86-get-r cpu +reg-rax+) #x8000000000000000)
  (chk "ror.1.cf" (if (/= (logand (risc86-rflags cpu) +fl-cf+) 0) 1 0) 1)
  (chk "ror.1.sf" (if (/= (logand (risc86-rflags cpu) +fl-sf+) 0) 1 0) 1)

  (risc86-set-r cpu +reg-rax+ #x4141414141414141)
  (run-uop cpu (risc86-enc-regop-imm +op-rol+ +reg-rax+ +reg-rax+ 4))
  (chk "rol.4" (risc86-get-r cpu +reg-rax+) #x1414141414141414)

  (risc86-set-r cpu +reg-rax+ #x4040404040404040)
  (risc86-set-r cpu +reg-rbx+ #x0101010101010101)
  (run-uop cpu (risc86-enc-regop +op-xor+ +reg-rax+ +reg-rax+ +reg-rbx+))
  (chk "xor.q" (risc86-get-r cpu +reg-rax+) #x4141414141414141)

  (risc86-set-r cpu +reg-rax+ #xFF00)
  (run-uop cpu (risc86-enc-regop-imm +op-or+ +reg-rax+ +reg-rax+ #x42))
  (chk "or.imm" (risc86-get-r cpu +reg-rax+) #xFF42)

  (risc86-set-r cpu +reg-rax+ #x4141414141414141)
  (risc86-set-r cpu +reg-rbx+ #xFEFEFEFEFEFEFEFE)
  (run-uop cpu (risc86-enc-regop +op-mov+ +reg-rax+ +reg-rbx+ +reg-rbx+))
  (chk "mov.reg" (risc86-get-r cpu +reg-rax+) #xFEFEFEFEFEFEFEFE)

  (run-uop cpu (risc86-enc-regop-imm +op-mov+ +reg-rax+ +reg-rax+ +msr-patch-level+))
  (chk "mov.imm" (risc86-get-r cpu +reg-rax+) +msr-patch-level+)

  (risc86-set-r cpu +reg-rax+ 0)
  (run-uop cpu (risc86-enc-regop-imm +op-sbit+ +reg-rax+ +reg-rax+ 7))
  (chk "sbit.7" (risc86-get-r cpu +reg-rax+) #x80))

;; 4. RFLAGS vs EFLAGS (ECF) and .ss synchronisation ([ZENTOOL] test/regop.sh & docs/status.md)
(let ((cpu (mkcpu)))
  ;; adc.sq with RFLAGS.CF=1 syncs CF -> ECF: 0xFFFF...FFFF + 0 + 1 = 0, CF=1, ZF=1
  (setf (risc86-rflags cpu) +fl-cf+
        (risc86-eflags cpu) 0)
  (risc86-set-r cpu +reg-rbx+ #xFFFFFFFFFFFFFFFF)
  (run-uop cpu (risc86-enc-regop-imm +op-adc+ +reg-rax+ +reg-rbx+ 0 +sz-q+ 1))
  (chk "adc.sq.cf1" (risc86-get-r cpu +reg-rax+) 0)
  (chk "adc.sq.zf"  (if (/= (logand (risc86-rflags cpu) +fl-zf+) 0) 1 0) 1)

  ;; adc.q (ss=0) does NOT copy RFLAGS.CF into ECF
  (setf (risc86-rflags cpu) +fl-cf+
        (risc86-eflags cpu) 0)
  (risc86-set-r cpu +reg-rbx+ #xFFFFFFFFFFFFFFFF)
  (run-uop cpu (risc86-enc-regop-imm +op-adc+ +reg-rax+ +reg-rbx+ 0 +sz-q+ 0))
  (chk "adc.q.nocf" (risc86-get-r cpu +reg-rax+) #xFFFFFFFFFFFFFFFF)

  ;; add.bs flags parity ([ZENTOOL] test/regop.sh post-Milan)
  (risc86-set-r cpu +reg-rax+ 1)
  (risc86-set-r cpu +reg-rbx+ #xFF)
  (run-uop cpu (risc86-enc-regop +op-add+ +reg-rax+ +reg-rax+ +reg-rbx+ +sz-b+ 1))
  (chk "add.bs.cf" (if (/= (logand (risc86-rflags cpu) +fl-cf+) 0) 1 0) 1)
  (chk "add.bs.zf" (if (/= (logand (risc86-rflags cpu) +fl-zf+) 0) 1 0) 1))

;; 5. Segmented LdStOps: ls, ms (MSR_AMD64_PATCH_LEVEL 0x262), ps, .p non-faulting ([ZENTOOL] test/stop.sh)
(let ((cpu (mkcpu)))
  ;; Linear memory ld.q and ld.d (32-bit zero-extended)
  (risc86-mem-w64 cpu #x100 #x5345435245543432)
  (risc86-set-r cpu +reg-rax+ #x100)
  (run-uop cpu (risc86-enc-ld +reg-rcx+ +seg-ls+ +reg-rax+ 0 0 0 +sz-q+))
  (chk "ld.q.ls" (risc86-get-r cpu +reg-rcx+) #x5345435245543432)
  (run-uop cpu (risc86-enc-ld +reg-rdx+ +seg-ls+ +reg-rax+ 0 0 0 +sz-d+))
  (chk "ld.d.ls.zext" (risc86-get-r cpu +reg-rdx+) #x0000000045543432)

  ;; Pure store ld.pq and ld.pd ([ZENTOOL] test/stop.sh)
  (risc86-set-r cpu +reg-rbx+ #x4142434445464748)
  (run-uop cpu (risc86-enc-st +seg-ls+ +reg-rax+ +reg-rbx+ 0 0 0 +sz-q+ 1))
  (chk "st.pq.ls" (risc86-mem-r64 cpu #x100) #x4142434445464748)
  (risc86-set-r cpu +reg-rbx+ #x4141414141414141)
  (run-uop cpu (risc86-enc-st +seg-ls+ +reg-rax+ +reg-rbx+ 0 0 0 +sz-d+ 1))
  (chk "st.pd.ls" (risc86-mem-r64 cpu #x100) #x4142434441414141)

  ;; Internal MS segment: write & read MSR_AMD64_PATCH_LEVEL (ms:0x262) via [rbx+0x62]
  (risc86-set-r cpu +reg-rax+ +msr-patch-level+)
  (risc86-set-r cpu +reg-rbx+ #x086001FF)
  (run-uop cpu (risc86-enc-st +seg-ms+ +reg-rax+ +reg-rbx+ 0 0 0 +sz-q+ 1))
  (risc86-set-r cpu +reg-rbx+ #x200)
  (run-uop cpu (risc86-enc-ld +reg-rcx+ +seg-ms+ +reg-rbx+ 0 #x62 0 +sz-d+))
  (chk "ld.d.ms.262" (risc86-get-r cpu +reg-rcx+) #x086001FF)

  ;; Physical memory segment ps
  (risc86-set-r cpu +reg-rax+ #x40)
  (risc86-set-r cpu +reg-rbx+ #xCAFEBABE12345678)
  (run-uop cpu (risc86-enc-st +seg-ps+ +reg-rax+ +reg-rbx+ 0 0 0 +sz-q+ 0))
  (run-uop cpu (risc86-enc-ld +reg-rdx+ +seg-ps+ +reg-rax+ 0 0 0 +sz-q+))
  (chk "ldst.ps" (risc86-get-r cpu +reg-rdx+) #xCAFEBABE12345678)

  ;; Faulting OPCLASS_ST vs non-faulting OPCLASS_STN (.p) out-of-range linear access
  (risc86-set-r cpu +reg-rax+ #x10000)
  (run-uop cpu (risc86-enc-st +seg-ls+ +reg-rax+ +reg-rbx+ 0 0 0 +sz-q+ 1))
  (chk "st.pure.nofault" (risc86-exc cpu) +exc-none+)
  (run-uop cpu (risc86-enc-st +seg-ls+ +reg-rax+ +reg-rbx+ 0 0 0 +sz-q+ 0))
  (chk "st.fault" (risc86-exc cpu) +exc-fault+)

  ;; Near-UINT64_MAX address must fault (not wrap (+ addr need) past bounds check)
  (setf (risc86-exc cpu) +exc-none+)
  (risc86-set-r cpu +reg-rax+ #xFFFFFFFFFFFFFFFC)
  (run-uop cpu (risc86-enc-ld +reg-rdx+ +seg-ls+ +reg-rax+ 0 0 0 +sz-q+))
  (chk "ld.ls.wrap.fault" (risc86-exc cpu) +exc-fault+)
  (setf (risc86-exc cpu) +exc-none+)
  (run-uop cpu (risc86-enc-st +seg-ps+ +reg-rax+ +reg-rbx+ 0 0 0 +sz-q+ 0))
  (chk "st.ps.wrap.fault" (risc86-exc cpu) +exc-fault+))

;; 6. VZEROUPPER, OpQuad sequencer (SEQ_RELATIVE, SEQ_ABSOLUTE, BrOp jmp), illegal refusal
(let ((cpu (mkcpu)))
  (dotimes (i 16) (setf (aref (risc86-ymm-upper cpu) i) #xAAAAAAAAAAAAAAAA))
  (run-uop cpu (risc86-enc-regop +op-vzu-32b+ 0 0 0))
  (chk "vzu32.lo" (aref (risc86-ymm-upper cpu) 7) 0)
  (chk "vzu32.hi" (aref (risc86-ymm-upper cpu) 8) #xAAAAAAAAAAAAAAAA)
  (run-uop cpu (risc86-enc-regop +op-vzu-64b+ 0 0 0))
  (chk "vzu64.hi" (aref (risc86-ymm-upper cpu) 15) 0)

  ;; Multi-quad sequence: quad 0 -> SEQ_RELATIVE(+2) -> quad 2 -> BrOp jmp 4 -> quad 4 -> halt
  (let ((nop (risc86-enc-nop)))
    (risc86-start cpu 0)
    (risc86-emit-quad cpu 0
                      (risc86-enc-regop-imm +op-mov+ +reg-rax+ +reg-rax+ 10)
                      nop nop nop
                      (risc86-enc-seq 2 +seq-relative+ 1))
    (risc86-emit-quad cpu 2
                      (risc86-enc-regop-imm +op-add+ +reg-rax+ +reg-rax+ 20)
                      (risc86-enc-jmp 4)
                      nop nop
                      0)
    (risc86-emit-quad cpu 4
                      (risc86-enc-regop-imm +op-add+ +reg-rax+ +reg-rax+ 12)
                      nop nop nop
                      (risc86-enc-seq 0 +seq-halt+ 0))
    (chk "quads.run" (risc86-run cpu 10) 3)
    (chk "quads.rax" (risc86-get-r cpu +reg-rax+) 42))

  ;; Illegal micro-op raises +exc-illegal+
  (risc86-start cpu 0)
  (run-uop cpu (risc86-enc-regop #x00 +reg-rax+ +reg-rbx+ +reg-rcx+))
  (chk "illegal.exc" (risc86-exc cpu) +exc-illegal+))

(summary "risc86_sem")
