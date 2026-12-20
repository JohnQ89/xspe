;;;; regop.lisp - AMD Zen RISC86 RegOp (RUX/RUY) encodings and semantics.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Covers all 28 RegOp opcodes catalogued in [ZENTOOL] (risc86.h,
;;;; docs/reference.md, test/regop.sh). Hardware-verified opcodes are marked T;
;;;; partially reverse-engineered or alias opcodes are marked NIL (unverified).

(in-package :isa.risc86)

;;; ---- Width-parametric static helpers (zero bignum allocation) -----------------------------

(defun risc86-add-core (cpu reg2 old a b cin sz ss)
  "Compute A + B + CIN at width SZ, merge into REG2, and update flags."
  (declare (type risc86-cpu cpu) (type u8 reg2 cin sz ss) (type u64 old a b))
  (let* ((bits (risc86-size-bits sz))
         (mask (risc86-size-mask sz))
         (s1 (wrap 64 (+ a b)))
         (s2 (wrap 64 (+ s1 cin)))
         (res (logand s2 mask))
         (cf (if (= sz 3)
                 (if (or (< s1 a) (and (/= cin 0) (= s1 #xFFFFFFFFFFFFFFFF))) 1 0)
                 (if (> (+ (+ a b) cin) mask) 1 0)))
         (sign-pos (- bits 1))
         (of (logand (ash (logand (logxor #xFFFFFFFFFFFFFFFF (logxor a b))
                                  (logxor a res))
                          (- sign-pos))
                     1))
         (af (logand (ash (logxor (logxor a b) res) -4) 1)))
    (declare (type u8 bits sign-pos cf of af) (type u64 mask s1 s2 res))
    (risc86-set-r cpu reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res cf of af ss))
  0)

(defun risc86-sub-core (cpu reg2 old a b bin sz ss)
  "Compute A - B - BIN at width SZ, merge into REG2, and update flags."
  (declare (type risc86-cpu cpu) (type u8 reg2 bin sz ss) (type u64 old a b))
  (let* ((bits (risc86-size-bits sz))
         (mask (risc86-size-mask sz))
         (res (logand (wrap 64 (- (wrap 64 (- a b)) bin)) mask))
         (cf (if (or (< a b) (and (/= bin 0) (= a b))) 1 0))
         (sign-pos (- bits 1))
         (of (logand (ash (logand (logxor a b) (logxor a res)) (- sign-pos)) 1))
         (af (logand (ash (logxor (logxor a b) res) -4) 1)))
    (declare (type u8 bits sign-pos cf of af) (type u64 mask res))
    (risc86-set-r cpu reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res cf of af ss))
  0)

(defun risc86-logic-core (cpu reg2 old res sz ss)
  "Write bitwise result RES at width SZ and update flags (CF=0, OF=0)."
  (declare (type risc86-cpu cpu) (type u8 reg2 sz ss) (type u64 old res))
  (let ((r (logand res (risc86-size-mask sz))))
    (declare (type u64 r))
    (risc86-set-r cpu reg2 (risc86-merge-dest old r sz))
    (risc86-update-flags cpu sz r 0 0 0 ss))
  0)

(defun risc86-rol-val (v cnt bits mask)
  "Rotate V left by CNT bits within a BITS-wide field."
  (declare (type u64 v mask) (type u8 cnt bits))
  (let ((c (logand cnt (- bits 1))))
    (declare (type u8 c))
    (if (= c 0)
        (logand v mask)
        (logand (logior (ash v c) (ash (logand v mask) (- c bits))) mask))))

(defun risc86-ror-val (v cnt bits mask)
  "Rotate V right by CNT bits within a BITS-wide field."
  (declare (type u64 v mask) (type u8 cnt bits))
  (let ((c (logand cnt (- bits 1))))
    (declare (type u8 c))
    (if (= c 0)
        (logand v mask)
        (logand (logior (ash (logand v mask) (- c)) (ash v (- bits c))) mask))))

(defun risc86-bswap-val (v sz)
  "Byte-swap V at operand size SZ."
  (declare (type u64 v) (type u8 sz))
  (case (logand sz 3)
    (0 (logand v #xFF))
    (1 (bswap 16 (logand v #xFFFF)))
    (2 (bswap 32 (logand v #xFFFFFFFF)))
    (t (bswap 64 v))))

;;; ---- Arithmetic RegOps ([ZENTOOL] risc86.h, test/regop.sh) --------------------------------

(defr86-regop add +op-add+ t
  "Add: reg2 <- src1 + src2 ([ZENTOOL] test/regop.sh)"
  (risc86-add-core cpu reg2 old src1 src2 0 sz ss))

(defr86-regop add2 +op-add2+ nil
  "Add variant 2: reg2 <- src1 + src2 (unverified alias; [ZENTOOL] risc86.h)"
  (risc86-add-core cpu reg2 old src1 src2 0 sz ss))

(defr86-regop add3 +op-add3+ nil
  "Add variant 3: reg2 <- src1 + src2 (unverified alias; [ZENTOOL] risc86.h)"
  (risc86-add-core cpu reg2 old src1 src2 0 sz ss))

(defr86-regop adc +op-adc+ t
  "Add with carry (ECF; synced from RFLAGS.CF when ss=1): reg2 <- src1 + src2 + cf ([ZENTOOL] test/regop.sh)"
  (let ((cin (risc86-in-cf cpu ss)))
    (declare (type u8 cin))
    (risc86-add-core cpu reg2 old src1 src2 cin sz ss)))

(defr86-regop sub +op-sub+ t
  "Subtract: reg2 <- src1 - src2 ([ZENTOOL] test/regop.sh)"
  (risc86-sub-core cpu reg2 old src1 src2 0 sz ss))

(defr86-regop sbb +op-sbb+ t
  "Subtract with borrow (ECF; synced from RFLAGS.CF when ss=1): reg2 <- src1 - src2 - cf ([ZENTOOL])"
  (let ((bin (risc86-in-cf cpu ss)))
    (declare (type u8 bin))
    (risc86-sub-core cpu reg2 old src1 src2 bin sz ss)))

(defr86-regop nadd +op-nadd+ t
  "Negated-operand add: reg2 <- (~src1) + src2 ([ZENTOOL] test/regop.sh)"
  (let ((na (logand (logxor src1 mask) mask)))
    (declare (type u64 na))
    (risc86-add-core cpu reg2 old na src2 0 sz ss)))

(defr86-regop nsub +op-nsub+ t
  "Negated reverse subtract: reg2 <- ~(src2 - src1) ([ZENTOOL] test/regop.sh)"
  (let* ((diff (logand (wrap 64 (- src2 src1)) mask))
         (res (logand (logxor diff mask) mask))
         (cf (if (< src2 src1) 1 0)))
    (declare (type u64 diff res) (type u8 cf))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res cf 0 0 ss)))

;;; ---- Bitwise Logic RegOps ([ZENTOOL] risc86.h, test/regop.sh) -----------------------------

(defr86-regop and +op-and+ t
  "Bitwise AND: reg2 <- src1 & src2 ([ZENTOOL] docs/reference.md)"
  (risc86-logic-core cpu reg2 old (logand src1 src2) sz ss))

(defr86-regop or +op-or+ t
  "Bitwise OR: reg2 <- src1 | src2 ([ZENTOOL] test/regop.sh)"
  (risc86-logic-core cpu reg2 old (logior src1 src2) sz ss))

(defr86-regop xor +op-xor+ t
  "Bitwise XOR: reg2 <- src1 ^ src2 ([ZENTOOL] test/regop.sh)"
  (risc86-logic-core cpu reg2 old (logxor src1 src2) sz ss))

;;; ---- Shift & Rotate RegOps ([ZENTOOL] risc86.h, test/regop.sh, [AOHPM]) -------------------

(defr86-regop shl +op-shl+ t
  "Shift left logical: reg2 <- src1 << (src2 & (bits-1)) ([ZENTOOL] test/regop.sh)"
  (let* ((cnt (logand src2 (- bits 1)))
         (res (logand (ash src1 cnt) mask))
         (cf (if (= cnt 0)
                 (risc86-in-cf cpu ss)
                 (logand (ash src1 (- cnt bits)) 1))))
    (declare (type u8 cnt cf) (type u64 res))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res cf 0 0 ss)))

(defr86-regop shr +op-shr+ t
  "Shift right logical: reg2 <- src1 >> (src2 & (bits-1)) ([ZENTOOL] docs/reference.md)"
  (let* ((cnt (logand src2 (- bits 1)))
         (res (logand (ash src1 (- cnt)) mask))
         (cf (if (= cnt 0)
                 (risc86-in-cf cpu ss)
                 (logand (ash src1 (- 1 cnt)) 1))))
    (declare (type u8 cnt cf) (type u64 res))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res cf 0 0 ss)))

(defr86-regop rol +op-rol+ t
  "Rotate left: reg2 <- rol(src1, src2) ([ZENTOOL] test/regop.sh)"
  (let* ((cnt (logand src2 (- bits 1)))
         (res (risc86-rol-val src1 cnt bits mask))
         (cf (if (= cnt 0) (risc86-in-cf cpu ss) (logand res 1))))
    (declare (type u8 cnt cf) (type u64 res))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res cf 0 0 ss)))

(defr86-regop ror +op-ror+ t
  "Rotate right: reg2 <- ror(src1, src2) ([ZENTOOL] test/regop.sh)"
  (let* ((cnt (logand src2 (- bits 1)))
         (res (risc86-ror-val src1 cnt bits mask))
         (cf (if (= cnt 0)
                 (risc86-in-cf cpu ss)
                 (logand (ash res (- 1 bits)) 1))))
    (declare (type u8 cnt cf) (type u64 res))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res cf 0 0 ss)))

(defr86-regop rlc +op-rlc+ nil
  "Rotate left through carry (ECF) (unverified edge counts; [ZENTOOL] risc86.h)"
  (let* ((cin (risc86-in-cf cpu ss))
         (cnt (logand src2 (- bits 1)))
         (v src1)
         (c cin))
    (declare (type u8 cin cnt c) (type u64 v))
    (dotimes (i cnt)
      (let ((msb (logand (ash v (- 1 bits)) 1)))
        (declare (type u8 msb))
        (setq v (logand (logior (ash v 1) c) mask)
              c msb)))
    (set-reg gpr reg2 (risc86-merge-dest old v sz))
    (risc86-update-flags cpu sz v c 0 0 ss)))

(defr86-regop rrc +op-rrc+ nil
  "Rotate right through carry (ECF) (unverified edge counts; [ZENTOOL] risc86.h)"
  (let* ((cin (risc86-in-cf cpu ss))
         (cnt (logand src2 (- bits 1)))
         (v src1)
         (c cin))
    (declare (type u8 cin cnt c) (type u64 v))
    (dotimes (i cnt)
      (let ((lsb (logand v 1)))
        (declare (type u8 lsb))
        (setq v (logand (logior (ash v -1) (ash (logand c 1) (- bits 1))) mask)
              c lsb)))
    (set-reg gpr reg2 (risc86-merge-dest old v sz))
    (risc86-update-flags cpu sz v c 0 0 ss)))

(defr86-regop src +op-src+ nil
  "Shift left with carry fill (ECF) ([ZENTOOL] docs/reference.md, unverified)"
  (let* ((cin (risc86-in-cf cpu ss))
         (cnt (logand src2 (- bits 1)))
         (res (if (= cnt 0)
                  src1
                  (logand (logior (ash src1 cnt) (ash cin (- cnt 1))) mask)))
         (cf (if (= cnt 0) cin (logand (ash src1 (- cnt bits)) 1))))
    (declare (type u8 cin cnt cf) (type u64 res))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res cf 0 0 ss)))

(defr86-regop bll +op-bll+ nil
  "Bit-level shift left (unverified; [ZENTOOL] risc86.h)"
  (let* ((cnt (logand src2 (- bits 1)))
         (res (logand (ash src1 cnt) mask)))
    (declare (type u8 cnt) (type u64 res))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res 0 0 0 ss)))

(defr86-regop rrd +op-rrd+ nil
  "Rotate right double-width / variant (unverified; [ZENTOOL] risc86.h)"
  (let* ((cnt (logand src2 (- bits 1)))
         (res (risc86-ror-val src1 cnt bits mask)))
    (declare (type u8 cnt) (type u64 res))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res 0 0 0 ss)))

(defr86-regop srd +op-srd+ nil
  "Arithmetic shift right (unverified; [ZENTOOL] risc86.h)"
  (let* ((cnt (logand src2 (- bits 1)))
         (sign-bit (if (/= (logand src1 (ash 1 (- bits 1))) 0) 1 0))
         (shifted (ash src1 (- cnt)))
         (fill (if (and (/= sign-bit 0) (/= cnt 0))
                   (logand (logxor mask (ash mask (- cnt))) mask)
                   0))
         (res (logand (logior shifted fill) mask))
         (cf (if (= cnt 0) (risc86-in-cf cpu ss) (logand (ash src1 (- 1 cnt)) 1))))
    (declare (type u8 cnt sign-bit cf) (type u64 shifted fill res))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res cf 0 0 ss)))

;;; ---- Bit manipulation, byte swap, moves & YMM state ([ZENTOOL] risc86.h) ------------------

(defr86-regop popcnt +op-popcnt+ t
  "Population count at width SZ, preserving upper bits for .b/.w ([ZENTOOL] test/regop.sh)"
  (let ((res (popcnt 64 src1)))
    (declare (type u64 res))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res 0 0 0 ss)))

(defr86-regop sbit +op-sbit+ nil
  "Set bit (src2 mod bits) in src1 ([ZENTOOL] docs/reference.md)"
  (let* ((idx (logand src2 (- bits 1)))
         (bit (ash 1 idx))
         (cf (if (/= (logand src1 bit) 0) 1 0))
         (res (logand (logior src1 bit) mask)))
    (declare (type u8 idx cf) (type u64 bit res))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))
    (risc86-update-flags cpu sz res cf 0 0 ss)))

(defr86-regop bswap +op-bswap+ t
  "Byte swap at width SZ ([ZENTOOL] test/regop.sh)"
  (let ((res (risc86-bswap-val src1 sz)))
    (declare (type u64 res))
    (set-reg gpr reg2 (risc86-merge-dest old res sz))))

(defr86-regop mov +op-mov+ t
  "Move: reg2 <- imm16 (when mode3=1) else reg[reg1] ([ZENTOOL] test/regop.sh & docs/reference.md)"
  (let ((val (if (/= mode3 0) src2 src1)))
    (declare (type u64 val))
    (set-reg gpr reg2 (risc86-merge-dest old val sz))))

(defr86-regop mov2 +op-mov2+ nil
  "Move variant 2 (unverified; [ZENTOOL] risc86.h)"
  (let ((val (if (/= mode3 0) src2 src1)))
    (declare (type u64 val))
    (set-reg gpr reg2 (risc86-merge-dest old val sz))))

(defr86-regop vzeroupper32 +op-vzu-32b+ nil
  "VZEROUPPER (32-bit mode): zero upper YMM halves of ymm0..ymm7 ([ZENTOOL] risc86.h)"
  (dotimes (i 8)
    (setf (aref (risc86-ymm-upper cpu) i) 0)))

(defr86-regop vzeroupper64 +op-vzu-64b+ nil
  "VZEROUPPER (64-bit mode): zero upper YMM halves of ymm0..ymm15 ([ZENTOOL] risc86.h)"
  (dotimes (i 16)
    (setf (aref (risc86-ymm-upper cpu) i) 0)))
