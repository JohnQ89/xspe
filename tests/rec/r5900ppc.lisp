;;;; r5900ppc.lisp - End-to-end PPC64 recompiler test for PS2 R5900 (mipsppc), lowered to C:
;;;;   1. Proves mipsppc (R5900) lowers cleanly to C in a PS2 PPC64 build (src/rec/files.cmake with
;;;;      XSPE_HOST=ppc, XSPE_MACHINE=ps2, zero-file auto-pair + auto-regmap).
;;;;   2. Translates real R5900 blocks (32/64-bit ALU, bitwise, shifts, comparisons, branches + delay
;;;;      slots, little-endian RAM loads and stores with code-line checks) into big-endian PPC64
;;;;      machine code, verifies every emitted word decodes in isa.ppc:ppu-decode, and executes the
;;;;      emitted PPC64 blocks through isa.ppc:ppu-run.
;;;;   3. Asserts bit-exact 64-bit GPR, PC/NPC, and little-endian RAM parity against isa.mips:r5900-step
;;;;      plus PPC64 ELFv1 r14..r31 and r1 preservation.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :rec)

;; Standalone single-block returns inside isa.ppc:ppu-run (no host-pointer link cells)
(defun rec-links-p () nil)

;; Satisfy isa.ppc's :hle hooks under eeps2.lisp's :hle build model
(defun isa.ppc:hle-trap (cpu index)
  (declare (type isa.ppc::ppu cpu) (type u32 index) (ignore cpu index))
  nil)

(defun isa.ppc:lv2-syscall (cpu)
  (declare (type isa.ppc::ppu cpu) (ignore cpu))
  nil)

