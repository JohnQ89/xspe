;;;; n64ppc.lisp - End-to-end PPC64 recompiler test for N64 (VR4300 + RSP -> PPC64), lowered to C:
;;;;   1. Proves mipsppc (VR4300) and n64ppc (RSP) coexist and lower cleanly to C in a single N64 PPC64
;;;;      build (src/rec/files.cmake with XSPE_HOST=ppc, XSPE_MACHINE=n64, zero-file auto-pair + auto-regmap).
;;;;   2. Translates real VR4300 blocks (32/64-bit ALU, shifts, comparisons, branches + delay slots,
;;;;      big-endian RDRAM loads) and RSP blocks (32-bit ALU, branches + delay slots, big-endian DMEM
;;;;      window loads & stores) into big-endian PPC64 machine code, verifies every emitted word decodes
;;;;      in isa.ppc:ppu-decode, and executes the emitted PPC64 blocks through isa.ppc:ppu-run.
;;;;   3. Asserts bit-exact 64-bit GPR slots (verifying both 64-bit VR4300 and 32-bit big-endian +4 RSP
;;;;      layouts), PC/NPC, and DMEM parity against isa.mips:vr4300-step / rsp-step plus PPC64 ELFv1
;;;;      r14..r31 and r1 preservation.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :rec)

;; Standalone single-block returns inside isa.ppc:ppu-run (no host-pointer link cells)
(defun rec-links-p () nil)

;; Satisfy isa.ppc's :hle hooks under vrbuild.lisp's :hle build model
(defun isa.ppc:hle-trap (cpu index)
  (declare (type isa.ppc::ppu cpu) (type u32 index) (ignore cpu index))
  nil)

(defun isa.ppc:lv2-syscall (cpu)
  (declare (type isa.ppc::ppu cpu) (ignore cpu))
  nil)

