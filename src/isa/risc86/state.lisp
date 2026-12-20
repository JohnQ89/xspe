;;;; state.lisp - architectural state of the AMD Zen RISC86 microcode ISA.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Modelled after [ZENTOOL] (Google Security Research EntrySign, Apache-2.0),
;;;; [AOHPM] (Shriver & Smith 1998, Table 3.4 & Ch. 2-3), [BOCHUM-UCODE]
;;;; (Koppe et al., USENIX Security 2017) and [US6336178B1]:
;;;;   - 64-bit little-endian micro-ops (union BaseOp, [ZENTOOL] ucode.h) packed
;;;;     into 4-op OpQuads + a 32-bit sequence word (struct ucodeops).
;;;;   - 32 x 64-bit micro-registers (r0..r15 environment/scratch substitutions,
;;;;     r16..r31 architectural x86-64 GPRs rax..r15; [ZENTOOL] risc86.h).
;;;;   - Dual flag state: architectural RFLAGS and microcode emulated flags
;;;;     (EFLAGS/ECF), synchronised when RegOp.ss = 1 ([ZENTOOL] docs/status.md,
;;;;     test/regop.sh).
;;;;   - Segmented load/store address spaces: ls (linear virtual, 6), ms (MSR /
;;;;     internal machine state, 5; e.g. ms:0x262 MSR_AMD64_PATCH_LEVEL),
;;;;     ps (physical RAM, 9), vs (virtual/auxiliary, 0) ([ZENTOOL] risc86.h,
;;;;     docs/reference.md).

(in-package :isa.risc86)

(defisa risc86 :width 64 :endian :little :state risc86-cpu
  :doc "AMD Zen RISC86 internal microcode ISA (64-bit uops in 4-op OpQuads + 32-bit seqword; [ZENTOOL], [AOHPM])")

;;; ---- Exceptions ---------------------------------------------------------------------------

(defconstant +exc-none+          0)
(defconstant +exc-illegal+       1)
(defconstant +exc-fault+         2)
(defconstant +exc-halt+          3)
(defconstant +exc-unimplemented+ 4)

;;; ---- OpClass (bits 61:59, [AOHPM] Table 3.4 & [ZENTOOL] risc86.h) -------------------------

