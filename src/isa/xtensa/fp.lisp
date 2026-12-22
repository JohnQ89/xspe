;;;; fp.lisp - Xtensa Floating-Point Coprocessor Options (:fp single-precision and :dfp double-precision DFPU).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; [XTISA] 4.3.11 (Floating-Point Coprocessor), [QEMUXT] core-de233_fpu/xtensa-modules.c.inc,
;;;; translate.c and fpu_helper.c (read as facts).
;;;;
;;;; Register file: 16 64-bit registers f0-f15 (state.lisp, fr). Double-precision
;;;; instructions use all 64 bits; single-precision instructions read the low 32 bits
;;;; and zero-extend their 32-bit results to 64 bits. MOV.S, MOVEQZ.S..MOVT.S and
;;;; ADDEXPM.S copy the full 64-bit register, as the DFPU does.
;;;;
;;;; Control/status user registers:
;;;;   FCR (UR 232): bits 1..0 rounding mode (0=RNE, 1=RTZ, 2=RUP, 3=RDN), bits 6..2 enables.
;;;;   FSR (UR 233): bits 11..7 sticky flags (7=I, 8=U, 9=O, 10=Z, 11=V).
;;;;
;;;; Iterative division and square root sequences (DIV0/SQRT0/NEXP01/ADDEXP/DIVN with
;;;; MKDADJ/MKSADJ/ADDEXPM): as in [QEMUXT], MKDADJ computes fs / fr and MKSADJ computes
;;;; sqrt(fs) in the FCR rounding mode with IEEE flags, ADDEXPM copies the result into
;;;; the destination register, and DIV0/SQRT0/NEXP01/ADDEXP/DIVN are no-ops; MADDN
;;;; computes a round-to-nearest-even FMA without modifying FSR so both standalone MADDN
;;;; and full compiler div/sqrt sequences produce exact IEEE-754 results and flags.

(in-package :isa.xtensa)

;;; ---- coprocessor enable, rounding mode, FSR flags, register views -----------------

