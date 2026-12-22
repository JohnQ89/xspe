;;;; alu.lisp - Xtensa computation: add, logic, shifts, moves, and the options' multiply, divide, misc operations and Booleans.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Each instruction from its page in [XTISA] chapter 6 ("Operation"), its
;;;; encoding and the names of its fields from the table (gen/opcodes.lisp).
;;;;
;;;; Undefined results [XTISA]: SLLI with its shift field 0 ("the result of
;;;; this instruction is undefined") and ANY4, ALL4, ANY8, ALL8 with a bs
;;;; that is not a multiple of 4 or 8 ("the operation of this instruction
;;;; is not defined") are (undefined 32) and (undefined 1). QUOS of
;;;; -2147483648 by -1 is "not detected": the quotient 2^31 wrapped to 32
;;;; bits, as the operation's 32-bit result.

(in-package :isa.xtensa)

;; an AR as a signed 32-bit integer
(defmacro sreg (n) `(sext 32 (reg ar ,n)))

;; Boolean register N (Boolean Option) and its write
(defmacro bbit (n) `(bit-at (reg br) ,n))
(defmacro set-bbit (n v) `(set-reg br (dpb ,v (byte 1 ,n) (reg br))))

;;; ---- the core: add, subtract, logic [XTISA] 6 ---------------------------------------

(defxt add (:asm "add" rr ss tt) (:doc "ADD ar, as, at")
  (set-reg ar rr (wrap 32 (+ (reg ar ss) (reg ar tt)))))
(defxt addx2 (:asm "addx2" rr ss tt) (:doc "ADDX2: (as << 1) + at")
  (set-reg ar rr (wrap 32 (+ (ash (reg ar ss) 1) (reg ar tt)))))
(defxt addx4 (:asm "addx4" rr ss tt) (:doc "ADDX4: (as << 2) + at")
  (set-reg ar rr (wrap 32 (+ (ash (reg ar ss) 2) (reg ar tt)))))
(defxt addx8 (:asm "addx8" rr ss tt) (:doc "ADDX8: (as << 3) + at")
  (set-reg ar rr (wrap 32 (+ (ash (reg ar ss) 3) (reg ar tt)))))
(defxt sub (:asm "sub" rr ss tt) (:doc "SUB ar, as, at")
  (set-reg ar rr (wrap 32 (- (reg ar ss) (reg ar tt)))))
(defxt subx2 (:asm "subx2" rr ss tt) (:doc "SUBX2: (as << 1) - at")
  (set-reg ar rr (wrap 32 (- (ash (reg ar ss) 1) (reg ar tt)))))
(defxt subx4 (:asm "subx4" rr ss tt) (:doc "SUBX4: (as << 2) - at")
  (set-reg ar rr (wrap 32 (- (ash (reg ar ss) 2) (reg ar tt)))))
(defxt subx8 (:asm "subx8" rr ss tt) (:doc "SUBX8: (as << 3) - at")
  (set-reg ar rr (wrap 32 (- (ash (reg ar ss) 3) (reg ar tt)))))
(defxt and (:asm "and" rr ss tt) (:doc "AND ar, as, at")
  (set-reg ar rr (wrap 32 (logand (reg ar ss) (reg ar tt)))))
(defxt or (:asm "or" rr ss tt) (:doc "OR ar, as, at")
  (set-reg ar rr (wrap 32 (logior (reg ar ss) (reg ar tt)))))
(defxt xor (:asm "xor" rr ss tt) (:doc "XOR ar, as, at")
  (set-reg ar rr (wrap 32 (logxor (reg ar ss) (reg ar tt)))))
(defxt neg (:asm "neg" rr tt) (:doc "NEG ar, at: 0 - at")
  (set-reg ar rr (wrap 32 (- (reg ar tt)))))
;; "ABS ... the absolute value of at ... -2^31 ... yields -2^31" [XTISA] 6, ABS
(defxt abs (:asm "abs" rr tt) (:doc "ABS ar, at")
  (set-reg ar rr (wrap 32 (abs (sreg tt)))))

;; ADDI at, as, -128..127; ADDMI at, as, -32768..32512 (a multiple of 256)
(defxt addi (:asm "addi" tt ss (:simm imm8)) (:doc "ADDI at, as, imm8")
  (set-reg ar tt (wrap 32 (+ (reg ar ss) (sext 8 imm8)))))
(defxt addmi (:asm "addmi" tt ss (:sscale imm8 256)) (:doc "ADDMI at, as, imm8 << 8")
  (set-reg ar tt (wrap 32 (+ (reg ar ss) (ash (sext 8 imm8) 8)))))
;; MOVI at, -2048..2047: the s field holds imm12's bits 11..8
(defxt movi (:asm "movi" tt (:split imm12bhi imm12blo :signed t)) (:doc "MOVI at, imm12")
  (set-reg ar tt (wrap 32 (sext 12 (logior (ash imm12bhi 8) imm12blo)))))

;;; ---- the Code Density Option's computation [XTISA] 4.3.1 ---------------------------

(defxt add.n (:asm "add.n" rr ss tt) (:doc "ADD.N ar, as, at")
  (set-reg ar rr (wrap 32 (+ (reg ar ss) (reg ar tt)))))
;; ADDI.N ar, as, -1 or 1..15: "the immediate ... 0 encodes -1" [XTISA] 6, ADDI.N
(defxt addi.n (:asm "addi.n" rr ss (:addin tt)) (:doc "ADDI.N ar, as, imm")
  (set-reg ar rr (wrap 32 (+ (reg ar ss) (if (= tt 0) -1 tt)))))
(defxt mov.n (:asm "mov.n" tt ss) (:doc "MOV.N at, as")
  (set-reg ar tt (reg ar ss)))
;; MOVI.N as, -32..95: imm7 sign-extended "with the logical and of its two
;; most significant bits" [XTISA] 6, MOVI.N
(defxt movi.n (:asm "movi.n" ss (:movin imm7hi imm7lo))
  (:doc "MOVI.N as, imm7")
  (let ((imm7 (logior (ash imm7hi 4) imm7lo)))
    (set-reg ar ss (wrap 32 (if (= (logand imm7 #x60) #x60) (- imm7 128) imm7)))))

;;; ---- shifts [XTISA] 3.6.4, 6 ----------------------------------------------------------
;;;
;;; SAR holds 0..63. SRC, SRL, SRA and SLL shift a 64-bit value right by
;;; SAR and keep its low 32 bits: SRC as || at, SRL 0^32 || at, SRA at
;;; sign-extended, SLL as || 0^32 (so SSL's SAR = 32 - n shifts left by n).

(defxt extui (:asm "extui" rr tt (:split saehi saelo) (:sub op2 1))
  (:doc "EXTUI ar, at, shiftimm, maskimm")
  (set-reg ar rr (wrap 32 (logand (ash (reg ar tt) (- (logior (ash saehi 4) saelo))) (ones (+ op2 1))))))
;; SLLI ar, as, 1..31: the field holds 32 - the shift
(defxt slli (:asm "slli" rr ss (:neg32 salhi sallo))
  (:doc "SLLI ar, as, sa")
  (let ((f (logior (ash salhi 4) sallo)))
    (set-reg ar rr (if (= f 0) (undefined 32) (wrap 32 (ash (reg ar ss) (- 32 f)))))))
(defxt srai (:asm "srai" rr tt (:split sargthi sargtlo))
  (:doc "SRAI ar, at, sa")
  (set-reg ar rr (wrap 32 (ash (sreg tt) (- (logior (ash sargthi 4) sargtlo))))))
(defxt srli (:asm "srli" rr tt ss) (:doc "SRLI ar, at, 0..15")
  (set-reg ar rr (wrap 32 (ash (reg ar tt) (- ss)))))
(defxt src (:asm "src" rr ss tt) (:doc "SRC ar, as, at: (as || at) >> SAR")
  (set-reg ar rr (wrap 32 (ash (logior (ash (reg ar ss) 32) (reg ar tt)) (- (reg sar))))))
(defxt srl (:asm "srl" rr tt) (:doc "SRL ar, at: (0 || at) >> SAR")
  (set-reg ar rr (wrap 32 (ash (reg ar tt) (- (reg sar))))))
(defxt sll (:asm "sll" rr ss) (:doc "SLL ar, as: (as || 0) >> SAR")
  (set-reg ar rr (wrap 32 (ash (ash (reg ar ss) 32) (- (reg sar))))))
(defxt sra (:asm "sra" rr tt) (:doc "SRA ar, at: at sign-extended >> SAR")
  (set-reg ar rr (wrap 32 (ash (sreg tt) (- (reg sar))))))

(defxt ssr (:asm "ssr" ss) (:doc "SSR as: SAR <- as[4:0]")
  (set-reg sar (wrap 5 (reg ar ss))))
(defxt ssl (:asm "ssl" ss) (:doc "SSL as: SAR <- 32 - as[4:0]")
  (set-reg sar (- 32 (wrap 5 (reg ar ss)))))
(defxt ssa8l (:asm "ssa8l" ss) (:doc "SSA8L as: SAR <- as[1:0] * 8")
  (set-reg sar (ash (wrap 2 (reg ar ss)) 3)))
(defxt ssa8b (:asm "ssa8b" ss) (:doc "SSA8B as: SAR <- 32 - as[1:0] * 8")
  (set-reg sar (- 32 (ash (wrap 2 (reg ar ss)) 3))))
(defxt ssai (:asm "ssai" (:split sashi saslo)) (:doc "SSAI 0..31")
  (set-reg sar (logior (ash sashi 4) saslo)))

;;; ---- Miscellaneous Operations Option [XTISA] 4.3.8 -------------------------------

(defxt nsa (:asm "nsa" tt ss) (:doc "NSA at, as: the redundant sign bits")
  (set-reg ar tt (cls 32 (reg ar ss))))
(defxt nsau (:asm "nsau" tt ss) (:doc "NSAU at, as: the leading zeros, 32 for 0")
  (set-reg ar tt (clz 32 (reg ar ss))))
(defxt min (:asm "min" rr ss tt) (:doc "MIN ar, as, at (signed)")
  (set-reg ar rr (if (< (sreg ss) (sreg tt)) (reg ar ss) (reg ar tt))))
(defxt max (:asm "max" rr ss tt) (:doc "MAX ar, as, at (signed)")
  (set-reg ar rr (if (< (sreg ss) (sreg tt)) (reg ar tt) (reg ar ss))))
(defxt minu (:asm "minu" rr ss tt) (:doc "MINU ar, as, at")
  (set-reg ar rr (if (< (reg ar ss) (reg ar tt)) (reg ar ss) (reg ar tt))))
(defxt maxu (:asm "maxu" rr ss tt) (:doc "MAXU ar, as, at")
  (set-reg ar rr (if (< (reg ar ss) (reg ar tt)) (reg ar tt) (reg ar ss))))
;; SEXT ar, as, 7..22: bit imm of as copied to the bits above; the t field holds imm - 7
(defxt sext (:asm "sext" rr ss (:sub tt 7)) (:doc "SEXT ar, as, imm")
  (set-reg ar rr (wrap 32 (sext (+ tt 8) (reg ar ss)))))
;; CLAMPS ar, as, 7..22: as clamped to the signed range of imm + 1 bits
(defxt clamps (:asm "clamps" rr ss (:sub tt 7)) (:doc "CLAMPS ar, as, imm")
  (let ((hi (- (ash 1 (+ tt 7)) 1)) (lo (- (ash 1 (+ tt 7)))) (x (sreg ss)))
    (set-reg ar rr (wrap 32 (if (< x lo) lo (if (> x hi) hi x))))))

;; SALT and SALTU: the later hardware's set if less than ([QEMUXT]
;; translate.c, translate_salt; not in [XTISA])
(defxt salt (:asm "salt" rr ss tt) (:doc "SALT ar, as, at: ar <- 1 if as < at (signed), else 0")
  (set-reg ar rr (b2i (< (sreg ss) (sreg tt)))))
(defxt saltu (:asm "saltu" rr ss tt) (:doc "SALTU ar, as, at: ar <- 1 if as < at, else 0")
  (set-reg ar rr (b2i (< (reg ar ss) (reg ar tt)))))

;;; ---- conditional moves [XTISA] 6 --------------------------------------------------

(defxt moveqz (:asm "moveqz" rr ss tt) (:doc "MOVEQZ: ar <- as if at = 0")
  (set-reg ar rr (if (= (reg ar tt) 0) (reg ar ss) (reg ar rr))))
(defxt movnez (:asm "movnez" rr ss tt) (:doc "MOVNEZ: ar <- as if at /= 0")
  (set-reg ar rr (if (/= (reg ar tt) 0) (reg ar ss) (reg ar rr))))
(defxt movltz (:asm "movltz" rr ss tt) (:doc "MOVLTZ: ar <- as if at < 0")
  (set-reg ar rr (if (< (sreg tt) 0) (reg ar ss) (reg ar rr))))
(defxt movgez (:asm "movgez" rr ss tt) (:doc "MOVGEZ: ar <- as if at >= 0")
  (set-reg ar rr (if (>= (sreg tt) 0) (reg ar ss) (reg ar rr))))
(defxt movf (:asm "movf" rr ss tt) (:doc "MOVF: ar <- as if bt is false")
  (set-reg ar rr (if (= (bbit tt) 0) (reg ar ss) (reg ar rr))))
(defxt movt (:asm "movt" rr ss tt) (:doc "MOVT: ar <- as if bt is true")
  (set-reg ar rr (if (= (bbit tt) 1) (reg ar ss) (reg ar rr))))

;;; ---- multiply and divide [XTISA] 4.3.4 to 4.3.6 ------------------------------------

(defxt mul16u (:asm "mul16u" rr ss tt) (:doc "MUL16U: as[15:0] * at[15:0]")
  (set-reg ar rr (wrap 32 (* (wrap 16 (reg ar ss)) (wrap 16 (reg ar tt))))))
(defxt mul16s (:asm "mul16s" rr ss tt) (:doc "MUL16S: as[15:0] * at[15:0], signed")
  (set-reg ar rr (wrap 32 (* (sext 16 (reg ar ss)) (sext 16 (reg ar tt))))))
(defxt mull (:asm "mull" rr ss tt) (:doc "MULL: the low 32 bits of as * at")
  (set-reg ar rr (wrap 32 (* (reg ar ss) (reg ar tt)))))
(defxt muluh (:asm "muluh" rr ss tt) (:doc "MULUH: the high 32 bits, unsigned")
  (set-reg ar rr (mulh 32 (reg ar ss) (reg ar tt) :unsigned)))
(defxt mulsh (:asm "mulsh" rr ss tt) (:doc "MULSH: the high 32 bits, signed")
  (set-reg ar rr (mulh 32 (reg ar ss) (reg ar tt) :signed)))
;; a divisor of 0: an Integer Divide by Zero exception [XTISA] 6, QUOU
(defxt quou (:asm "quou" rr ss tt) (:doc "QUOU ar, as, at")
  (if (= (reg ar tt) 0) (raise :divide-error) (set-reg ar rr (wrap 32 (truncate (reg ar ss) (reg ar tt))))))
(defxt quos (:asm "quos" rr ss tt) (:doc "QUOS ar, as, at")
  (if (= (reg ar tt) 0) (raise :divide-error) (set-reg ar rr (wrap 32 (truncate (sreg ss) (sreg tt))))))
(defxt remu (:asm "remu" rr ss tt) (:doc "REMU ar, as, at")
  (if (= (reg ar tt) 0) (raise :divide-error) (set-reg ar rr (wrap 32 (rem (reg ar ss) (reg ar tt))))))
(defxt rems (:asm "rems" rr ss tt) (:doc "REMS ar, as, at")
  (if (= (reg ar tt) 0) (raise :divide-error) (set-reg ar rr (wrap 32 (rem (sreg ss) (sreg tt))))))

;;; ---- Boolean Option [XTISA] 4.3.10 -------------------------------------------------

(defxt andb (:asm "andb" rr ss tt) (:doc "ANDB br, bs, bt")
  (set-bbit rr (logand (bbit ss) (bbit tt))))
(defxt andbc (:asm "andbc" rr ss tt) (:doc "ANDBC br, bs, bt: bs and not bt")
  (set-bbit rr (logand (bbit ss) (- 1 (bbit tt)))))
(defxt orb (:asm "orb" rr ss tt) (:doc "ORB br, bs, bt")
  (set-bbit rr (logior (bbit ss) (bbit tt))))
(defxt orbc (:asm "orbc" rr ss tt) (:doc "ORBC br, bs, bt: bs or not bt")
  (set-bbit rr (logior (bbit ss) (- 1 (bbit tt)))))
(defxt xorb (:asm "xorb" rr ss tt) (:doc "XORB br, bs, bt")
  (set-bbit rr (logxor (bbit ss) (bbit tt))))
;; ANY4 ALL4 ANY8 ALL8 bt, bs: bs must be a multiple of 4 (8) (header)
(defxt any4 (:asm "any4" tt ss) (:doc "ANY4 bt, bs")
  (set-bbit tt (if (= (wrap 2 ss) 0) (b2i (/= (bit-field (reg br) ss 4) 0)) (undefined 1))))
(defxt all4 (:asm "all4" tt ss) (:doc "ALL4 bt, bs")
  (set-bbit tt (if (= (wrap 2 ss) 0) (b2i (= (bit-field (reg br) ss 4) 15)) (undefined 1))))
(defxt any8 (:asm "any8" tt ss) (:doc "ANY8 bt, bs")
  (set-bbit tt (if (= (wrap 3 ss) 0) (b2i (/= (bit-field (reg br) ss 8) 0)) (undefined 1))))
(defxt all8 (:asm "all8" tt ss) (:doc "ALL8 bt, bs")
  (set-bbit tt (if (= (wrap 3 ss) 0) (b2i (= (bit-field (reg br) ss 8) 255)) (undefined 1))))