(defconstant +opclass-spec+ #b000)  ; SpecOp: not issued to an execution unit
(defconstant +opclass-br+   #b001)  ; BrOp: microcode branch ([ZENTOOL] risc86.h)
(defconstant +opclass-ld+   #b010)  ; LdOp: issued to Load Unit
(defconstant +opclass-stn+  #b100)  ; StOp (non-faulting / pure, .p suffix)
(defconstant +opclass-st+   #b101)  ; StOp (may reference memory / fault)
(defconstant +opclass-regx+ #b110)  ; RegOp restricted to RUX (.x suffix)
(defconstant +opclass-reg+  #b111)  ; RegOp issued to RUX or RUY

;;; ---- RegOp opcodes (bits 54:47, [ZENTOOL] risc86.h) ---------------------------------------

(defconstant +op-nsub+    #x19)     ; ~(src2 - src1)
(defconstant +op-and+     #x30)     ; src1 & src2
(defconstant +op-shl+     #x40)     ; src1 << count
(defconstant +op-bll+     #x41)     ; bit-level / double-width shift left (unverified)
(defconstant +op-rol+     #x42)     ; rotate left
(defconstant +op-rlc+     #x44)     ; rotate left through carry (ECF)
(defconstant +op-rrd+     #x46)     ; rotate right double / arithmetic (unverified)
(defconstant +op-src+     #x47)     ; shift left with carry (ECF)
(defconstant +op-shr+     #x48)     ; logical shift right
(defconstant +op-ror+     #x4A)     ; rotate right
(defconstant +op-rrc+     #x4C)     ; rotate right through carry (ECF)
(defconstant +op-srd+     #x4F)     ; arithmetic shift right / double (unverified)
(defconstant +op-sub+     #x50)     ; src1 - src2
(defconstant +op-sbb+     #x52)     ; src1 - src2 - ECF
(defconstant +op-nadd+    #x55)     ; (~src1) + src2
(defconstant +op-add2+    #x5C)     ; add variant 2
(defconstant +op-adc+     #x5D)     ; src1 + src2 + ECF
(defconstant +op-add3+    #x5E)     ; add variant 3
(defconstant +op-add+     #x5F)     ; src1 + src2
(defconstant +op-vzu-64b+ #x6F)     ; vzeroupper (64-bit mode)
(defconstant +op-popcnt+  #x70)     ; population count
(defconstant +op-sbit+    #x72)     ; set bit
(defconstant +op-vzu-32b+ #x7F)     ; vzeroupper (32-bit mode)
(defconstant +op-mov2+    #x93)     ; move variant 2
(defconstant +op-mov+     #xA0)     ; move
(defconstant +op-bswap+   #xA9)     ; byte swap
(defconstant +op-xor+     #xB5)     ; src1 ^ src2
(defconstant +op-or+      #xBE)     ; src1 | src2

;;; ---- LdStOp, SpecOp, BrOp, SRegOp opcodes ([ZENTOOL] risc86.h) ----------------------------

(defconstant +op-ld+   #x00)
(defconstant +op-st+   #x00)
(defconstant +op-nop+  #xFF)
(defconstant +op-jmp+  #x05)
(defconstant +op-sreg+ #xA0)

;;; ---- Segments (bits 13:10 of LdStOp, [ZENTOOL] risc86.h & [US6336178B1]) ------------------

(defconstant +seg-vs+ #b0000)       ; virtual / auxiliary segment
(defconstant +seg-ms+ #b0101)       ; MSR / internal machine-state space
(defconstant +seg-ls+ #b0110)       ; linear virtual address space
(defconstant +seg-ps+ #b1001)       ; physical RAM

;;; ---- Operand sizes (bits 43:42, width = 8 << size) ----------------------------------------

(defconstant +sz-b+ 0)              ; 8-bit  (.b)
(defconstant +sz-w+ 1)              ; 16-bit (.w)
(defconstant +sz-d+ 2)              ; 32-bit (.d)
(defconstant +sz-q+ 3)              ; 64-bit (.q, default)

;;; ---- Sequence word actions (seq[19:16], [ZENTOOL] ucode.h) --------------------------------

(defconstant +seq-relative+ 0)      ; advance to pc + target
(defconstant +seq-absolute+ 2)      ; jump to ROM/Patch quad target
(defconstant +seq-halt+     15)     ; end microcode sequence cleanly

;;; ---- RFLAGS / EFLAGS bits -----------------------------------------------------------------

(defconstant +fl-cf+ #x001)
(defconstant +fl-pf+ #x004)
(defconstant +fl-af+ #x010)
(defconstant +fl-zf+ #x040)
(defconstant +fl-sf+ #x080)
(defconstant +fl-of+ #x800)
(defconstant +fl-arith-mask+ #x8D5) ; CF | PF | AF | ZF | SF | OF

;;; ---- Micro-register indices ([ZENTOOL] risc86.h: 0..15 env/temp, 16..31 x86-64 GPRs) ------

(defconstant +reg-rax+ 16)
(defconstant +reg-rcx+ 17)
(defconstant +reg-rdx+ 18)
(defconstant +reg-rbx+ 19)
(defconstant +reg-rsp+ 20)
(defconstant +reg-rbp+ 21)
(defconstant +reg-rsi+ 22)
(defconstant +reg-rdi+ 23)
(defconstant +reg-r8+  24)
(defconstant +reg-r9+  25)
(defconstant +reg-r10+ 26)
(defconstant +reg-r11+ 27)
(defconstant +reg-r12+ 28)
(defconstant +reg-r13+ 29)
(defconstant +reg-r14+ 30)
(defconstant +reg-r15+ 31)

;;; ---- Known internal MS addresses ([ZENTOOL] docs/reference.md) ----------------------------

(defconstant +msr-patch-level+ #x262)

;;; ---- Static array bounds ------------------------------------------------------------------

(defconstant +risc86-max-quads+ 256)
(defconstant +risc86-quad-uops+ 1024) ; 256 quads * 4 uops
(defconstant +risc86-mem-size+  8192)
(defconstant +risc86-phys-size+ 4096)
(defconstant +risc86-ms-max+    64)

;;; ---- CPU state struct ---------------------------------------------------------------------

(defstruct (risc86-cpu (:conc-name risc86-))
  (r            (make-array 32 :element-type 'u64 :initial-element 0)
                :type (simple-array u64 (32)))
  (rflags       0 :type u64)
  (eflags       0 :type u64)
  (ymm-upper    (make-array 16 :element-type 'u64 :initial-element 0)
                :type (simple-array u64 (16)))
  (pc           0 :type u32)
  (npc          0 :type u32)
  (branch-taken 0 :type u8)
  (quad-ops     (make-array +risc86-quad-uops+ :element-type 'u64 :initial-element 0)
                :type (simple-array u64 (1024)))
  (quad-seq     (make-array +risc86-max-quads+ :element-type 'u32 :initial-element 0)
                :type (simple-array u32 (256)))
  (mem          (make-array +risc86-mem-size+ :element-type 'u8 :initial-element 0)
                :type (simple-array u8 (8192)))
  (phys         (make-array +risc86-phys-size+ :element-type 'u8 :initial-element 0)
                :type (simple-array u8 (4096)))
  (ms-addr      (make-array +risc86-ms-max+ :element-type 'u32 :initial-element 0)
                :type (simple-array u32 (64)))
  (ms-val       (make-array +risc86-ms-max+ :element-type 'u64 :initial-element 0)
                :type (simple-array u64 (64)))
  (ms-count     0 :type u8)
  (exc          0 :type u8)
  (exc-arg      0 :type u64)
  (stop         0 :type u8)
  (cycles       0 :type u64))

;;; ---- Normalised core declarations (docs/norm.md) ------------------------------------------

(defregs risc86-cpu
  (gpr :count 32 :width 64 :role :gpr :slot risc86-r))

(defexceptions risc86-cpu :place (risc86-exc cpu)
  :kinds ((:illegal       +exc-illegal+)
          (:fault         +exc-fault+)
          (:halt          +exc-halt+)
          (:unimplemented +exc-unimplemented+)))

(defcontrol risc86-cpu :pc (risc86-pc cpu) :npc (risc86-npc cpu)
  :addr-width 32 :insn-bytes 8 :rel-base :pc)

(defmem risc86-cpu :order :le :addr-width 64)

;;; ---- Register, width and flag helpers -----------------------------------------------------

(defun risc86-get-r (cpu idx)
  "Read 64-bit micro-register IDX (0..31)."
  (declare (type risc86-cpu cpu) (type u8 idx))
  (aref (risc86-r cpu) (logand idx 31)))

(defun risc86-set-r (cpu idx val)
  "Write 64-bit value VAL to micro-register IDX (0..31)."
  (declare (type risc86-cpu cpu) (type u8 idx) (type u64 val))
  (setf (aref (risc86-r cpu) (logand idx 31)) (wrap 64 val))
  0)

(defun risc86-size-bits (sz)
  "Operand bit width for 2-bit SIZE field (0->8, 1->16, 2->32, 3->64)."
  (declare (type u8 sz))
  (case (logand sz 3)
    (0 8)
    (1 16)
    (2 32)
    (t 64)))

(defun risc86-size-mask (sz)
  "Bit mask for 2-bit SIZE field."
  (declare (type u8 sz))
  (case (logand sz 3)
    (0 #xFF)
    (1 #xFFFF)
    (2 #xFFFFFFFF)
    (t #xFFFFFFFFFFFFFFFF)))

(defun risc86-merge-dest (old val sz)
  "Merge sized RegOp result VAL into OLD destination register.
Per [ZENTOOL] test/regop.sh, 8-bit (.b) and 16-bit (.w) RegOps preserve the
upper bits of the destination register, 32-bit (.d) zero-extends to 64 bits,
and 64-bit (.q) writes all 64 bits."
  (declare (type u64 old val) (type u8 sz))
  (case (logand sz 3)
    (0 (logior (logand old #xFFFFFFFFFFFFFF00) (logand val #xFF)))
    (1 (logior (logand old #xFFFFFFFFFFFF0000) (logand val #xFFFF)))
    (2 (logand val #xFFFFFFFF))
    (t (wrap 64 val))))

(defun risc86-imm-val (imm16 isig)
  "Decode 16-bit immediate IMM16: sign-extended to 64 bits when ISIG=1, else zero-extended."
  (declare (type u64 imm16) (type u8 isig))
  (let ((v (logand imm16 #xFFFF)))
    (declare (type u64 v))
    (if (and (/= isig 0) (/= (logand v #x8000) 0))
        (logior v #xFFFFFFFFFFFF0000)
        v)))

(defun risc86-parity-bit (v)
  "x86 even-parity flag (PF, bit 2) of low 8 bits of V."
  (declare (type u64 v))
  (if (= (logand (popcnt 8 (logand v #xFF)) 1) 0) +fl-pf+ 0))

(defun risc86-in-cf (cpu ss)
  "Return carry input (0 or 1) for carry-consuming RegOps (adc/sbb/rlc/rrc/src).
Per [ZENTOOL] docs/status.md and test/regop.sh, ss=1 synchronises CF from
architectural RFLAGS into ECF; ss=0 reads microcode EFLAGS.ECF directly."
  (declare (type risc86-cpu cpu) (type u8 ss))
  (let ((src (if (/= ss 0) (risc86-rflags cpu) (risc86-eflags cpu))))
    (declare (type u64 src))
    (if (/= (logand src +fl-cf+) 0) 1 0)))

(defun risc86-update-flags (cpu sz res cf of af ss)
  "Update microcode EFLAGS and, when SS=1, synchronise architectural RFLAGS."
  (declare (type risc86-cpu cpu) (type u8 sz cf of af ss) (type u64 res))
  (let* ((mask (risc86-size-mask sz))
         (bits (risc86-size-bits sz))
         (r (logand res mask))
         (zf (if (= r 0) +fl-zf+ 0))
         (sf (if (/= (logand r (ash 1 (- bits 1))) 0) +fl-sf+ 0))
         (pf (risc86-parity-bit r))
         (fl (logior (if (/= cf 0) +fl-cf+ 0)
                     pf
                     (if (/= af 0) +fl-af+ 0)
                     zf
                     sf
                     (if (/= of 0) +fl-of+ 0))))
    (declare (type u64 mask r zf sf pf fl) (type u8 bits))
    (setf (risc86-eflags cpu)
          (logior (logand (risc86-eflags cpu) (logxor #xFFFFFFFFFFFFFFFF +fl-arith-mask+)) fl))
    (when (/= ss 0)
      (setf (risc86-rflags cpu)
            (logior (logand (risc86-rflags cpu) (logxor #xFFFFFFFFFFFFFFFF +fl-arith-mask+)) fl))))
  0)

;;; ---- Little-endian linear & physical memory helpers ---------------------------------------

(defun risc86-mem-r8 (cpu addr)
  (declare (type risc86-cpu cpu) (type u64 addr))
  (aref (risc86-mem cpu) (logand addr (1- +risc86-mem-size+))))

(defun risc86-mem-w8 (cpu addr val)
  (declare (type risc86-cpu cpu) (type u64 addr) (type u8 val))
  (setf (aref (risc86-mem cpu) (logand addr (1- +risc86-mem-size+))) val)
  0)

(defun risc86-mem-r32 (cpu addr)
  (declare (type risc86-cpu cpu) (type u64 addr))
  (let ((b0 (risc86-mem-r8 cpu addr))
        (b1 (risc86-mem-r8 cpu (+ addr 1)))
        (b2 (risc86-mem-r8 cpu (+ addr 2)))
        (b3 (risc86-mem-r8 cpu (+ addr 3))))
    (declare (type u64 b0 b1 b2 b3))
    (logior b0 (ash b1 8) (ash b2 16) (ash b3 24))))

(defun risc86-mem-w32 (cpu addr val)
  (declare (type risc86-cpu cpu) (type u64 addr val))
  (risc86-mem-w8 cpu addr       (logand val #xFF))
  (risc86-mem-w8 cpu (+ addr 1) (logand (ash val -8) #xFF))
  (risc86-mem-w8 cpu (+ addr 2) (logand (ash val -16) #xFF))
  (risc86-mem-w8 cpu (+ addr 3) (logand (ash val -24) #xFF))
  0)

(defun risc86-mem-r64 (cpu addr)
  (declare (type risc86-cpu cpu) (type u64 addr))
  (logior (risc86-mem-r32 cpu addr)
          (ash (risc86-mem-r32 cpu (+ addr 4)) 32)))

(defun risc86-mem-w64 (cpu addr val)
  (declare (type risc86-cpu cpu) (type u64 addr val))
  (risc86-mem-w32 cpu addr (logand val #xFFFFFFFF))
  (risc86-mem-w32 cpu (+ addr 4) (logand (ash val -32) #xFFFFFFFF))
  0)

(defun risc86-phys-r8 (cpu addr)
  (declare (type risc86-cpu cpu) (type u64 addr))
  (aref (risc86-phys cpu) (logand addr (1- +risc86-phys-size+))))

(defun risc86-phys-w8 (cpu addr val)
  (declare (type risc86-cpu cpu) (type u64 addr) (type u8 val))
  (setf (aref (risc86-phys cpu) (logand addr (1- +risc86-phys-size+))) val)
  0)

(defun risc86-phys-r32 (cpu addr)
  (declare (type risc86-cpu cpu) (type u64 addr))
  (let ((b0 (risc86-phys-r8 cpu addr))
        (b1 (risc86-phys-r8 cpu (+ addr 1)))
        (b2 (risc86-phys-r8 cpu (+ addr 2)))
        (b3 (risc86-phys-r8 cpu (+ addr 3))))
    (declare (type u64 b0 b1 b2 b3))
    (logior b0 (ash b1 8) (ash b2 16) (ash b3 24))))

(defun risc86-phys-w32 (cpu addr val)
  (declare (type risc86-cpu cpu) (type u64 addr val))
  (risc86-phys-w8 cpu addr       (logand val #xFF))
  (risc86-phys-w8 cpu (+ addr 1) (logand (ash val -8) #xFF))
  (risc86-phys-w8 cpu (+ addr 2) (logand (ash val -16) #xFF))
  (risc86-phys-w8 cpu (+ addr 3) (logand (ash val -24) #xFF))
  0)

(defun risc86-phys-r64 (cpu addr)
  (declare (type risc86-cpu cpu) (type u64 addr))
  (logior (risc86-phys-r32 cpu addr)
          (ash (risc86-phys-r32 cpu (+ addr 4)) 32)))

(defun risc86-phys-w64 (cpu addr val)
  (declare (type risc86-cpu cpu) (type u64 addr val))
  (risc86-phys-w32 cpu addr (logand val #xFFFFFFFF))
  (risc86-phys-w32 cpu (+ addr 4) (logand (ash val -32) #xFFFFFFFF))
  0)

;;; ---- Internal MS (MSR / machine-state) space ([ZENTOOL] docs/reference.md) ----------------

(defun risc86-ms-read (cpu addr)
  "Read 64-bit value from internal MS address ADDR (0 if unset)."
  (declare (type risc86-cpu cpu) (type u32 addr))
  (let ((n (risc86-ms-count cpu))
        (addrs (risc86-ms-addr cpu))
        (vals (risc86-ms-val cpu)))
    (declare (type u8 n))
    (dotimes (i n)
      (when (= (aref addrs i) addr)
        (return-from risc86-ms-read (aref vals i)))))
  0)

(defun risc86-ms-write (cpu addr val)
  "Write 64-bit VAL to internal MS address ADDR (e.g. ms:0x262 MSR_AMD64_PATCH_LEVEL)."
  (declare (type risc86-cpu cpu) (type u32 addr) (type u64 val))
  (let ((n (risc86-ms-count cpu))
        (addrs (risc86-ms-addr cpu))
        (vals (risc86-ms-val cpu)))
    (declare (type u8 n))
    (dotimes (i n)
      (when (= (aref addrs i) addr)
        (setf (aref vals i) (wrap 64 val))
        (return-from risc86-ms-write 0)))
    (when (< n +risc86-ms-max+)
      (setf (aref addrs n) addr
            (aref vals n) (wrap 64 val)
            (risc86-ms-count cpu) (+ n 1))))
  0)

;;; ---- Segmented LdStOp read/write dispatch -------------------------------------------------

(defun risc86-seg-read (cpu seg addr width-q non-faulting)
  "Read 32-bit (WIDTH-Q=0, zero-extended) or 64-bit (WIDTH-Q=1) from segment SEG at ADDR."
  (declare (type risc86-cpu cpu) (type u8 seg width-q non-faulting) (type u64 addr))
  (cond
    ((= seg +seg-ms+)
     (let ((v (risc86-ms-read cpu (logand addr #xFFFFFFFF))))
       (declare (type u64 v))
       (if (/= width-q 0) v (logand v #xFFFFFFFF))))
    ((or (= seg +seg-ls+) (= seg +seg-vs+))
     (let ((need (if (/= width-q 0) 8 4)))
       (declare (type u64 need))
       (if (> (+ addr need) +risc86-mem-size+)
           (progn
             (when (= non-faulting 0)
               (setf (risc86-exc cpu) +exc-fault+
                     (risc86-exc-arg cpu) addr))
             0)
           (if (/= width-q 0) (risc86-mem-r64 cpu addr) (risc86-mem-r32 cpu addr)))))
    ((= seg +seg-ps+)
     (let ((need (if (/= width-q 0) 8 4)))
       (declare (type u64 need))
       (if (> (+ addr need) +risc86-phys-size+)
           (progn
             (when (= non-faulting 0)
               (setf (risc86-exc cpu) +exc-fault+
                     (risc86-exc-arg cpu) addr))
             0)
           (if (/= width-q 0) (risc86-phys-r64 cpu addr) (risc86-phys-r32 cpu addr)))))
    (t
     (when (= non-faulting 0)
       (setf (risc86-exc cpu) +exc-unimplemented+
             (risc86-exc-arg cpu) seg))
     0)))

(defun risc86-seg-write (cpu seg addr val width-q non-faulting)
  "Write 32-bit (WIDTH-Q=0) or 64-bit (WIDTH-Q=1) VAL to segment SEG at ADDR."
  (declare (type risc86-cpu cpu) (type u8 seg width-q non-faulting) (type u64 addr val))
  (cond
    ((= seg +seg-ms+)
     (let ((wval (if (/= width-q 0) (wrap 64 val) (logand val #xFFFFFFFF))))
       (declare (type u64 wval))
       (risc86-ms-write cpu (logand addr #xFFFFFFFF) wval)))
    ((or (= seg +seg-ls+) (= seg +seg-vs+))
     (let ((need (if (/= width-q 0) 8 4)))
       (declare (type u64 need))
       (if (> (+ addr need) +risc86-mem-size+)
           (when (= non-faulting 0)
             (setf (risc86-exc cpu) +exc-fault+
                   (risc86-exc-arg cpu) addr))
           (if (/= width-q 0)
               (risc86-mem-w64 cpu addr val)
               (risc86-mem-w32 cpu addr val)))))
    ((= seg +seg-ps+)
     (let ((need (if (/= width-q 0) 8 4)))
       (declare (type u64 need))
       (if (> (+ addr need) +risc86-phys-size+)
           (when (= non-faulting 0)
             (setf (risc86-exc cpu) +exc-fault+
                   (risc86-exc-arg cpu) addr))
           (if (/= width-q 0)
               (risc86-phys-w64 cpu addr val)
               (risc86-phys-w32 cpu addr val)))))
    (t
     (when (= non-faulting 0)
       (setf (risc86-exc cpu) +exc-unimplemented+
             (risc86-exc-arg cpu) seg))))
  0)

;;; ---- Reset & startup ----------------------------------------------------------------------

(defun risc86-reset (cpu)
  "Reset all micro-registers, flags, quad store, memory, MSRs and status."
  (declare (type risc86-cpu cpu))
  (dotimes (i 32) (setf (aref (risc86-r cpu) i) 0))
  (dotimes (i 16) (setf (aref (risc86-ymm-upper cpu) i) 0))
  (dotimes (i +risc86-quad-uops+) (setf (aref (risc86-quad-ops cpu) i) #x007F9C0000000000))
  (dotimes (i +risc86-max-quads+) (setf (aref (risc86-quad-seq cpu) i) 0))
  (dotimes (i +risc86-mem-size+) (setf (aref (risc86-mem cpu) i) 0))
  (dotimes (i +risc86-phys-size+) (setf (aref (risc86-phys cpu) i) 0))
  (dotimes (i +risc86-ms-max+)
    (setf (aref (risc86-ms-addr cpu) i) 0
          (aref (risc86-ms-val cpu) i) 0))
  (setf (risc86-rflags cpu) 0
        (risc86-eflags cpu) 0
        (risc86-pc cpu) 0
        (risc86-npc cpu) 0
        (risc86-branch-taken cpu) 0
        (risc86-ms-count cpu) 0
        (risc86-exc cpu) +exc-none+
        (risc86-exc-arg cpu) 0
        (risc86-stop cpu) 0
        (risc86-cycles cpu) 0)
  0)

(defun risc86-start (cpu start-pc)
  "Reset CPU and position microcode PC at quad START-PC."
  (declare (type risc86-cpu cpu) (type u32 start-pc))
  (risc86-reset cpu)
  (setf (risc86-pc cpu) start-pc
        (risc86-npc cpu) start-pc)
  0)
