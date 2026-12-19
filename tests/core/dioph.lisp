;;;; dioph.lisp - exhaustive verification of src/core/dioph.lisp:
;;;;   1. Multivariate polynomial normal forms & equivalence over Z, Z/2^w Z, GF(2), and GF(2)-bool
;;;;   2. Diophantine rational/weighted interpolation synthesis & domain-exact proofs (BCn/ASTC/255/RGB/SWAR)
;;;;   3. IEEE 754 float bit-hack equivalences (:f32 and :f64 across finite/zero/subnormal/Inf/NaN edges)
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(let ((failures 0))
  (labels
    ((check (label ok &optional detail)
       (unless ok
         (incf failures)
         (format t "FAIL ~A~@[ (~S)~]~%" label detail))))

    ;; ========================================================================
    ;; 1. Polynomial normal forms over Z, Z/2^w Z, GF(2), and GF(2)-bool (ANF)
    ;; ========================================================================
    (check "poly-z-diff-of-sq"
           (dioph-poly-equiv-p '(* (+ a b) (- a b)) '(- (* a a) (* b b)) :ring :int))
    (check "poly-z-cancel"
           (eql (dioph-poly-simplify '(+ x (- y x) (- y)) :ring :int) 0))
    (check "poly-z-neg-mismatch"
           (not (dioph-poly-equiv-p '(* (+ a b) (+ a b)) '(+ (* a a) (* b b)) :ring :int)))
    (check "poly-z-ash-mul"
           (dioph-poly-equiv-p '(+ (ash x 3) (ash x 1) x) '(* 11 x) :ring :int))
    (check "poly-z-strength-reduce-4"
           (equal (dioph-poly-simplify '(+ x x x x) :ring :int) '(ash x 2)))
    (check "poly-z-strength-reduce-5"
           (equal (dioph-poly-simplify '(+ (* 3 x) (* 2 x)) :ring :int) '(+ (ash x 2) x)))
    (check "poly-z-strength-reduce-7"
           (equal (dioph-poly-simplify '(* 7 x) :ring :int) '(- (ash x 3) x)))
    ;; Horner factoring: 1 + 2x + 3x^2 + 4x^3 evaluates identically and uses nested form
    (let* ((raw '(+ 1 (* 2 x) (* 3 (* x x)) (* 4 (* x (* x x)))))
           (horner (dioph-poly-simplify raw :ring :int :horner t :strength-reduce nil)))
      (check "poly-z-horner-equiv" (dioph-poly-equiv-p raw horner :ring :int))
      (check "poly-z-horner-values"
             (loop for v from -5 to 5
                   always (= (dioph-eval-expr raw (list (cons 'x v)))
                             (dioph-eval-expr horner (list (cons 'x v)))))))
    ;; Opaque sub-expressions preserved as atomic indeterminates
    (check "poly-z-opaque-cancel"
           (dioph-poly-equiv-p '(+ (* 3 (ash a -4)) (* 2 (ash a -4)))
                         '(* 5 (ash a -4)) :ring :int))

    ;; Modular bitvectors Z / 2^w Z
    (check "poly-mod8-wrap-cancel"
           (dioph-poly-equiv-p '(+ (* 255 x) x) 0 :ring :int :width 8))
    (check "poly-mod32-lognot"
           (dioph-poly-equiv-p '(+ x (lognot x)) -1 :ring '(:mod 32)))
    (check "poly-mod32-diff-of-sq"
           (dioph-poly-equiv-p '(wrap 32 (* (+ a b) (- a b)))
                         '(wrap 32 (- (* a a) (* b b))) :ring '(:mod 32)))
    ;; Multivariate Newton-box vanishing polynomials over Z / 2^w Z
    (check "poly-mod64-vanish-even-pair"
           (dioph-poly-equiv-p '(* (ash 1 63) (* x (- x 1))) 0 :ring '(:mod 64)))
    (check "poly-mod64-nonvanish-half"
           (not (dioph-poly-equiv-p '(* (ash 1 62) (* x (- x 1))) 0 :ring '(:mod 64))))
    (check "poly-mod32-vanish-4consec"
           (dioph-poly-equiv-p '(* (ash 1 30) (* x (- x 1) (- x 2) (- x 3))) 0 :ring '(:mod 32)))
    (check "poly-mod64-vanish-bivar"
           (dioph-poly-equiv-p '(* (ash 1 62) (* x (- x 1)) (* y (- y 1))) 0 :ring '(:mod 64)))
    (check "poly-mod8-x-sq-plus-x-times-128"
           (dioph-poly-equiv-p '(* 128 (+ (* x x) x)) 0 :ring '(:mod 8)))

    ;; GF(2) carry-less algebra (logxor / clmul)
    (check "poly-gf2-xor-cancel"
           (dioph-poly-equiv-p '(logxor a b a) 'b :ring :gf2))
    (check "poly-gf2-frobenius"
           (dioph-poly-equiv-p '(clmul (logxor a b) (logxor a b))
                         '(logxor (clmul a a) (clmul b b)) :ring :gf2))
    (check "poly-gf2-distributive"
           (dioph-poly-equiv-p '(clmul a (logxor b c))
                         '(logxor (clmul a b) (clmul a c)) :ring :gf2))
    (check "poly-gf2-distinct"
           (not (dioph-poly-equiv-p '(clmul a b) '(logxor a b) :ring :gf2)))

    ;; GF(2)-bool Algebraic Normal Form (bitwise / 1-bit boolean equivalence)
    (check "poly-anf-demorgan-or"
           (dioph-poly-equiv-p '(lognot (logior a b)) '(logand (lognot a) (lognot b)) :ring :gf2-bool))
    (check "poly-anf-demorgan-and"
           (dioph-poly-equiv-p '(lognot (logand a b)) '(logior (lognot a) (lognot b)) :ring :gf2-bool))
    (check "poly-anf-bitwise-mux"
           (dioph-poly-equiv-p '(logior (logand a m) (logand b (lognot m)))
                         '(logxor b (logand (logxor a b) m)) :ring :gf2-bool))
    (check "poly-anf-absorption"
           (dioph-poly-equiv-p '(logior a (logand a b)) 'a :ring :gf2-bool))
    (check "poly-anf-split"
           (dioph-poly-equiv-p '(logxor (logand a b) (logand a (lognot b))) 'a :ring :gf2-bool))
    (check "poly-anf-or-vs-xor-distinct"
           (not (dioph-poly-equiv-p '(logior a b) '(logxor a b) :ring :gf2-bool)))
    (format t "poly: ok~%")

    ;; ========================================================================
    ;; 2. Diophantine integer representations & exhaustive domain proofs
    ;; ========================================================================

    ;; BC1 1/3 and 2/3 over ALL 65,536 (c0, c1) in [0..255]^2
    (let* ((bc1-bf (dioph-synth-interp 2 1 0 3 255 255 :allow-bias nil :xvar 'c0 :yvar 'c1))
           (bc1-ms (dioph-synth-interp 2 1 0 3 255 255 :allow-bias t :xvar 'c0 :yvar 'c1))
           (m-bf (getf bc1-bf :m)) (s-bf (getf bc1-bf :shift))
           (m-ms (getf bc1-ms :m)) (k-ms (getf bc1-ms :k)) (s-ms (getf bc1-ms :shift))
           (bad 0))
      (check "dioph-bc1-bf-params" (and (= m-bf 683) (= (getf bc1-bf :k) 0) (= s-bf 11)) bc1-bf)
      (check "dioph-bc1-ms-params" (and (= m-ms 341) (= k-ms 341) (= s-ms 10)) bc1-ms)
      (dotimes (c0 256)
        (dotimes (c1 256)
          (let* ((n1 (+ (* 2 c0) c1))
                 (n2 (+ c0 (* 2 c1)))
                 (r1 (truncate n1 3))
                 (r2 (truncate n2 3)))
            (unless (and (= (ash (* n1 m-bf) (- s-bf)) r1)
                         (= (ash (* n2 m-bf) (- s-bf)) r2)
                         (= (ash (+ (* n1 m-ms) k-ms) (- s-ms)) r1)
                         (= (ash (+ (* n2 m-ms) k-ms) (- s-ms)) r2))
              (incf bad)))))
      (check "dioph-bc1-exhaustive-65536" (= bad 0) bad))

    ;; BC3/BC4 7-step alpha ramps (k = 1..6) over ALL 65,536 (a0, a1) in [0..255]^2 (393,216 points)
    (let* ((bc3-7 (dioph-synth-interp 6 1 0 7 255 255 :allow-bias nil :xvar 'a0 :yvar 'a1))
           (m7 (getf bc3-7 :m)) (s7 (getf bc3-7 :shift))
           (bad 0))
      (check "dioph-bc3-7-params" (and (= m7 2341) (= (getf bc3-7 :k) 0) (= s7 14)) bc3-7)
      (dotimes (a0 256)
        (dotimes (a1 256)
          (loop for k from 1 to 6 do
            (let ((n (+ (* (- 7 k) a0) (* k a1))))
              (unless (= (ash (* n m7) (- s7)) (truncate n 7))
                (incf bad))))))
      (check "dioph-bc3-7-exhaustive-393216" (= bad 0) bad))

    ;; BC3/BC4 5-step alpha ramps (k = 1..4) over ALL 65,536 (a0, a1) in [0..255]^2 (262,144 points)
    (let* ((bc3-5 (dioph-synth-interp 4 1 0 5 255 255 :allow-bias nil :xvar 'a0 :yvar 'a1))
           (m5 (getf bc3-5 :m)) (s5 (getf bc3-5 :shift))
           (bad 0))
      (check "dioph-bc3-5-params" (and (= m5 1639) (= (getf bc3-5 :k) 0) (= s5 13)) bc3-5)
      (dotimes (a0 256)
        (dotimes (a1 256)
          (loop for k from 1 to 4 do
            (let ((n (+ (* (- 5 k) a0) (* k a1))))
              (unless (= (ash (* n m5) (- s5)) (truncate n 5))
                (incf bad))))))
      (check "dioph-bc3-5-exhaustive-262144" (= bad 0) bad))

    ;; ASTC weight 1/64 & 3/64 and unorm16->unorm8 over ALL 65,536 u16 values
    (let ((w1 (dioph-synth-interp 63 1 32 64 255 255 :xvar 'e0 :yvar 'e1))
          (w3 (dioph-synth-interp 61 3 32 64 255 255 :xvar 'e0 :yvar 'e1)))
      (check "dioph-astc-w1-shift6" (and (= (getf w1 :m) 1) (= (getf w1 :shift) 6)) w1)
      (check "dioph-astc-w3-shift6" (and (= (getf w3 :m) 1) (= (getf w3 :shift) 6)) w3)
      (check "dioph-astc-w3-ir-equiv"
             (dioph-domain-equiv-p '(floor (+ (* 61 e0) (* 3 e1) 32) 64)
                                   (getf w3 :expr) '((e0 0 31) (e1 0 31)))))
    (multiple-value-bind (m k s expr) (dioph-synth-affine 255 32768 65535 0 65535 :var 'c)
      (check "dioph-astc-u16-to-u8-params" (and (= m 255) (= k 32895) (= s 16)) (list m k s expr))
      (let ((bad 0))
        (dotimes (c 65536)
          (unless (= (ash (+ (* c m) k) (- s)) (truncate (+ (* c 255) 32768) 65535))
            (incf bad)))
        (check "dioph-astc-u16-to-u8-exhaustive-65536" (= bad 0) bad)))

    ;; Exact x/255 and rounded (x + 127)/255 Mersenne shift-add over full u16 / u8*u8 ranges
    (let* ((d255 (dioph-synth-mersenne-div 8 :bias 0 :max-n 65535 :var 'x))
           (d255r (dioph-synth-mersenne-div 8 :bias 127 :max-n 65025 :var 'x))
           (bad1 0) (bad2 0))
      (check "dioph-div255-form"
             (equal (getf d255 :expr) '(ash (+ (+ x 1) (ash (+ x 1) -8)) -8)) d255)
      (check "dioph-div255r-form"
             (equal (getf d255r :expr) '(ash (+ (+ x 128) (ash (+ x 128) -8)) -8)) d255r)
      (dotimes (x 65536)
        (let ((t1 (+ x 1)))
          (unless (= (ash (+ t1 (ash t1 -8)) -8) (truncate x 255)) (incf bad1))))
      (dotimes (x 65026)
        (let ((t2 (+ x 128)))
          (unless (= (ash (+ t2 (ash t2 -8)) -8) (truncate (+ x 127) 255)) (incf bad2))))
      (check "dioph-div255-exhaustive-65536" (= bad1 0) bad1)
      (check "dioph-div255-round-exhaustive-65026" (= bad2 0) bad2))

    ;; RGB5->8 & RGB6->8: synthesized affine is 100% bit-exact to rounded floor;
    ;; bit-replication (x<<3)|(x>>2) is exact to (x*33)>>2 (and differs from rounded floor at x=3!)
    (multiple-value-bind (m5 k5 s5 e5) (dioph-synth-affine 255 15 31 0 31 :var 'x)
      (declare (ignore m5 k5 s5))
      (check "dioph-rgb5-affine-vs-floor"
             (dioph-domain-equiv-p '(floor (+ (* x 255) 15) 31) e5 '((x 0 31))))
      (check "dioph-rgb5-bitrep-exact-mul"
             (dioph-domain-equiv-p '(logior (ash x 3) (ash x -2))
                                   '(ash (* x 33) -2) '((x 0 31))))
      (multiple-value-bind (ok env v1 v2)
          (dioph-domain-equiv-p '(floor (+ (* x 255) 15) 31)
                                '(logior (ash x 3) (ash x -2)) '((x 0 31)))
        (check "dioph-rgb5-bitrep-differs-at-3"
               (and (not ok) (= (cdr (assoc 'x env)) 3) (= v1 25) (= v2 24)))))
    (multiple-value-bind (m6 k6 s6 e6) (dioph-synth-affine 255 31 63 0 63 :var 'x)
      (declare (ignore m6 k6 s6))
      (check "dioph-rgb6-affine-vs-floor"
             (dioph-domain-equiv-p '(floor (+ (* x 255) 31) 63) e6 '((x 0 63))))
      (check "dioph-rgb6-bitrep-exact-mul"
             (dioph-domain-equiv-p '(logior (ash x 2) (ash x -4))
                                   '(ash (* x 65) -4) '((x 0 63))))
      (multiple-value-bind (ok env v1 v2)
          (dioph-domain-equiv-p '(floor (+ (* x 255) 31) 63)
                                '(logior (ash x 2) (ash x -4)) '((x 0 63)))
        (check "dioph-rgb6-bitrep-differs-at-11"
               (and (not ok) (= (cdr (assoc 'x env)) 11) (= v1 45) (= v2 44)))))

    ;; Overflow-free SWAR floor & ceil averages over ALL 65,536 (a, b) in [0..255]^2
    (let ((bad 0))
      (dotimes (a 256)
        (dotimes (b 256)
          (unless (and (= (+ (logand a b) (ash (logxor a b) -1)) (ash (+ a b) -1))
                       (= (- (logior a b) (ash (logxor a b) -1)) (ash (+ a b 1) -1)))
            (incf bad))))
      (check "dioph-swar-avg-exhaustive-65536" (= bad 0) bad))
    ;; IR-level domain checker & refutation counterexample test
    (check "dioph-swar-avg-ir"
           (dioph-domain-equiv-p '(ash (+ a b 1) -1)
                                 '(- (logior a b) (ash (logxor a b) -1))
                                 '((a 0 31) (b 0 31))))
    (multiple-value-bind (ok env v1 v2)
        (dioph-domain-equiv-p '(floor n 3) '(ash (* n 341) -10) '((n 0 10)))
      (check "dioph-refute-bad-mul" (and (not ok) (= (cdr (assoc 'n env)) 3) (= v1 1) (= v2 0))))
    ;; Built-in codec table builds cleanly with every entry marked :exact t
    (let ((tbl (dioph-codec-table)))
      (check "dioph-codec-table-complete"
             (and (>= (length tbl) 15)
                  (loop for entry in tbl always (getf (cdr entry) :exact)))))
    (format t "dioph: ok~%")

    ;; ========================================================================
    ;; 3. IEEE 754 float bit-hack equivalences (:f32 and :f64)
    ;; ========================================================================

    ;; Comprehensive edge-case bit-pattern corpora (finite, +-0, subnormals, +-Inf, +-sNaN, +-qNaN)
    (let* ((f32-non-nan (list #x00000000 #x80000000       ; +0.0, -0.0
                              #x00000001 #x80000001       ; +-min subnormal
                              #x007FFFFF #x807FFFFF       ; +-max subnormal
                              #x00800000 #x80800000       ; +-min normal
                              #x3F000000 #xBF000000       ; +-0.5
                              #x3F800000 #xBF800000       ; +-1.0
                              #x3FC00000 #xBFC00000       ; +-1.5
                              #x40200000 #xC0200000       ; +-2.5
                              #x40600000 #xC0600000       ; +-3.5
                              #x42290000 #xC2290000       ; +-42.25
                              #x4A7FFFFE #xCA800000       ; +4194303.0, -4194304.0
                              #x7F7FFFFF #xFF7FFFFF       ; +-max normal
                              #x7F800000 #xFF800000))     ; +Inf, -Inf
           (f32-nans (list #x7F800001 #xFF800001          ; +-sNaN
                           #x7FBFFFFF #xFFBFFFFF          ; +-sNaN payload
                           #x7FC00000 #xFFC00000          ; +-qNaN
                           #x7FFFFFFF #xFFFFFFFF))        ; +-qNaN max payload
           (f32-all (append f32-non-nan f32-nans))
           (f64-non-nan (list #x0000000000000000 #x8000000000000000
                              #x0000000000000001 #x8000000000000001
                              #x000FFFFFFFFFFFFF #x800FFFFFFFFFFFFF
                              #x0010000000000000 #x8010000000000000
                              #x3FE0000000000000 #xBFE0000000000000
                              #x3FF0000000000000 #xBFF0000000000000
                              #x4004000000000000 #xC004000000000000  ; +-2.5
                              #x400C000000000000 #xC00C000000000000  ; +-3.5
                              #x41DFFFFFFFC00000 #xC1E0000000000000  ; +2147483647.0, -2147483648.0
                              #x7FEFFFFFFFFFFFFF #xFFEFFFFFFFFFFFFF
                              #x7FF0000000000000 #xFFF0000000000000))
           (f64-nans (list #x7FF0000000000001 #xFFF0000000000001
                           #x7FF8000000000000 #xFFF8000000000000
                           #x7FFFFFFFFFFFFFFF #xFFFFFFFFFFFFFFFF))
           (f64-all (append f64-non-nan f64-nans)))

      ;; 3a. Exact bit-level sign, magnitude, copysign, zero, <0, >0 across ALL patterns (incl. NaN & -0.0)
      (let ((bad32 0) (bad64 0)
            (e-fneg32 (float-bithack-expand-node '(fneg :f32 x) :domain :exact))
            (e-fabs32 (float-bithack-expand-node '(fabs :f32 x) :domain :exact))
            (e-cs32   (float-bithack-expand-node '(fcopysign :f32 x y) :domain :exact))
            (e-z32    (float-bithack-expand-node '(fzero-p :f32 x) :domain :exact))
            (e-eq0-32 (float-bithack-expand-node '(feq :f32 x 0) :domain :exact))
            (e-lt0-32 (float-bithack-expand-node '(flt :f32 x 0) :domain :exact))
            (e-gt0-32 (float-bithack-expand-node '(flt :f32 0 x) :domain :exact))
            (e-fneg64 (float-bithack-expand-node '(fneg :f64 x) :domain :exact))
            (e-fabs64 (float-bithack-expand-node '(fabs :f64 x) :domain :exact))
            (e-cs64   (float-bithack-expand-node '(fcopysign :f64 x y) :domain :exact))
            (e-eq0-64 (float-bithack-expand-node '(feq :f64 x 0) :domain :exact))
            (e-lt0-64 (float-bithack-expand-node '(flt :f64 x 0) :domain :exact))
            (e-gt0-64 (float-bithack-expand-node '(flt :f64 0 x) :domain :exact)))
        (dolist (x f32-all)
          (let ((env (list (cons 'x x) (cons 'y #xBF800000))))
            (unless (and (= (dioph-eval-expr e-fneg32 env) (fneg :f32 x))
                         (= (dioph-eval-expr e-fabs32 env) (fabs :f32 x))
                         (= (dioph-eval-expr e-cs32 env) (fcopysign :f32 x #xBF800000))
                         (eq (not (null (dioph-eval-expr e-z32 env))) (not (null (fzero-p :f32 x))))
                         (= (dioph-eval-expr e-eq0-32 env) (feq :f32 x 0))
                         (= (dioph-eval-expr e-eq0-32 env) (feq :f32 x #x80000000))
                         (= (dioph-eval-expr e-lt0-32 env) (flt :f32 x 0))
                         (= (dioph-eval-expr e-lt0-32 env) (flt :f32 x #x80000000))
                         (= (dioph-eval-expr e-gt0-32 env) (flt :f32 0 x))
                         (= (dioph-eval-expr e-gt0-32 env) (flt :f32 #x80000000 x)))
              (incf bad32))))
        (dolist (x f64-all)
          (let ((env (list (cons 'x x) (cons 'y #xBFF0000000000000))))
            (unless (and (= (dioph-eval-expr e-fneg64 env) (fneg :f64 x))
                         (= (dioph-eval-expr e-fabs64 env) (fabs :f64 x))
                         (= (dioph-eval-expr e-cs64 env) (fcopysign :f64 x #xBFF0000000000000))
                         (= (dioph-eval-expr e-eq0-64 env) (feq :f64 x 0))
                         (= (dioph-eval-expr e-lt0-64 env) (flt :f64 x 0))
                         (= (dioph-eval-expr e-gt0-64 env) (flt :f64 0 x)))
              (incf bad64))))
        (check "float-exact-f32-all-edges" (= bad32 0) bad32)
        (check "float-exact-f64-all-edges" (= bad64 0) bad64))

      ;; 3b. Non-NaN comparisons (flt(x,0), fle(0,x), fle(x,0)) + sign-of-product
      (let ((bad32 0) (bad64 0)
            (e-lt-nn32 (float-bithack-expand-node '(flt :f32 x 0) :domain :no-nan))
            (e-ge-nn32 (float-bithack-expand-node '(fle :f32 0 x) :domain :no-nan))
            (e-le-nn32 (float-bithack-expand-node '(fle :f32 x 0) :domain :no-nan))
            (e-lt-nn64 (float-bithack-expand-node '(flt :f64 x 0) :domain :no-nan))
            (e-ge-nn64 (float-bithack-expand-node '(fle :f64 0 x) :domain :no-nan))
            (e-le-nn64 (float-bithack-expand-node '(fle :f64 x 0) :domain :no-nan)))
        (check "float-domain-gating-exact-blocks-fle"
               (null (float-bithack-expand-node '(fle :f32 0 x) :domain :exact)))
        (dolist (x f32-non-nan)
          (let ((env (list (cons 'x x))))
            (unless (and (= (dioph-eval-expr e-lt-nn32 env) (flt :f32 x 0))
                         (= (dioph-eval-expr e-ge-nn32 env) (fle :f32 0 x))
                         (= (dioph-eval-expr e-le-nn32 env) (fle :f32 x 0)))
              (incf bad32))))
        (dolist (x f64-non-nan)
          (let ((env (list (cons 'x x))))
            (unless (and (= (dioph-eval-expr e-lt-nn64 env) (flt :f64 x 0))
                         (= (dioph-eval-expr e-ge-nn64 env) (fle :f64 0 x))
                         (= (dioph-eval-expr e-le-nn64 env) (fle :f64 x 0)))
              (incf bad64))))
        ;; Sign of product: fsign(fmul(a,b)) == xor(fsign(a), fsign(b)) on finite/non-NaN pairs (excl. 0*Inf)
        (let ((prod-samples '(#x00000000 #x80000000 #x00000001 #x80000001 #x3F800000 #xBF800000 #x42290000 #xC2290000)))
          (dolist (a prod-samples)
            (dolist (b prod-samples)
              (unless (= (fsign :f32 (fmul :f32 :rne a b)) (logxor (fsign :f32 a) (fsign :f32 b)))
                (incf bad32)))))
        (check "float-nonan-f32" (= bad32 0) bad32)
        (check "float-nonan-f64" (= bad64 0) bad64))

      ;; 3c. Exponent/mantissa extraction and ldexp/scalbn via biased-exponent integer add
      (let ((bad32 0) (bad64 0))
        (check "float-exp-f32-1.0"
               (= (dioph-eval-expr (ieee-exp-unbiased-form :f32 'x) '((x . #x3F800000))) 0))
        (check "float-exp-f32-42.25"
               (= (dioph-eval-expr (ieee-exp-unbiased-form :f32 'x) '((x . #x42290000))) 5))
        (check "float-mant-f32-1.5"
               (= (dioph-eval-expr (ieee-mantissa-form :f32 'x :implicit-one t) '((x . #x3FC00000))) #xC00000))
        (check "float-ldexp-rule-gating"
               (and (null (float-bithack-expand-node '(fmul :f32 :rne x #x41000000) :domain :exact))
                    (equal (float-bithack-expand-node '(fmul :f32 :rne x #x41000000) :domain :normal)
                           '(wrap 32 (+ x #x01800000)))))
        (dolist (k '(-10 -1 0 1 3 7 23))
          (let ((p32 (ieee-pow2-bits :f32 k))
                (p64 (ieee-pow2-bits :f64 k))
                (ld32 (ieee-ldexp-bithack :f32 'x k))
                (ld32z (ieee-ldexp-bithack :f32 'x k :preserve-zero t))
                (ld64 (ieee-ldexp-bithack :f64 'x k)))
            (dolist (x f32-non-nan)
              (when (ieee-ldexp-safe-p :f32 x k)
                (unless (= (dioph-eval-expr ld32 (list (cons 'x x))) (fmul :f32 :rne x p32))
                  (incf bad32)))
              (when (or (ieee-ldexp-safe-p :f32 x k) (fzero-p :f32 x))
                (unless (= (dioph-eval-expr ld32z (list (cons 'x x))) (fmul :f32 :rne x p32))
                  (incf bad32))))
            (dolist (x f64-non-nan)
              (when (ieee-ldexp-safe-p :f64 x k)
                (unless (= (dioph-eval-expr ld64 (list (cons 'x x))) (fmul :f64 :rne x p64))
                  (incf bad64))))))
        (check "float-ldexp-f32" (= bad32 0) bad32)
        (check "float-ldexp-f64" (= bad64 0) bad64))

      ;; 3d. Magic-constant float<->int rounding (:rne) & UNORM8/16 fast conversions
      (let ((bad-s32 0) (bad-s64 0) (bad-u32 0) (bad-i2f 0) (bad-unorm 0)
            (mc32 (ieee-magic-signed-const :f32))
            (mu32 (ieee-magic-unsigned-const :f32))
            (mc64 (ieee-magic-signed-const :f64))
            (mu64 (ieee-magic-unsigned-const :f64)))
        (check "float-magic-consts"
               (and (= mc32 #x4B400000) (= mu32 #x4B000000)
                    (= mc64 #x4338000000000000) (= mu64 #x4330000000000000)))
        ;; Signed :f32 magic rounding across tie-to-even, negative, positive, and [-2^22, 2^22-1] bounds
        (dolist (fv '(0.0 -0.0 0.25 -0.25 0.5 -0.5 1.5 -1.5 2.5 -2.5 3.5 -3.5 3.6 -3.6
                      42.25 -42.75 1000.5 -1000.5 4194303.0 -4194304.0))
          (let* ((xb (f32-bits fv))
                 (ref (fcvt-to-int :f32 :rne xb (- (ash 1 31)) (1- (ash 1 31))))
                 (got (dioph-sext 32 (dioph-mod-2w (- (fadd :f32 :rne xb mc32) mc32) 32))))
            (unless (= got ref) (incf bad-s32))))
        ;; Signed :f64 magic rounding (low 32-bit direct extraction on full int32 [-2^31, 2^31-1]!)
        (dolist (dv '(0.0d0 -0.0d0 0.5d0 -0.5d0 1.5d0 -1.5d0 2.5d0 -2.5d0 3.5d0 -3.5d0
                      123456789.5d0 -123456789.5d0 2147483647.0d0 -2147483648.0d0))
          (let* ((xb (f64-bits dv))
                 (ref (fcvt-to-int :f64 :rne xb (- (ash 1 31)) (1- (ash 1 31))))
                 (got32 (dioph-sext 32 (dioph-mod-2w (fadd :f64 :rne xb mc64) 32)))
                 (got64 (dioph-sext 64 (dioph-mod-2w (- (fadd :f64 :rne xb mc64) mc64) 64))))
            (unless (and (= got32 ref) (= got64 ref)) (incf bad-s64))))
        ;; Unsigned :f32 magic rounding & int-to-float bit-hack
        (dolist (uv '(0 1 2 7 255 1024 65535 123456 8388607))
          (let* ((fb-ref (int-to-f :f32 :rne uv))
                 (fb-got (fsub :f32 :rne (logior uv mu32) mu32))
                 (back (logand (fadd :f32 :rne fb-ref mu32) #x007FFFFF)))
            (unless (and (= fb-got fb-ref) (= back uv)) (incf bad-i2f))))
        (dolist (fv '(0.0 0.49 0.5 1.5 2.5 3.5 254.6 65535.0 8388607.0))
          (let* ((xb (f32-bits fv))
                 (ref (fcvt-to-int :f32 :rne xb 0 #x007FFFFF))
                 (got (logand (fadd :f32 :rne xb mu32) #x007FFFFF)))
            (unless (= got ref) (incf bad-u32))))
        ;; Fast range-clamped UNORM8 conversion [0.0, 1.0] -> [0, 255]
        (let ((scale255 (f32-bits 255.0)))
          (dotimes (i 256)
            (let* ((xb (f32-bits (/ (float i 1.0) 255.0)))
                   (prod (fmul :f32 :rne xb scale255))
                   (ref (fcvt-to-int :f32 :rne prod 0 255))
                   (got (logand (fadd :f32 :rne prod mu32) #xFF)))
              (unless (and (= got ref) (= got i)) (incf bad-unorm)))))
        ;; Verify AST shapes emitted by magic/unorm helper builders
        (check "float-magic-f64-i32-ast"
               (equal (ieee-magic-round-to-int-bithack :f64 'x :signed t :int-bits 32)
                      '(sext 32 (wrap 32 (fadd :f64 :rne x #x4338000000000000)))))
        (check "float-magic-u2f-ast"
               (equal (ieee-magic-uint-to-float-bithack :f32 'u)
                      '(fsub :f32 :rne (logior u #x4B000000) #x4B000000)))
        (check "float-unorm8-ast"
               (equal (ieee-unorm-bithack :f32 'x 8)
                      '(logand (fadd :f32 :rne (fmul :f32 :rne x #x437F0000) #x4B000000) #xFF)))
        (check "float-magic-s32" (= bad-s32 0) bad-s32)
        (check "float-magic-s64" (= bad-s64 0) bad-s64)
        (check "float-magic-u32" (= bad-u32 0) bad-u32)
        (check "float-magic-i2f" (= bad-i2f 0) bad-i2f)
        (check "float-magic-unorm8" (= bad-unorm 0) bad-unorm))

      ;; 3e. Total-order key preserves strict ordering across all non-NaN :f32 and :f64 values
      (let* ((ord32 '(#xFF800000 #xFF7FFFFF #xC2290000 #xBF800000 #x80800000 #x80000001 #x80000000
                      #x00000000 #x00000001 #x00800000 #x3F800000 #x42290000 #x7F7FFFFF #x7F800000))
             (ord64 '(#xFFF0000000000000 #xFFEFFFFFFFFFFFFF #xBFF0000000000000 #x8000000000000001 #x8000000000000000
                      #x0000000000000000 #x0000000000000001 #x3FF0000000000000 #x7FEFFFFFFFFFFFFF #x7FF0000000000000))
             (kf32 (ieee-order-key-form :f32 'x))
             (kf64 (ieee-order-key-form :f64 'x))
             (ks32 (mapcar (lambda (v) (dioph-eval-expr kf32 (list (cons 'x v)))) ord32))
             (ks64 (mapcar (lambda (v) (dioph-eval-expr kf64 (list (cons 'x v)))) ord64)))
        (check "float-total-order-f32"
               (loop for a in ks32 for b in (cdr ks32) always (< a b)) ks32)
        (check "float-total-order-f64"
               (loop for a in ks64 for b in (cdr ks64) always (< a b)) ks64))

      ;; 3f. Rewrite / cover / unified DIOPH-EQUIV-P integration hooks
      (check "float-rewrite-fneg-fneg"
             (equal (float-bithack-simplify '(fneg :f32 (fneg :f32 x))) 'x))
      (check "float-rewrite-fcopysign-fabs"
             (equal (float-bithack-simplify '(fcopysign :f64 (fneg :f64 x) (fabs :f64 y)))
                    '(fabs :f64 x)))
      (check "float-rewrite-sign-mul-domain"
             (and (equal (float-bithack-simplify '(fsign :f32 (fmul :f32 :rne a b)) :domain :exact)
                         '(fsign :f32 (fmul :f32 :rne a b)))
                  (equal (float-bithack-simplify '(fsign :f32 (fmul :f32 :rne a b)) :domain :no-nan)
                         '(logxor (fsign :f32 a) (fsign :f32 b)))))
      (check "float-cover-rewrites-export"
             (and (= (length (float-bithack-cover-rewrites :domain :exact)) 7)
                  (= (length (float-bithack-cover-rewrites :domain :no-nan)) 9)))
      ;; Unified DIOPH-EQUIV-P: (fneg :f32 (fneg :f32 x)) lowered to bit-level equals x in GF(2)!
      (check "dioph-unified-float-gf2-equiv"
             (dioph-equiv-p '(logxor (fneg :f32 x) #x80000000) 'x
                            :ring :gf2 :float-domain :exact :bit-lower t))
      (check "dioph-unified-fcopysign-anf-equiv"
             (dioph-equiv-p '(fcopysign :f32 x y)
                            '(logior (logand x #x7FFFFFFF) (logand y #x80000000))
                            :ring :gf2-bool :float-domain :exact :bit-lower t))
      (format t "float-bithacks: ok~%"))

    (format t "core_dioph failures: ~D~%" failures)
    (unless (= failures 0)
      (error "core_dioph failed with ~D failures" failures))))