(defconstant +ppc-code-base+  #x00400000)
(defconstant +ppc-sp-base+    #x00500000)
(defconstant +ppc-ctx-base+   #x00600000)
(defconstant +ppc-ret-pc+     #x00700000)
(defconstant +ppc-mem-base+   #x00800000)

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

(defmacro def-r59-prog (name &rest forms)
  (let* ((ws (loop for f in forms
                   collect (apply #'isa-encode 'isa.mips::r5900 (car f) (cdr f))))
         (padded (append ws (make-list (- 32 (length ws)) :initial-element 0))))
    `(progn
       (declaim (type (simple-array u32 (32)) ,name))
       (defparameter ,name (make-array 32 :element-type '(unsigned-byte 32)
                                       :initial-contents ',padded)))))

;; Program 1: 32-bit and 64-bit ALU, bitwise, shifts, comparisons
(def-r59-prog *r59-alu*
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

;; Program 2: conditional branch taken + delay slot
(def-r59-prog *r59-br-taken*
  (isa.mips::addu  :rd 10 :rs 1 :rt 2)
  (isa.mips::beq   :rs 4 :rt 4 :offset 3)
  (isa.mips::addiu :rt 11 :rs 10 :imm 7))

;; Program 3: conditional branch not taken + delay slot
(def-r59-prog *r59-br-nottaken*
  (isa.mips::addu  :rd 10 :rs 1 :rt 2)
  (isa.mips::beq   :rs 1 :rt 2 :offset 3)
  (isa.mips::addiu :rt 11 :rs 10 :imm 9))

;; Program 4: little-endian EE RAM loads (lb, lbu, lh, lhu, lw, lwu, ld)
;; Exercises rec-emit-window-guard (miss), rec-emit-ram-read (swap=0, lwbrx+rldimi / lwbrx / lhbrx / lbzx)
(def-r59-prog *r59-loads*
  (isa.mips::ld  :rt 10 :rs 6 :imm 0)
  (isa.mips::lw  :rt 11 :rs 6 :imm 8)
  (isa.mips::lwu :rt 12 :rs 6 :imm 0)
  (isa.mips::lh  :rt 13 :rs 6 :imm 12)
  (isa.mips::lhu :rt 14 :rs 6 :imm 12)
  (isa.mips::lb  :rt 15 :rs 6 :imm 14)
  (isa.mips::lbu :rt 16 :rs 6 :imm 14))

;; Program 5: little-endian scratchpad window (0x70000000) stores and loads
;; Exercises rec-emit-window-guard (hit), rec-emit-ram-write (stwbrx+srdi+stwbrx / stwbrx / sthbrx / stbx),
;; and rec-emit-ram-read on the scratchpad path
(def-r59-prog *r59-spr*
  (isa.mips::sd  :rt 2 :rs 7 :imm 0)
  (isa.mips::sw  :rt 1 :rs 7 :imm 8)
  (isa.mips::sh  :rt 3 :rs 7 :imm 12)
  (isa.mips::sb  :rt 4 :rs 7 :imm 14)
  (isa.mips::ld  :rt 10 :rs 7 :imm 0)
  (isa.mips::lw  :rt 11 :rs 7 :imm 8)
  (isa.mips::lwu :rt 12 :rs 7 :imm 0)
  (isa.mips::lh  :rt 13 :rs 7 :imm 12)
  (isa.mips::lhu :rt 14 :rs 7 :imm 12)
  (isa.mips::lb  :rt 15 :rs 7 :imm 14)
  (isa.mips::lbu :rt 16 :rs 7 :imm 14))

;; Program 6: EE RAM stores (exercises rec-emit-code-line-check + rec-emit-ram-write emission and decode)
(def-r59-prog *r59-ram-store*
  (isa.mips::sd  :rt 2 :rs 6 :imm 0)
  (isa.mips::sw  :rt 1 :rs 6 :imm 8)
  (isa.mips::sh  :rt 3 :rs 6 :imm 12)
  (isa.mips::sb  :rt 4 :rs 6 :imm 14))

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

(defun r59-init-state (cpu pc)
  (declare (type isa.mips::mips cpu) (type u32 pc))
  (dotimes (g 32) (setf (aref (isa.mips::mips-gpr cpu) g) 0))
  (setf (isa.mips::mips-hi cpu) #x1122334455667788
        (isa.mips::mips-lo cpu) #x99AABBCCDDEEFF00
        (isa.mips::mips-pc cpu) pc
        (isa.mips::mips-npc cpu) (wrap 32 (+ pc 4))
        (isa.mips::mips-nnpc cpu) (wrap 32 (+ pc 8))
        (isa.mips::mips-bd cpu) 0
        (isa.mips::mips-jmp cpu) 0
        (isa.mips::mips-exc cpu) 0)
  (setf (aref (isa.mips::mips-gpr cpu) 1) #x0000000012345678
        (aref (isa.mips::mips-gpr cpu) 2) #xFFFFFFFF87654321
        (aref (isa.mips::mips-gpr cpu) 3) #x00000000CAFEBABE
        (aref (isa.mips::mips-gpr cpu) 4) #x00000000000000A5
        (aref (isa.mips::mips-gpr cpu) 6) #x0000000000001000
        (aref (isa.mips::mips-gpr cpu) 7) #x0000000070000000)
  nil)

(declaim (type (simple-array u8 (16)) *r59-seed-bytes*))
(defparameter *r59-seed-bytes*
  (make-array 16 :element-type '(unsigned-byte 8)
                 :initial-contents '(#x21 #x43 #x65 #x87 #xEF #xCD #xAB #x89
                                     #x78 #x56 #x34 #x92 #xBE #xBA #xA5 #x7F)))

(defun r59-seed-ram (off)
  "seed 16 bytes of little-endian test data at both EE RAM OFF and PPC membase+OFF"
  (declare (type u32 off))
  (dotimes (i 16)
    (mem-write 8 (+ off i) (aref *r59-seed-bytes* i))
    (mem-write 8 (+ +ppc-mem-base+ off i) (aref *r59-seed-bytes* i)))
  nil)

(defun r59-diff-block (label words n spr-p)
  (declare (type string label) (type (simple-array u32 (32)) words) (type u32 n) (type u8 spr-p))
  (let* ((pc #x00000400) (phys #x400) (cpu *mips-ref*) (fails-before *fail-count*)
         (data-off (if (= spr-p 1) #x2000 #x1000))
         (mem-base (if (= spr-p 1) (wrap 64 (- (+ +ppc-mem-base+ #x2000) #x70000000)) +ppc-mem-base+)))
    (declare (type u32 pc phys fails-before data-off) (type u64 mem-base))
    ;; Install program in EE RAM (little-endian) and terminate with back-to-back JR $ra
    (dotimes (i n)
      (mem-write 32 (+ phys (* 4 i)) (bswap 32 (aref words i))))
    (mem-write 32 (+ phys (* 4 n)) (bswap 32 #x03E00008))
    (mem-write 32 (+ phys (* 4 (+ n 1))) (bswap 32 #x03E00008))
    ;; Zero data area and seed EE RAM loads region
    (dotimes (i #x40)
      (mem-write 8 (+ data-off i) 0)
      (mem-write 8 (+ +ppc-mem-base+ data-off i) 0))
    (when (= spr-p 0) (r59-seed-ram #x1000))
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
        (fail-hex label "unexpected R5900 fallback(s)" (- *rec-fallback* fb-before) 0))
      ;; Sync initial state to big-endian PPC64 memory, run emitted PPC64 block
      (r59-init-state cpu pc)
      (mips-sync-to-ppc cpu +ppc-ctx-base+)
      (let ((ran (ppc-exec-block label entry code-len +ppc-ctx-base+ mem-base)))
        (declare (type u32 ran))
        (unless (= ran n)
          (fail-hex label "returned insn count" ran n)))
      ;; Run reference R5900 interpreter
      (dotimes (i n) (isa.mips::r5900-step cpu))
      ;; Compare GPRs, PC, NPC, and data bytes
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
        (unless (= got-npc want-npc) (fail-hex label "NPC mismatch" got-npc want-npc)))
      (dotimes (i #x40)
        (let ((got (mem-read 8 (+ +ppc-mem-base+ data-off i)))
              (want (mem-read 8 (+ data-off i))))
          (unless (= got want)
            (fail-hex label "RAM byte mismatch" got want)))))
    (when (= *fail-count* fails-before)
      (setq *pass-count* (+ *pass-count* 1))
      (host-write-string "ok r5900 ") (host-write-string label) (host-newline)))
  nil)

(defun r59-decode-only (label words n)
  (declare (type string label) (type (simple-array u32 (32)) words) (type u32 n))
  (let ((pc #x00000400) (phys #x400) (fails-before *fail-count*))
    (declare (type u32 pc phys fails-before))
    (dotimes (i n)
      (mem-write 32 (+ phys (* 4 i)) (bswap 32 (aref words i))))
    (mem-write 32 (+ phys (* 4 n)) (bswap 32 #x03E00008))
    (mem-write 32 (+ phys (* 4 (+ n 1))) (bswap 32 #x03E00008))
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
        (fail-hex label "unexpected R5900 fallback(s)" (- *rec-fallback* fb-before) 0))
      (ppc-verify-decode label entry code-len))
    (when (= *fail-count* fails-before)
      (setq *pass-count* (+ *pass-count* 1))
      (host-write-string "ok r5900 ") (host-write-string label) (host-newline)))
  nil)

(define-needs-check ee-needs isa.mips::r5900 rec isa.mips::r5900-decode isa.mips::daddu :begin nil)
(define-needs-check ee-needs-la isa.mips::r5900 rec isa.mips::r5900-decode nil :begin nil :native rec-load-addr
  :what "load address")
(define-needs-check ee-needs-lv isa.mips::r5900 rec isa.mips::r5900-decode nil :begin nil :native rec-load-value
  :what "load value")
(define-needs-check ee-needs-sa isa.mips::r5900 rec isa.mips::r5900-decode nil :begin nil :native rec-store-addr
  :what "store address")
(define-needs-check ee-needs-sv isa.mips::r5900 rec isa.mips::r5900-decode nil :begin nil :native rec-store-value
  :what "store value")

(defun r59-test-vjoin ()
  "verify rec-vjoin-in and rec-vjoin-out on both aliased and unaliased R5900 128-bit GPRs (gpr + gprhi)"
  (let ((fails-before *fail-count*)
        (off-gpr (slot-offset isa.mips::mips gpr))
        (off-hi  (slot-offset isa.mips::mips gprhi)))
    (declare (type u32 fails-before off-gpr off-hi))
    (rec-reset)
    (setq *rec-gpr-base* off-gpr)
    (dotimes (g *rec-gprs-held*) (setf (aref *rec-uses* g) 0))
    (setq *rec-temps-max* 0)
    (rec-vbegin-block)
    ;; Make g=1 and g=4 hot so they get host GPR aliases; leave g=2 and g=3 unaliased in context memory
    (setq *rec-counting* 1)
    (rec-count 1) (rec-count 1)
    (rec-count 4) (rec-count 4)
    (setq *rec-counting* 0)
    (rec-choose-hot)
    (rec-choose-vhot)
    (unless (/= (aref *rec-alias* 1) +no-reg+) (fail-msg "vjoin" "g=1 expected aliased"))
    (unless (=  (aref *rec-alias* 2) +no-reg+) (fail-msg "vjoin" "g=2 expected unaliased"))
    (unless (=  (aref *rec-alias* 3) +no-reg+) (fail-msg "vjoin" "g=3 expected unaliased"))
    (unless (/= (aref *rec-alias* 4) +no-reg+) (fail-msg "vjoin" "g=4 expected aliased"))
    (setq *rec-dirty* 0 *rec-chain* 0 *rec-aot* 0 *rec-aot-internal* 0)
    (let ((entry (rec-emit-prologue)))
      (declare (type u32 entry))
      (rec-begin-insn)
      (rec-vec-begin)
      (let ((va (rec-vjoin-in 1 (+ off-hi 8)))
            (vb (rec-vjoin-in 2 (+ off-hi 16)))
            (vc (rec-vtemp)))
        (declare (type u8 va vb vc))
        (rec-ppc (ppcw vadduhm :vd vc :va va :vb vb))
        (rec-vjoin-out 3 (+ off-hi 24) vc)
        (rec-vjoin-out 4 (+ off-hi 32) vc)
        (rec-vtemp-free vc 255) (rec-vtemp-free vb 255) (rec-vtemp-free va 255))
      (rec-flush-dirty)
      (rec-mov-imm +ppc-a0+ 1)
      (rec-emit-epilogue)
      (let ((code-len (- *rec-pos* entry)))
        (declare (type u32 code-len))
        ;; g=1: hi=0001_0002_0003_FFFF, lo=0004_0005_0006_0007
        ;; g=2: hi=0010_0020_0030_0002, lo=0002_0003_0004_0005
        (mem-write 64 (+ +ppc-ctx-base+ off-gpr 8)  #x0004000500060007)
        (mem-write 64 (+ +ppc-ctx-base+ off-hi  8)  #x000100020003FFFF)
        (mem-write 64 (+ +ppc-ctx-base+ off-gpr 16) #x0002000300040005)
        (mem-write 64 (+ +ppc-ctx-base+ off-hi  16) #x0010002000300002)
        (mem-write 64 (+ +ppc-ctx-base+ off-gpr 24) 0)
        (mem-write 64 (+ +ppc-ctx-base+ off-hi  24) 0)
        (mem-write 64 (+ +ppc-ctx-base+ off-gpr 32) #xDEADBEEFCAFEBABE)
        (mem-write 64 (+ +ppc-ctx-base+ off-hi  32) #xDEADBEEFCAFEBABE)
        (let ((ran (ppc-exec-block "vjoin" entry code-len +ppc-ctx-base+ +ppc-mem-base+)))
          (declare (type u32 ran))
          (unless (= ran 1) (fail-hex "vjoin" "ret" ran 1)))
        ;; vadduhm: hi=0011_0022_0033_0001, lo=0006_0008_000A_000C
        (let ((lo3 (mem-read 64 (+ +ppc-ctx-base+ off-gpr 24)))
              (hi3 (mem-read 64 (+ +ppc-ctx-base+ off-hi  24)))
              (lo4 (mem-read 64 (+ +ppc-ctx-base+ off-gpr 32)))
              (hi4 (mem-read 64 (+ +ppc-ctx-base+ off-hi  32))))
          (declare (type u64 lo3 hi3 lo4 hi4))
          (unless (= lo3 #x00060008000A000C) (fail-hex "vjoin" "unaliased gpr[3]"   lo3 #x00060008000A000C))
          (unless (= hi3 #x0011002200330001) (fail-hex "vjoin" "unaliased gprhi[3]" hi3 #x0011002200330001))
          (unless (= lo4 #x00060008000A000C) (fail-hex "vjoin" "aliased gpr[4]"     lo4 #x00060008000A000C))
          (unless (= hi4 #x0011002200330001) (fail-hex "vjoin" "aliased gprhi[4]"   hi4 #x0011002200330001)))))
    (when (= *fail-count* fails-before)
      (setq *pass-count* (+ *pass-count* 1))
      (host-write-string "ok r5900 vjoin") (host-newline)))
  nil)

(define-entry main "main" ()
  (r59-diff-block "alu" *r59-alu* 20 0)
  (r59-diff-block "br-taken" *r59-br-taken* 3 0)
  (r59-diff-block "br-nottaken" *r59-br-nottaken* 3 0)
  (r59-diff-block "loads" *r59-loads* 7 0)
  (r59-diff-block "spr" *r59-spr* 11 1)
  (r59-decode-only "ram-store-decode" *r59-ram-store* 4)
  (r59-test-vjoin)
  (ee-needs)
  (ee-needs-la)
  (ee-needs-lv)
  (ee-needs-sa)
  (ee-needs-sv)
  (host-write-string "rec_r5900_ppc: ") (host-write-udec *pass-count*)
  (host-write-string " passed, ") (host-write-udec *fail-count*)
  (host-write-string " failed") (host-newline)
  nil)

#-ctil (main)
