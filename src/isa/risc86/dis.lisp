;;;; dis.lisp - symbolic name tables matching [ZENTOOL] risc86.c for AMD RISC86.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.risc86)

(defun risc86-size-suffix (sz)
  "Return the single-character operand size suffix for SZ (0..3) ([ZENTOOL] risc86.c)."
  (case (logand sz 3)
    (0 "b")
    (1 "w")
    (2 "d")
    (t "q")))

(defun risc86-reg-name (reg)
  "Return the symbolic name for micro-register REG (0..31) ([ZENTOOL] risc86.c)."
  (case reg
    (16 "rax") (17 "rcx") (18 "rdx") (19 "rbx")
    (20 "rsp") (21 "rbp") (22 "rsi") (23 "rdi")
    (24 "r8")  (25 "r9")  (26 "r10") (27 "r11")
    (28 "r12") (29 "r13") (30 "r14") (31 "r15")
    (t (if (and (>= reg 0) (< reg 16))
           (format nil "reg~D" reg)
           "<bad>"))))

(defun risc86-seg-name (seg)
  "Return the symbolic segment name for 4-bit SEG ([ZENTOOL] risc86.c & [US6336178B1])."
  (case seg
    (0 "vs")
    (5 "ms")
    (6 "ls")
    (9 "ps")
    (t (if (and (>= seg 0) (<= seg 15))
           (format nil "~D" seg)
           "<bad>"))))

(defun risc86-op-name (opclass opcode)
  "Return the mnemonic string for (OPCLASS, OPCODE) ([ZENTOOL] risc86.c)."
  (cond
    ((or (= opclass +opclass-reg+) (= opclass +opclass-regx+))
     (case opcode
       (#x19 "nsub")    (#x30 "and")    (#x40 "shl")    (#x41 "bll")
       (#x42 "rol")     (#x44 "rlc")    (#x46 "rrd")    (#x47 "src")
       (#x48 "shr")     (#x4A "ror")    (#x4C "rrc")    (#x4F "srd")
       (#x50 "sub")     (#x52 "sbb")    (#x55 "nadd")   (#x5C "add2")
       (#x5D "adc")     (#x5E "add3")   (#x5F "add")    (#x6F "vzeroupper_64b")
       (#x70 "popcnt")  (#x72 "sbit")   (#x7F "vzeroupper_32b")
       (#x93 "mov2")    (#xA0 "mov")    (#xA9 "bswap")  (#xB5 "xor")
       (#xBE "or")
       (t "<bad>")))
    ((or (= opclass +opclass-st+) (= opclass +opclass-stn+))
     (if (= opcode +op-st+) "ld" "<bad>"))
    ((= opclass +opclass-ld+)
     (if (= opcode +op-ld+) "st" "<bad>"))
    ((= opclass +opclass-br+)
     (if (= opcode +op-jmp+) "jmp" "<bad>"))
    ((= opclass +opclass-spec+)
     (if (= opcode +op-nop+) "nop" "<bad>"))
    (t "<bad>")))