(defconstant +ppc-code-base+ #x00400000)
(defconstant +ppc-sp-base+   #x00500000)
(defconstant +ppc-ctx-base+  #x00600000)
(defconstant +ppc-ret-pc+    #x00700000)
(defconstant +ppc-mem-base+  #x00800000)

(declaim (type u32 *fail-count* *pass-count*))
(defparameter *fail-count* 0)
(defparameter *pass-count* 0)

(defun fail-msg (label what)
  (declare (type string label what))
  (setq *fail-count* (+ *fail-count* 1))
  (host-write-string "FAIL ") (host-write-string label) (host-write-string ": ")
  (host-write-string what) (host-newline)
  nil)

(defun fail-hex (label what got want)
  (declare (type string label what) (type u64 got want))
  (setq *fail-count* (+ *fail-count* 1))
  (host-write-string "FAIL ") (host-write-string label) (host-write-string " ")
  (host-write-string what) (host-write-string ": got ") (host-write-hex got 16)
  (host-write-string " want ") (host-write-hex want 16) (host-newline)
  nil)

(defmacro def-mips-prog (isa name &rest forms)
  (let* ((ws (loop for f in forms
                   collect (apply #'isa-encode isa (car f) (cdr f))))
         (padded (append ws (make-list (- 32 (length ws)) :initial-element 0))))
    `(progn
       (declaim (type (simple-array u32 (32)) ,name))
       (defparameter ,name (make-array 32 :element-type '(unsigned-byte 32)
                                       :initial-contents ',padded)))))

;; VR4300 program 1: 32-bit and 64-bit ALU, bitwise, shifts, comparisons
(def-mips-prog isa.mips::vr4300 *vr-alu*
  (isa.mips::addu   :rd 10 :rs 1 :rt 2)
  (isa.mips::addiu  :rt 11 :rs 1 :imm #xFFF5)
  (isa.mips::subu   :rd 12 :rs 2 :rt 1)
  (isa.mips::and    :rd 13 :rs 1 :rt 2)
  (isa.mips::or     :rd 14 :rs 1 :rt 2)
  (isa.mips::xor    :rd 15 :rs 1 :rt 2)
  (isa.mips::nor    :rd 16 :rs 1 :rt 2)
  (isa.mips::andi   :rt 17 :rs 1 :imm #x0F0F)
  (isa.mips::ori    :rt 18 :rs 2 :imm #xA55A)
  (isa.mips::xori   :rt 19 :rs 3 :imm #x1234)
  (isa.mips::lui    :rt 20 :imm #x8024)
  (isa.mips::sll    :rd 21 :rt 1 :sa 5)
  (isa.mips::srl    :rd 22 :rt 1 :sa 3)
  (isa.mips::sra    :rd 23 :rt 2 :sa 4)
  (isa.mips::slt    :rd 24 :rs 2 :rt 1)
  (isa.mips::sltu   :rd 25 :rs 1 :rt 2)
  (isa.mips::daddu  :rd 26 :rs 1 :rt 2)
  (isa.mips::dsubu  :rd 27 :rs 2 :rt 1)
  (isa.mips::dsll   :rd 28 :rt 1 :sa 7)
  (isa.mips::dsrl32 :rd 29 :rt 2 :sa 4))

;; VR4300 program 2: conditional branch taken + delay slot
(def-mips-prog isa.mips::vr4300 *vr-br-taken*
  (isa.mips::addu  :rd 10 :rs 1 :rt 2)
  (isa.mips::beq   :rs 4 :rt 4 :offset 3)
  (isa.mips::addiu :rt 11 :rs 10 :imm 7))

;; VR4300 program 3: conditional branch not taken + delay slot
(def-mips-prog isa.mips::vr4300 *vr-br-nottaken*
  (isa.mips::addu  :rd 10 :rs 1 :rt 2)
  (isa.mips::beq   :rs 1 :rt 2 :offset 3)
  (isa.mips::addiu :rt 11 :rs 10 :imm 9))

;; VR4300 program 4: KSEG0 RDRAM big-endian loads (lb, lbu, lh, lhu, lw, lwu, ld)
(def-mips-prog isa.mips::vr4300 *vr-loads*
  (isa.mips::lb  :rt 10 :rs 6 :imm 0)
  (isa.mips::lbu :rt 11 :rs 6 :imm 1)
  (isa.mips::lh  :rt 12 :rs 6 :imm 2)
  (isa.mips::lhu :rt 13 :rs 6 :imm 4)
  (isa.mips::lw  :rt 14 :rs 6 :imm 8)
  (isa.mips::lwu :rt 15 :rs 6 :imm 12)
  (isa.mips::ld  :rt 16 :rs 6 :imm 16))

;; VR4300 program 5: KSEG0 RDRAM big-endian stores (sb, sh, sw, sd)
(def-mips-prog isa.mips::vr4300 *vr-stores*
  (isa.mips::sb  :rt 1 :rs 6 :imm 0)
  (isa.mips::sh  :rt 2 :rs 6 :imm 2)
  (isa.mips::sw  :rt 3 :rs 6 :imm 4)
  (isa.mips::sd  :rt 4 :rs 6 :imm 8))

;; RSP program 1: 32-bit ALU, bitwise, shifts
(def-mips-prog isa.mips::rsp *rsp-alu*
  (isa.mips::addu  :rd 10 :rs 1 :rt 2)
  (isa.mips::addiu :rt 11 :rs 1 :imm #xFFE0)
  (isa.mips::subu  :rd 12 :rs 2 :rt 1)
  (isa.mips::and   :rd 13 :rs 1 :rt 2)
  (isa.mips::or    :rd 14 :rs 1 :rt 2)
  (isa.mips::xor   :rd 15 :rs 1 :rt 2)
  (isa.mips::nor   :rd 16 :rs 1 :rt 2)
  (isa.mips::lui   :rt 17 :imm #x1234)
  (isa.mips::sll   :rd 18 :rt 1 :sa 4)
  (isa.mips::srl   :rd 19 :rt 2 :sa 3)
  (isa.mips::sra   :rd 20 :rt 2 :sa 2)
  (isa.mips::slt   :rd 21 :rs 2 :rt 1)
  (isa.mips::sltu  :rd 22 :rs 1 :rt 2))

;; RSP program 2: DMEM window big-endian stores and loads
(def-mips-prog isa.mips::rsp *rsp-dmem*
  (isa.mips::sw  :rt 1 :rs 6 :imm #x20)
  (isa.mips::sh  :rt 2 :rs 6 :imm #x24)
  (isa.mips::sb  :rt 3 :rs 6 :imm #x26)
  (isa.mips::lw  :rt 10 :rs 6 :imm #x20)
  (isa.mips::lh  :rt 11 :rs 6 :imm #x24)
  (isa.mips::lhu :rt 12 :rs 6 :imm #x24)
  (isa.mips::lb  :rt 13 :rs 6 :imm #x26)
  (isa.mips::lbu :rt 14 :rs 6 :imm #x26))

;; RSP program 3: branch + delay slot
(def-mips-prog isa.mips::rsp *rsp-br*
  (isa.mips::addu  :rd 10 :rs 1 :rt 2)
  (isa.mips::bne   :rs 1 :rt 2 :offset 4)
  (isa.mips::addiu :rt 11 :rs 10 :imm 13))

;;; ---- Runtime PPC64 execution harness (big-endian isa.ppc:ppu-run) ------------------------------

(declaim (type isa.ppc::ppu *ppu-cpu*)
         (type isa.mips::mips *mips-ref*)
         (type (simple-array u64 (18)) *ppc-saved*))
(defparameter *ppu-cpu* (isa.ppc::make-ppu))
(defparameter *mips-ref* (isa.mips::make-mips))
(defparameter *ppc-saved* (make-array 18 :element-type '(unsigned-byte 64) :initial-element 0))

(defun ppc-verify-decode (label entry code-len)
  (declare (type string label) (type u32 entry code-len))
  (when (/= (logand code-len 3) 0)
    (fail-msg label "emitted PPC64 code length not 4-byte aligned")
    (return-from ppc-verify-decode nil))
  (loop for off of-type u32 from entry below (+ entry code-len) by 4 do
    (let ((w (logior (ash (aref *rec-code* off) 24)
                     (ash (aref *rec-code* (+ off 1)) 16)
                     (ash (aref *rec-code* (+ off 2)) 8)
                     (aref *rec-code* (+ off 3)))))
      (declare (type u32 w))
      (when (< (isa.ppc::ppu-decode w) 0)
        (fail-hex label "undecodable PPC64 word" w off))))
  nil)

(defun ppc-exec-block (label entry code-len ctx-base mem-base)
  (declare (type string label) (type u32 entry code-len) (type u64 ctx-base mem-base))
  (ppc-verify-decode label entry code-len)
  (dotimes (i code-len)
    (mem-write 8 (+ +ppc-code-base+ i) (aref *rec-code* (+ entry i))))
  (let ((ppu *ppu-cpu*))
    (dotimes (r 32) (setf (aref (isa.ppc::ppu-gpr ppu) r) 0))
    (setf (isa.ppc::ppu-cr ppu) 0 (isa.ppc::ppu-xer ppu) 0 (isa.ppc::ppu-ctr ppu) 0
          (isa.ppc::ppu-exc ppu) 0)
    (dotimes (k 18)
      (let ((v (wrap 64 (+ #xCAFEBABE00000000 (* (+ k 1) #x0102030405060708)))))
        (setf (aref *ppc-saved* k) v
              (aref (isa.ppc::ppu-gpr ppu) (+ 14 k)) v)))
    (setf (aref (isa.ppc::ppu-gpr ppu) 1) +ppc-sp-base+
          (aref (isa.ppc::ppu-gpr ppu) 2) #x1122334455667788
          (aref (isa.ppc::ppu-gpr ppu) 3) ctx-base
          (aref (isa.ppc::ppu-gpr ppu) 4) mem-base
          (aref (isa.ppc::ppu-gpr ppu) 5) 0
          (isa.ppc::ppu-lr ppu) +ppc-ret-pc+
          (isa.ppc::ppu-pc ppu) +ppc-code-base+)
    (isa.ppc::ppu-run ppu +ppc-ret-pc+ 100000)
    (unless (and (= (isa.ppc::ppu-pc ppu) +ppc-ret-pc+) (= (isa.ppc::ppu-exc ppu) 0))
      (fail-hex label "PPC64 fault pc" (isa.ppc::ppu-pc ppu) +ppc-ret-pc+)
      (fail-hex label "PPC64 fault exc" (isa.ppc::ppu-exc ppu) 0)
      (fail-hex label "PPC64 fault word" (mem-read 32 (isa.ppc::ppu-pc ppu)) 0))
    (dotimes (k 18)
      (unless (= (aref (isa.ppc::ppu-gpr ppu) (+ 14 k)) (aref *ppc-saved* k))
        (fail-hex label "PPC64 callee-saved GPR clobbered" (+ 14 k) 0)))
    (unless (= (aref (isa.ppc::ppu-gpr ppu) 1) +ppc-sp-base+)
      (fail-msg label "PPC64 SP (r1) clobbered"))
    (ldb (byte 32 0) (aref (isa.ppc::ppu-gpr ppu) 3))))

(defun mips-sync-to-ppc (cpu ctx-base)
  (declare (type isa.mips::mips cpu) (type u64 ctx-base))
  (dotimes (g 32)
    (mem-write 64 (+ ctx-base (slot-offset isa.mips::mips gpr) (* 8 g))
               (aref (isa.mips::mips-gpr cpu) g)))
  (mem-write 64 (+ ctx-base (slot-offset isa.mips::mips hi)) (isa.mips::mips-hi cpu))
  (mem-write 64 (+ ctx-base (slot-offset isa.mips::mips lo)) (isa.mips::mips-lo cpu))
  (mem-write 32 (+ ctx-base (slot-offset isa.mips::mips pc)) (isa.mips::mips-pc cpu))
  (mem-write 32 (+ ctx-base (slot-offset isa.mips::mips npc)) (isa.mips::mips-npc cpu))
  (mem-write 32 (+ ctx-base (slot-offset isa.mips::mips nnpc)) (isa.mips::mips-nnpc cpu))
  (mem-write 8  (+ ctx-base (slot-offset isa.mips::mips bd)) (isa.mips::mips-bd cpu))
  (mem-write 8  (+ ctx-base (slot-offset isa.mips::mips jmp)) (isa.mips::mips-jmp cpu))
  (mem-write 8  (+ ctx-base (slot-offset isa.mips::mips exc)) (isa.mips::mips-exc cpu))
  nil)

(defun mips-init-state (cpu pc xlen)
  (declare (type isa.mips::mips cpu) (type u32 pc xlen))
  (dotimes (g 32) (setf (aref (isa.mips::mips-gpr cpu) g) 0))
  (setf (isa.mips::mips-hi cpu) #x1122334455667788
        (isa.mips::mips-lo cpu) #x99AABBCCDDEEFF00
        (isa.mips::mips-pc cpu) pc
        (isa.mips::mips-npc cpu) (wrap 32 (+ pc 4))
        (isa.mips::mips-nnpc cpu) (wrap 32 (+ pc 8))
        (isa.mips::mips-bd cpu) 0
        (isa.mips::mips-jmp cpu) 0
        (isa.mips::mips-exc cpu) 0)
  (if (= xlen 64)
      (setf (aref (isa.mips::mips-gpr cpu) 1) #x0000000012345678
            (aref (isa.mips::mips-gpr cpu) 2) #xFFFFFFFF87654321
            (aref (isa.mips::mips-gpr cpu) 3) #x00000000CAFEBABE
            (aref (isa.mips::mips-gpr cpu) 4) #x0000000000000042
            (aref (isa.mips::mips-gpr cpu) 6) #xFFFFFFFF80001000)
      (setf (aref (isa.mips::mips-gpr cpu) 1) #x0000000012345678
            (aref (isa.mips::mips-gpr cpu) 2) #x0000000087654321
            (aref (isa.mips::mips-gpr cpu) 3) #x00000000CAFEBABE
            (aref (isa.mips::mips-gpr cpu) 4) #x0000000000000042
            (aref (isa.mips::mips-gpr cpu) 6) #x0000000000000100))
  nil)

(declaim (type (simple-array u32 (8)) *vr-test-data*))
(defparameter *vr-test-data*
  (make-array 8 :element-type '(unsigned-byte 32)
                :initial-contents '(#x89ABCDEF #x12345678 #xDEADBEEF #xFEDCBA98
                                    #x01234567 #x89ABCDEF #x55AA33CC #x77665544)))

(defun vr-diff-block (label words n)
  (declare (type string label) (type (simple-array u32 (32)) words) (type u32 n))
  (let* ((pc #x80000400) (phys #x400) (cpu *mips-ref*) (fails-before *fail-count*))
    (declare (type u32 pc phys fails-before))
    ;; Install program in RDRAM (big-endian) and terminate block with back-to-back JR $ra
    (dotimes (i n)
      (mem-write 32 (+ phys (* 4 i)) (aref words i)))
    (mem-write 32 (+ phys (* 4 n)) #x03E00008)
    (mem-write 32 (+ phys (* 4 (+ n 1))) #x03E00008)
    ;; Seed big-endian RDRAM data at 0x1000 in both guest memory and PPC64 mem-base mirror
    (dotimes (i 8)
      (let ((a (+ #x1000 (* 4 i))) (w (aref *vr-test-data* i)))
        (mem-write 32 a w)
        (mem-write 32 (+ +ppc-mem-base+ a) w)))
    ;; Translate block
    (rec-reset)
    (let* ((fb-before *rec-fallback*)
           (slot (rec-translate-key pc pc 0))
           (entry (aref *rec-entry* slot))
           (len (aref *rec-len* slot))
           (code-len (- *rec-pos* entry)))
      (declare (type u32 fb-before slot entry len code-len))
      (unless (= len n)
        (fail-hex label "block len" len n))
      (unless (= *rec-fallback* fb-before)
        (fail-hex label "unexpected VR4300 fallback(s)" (- *rec-fallback* fb-before) 0))
      ;; Sync initial state to big-endian PPC64 memory, run emitted PPC64 block
      (mips-init-state cpu pc 64)
      (mips-sync-to-ppc cpu +ppc-ctx-base+)
      (let ((ran (ppc-exec-block label entry code-len +ppc-ctx-base+ +ppc-mem-base+)))
        (declare (type u32 ran))
        (unless (= ran n)
          (fail-hex label "returned insn count" ran n)))
      ;; Run reference VR4300 interpreter
      (dotimes (i n) (isa.mips::vr4300-step cpu))
      ;; Compare GPRs, PC, NPC
      (dotimes (g 32)
        (let ((got (mem-read 64 (+ +ppc-ctx-base+ (slot-offset isa.mips::mips gpr) (* 8 g))))
              (want (aref (isa.mips::mips-gpr cpu) g)))
          (unless (= got want)
            (fail-hex label "GPR mismatch" got want))))
      (let ((got-pc (mem-read 32 (+ +ppc-ctx-base+ (slot-offset isa.mips::mips pc))))
            (want-pc (isa.mips::mips-pc cpu)))
        (unless (= got-pc want-pc) (fail-hex label "PC mismatch" got-pc want-pc)))
      (let ((got-npc (mem-read 32 (+ +ppc-ctx-base+ (slot-offset isa.mips::mips npc))))
            (want-npc (isa.mips::mips-npc cpu)))
        (unless (= got-npc want-npc) (fail-hex label "NPC mismatch" got-npc want-npc))))
    (when (= *fail-count* fails-before)
      (setq *pass-count* (+ *pass-count* 1))
      (host-write-string "ok vr4300 ") (host-write-string label) (host-newline)))
  nil)

(defun rsp-diff-block (label words n)
  (declare (type string label) (type (simple-array u32 (32)) words) (type u32 n))
  (let* ((pc #x100) (cpu *mips-ref*) (fails-before *fail-count*)
         (dmem-host (+ +ppc-mem-base+ isa.mips:+rsp-dmem+)))
    (declare (type u32 pc fails-before) (type u64 dmem-host))
    ;; Install program in IMEM and terminate block with back-to-back JR $ra
    (dotimes (i n)
      (mem-write 32 (+ isa.mips:+rsp-imem+ pc (* 4 i)) (aref words i)))
    (mem-write 32 (+ isa.mips:+rsp-imem+ pc (* 4 n)) #x03E00008)
    (mem-write 32 (+ isa.mips:+rsp-imem+ pc (* 4 (+ n 1))) #x03E00008)
    (sys.n64::rsp-imem-written pc (* 4 (+ n 2)))
    ;; Zero DMEM test window in both guest memory and PPC64 mem-base mirror
    (dotimes (i #x200)
      (mem-write 8 (+ isa.mips:+rsp-dmem+ i) 0)
      (mem-write 8 (+ dmem-host i) 0))
    ;; Translate RSP block
    (rec-reset)
    (let* ((fb-before *rsp-rec-fallback*)
           (slot (rsp-rec-translate 0 0 pc))
           (entry (aref *lcode-entry* slot))
           (len (aref *lcode-len* slot))
           (code-len (- *rec-pos* entry)))
      (declare (type u32 fb-before slot entry len code-len))
      (unless (= len n)
        (fail-hex label "RSP block len" len n))
      (unless (= *rsp-rec-fallback* fb-before)
        (fail-hex label "unexpected RSP fallback(s)" (- *rsp-rec-fallback* fb-before) 0))
      ;; Sync initial state to big-endian PPC64 memory, run emitted PPC64 block
      (mips-init-state cpu pc 32)
      (mips-sync-to-ppc cpu +ppc-ctx-base+)
      (let ((ran (ppc-exec-block label entry code-len +ppc-ctx-base+ +ppc-mem-base+)))
        (declare (type u32 ran))
        (unless (= ran n)
          (fail-hex label "RSP returned insn count" ran n)))
      ;; Run reference RSP interpreter
      (dotimes (i n) (isa.mips::rsp-step cpu))
      ;; Compare full 64-bit GPR slots (verifies big-endian +4 low-half offset kept high 32 bits 0!)
      (dotimes (g 32)
        (let ((got (mem-read 64 (+ +ppc-ctx-base+ (slot-offset isa.mips::mips gpr) (* 8 g))))
              (want (aref (isa.mips::mips-gpr cpu) g)))
          (unless (= got want)
            (fail-hex label "RSP GPR mismatch" got want))))
      (let ((got-pc (mem-read 32 (+ +ppc-ctx-base+ (slot-offset isa.mips::mips pc))))
            (want-pc (isa.mips::mips-pc cpu)))
        (unless (= got-pc want-pc) (fail-hex label "RSP PC mismatch" got-pc want-pc)))
      (dotimes (i #x200)
        (let ((got (mem-read 8 (+ dmem-host i)))
              (want (mem-read 8 (+ isa.mips:+rsp-dmem+ i))))
          (unless (= got want)
            (fail-hex label "RSP DMEM byte mismatch" got want)))))
    (when (= *fail-count* fails-before)
      (setq *pass-count* (+ *pass-count* 1))
      (host-write-string "ok rsp ") (host-write-string label) (host-newline)))
  nil)

(defun vr-decode-only (label words n)
  (declare (type string label) (type (simple-array u32 (32)) words) (type u32 n))
  (let ((pc #x80001000) (phys #x1000) (fails-before *fail-count*))
    (declare (type u32 pc phys fails-before))
    (dotimes (i n)
      (mem-write 32 (+ phys (* 4 i)) (aref words i)))
    (mem-write 32 (+ phys (* 4 n)) #x03E00008)
    (mem-write 32 (+ phys (* 4 (+ n 1))) #x03E00008)
    (rec-reset)
    (let* ((fb-before *rec-fallback*)
           (slot (rec-translate-key pc pc 0))
           (entry (aref *rec-entry* slot))
           (len (aref *rec-len* slot))
           (code-len (- *rec-pos* entry)))
      (declare (type u32 fb-before slot entry len code-len))
      (unless (= len n)
        (fail-hex label "VR4300 block len" len n))
      (unless (= *rec-fallback* fb-before)
        (fail-hex label "unexpected VR4300 fallback(s)" (- *rec-fallback* fb-before) 0))
      (ppc-verify-decode label entry code-len))
    (when (= *fail-count* fails-before)
      (setq *pass-count* (+ *pass-count* 1))
      (host-write-string "ok vr4300 ") (host-write-string label) (host-newline)))
  nil)

(define-entry main "main" ()
  (vr-diff-block "alu" *vr-alu* 20)
  (vr-diff-block "br-taken" *vr-br-taken* 3)
  (vr-diff-block "br-nottaken" *vr-br-nottaken* 3)
  (vr-diff-block "loads" *vr-loads* 7)
  (vr-decode-only "stores-decode" *vr-stores* 4)
  (rsp-diff-block "alu" *rsp-alu* 13)
  (rsp-diff-block "dmem" *rsp-dmem* 8)
  (rsp-diff-block "br" *rsp-br* 3)
  (host-write-string "rec_n64_ppc: ") (host-write-udec *pass-count*)
  (host-write-string " passed, ") (host-write-udec *fail-count*)
  (host-write-string " failed") (host-newline)
  nil)

#-ctil (main)