(defmacro fp-enable-check ()
  (when (xt-model-has :coprocessor)
    `(when (= (logand (reg cpenable) 1) 0) (raise :cp0-disabled))))

;; Xtensa FCR[1:0] (0=RNE 1=RTZ 2=RUP 3=RDN) -> core rounding code (0=RNE 2=RTZ 3=RUP 4=RDN)
(defmacro xt-rm ()
  `(case (wrap 2 (reg fcr))
     (0 0)
     (1 2)
     (2 3)
     (t 4)))

;; core fflags mask (V=1 Z=2 O=4 U=8 I=16) -> Xtensa FSR sticky bits (I=7 U=8 O=9 Z=10 V=11)
(defun xt-fsr-bits (fl)
  (declare (type (unsigned-byte 32) fl))
  (logior (if (/= (logand fl +fflag-inexact+) 0) #x080 0)
          (if (/= (logand fl +fflag-underflow+) 0) #x100 0)
          (if (/= (logand fl +fflag-overflow+) 0) #x200 0)
          (if (/= (logand fl +fflag-divzero+) 0) #x400 0)
          (if (/= (logand fl +fflag-invalid+) 0) #x800 0)))

(defmacro xt-add-fsr (fl)
  `(set-reg fsr (logior (reg fsr) (xt-fsr-bits ,fl))))

(defmacro fr-s (i) `(wrap 32 (reg fr ,i)))
(defmacro set-fr-s (i v) `(set-reg fr ,i (wrap 64 (wrap 32 ,v))))
(defmacro fr-d (i) `(reg fr ,i))
(defmacro set-fr-d (i v) `(set-reg fr ,i (wrap 64 ,v)))

;;; ---- FCR / FSR user registers (UR 232, 233) ---------------------------------------

(defxt rur.fcr (:asm "rur.fcr" rr) (:doc "RUR.FCR ar")
  (fp-enable-check)
  (set-reg ar rr (reg fcr)))

(defxt wur.fcr (:asm "wur.fcr" tt) (:doc "WUR.FCR at")
  (fp-enable-check)
  (set-reg fcr (logand (reg ar tt) #x7F)))

(defxt rur.fsr (:asm "rur.fsr" rr) (:doc "RUR.FSR ar")
  (fp-enable-check)
  (set-reg ar rr (reg fsr)))

(defxt wur.fsr (:asm "wur.fsr" tt) (:doc "WUR.FSR at")
  (fp-enable-check)
  (set-reg fsr (logand (reg ar tt) #xF80)))

;;; ---- floating-point loads and stores (LSCI op0=3, LSCX op1=8) ---------------------

;; Single-precision immediate loads/stores (offset = imm8 * 4)
(defxt lsi (:asm "lsi" tt ss (:scale imm8 4))
  (:doc "LSI ft, as, 0..1020: load single-precision float")
  (fp-enable-check)
  (with-ea (a 32 (+ (reg ar ss) (ash imm8 2)))
    (set-fr-s tt (mem 32 a))))

(defxt ssi (:asm "ssi" tt ss (:scale imm8 4))
  (:doc "SSI ft, as, 0..1020: store single-precision float")
  (fp-enable-check)
  (with-ea (a 32 (+ (reg ar ss) (ash imm8 2)))
    (set-mem 32 a (fr-s tt))))

(defxt lsip (:asm "lsip" tt ss (:scale imm8 4))
  (:doc "LSIP ft, as, 0..1020: load single-precision float with post-increment")
  (fp-enable-check)
  (with-ea (a 32 (reg ar ss))
    (set-fr-s tt (mem 32 a))
    (set-reg ar ss (wrap 32 (+ a (ash imm8 2))))))

(defxt ssip (:asm "ssip" tt ss (:scale imm8 4))
  (:doc "SSIP ft, as, 0..1020: store single-precision float with post-increment")
  (fp-enable-check)
  (with-ea (a 32 (reg ar ss))
    (set-mem 32 a (fr-s tt))
    (set-reg ar ss (wrap 32 (+ a (ash imm8 2))))))

;; Single-precision indexed loads/stores
(defxt lsx (:asm "lsx" rr ss tt)
  (:doc "LSX fr, as, at: load single-precision float indexed")
  (fp-enable-check)
  (with-ea (a 32 (+ (reg ar ss) (reg ar tt)))
    (set-fr-s rr (mem 32 a))))

(defxt lsxp (:asm "lsxp" rr ss tt)
  (:doc "LSXP fr, as, at: load single-precision float indexed with post-increment")
  (fp-enable-check)
  (with-ea (a 32 (reg ar ss))
    (set-fr-s rr (mem 32 a))
    (set-reg ar ss (wrap 32 (+ a (reg ar tt))))))

(defxt ssx (:asm "ssx" rr ss tt)
  (:doc "SSX fr, as, at: store single-precision float indexed")
  (fp-enable-check)
  (with-ea (a 32 (+ (reg ar ss) (reg ar tt)))
    (set-mem 32 a (fr-s rr))))

(defxt ssxp (:asm "ssxp" rr ss tt)
  (:doc "SSXP fr, as, at: store single-precision float indexed with post-increment")
  (fp-enable-check)
  (with-ea (a 32 (reg ar ss))
    (set-mem 32 a (fr-s rr))
    (set-reg ar ss (wrap 32 (+ a (reg ar tt))))))

;; Double-precision immediate loads/stores (offset = imm8 * 8)
(defxt ldi (:asm "ldi" tt ss (:scale imm8 8))
  (:doc "LDI ft, as, 0..2040: load double-precision float")
  (fp-enable-check)
  (with-ea (a 64 (+ (reg ar ss) (ash imm8 3)))
    (set-fr-d tt (mem 64 a))))

(defxt sdi (:asm "sdi" tt ss (:scale imm8 8))
  (:doc "SDI ft, as, 0..2040: store double-precision float")
  (fp-enable-check)
  (with-ea (a 64 (+ (reg ar ss) (ash imm8 3)))
    (set-mem 64 a (fr-d tt))))

(defxt ldip (:asm "ldip" tt ss (:scale imm8 8))
  (:doc "LDIP ft, as, 0..2040: load double-precision float with post-increment")
  (fp-enable-check)
  (with-ea (a 64 (reg ar ss))
    (set-fr-d tt (mem 64 a))
    (set-reg ar ss (wrap 32 (+ a (ash imm8 3))))))

(defxt sdip (:asm "sdip" tt ss (:scale imm8 8))
  (:doc "SDIP ft, as, 0..2040: store double-precision float with post-increment")
  (fp-enable-check)
  (with-ea (a 64 (reg ar ss))
    (set-mem 64 a (fr-d tt))
    (set-reg ar ss (wrap 32 (+ a (ash imm8 3))))))

;; Double-precision indexed loads/stores
(defxt ldx (:asm "ldx" rr ss tt)
  (:doc "LDX fr, as, at: load double-precision float indexed")
  (fp-enable-check)
  (with-ea (a 64 (+ (reg ar ss) (reg ar tt)))
    (set-fr-d rr (mem 64 a))))

(defxt ldxp (:asm "ldxp" rr ss tt)
  (:doc "LDXP fr, as, at: load double-precision float indexed with post-increment")
  (fp-enable-check)
  (with-ea (a 64 (reg ar ss))
    (set-fr-d rr (mem 64 a))
    (set-reg ar ss (wrap 32 (+ a (reg ar tt))))))

(defxt sdx (:asm "sdx" rr ss tt)
  (:doc "SDX fr, as, at: store double-precision float indexed")
  (fp-enable-check)
  (with-ea (a 64 (+ (reg ar ss) (reg ar tt)))
    (set-mem 64 a (fr-d rr))))

(defxt sdxp (:asm "sdxp" rr ss tt)
  (:doc "SDXP fr, as, at: store double-precision float indexed with post-increment")
  (fp-enable-check)
  (with-ea (a 64 (reg ar ss))
    (set-mem 64 a (fr-d rr))
    (set-reg ar ss (wrap 32 (+ a (reg ar tt))))))

;;; ---- arithmetic, FMA, conversions, and div/sqrt helpers ---------------------------

;; Binary op with DFPU first-NaN-quieted propagation and FSR flag update
(defmacro xt-fp-bin (fmt op a b)
  (let ((va (gensym "A")) (vb (gensym "B")) (rm (gensym "RM")))
    `(let ((,va ,a) (,vb ,b) (,rm (xt-rm)))
       (xt-add-fsr (fflags ,op ,fmt ,rm ,va ,vb))
       (cond ((fnan-p ,fmt ,va) (fquiet ,fmt ,va))
             ((fnan-p ,fmt ,vb) (fquiet ,fmt ,vb))
             (t (,op ,fmt ,rm ,va ,vb))))))

;; FMA (c + a*b or c - a*b) with DFPU NaN priority (c, b, a) and invalid on inf*0 + qNaN
(defmacro xt-fp-fma (fmt rm a b c &key neg (flags t))
  (let ((va (gensym "A")) (vb (gensym "B")) (vc (gensym "C")) (vrm (gensym "RM")))
    `(let ((,va ,a) (,vb ,b) (,vc ,c) (,vrm ,rm))
       ,@(when flags
           `((let ((fl (fflags ffma ,fmt ,vrm ,(if neg `(fneg ,fmt ,va) va) ,vb ,vc)))
               (when (and (or (finf-p ,fmt ,va) (finf-p ,fmt ,vb))
                          (or (fzero-p ,fmt ,va) (fzero-p ,fmt ,vb)))
                 (setq fl (logior fl +fflag-invalid+)))
               (xt-add-fsr fl))))
       (cond ((fnan-p ,fmt ,vc) (fquiet ,fmt ,vc))
             ((fnan-p ,fmt ,vb) (fquiet ,fmt ,vb))
             ((fnan-p ,fmt ,va) (fquiet ,fmt ,va))
             (t (ffma ,fmt ,vrm ,(if neg `(fneg ,fmt ,va) va) ,vb ,vc))))))

;; Scale factor 2^k (k in -15..15) as a float bit pattern
(defmacro xt-pow2 (fmt k)
  (ecase fmt
    (:f32 `(ash (+ 127 ,k) 23))
    (:f64 `(ash (wrap 64 (+ 1023 ,k)) 52))))

;; Signed float-to-int with scale 2^tt: NaN -> INT32_MAX (#x7FFFFFFF) + Invalid
(defmacro xt-ftoi (fmt rm src scale)
  (let ((vs (gensym "S")) (vx (gensym "X")))
    `(let ((,vs ,src))
       (if (fnan-p ,fmt ,vs)
           (progn (xt-add-fsr +fflag-invalid+) #x7FFFFFFF)
           (let ((,vx (fmul ,fmt :rne ,vs (xt-pow2 ,fmt ,scale))))
             (xt-add-fsr (fflags fcvt-to-int ,fmt ,rm ,vx -2147483648 2147483647))
             (wrap 32 (fcvt-to-int ,fmt ,rm ,vx -2147483648 2147483647)))))))

;; Unsigned truncate with scale 2^tt: NaN -> #xFFFFFFFF + Invalid; negative converts signed
(defmacro xt-ftoui (fmt src scale)
  (let ((vs (gensym "S")) (vx (gensym "X")) (vr (gensym "R")))
    `(let ((,vs ,src))
       (cond ((fnan-p ,fmt ,vs)
              (xt-add-fsr +fflag-invalid+)
              #xFFFFFFFF)
             ((and (= (fsign ,fmt ,vs) 1) (not (fzero-p ,fmt ,vs)))
              (let* ((,vx (fmul ,fmt :rne ,vs (xt-pow2 ,fmt ,scale)))
                     (,vr (fcvt-to-int ,fmt :rtz ,vx -2147483648 2147483647)))
                (xt-add-fsr (if (/= ,vr 0)
                                +fflag-invalid+
                                (fflags fcvt-to-int ,fmt :rtz ,vx -2147483648 2147483647)))
                (wrap 32 ,vr)))
             (t
              (let ((,vx (fmul ,fmt :rne ,vs (xt-pow2 ,fmt ,scale))))
                (xt-add-fsr (fflags fcvt-to-int ,fmt :rtz ,vx 0 #xFFFFFFFF))
                (wrap 32 (fcvt-to-int ,fmt :rtz ,vx 0 #xFFFFFFFF))))))))

;; Int-to-float with scale 2^(-tt)
(defmacro xt-itof (fmt val scale)
  (let ((vi (gensym "I")) (rm (gensym "RM")) (vf (gensym "F")))
    `(let* ((,vi ,val) (,rm (xt-rm)) (,vf (int-to-f ,fmt ,rm ,vi)))
       (xt-add-fsr (fflags int-to-f ,fmt ,rm ,vi))
       (fmul ,fmt ,rm ,vf (xt-pow2 ,fmt (- ,scale))))))

;; Define the shared FP0/DFP0 arithmetic, FMA, conversion, unary, and div/sqrt instructions
(defmacro def-fp-suite (suffix fmt rd wr)
  (labels ((mnem (base) (format nil "~A.~A" base suffix))
           (sym (base) (intern (string-upcase (mnem base)) :isa.xtensa)))
    (let ((one (ecase fmt (:f32 #x3F800000) (:f64 #x3FF0000000000000)))
          (c0  (ecase fmt (:f32 #x00000000) (:f64 #x0000000000000000)))
          (c1  (ecase fmt (:f32 #x3F800000) (:f64 #x3FF0000000000000)))
          (c2  (ecase fmt (:f32 #x40000000) (:f64 #x4000000000000000)))
          (c3  (ecase fmt (:f32 #x3F000000) (:f64 #x3FE0000000000000))))
      `(progn
         ;; ADD, SUB, MUL
         (defxt ,(sym "add") (:asm ,(mnem "add") rr ss tt)
           (:doc ,(format nil "~:@(~A~) fr, fs, ft" (mnem "add")))
           (fp-enable-check)
           (,wr rr (xt-fp-bin ,fmt fadd (,rd ss) (,rd tt))))
         (defxt ,(sym "sub") (:asm ,(mnem "sub") rr ss tt)
           (:doc ,(format nil "~:@(~A~) fr, fs, ft" (mnem "sub")))
           (fp-enable-check)
           (,wr rr (xt-fp-bin ,fmt fsub (,rd ss) (,rd tt))))
         (defxt ,(sym "mul") (:asm ,(mnem "mul") rr ss tt)
           (:doc ,(format nil "~:@(~A~) fr, fs, ft" (mnem "mul")))
           (fp-enable-check)
           (,wr rr (xt-fp-bin ,fmt fmul (,rd ss) (,rd tt))))

         ;; MADD, MSUB, MADDN, DIVN
         (defxt ,(sym "madd") (:asm ,(mnem "madd") rr ss tt)
           (:doc ,(format nil "~:@(~A~) fr, fs, ft: fr <- fr + fs * ft" (mnem "madd")))
           (fp-enable-check)
           (,wr rr (xt-fp-fma ,fmt (xt-rm) (,rd ss) (,rd tt) (,rd rr))))
         (defxt ,(sym "msub") (:asm ,(mnem "msub") rr ss tt)
           (:doc ,(format nil "~:@(~A~) fr, fs, ft: fr <- fr - fs * ft" (mnem "msub")))
           (fp-enable-check)
           (,wr rr (xt-fp-fma ,fmt (xt-rm) (,rd ss) (,rd tt) (,rd rr) :neg t)))
         (defxt ,(sym "maddn") (:asm ,(mnem "maddn") rr ss tt)
           (:doc ,(format nil "~:@(~A~) fr, fs, ft: fr <- fr + fs * ft (RNE, no flags)" (mnem "maddn")))
           (fp-enable-check)
           (,wr rr (xt-fp-fma ,fmt 0 (,rd ss) (,rd tt) (,rd rr) :flags nil)))
         (defxt ,(sym "divn") (:asm ,(mnem "divn") rr ss tt)
           (:doc ,(format nil "~:@(~A~) fr, fs, ft: divide final step" (mnem "divn")))
           (fp-enable-check)
           nil)

         ;; ROUND, TRUNC, FLOOR, CEIL, UTRUNC
         (defxt ,(sym "round") (:asm ,(mnem "round") rr ss tt)
           (:doc ,(format nil "~:@(~A~) ar, fs, imm4" (mnem "round")))
           (fp-enable-check)
           (set-reg ar rr (xt-ftoi ,fmt :rne (,rd ss) tt)))
         (defxt ,(sym "trunc") (:asm ,(mnem "trunc") rr ss tt)
           (:doc ,(format nil "~:@(~A~) ar, fs, imm4" (mnem "trunc")))
           (fp-enable-check)
           (set-reg ar rr (xt-ftoi ,fmt :rtz (,rd ss) tt)))
         (defxt ,(sym "floor") (:asm ,(mnem "floor") rr ss tt)
           (:doc ,(format nil "~:@(~A~) ar, fs, imm4" (mnem "floor")))
           (fp-enable-check)
           (set-reg ar rr (xt-ftoi ,fmt :rdn (,rd ss) tt)))
         (defxt ,(sym "ceil") (:asm ,(mnem "ceil") rr ss tt)
           (:doc ,(format nil "~:@(~A~) ar, fs, imm4" (mnem "ceil")))
           (fp-enable-check)
           (set-reg ar rr (xt-ftoi ,fmt :rup (,rd ss) tt)))
         (defxt ,(sym "utrunc") (:asm ,(mnem "utrunc") rr ss tt)
           (:doc ,(format nil "~:@(~A~) ar, fs, imm4" (mnem "utrunc")))
           (fp-enable-check)
           (set-reg ar rr (xt-ftoui ,fmt (,rd ss) tt)))

         ;; FLOAT, UFLOAT
         (defxt ,(sym "float") (:asm ,(mnem "float") rr ss tt)
           (:doc ,(format nil "~:@(~A~) fr, as, imm4" (mnem "float")))
           (fp-enable-check)
           (,wr rr (xt-itof ,fmt (sext 32 (reg ar ss)) tt)))
         (defxt ,(sym "ufloat") (:asm ,(mnem "ufloat") rr ss tt)
           (:doc ,(format nil "~:@(~A~) fr, as, imm4" (mnem "ufloat")))
           (fp-enable-check)
           (,wr rr (xt-itof ,fmt (reg ar ss) tt)))

         ;; Unary ops (op2=15): MOV, ABS, CONST, NEG
         (defxt ,(sym "mov") (:asm ,(mnem "mov") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs" (mnem "mov")))
           (fp-enable-check)
           (set-reg fr rr (reg fr ss)))
         (defxt ,(sym "abs") (:asm ,(mnem "abs") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs" (mnem "abs")))
           (fp-enable-check)
           (,wr rr (fabs ,fmt (,rd ss))))
         (defxt ,(sym "const") (:asm ,(mnem "const") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, imm4: load 0.0 / 1.0 / 2.0 / 0.5" (mnem "const")))
           (fp-enable-check)
           (,wr rr (case (logand ss 3) (0 ,c0) (1 ,c1) (2 ,c2) (t ,c3))))
         (defxt ,(sym "neg") (:asm ,(mnem "neg") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs" (mnem "neg")))
           (fp-enable-check)
           (,wr rr (fneg ,fmt (,rd ss))))

         ;; Div / sqrt / reciprocal helpers (op2=15, t=7..15)
         (defxt ,(sym "div0") (:asm ,(mnem "div0") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs: divide initial step" (mnem "div0")))
           (fp-enable-check)
           nil)
         (defxt ,(sym "recip0") (:asm ,(mnem "recip0") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs: reciprocal initial step (1 / fs)" (mnem "recip0")))
           (fp-enable-check)
           (let ((a (,rd ss)))
             (cond ((fnan-p ,fmt a)
                    (when (fsnan-p ,fmt a) (xt-add-fsr +fflag-invalid+))
                    (,wr rr (fquiet ,fmt a)))
                   (t
                    (xt-add-fsr (logand (fflags fdiv ,fmt :rne ,one a)
                                        (logior +fflag-invalid+ +fflag-divzero+)))
                    (,wr rr (fdiv ,fmt :rne ,one a))))))
         (defxt ,(sym "sqrt0") (:asm ,(mnem "sqrt0") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs: square root initial step" (mnem "sqrt0")))
           (fp-enable-check)
           nil)
         (defxt ,(sym "rsqrt0") (:asm ,(mnem "rsqrt0") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs: reciprocal square root initial step (1 / sqrt(fs))" (mnem "rsqrt0")))
           (fp-enable-check)
           (let ((a (,rd ss)))
             (cond ((fnan-p ,fmt a)
                    (when (fsnan-p ,fmt a) (xt-add-fsr +fflag-invalid+))
                    (,wr rr (fquiet ,fmt a)))
                   ((fzero-p ,fmt a)
                    (xt-add-fsr +fflag-divzero+)
                    (,wr rr (finfinity ,fmt (fsign ,fmt a))))
                   ((= (fsign ,fmt a) 1)
                    (xt-add-fsr +fflag-invalid+)
                    (,wr rr (fdefault-nan ,fmt)))
                   (t
                    (,wr rr (fdiv ,fmt :rne ,one (fsqrt ,fmt :rne a)))))))
         (defxt ,(sym "nexp01") (:asm ,(mnem "nexp01") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs: narrow exponent range" (mnem "nexp01")))
           (fp-enable-check)
           nil)
         (defxt ,(sym "mksadj") (:asm ,(mnem "mksadj") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs: square root adjustment / sqrt(fs)" (mnem "mksadj")))
           (fp-enable-check)
           (let ((a (,rd ss)) (rm (xt-rm)))
             (xt-add-fsr (fflags fsqrt ,fmt rm a))
             (,wr rr (if (fnan-p ,fmt a) (fquiet ,fmt a) (fsqrt ,fmt rm a)))))
         (defxt ,(sym "mkdadj") (:asm ,(mnem "mkdadj") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs: divide adjustment / fs / fr" (mnem "mkdadj")))
           (fp-enable-check)
           (,wr rr (xt-fp-bin ,fmt fdiv (,rd ss) (,rd rr))))
         (defxt ,(sym "addexp") (:asm ,(mnem "addexp") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs: add exponent" (mnem "addexp")))
           (fp-enable-check)
           nil)
         (defxt ,(sym "addexpm") (:asm ,(mnem "addexpm") rr ss)
           (:doc ,(format nil "~:@(~A~) fr, fs: add exponent from mantissa" (mnem "addexpm")))
           (fp-enable-check)
           (set-reg fr rr (reg fr ss)))))))

(def-fp-suite "s" :f32 fr-s set-fr-s)
(def-fp-suite "d" :f64 fr-d set-fr-d)

;;; ---- format conversions and AR <-> FR transfers -----------------------------------

;; CVTD.S fr, fs: single -> double (exact; widens NaN payload, signals invalid on sNaN)
(defxt cvtd.s (:asm "cvtd.s" rr ss)
  (:doc "CVTD.S fr, fs: convert single-precision to double-precision")
  (fp-enable-check)
  (let ((a (fr-s ss)))
    (if (fnan-p :f32 a)
        (progn
          (when (fsnan-p :f32 a) (xt-add-fsr +fflag-invalid+))
          (set-fr-d rr (logior (ash (wrap 64 (fsign :f32 a)) 63)
                               #x7FF8000000000000
                               (ash (wrap 64 (bit-field a 0 22)) 29))))
        (set-fr-d rr (fcvt :f64 :f32 :rne a)))))

;; CVTS.D fr, fs: double -> single (FCR rounding mode; narrows NaN payload, updates FSR)
(defxt cvts.d (:asm "cvts.d" rr ss)
  (:doc "CVTS.D fr, fs: convert double-precision to single-precision")
  (fp-enable-check)
  (let ((a (fr-d ss)))
    (if (fnan-p :f64 a)
        (progn
          (when (fsnan-p :f64 a) (xt-add-fsr +fflag-invalid+))
          (set-fr-s rr (logior (ash (fsign :f64 a) 31)
                               #x7FC00000
                               (wrap 32 (bit-field a 29 22)))))
        (let ((rm (xt-rm)))
          (xt-add-fsr (fflags fcvt :f32 :f64 rm a))
          (set-fr-s rr (fcvt :f32 :f64 rm a))))))

;; RFR / WFR / RFRD / WFRD
(defxt rfr (:asm "rfr" rr ss)
  (:doc "RFR ar, fs: move low 32 bits of fs to ar")
  (fp-enable-check)
  (set-reg ar rr (fr-s ss)))

(defxt wfr (:asm "wfr" rr ss)
  (:doc "WFR fr, as: move as to low 32 bits of fr")
  (fp-enable-check)
  (set-fr-s rr (reg ar ss)))

(defxt rfrd (:asm "rfrd" rr ss)
  (:doc "RFRD ar, fs: move high 32 bits of fs to ar")
  (fp-enable-check)
  (set-reg ar rr (wrap 32 (bit-field (fr-d ss) 32 32))))

(defxt wfrd (:asm "wfrd" rr ss tt)
  (:doc "WFRD fr, as, at: compose 64-bit fr from high word as and low word at")
  (fp-enable-check)
  (set-fr-d rr (logior (ash (wrap 64 (reg ar ss)) 32) (wrap 64 (reg ar tt)))))

;;; ---- comparisons (FP1 op1=11, DFP1 op1=14) ----------------------------------------

(defmacro def-fp-cmp (suffix fmt rd)
  (labels ((mnem (base) (format nil "~A.~A" base suffix))
           (sym (base) (intern (string-upcase (mnem base)) :isa.xtensa)))
    `(progn
       (defxt ,(sym "un") (:asm ,(mnem "un") rr ss tt)
         (:doc ,(format nil "~:@(~A~) br, fs, ft: unordered" (mnem "un")))
         (fp-enable-check)
         (let ((a (,rd ss)) (b (,rd tt)))
           (xt-add-fsr (fflags funord ,fmt a b))
           (set-reg br (dpb (funord ,fmt a b) (byte 1 rr) (reg br)))))
       (defxt ,(sym "oeq") (:asm ,(mnem "oeq") rr ss tt)
         (:doc ,(format nil "~:@(~A~) br, fs, ft: ordered equal" (mnem "oeq")))
         (fp-enable-check)
         (let ((a (,rd ss)) (b (,rd tt)))
           (xt-add-fsr (fflags feq ,fmt a b))
           (set-reg br (dpb (feq ,fmt a b) (byte 1 rr) (reg br)))))
       (defxt ,(sym "ueq") (:asm ,(mnem "ueq") rr ss tt)
         (:doc ,(format nil "~:@(~A~) br, fs, ft: unordered or equal" (mnem "ueq")))
         (fp-enable-check)
         (let ((a (,rd ss)) (b (,rd tt)))
           (xt-add-fsr (fflags feq ,fmt a b))
           (set-reg br (dpb (logior (feq ,fmt a b) (funord ,fmt a b)) (byte 1 rr) (reg br)))))
       (defxt ,(sym "olt") (:asm ,(mnem "olt") rr ss tt)
         (:doc ,(format nil "~:@(~A~) br, fs, ft: ordered less than (signaling)" (mnem "olt")))
         (fp-enable-check)
         (let ((a (,rd ss)) (b (,rd tt)))
           (when (= (fcmp-signals ,fmt :lt a b) 1) (xt-add-fsr +fflag-invalid+))
           (set-reg br (dpb (flt ,fmt a b) (byte 1 rr) (reg br)))))
       (defxt ,(sym "ult") (:asm ,(mnem "ult") rr ss tt)
         (:doc ,(format nil "~:@(~A~) br, fs, ft: unordered or less than" (mnem "ult")))
         (fp-enable-check)
         (let ((a (,rd ss)) (b (,rd tt)))
           (xt-add-fsr (fflags flt ,fmt a b))
           (set-reg br (dpb (logior (flt ,fmt a b) (funord ,fmt a b)) (byte 1 rr) (reg br)))))
       (defxt ,(sym "ole") (:asm ,(mnem "ole") rr ss tt)
         (:doc ,(format nil "~:@(~A~) br, fs, ft: ordered less or equal (signaling)" (mnem "ole")))
         (fp-enable-check)
         (let ((a (,rd ss)) (b (,rd tt)))
           (when (= (fcmp-signals ,fmt :le a b) 1) (xt-add-fsr +fflag-invalid+))
           (set-reg br (dpb (fle ,fmt a b) (byte 1 rr) (reg br)))))
       (defxt ,(sym "ule") (:asm ,(mnem "ule") rr ss tt)
         (:doc ,(format nil "~:@(~A~) br, fs, ft: unordered or less or equal" (mnem "ule")))
         (fp-enable-check)
         (let ((a (,rd ss)) (b (,rd tt)))
           (xt-add-fsr (fflags fle ,fmt a b))
           (set-reg br (dpb (logior (fle ,fmt a b) (funord ,fmt a b)) (byte 1 rr) (reg br))))))))

(def-fp-cmp "s" :f32 fr-s)
(def-fp-cmp "d" :f64 fr-d)

;;; ---- conditional moves (FP1 op1=11, op2=8..13; full 64-bit on DFPU) ---------------

(defxt moveqz.s (:asm "moveqz.s" rr ss tt)
  (:doc "MOVEQZ.S fr, fs, at: move if at = 0")
  (fp-enable-check)
  (when (= (reg ar tt) 0) (set-reg fr rr (reg fr ss))))

(defxt movnez.s (:asm "movnez.s" rr ss tt)
  (:doc "MOVNEZ.S fr, fs, at: move if at /= 0")
  (fp-enable-check)
  (when (/= (reg ar tt) 0) (set-reg fr rr (reg fr ss))))

(defxt movltz.s (:asm "movltz.s" rr ss tt)
  (:doc "MOVLTZ.S fr, fs, at: move if at < 0")
  (fp-enable-check)
  (when (< (sext 32 (reg ar tt)) 0) (set-reg fr rr (reg fr ss))))

(defxt movgez.s (:asm "movgez.s" rr ss tt)
  (:doc "MOVGEZ.S fr, fs, at: move if at >= 0")
  (fp-enable-check)
  (when (>= (sext 32 (reg ar tt)) 0) (set-reg fr rr (reg fr ss))))

(defxt movf.s (:asm "movf.s" rr ss tt)
  (:doc "MOVF.S fr, fs, bt: move if bt = 0")
  (fp-enable-check)
  (when (= (bit-at (reg br) tt) 0) (set-reg fr rr (reg fr ss))))

(defxt movt.s (:asm "movt.s" rr ss tt)
  (:doc "MOVT.S fr, fs, bt: move if bt = 1")
  (fp-enable-check)
  (when (= (bit-at (reg br) tt) 1) (set-reg fr rr (reg fr ss))))
