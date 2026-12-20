;;;; enc.lisp - 64-bit micro-op encoders, bitfield unpackers and OpQuad emitter for AMD RISC86.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Every bitfield position matches [ZENTOOL] ucode.h (struct RegOp, LdStOp,
;;;; SpecOp, BrOp, seqword_t) and parse.c bit-for-bit.

(in-package :isa.risc86)

;;; ---- 64-bit Micro-Op Encoders -------------------------------------------------------------

(defun risc86-enc-regop (opcode reg2 reg1 reg0 &optional (size +sz-q+) (ss 0) (rux 0) (cc 0))
  "Encode 3-register RegOp: reg2 <- op(reg1, reg0).
Default matches [ZENTOOL] mcas (OPCLASS_REG, rmod=1, sizemsb=size>>1; if ss=1
and cc=0, cc defaults to #xF matching parse.c)."
  (declare (type u8 opcode reg2 reg1 reg0 size ss rux cc))
  (let* ((cls (if (/= rux 0) +opclass-regx+ +opclass-reg+))
         (sz (logand size 3))
         (szmsb (logand (ash sz -1) 1))
         (ccv (if (and (/= ss 0) (= cc 0)) #xF (logand cc #xF))))
    (declare (type u8 cls sz szmsb ccv))
    (logior (ash (logand cls 7) 59)
            (ash (logand opcode #xFF) 47)
            (ash szmsb 44)
            (ash sz 42)
            (ash (logand ss 1) 41)
            (ash ccv 37)
            (ash 1 36)
            (ash (logand reg2 31) 31)
            (ash (logand reg1 31) 26)
            (ash (logand reg0 31) 21))))

(defun risc86-enc-regop-imm (opcode reg2 reg1 imm16 &optional (size +sz-q+) (ss 0) (rux 0) (isig 0) (cc 0))
  "Encode immediate RegOp (mode3=1): reg2 <- op(reg1, imm16)."
  (declare (type u8 opcode reg2 reg1 size ss rux isig cc) (type u64 imm16))
  (let* ((cls (if (/= rux 0) +opclass-regx+ +opclass-reg+))
         (sz (logand size 3))
         (szmsb (logand (ash sz -1) 1))
         (ccv (if (and (/= ss 0) (= cc 0)) #xF (logand cc #xF))))
    (declare (type u8 cls sz szmsb ccv))
    (logior (ash (logand cls 7) 59)
            (ash (logand opcode #xFF) 47)
            (ash szmsb 44)
            (ash sz 42)
            (ash (logand ss 1) 41)
            (ash ccv 37)
            (ash 1 36)
            (ash (logand reg2 31) 31)
            (ash (logand reg1 31) 26)
            (ash 1 19)
            (ash (logand isig 1) 16)
            (logand imm16 #xFFFF))))

(defun risc86-enc-ld (reg2 seg reg1 &optional (reg0 0) (imm10 0) (has-idx 0) (size +sz-q+) (cls +opclass-st+) (wordsz 0))
  "Encode segmented load LdStOp (ldst=1, unknx=6, unkn3=#x3C, nop3=1, rmod=1; [ZENTOOL] parse.c).
HAS-IDX=0 selects [reg1+imm10] (op3=1); HAS-IDX=1 selects [reg1+reg0+imm10] (op3=0)."
  (declare (type u8 reg2 seg reg1 reg0 has-idx size cls wordsz) (type u64 imm10))
  (let* ((sz (logand size 3))
         (w (if (= sz +sz-q+) 1 0))
         (op3 (if (/= has-idx 0) 0 1)))
    (declare (type u8 sz w op3))
    (logior (ash (logand cls 7) 59)
            (ash 6 52)
            (ash #x3C 46)
            (ash 1 45)
            (ash w 44)
            (ash sz 42)
            (ash op3 37)
            (ash 1 36)
            (ash (logand reg2 31) 31)
            (ash (logand reg1 31) 26)
            (ash (logand reg0 31) 21)
            (ash (logand wordsz 1) 19)
            (ash 1 15)
            (ash (logand seg #xF) 10)
            (logand imm10 #x3FF))))

(defun risc86-enc-st (seg reg1 reg2 &optional (reg0 0) (imm10 0) (has-idx 0) (size +sz-q+) (pure 0) (wordsz 0))
  "Encode segmented store LdStOp (ldst=0, unknx=4, unkn3=#x2F, nop3=1, rmod=1; [ZENTOOL] parse.c).
PURE=1 selects non-faulting OPCLASS_STN (.p suffix); PURE=0 selects OPCLASS_ST."
  (declare (type u8 seg reg1 reg2 reg0 has-idx size pure wordsz) (type u64 imm10))
  (let* ((cls (if (/= pure 0) +opclass-stn+ +opclass-st+))
         (sz (logand size 3))
         (w (if (= sz +sz-q+) 1 0))
         (op3 (if (/= has-idx 0) 0 1)))
    (declare (type u8 cls sz w op3))
    (logior (ash (logand cls 7) 59)
            (ash 4 52)
            (ash #x2F 46)
            (ash w 44)
            (ash sz 42)
            (ash op3 37)
            (ash 1 36)
            (ash (logand reg2 31) 31)
            (ash (logand reg1 31) 26)
            (ash (logand reg0 31) 21)
            (ash (logand wordsz 1) 19)
            (ash 1 15)
            (ash (logand seg #xF) 10)
            (logand imm10 #x3FF))))

(defun risc86-enc-nop (&optional (size +sz-q+))
  "Encode SpecOp NOP (default size=3 -> 0x007F9C0000000000; [ZENTOOL] test/expected_output.txt)."
  (declare (type u8 size))
  (let* ((sz (logand size 3))
         (szmsb (logand (ash sz -1) 1)))
    (declare (type u8 sz szmsb))
    (logior (ash +opclass-spec+ 59)
            (ash +op-nop+ 47)
            (ash szmsb 44)
            (ash sz 42))))

(defun risc86-enc-jmp (target)
  "Encode BrOp JMP to quad address TARGET ([ZENTOOL] parse.c: class=1, type=5, rmod=1)."
  (declare (type u64 target))
  (logior (ash +opclass-br+ 59)
          (ash +op-jmp+ 47)
          (ash 1 36)
          (logand target #xFFFF)))

(defun risc86-enc-seq (target &optional (action +seq-relative+) (nodelay 1))
  "Pack 32-bit sequence word (seqword_t, [ZENTOOL] ucode.h)."
  (declare (type u32 target) (type u8 action nodelay))
  (logior (logand target #x1FFF)
          (ash (logand action #xF) 16)
          (ash (logand nodelay 1) 20)))

;;; ---- OpQuad Emitter -----------------------------------------------------------------------

(defun risc86-emit-quad (cpu quad-idx op0 op1 op2 op3 seq)
  "Write one 4-uop OpQuad + 32-bit sequence word at QUAD-IDX; returns QUAD-IDX + 1."
  (declare (type risc86-cpu cpu) (type u32 quad-idx seq) (type u64 op0 op1 op2 op3))
  (when (< quad-idx +risc86-max-quads+)
    (let ((base (ash quad-idx 2))
          (ops (risc86-quad-ops cpu)))
      (declare (type u32 base))
      (setf (aref ops base)       op0
            (aref ops (+ base 1)) op1
            (aref ops (+ base 2)) op2
            (aref ops (+ base 3)) op3
            (aref (risc86-quad-seq cpu) quad-idx) seq)))
  (+ quad-idx 1))

;;; ---- Bitfield Unpackers -------------------------------------------------------------------

(defun risc86-op-class (w)
  (declare (type u64 w))
  (logand (ash w -59) 7))

(defun risc86-reg-type (w)
  (declare (type u64 w))
  (logand (ash w -47) #xFF))

(defun risc86-reg-r0 (w)
  (declare (type u64 w))
  (logand (ash w -21) 31))

(defun risc86-reg-r1 (w)
  (declare (type u64 w))
  (logand (ash w -26) 31))

(defun risc86-reg-r2 (w)
  (declare (type u64 w))
  (logand (ash w -31) 31))

(defun risc86-reg-imm16 (w)
  (declare (type u64 w))
  (logand w #xFFFF))

(defun risc86-reg-mode3 (w)
  (declare (type u64 w))
  (logand (ash w -19) 1))

(defun risc86-reg-ss (w)
  (declare (type u64 w))
  (logand (ash w -41) 1))

(defun risc86-reg-cc (w)
  (declare (type u64 w))
  (logand (ash w -37) #xF))

(defun risc86-reg-size (w)
  (declare (type u64 w))
  (logand (ash w -42) 3))

(defun risc86-ldst-seg (w)
  (declare (type u64 w))
  (logand (ash w -10) #xF))

(defun risc86-ldst-imm (w)
  (declare (type u64 w))
  (logand w #x3FF))

(defun risc86-ldst-ldst (w)
  (declare (type u64 w))
  (logand (ash w -45) 1))

(defun risc86-ldst-op3 (w)
  (declare (type u64 w))
  (logand (ash w -37) 1))

(defun risc86-seq-target (seq)
  (declare (type u32 seq))
  (logand seq #x1FFF))

(defun risc86-seq-action (seq)
  (declare (type u32 seq))
  (logand (ash seq -16) #xF))

(defun risc86-seq-nodelay (seq)
  (declare (type u32 seq))
  (logand (ash seq -20) 1))
