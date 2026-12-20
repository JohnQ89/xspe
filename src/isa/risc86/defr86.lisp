;;;; defr86.lisp - compile-time opcode metadata and DEFINSN helpers for AMD RISC86.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.risc86)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *risc86-opcodes* nil
    "Alist of registered RISC86 metadata: ((name opclass opcode verified-p doc) ...).")

  (defun %r86-bin8 (n)
    "Format unsigned 8-bit integer N as an 8-character binary string."
    (let ((s (make-string 8 :initial-element #\0)))
      (dotimes (i 8)
        (when (/= (logand (ash n (- i 7)) 1) 0)
          (setf (char s i) #\1)))
      s))

  (defun %r86-regop-pattern (opcode)
    "64-bit DEFINSN bit pattern matching RegOp OPCODE in OPCLASS_REG (111) or OPCLASS_REGX (110).
Bit layout from [ZENTOOL] ucode.h (struct RegOp):
  [63:62] ..  [61:60] 11  [59] .(0=REGX,1=REG)  [58:55] ....(ext)  [54:47] type
  [46:44] ...(pada+sizemsb)  [43:42] size  [41] ss  [40:37] ....(cc)  [36] .(rmod)
  [35:31] reg2  [30:26] reg1  [25:21] reg0  [20] .  [19] mode3  [18:17] ..  [16] isig  [15:0] imm16."
    (concatenate 'string
                 ".. 11 . .... "
                 (%r86-bin8 opcode)
                 " ... size:2 ss:1 .... . reg2:5 reg1:5 reg0:5 . mode3:1 .. isig:1 imm16:16")))

(defmacro defrisc86 (name opclass opcode verified-p &optional (doc ""))
  "Register AMD RISC86 micro-op metadata at compile/load time."
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (setq *risc86-opcodes*
           (cons (list ',name ,opclass ,opcode ,verified-p ,doc)
                 (remove-if (lambda (e) (and (= (second e) ,opclass)
                                             (= (third e) ,opcode)))
                            *risc86-opcodes*)))
     ',name))

(defmacro defr86-regop (name opcode verified-p doc &body body)
  "Define a 64-bit AMD RISC86 RegOp (matching OPCLASS_REG and OPCLASS_REGX) as a core DEFINSN.
Inside BODY, SRC1 is reg[reg1], SRC2 is imm (if mode3=1) else reg[reg0], OLD is reg[reg2],
SZ is size (0..3), BITS is (8 << sz), MASK is the sized bitmask, and SS is the Set Status bit."
  `(progn
     (defrisc86 ,name +opclass-reg+ ,opcode ,verified-p ,doc)
     (definsn risc86 ,name ,(%r86-regop-pattern (symbol-value opcode))
       (:asm ,(string-downcase (symbol-name name)) reg2 reg1 reg0 imm16)
       (:doc ,doc)
       (let* ((sz (logand size 3))
              (bits (risc86-size-bits sz))
              (mask (risc86-size-mask sz))
              (old (reg gpr reg2))
              (src1 (logand (reg gpr reg1) mask))
              (raw2 (if (/= mode3 0)
                        (risc86-imm-val imm16 isig)
                        (reg gpr reg0)))
              (src2 (logand raw2 mask)))
         (declare (type u8 sz bits)
                  (type u64 mask old src1 raw2 src2)
                  (ignorable bits mask old src1 raw2 src2))
         ,@body))))
