;;;; ucasopt.lisp - thorough soundness & impact tests for src/core/ucasopt.lisp:
;;;;   1. Matrix-form linear / GF(2) affine bit-transform composition, inversion, equivalence & lowering
;;;;   2. WORM (write-once-read-many) constant-table lifecycle proof, periodicity & lookup promotion
;;;;   3. Partial-const k * n strength reduction (factored + CSD shift-add/sub chains via cost model)
;;;;   4. perm-select lane-permutation + select fusion & subgroup/vector butterfly-select lowering
;;;;   5. Exact < 2^24 integer representation in f32 (and f16/f64), -0.0 soundness & magic-bias lowering
;;;;   6. Unified ucas-opt-simplify & live core:rules integration
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(let ((failures 0))
  (labels
      ((check (label ok &optional detail)
         (unless ok
           (incf failures)
           (format t "FAIL ~A~@[ (~S)~]~%" label detail))))

    ;; ========================================================================
    ;; 1. Matrix-form linear / GF(2) affine bit-transform rewrites
    ;; ========================================================================
    ;; 1a. Exact Gray code and inverse Gray code (composed -> identity on all 2^32 inputs!)
    (let* ((gray-ir '(logxor x (ash (wrap 32 x) -1)))
           (inv-gray-ir '(let-free-chain))
           (g1 (gf2-affine-from-expr gray-ir 'x 32))
           (g-inv (gf2-affine-invert g1))
           (comp (gf2-affine-compose g-inv g1))
           (comp2 (gf2-affine-compose g1 g-inv)))
      (declare (ignore inv-gray-ir))
      (check "gf2-gray-invertible" (and g1 g-inv (= (gf2-affine-rank g1) 32)))
      (check "gf2-gray-compose-id" (and (gf2-affine-identity-p comp) (gf2-affine-identity-p comp2)))
      ;; Exhaustive 8-bit check on Gray code & inverse
      (let* ((g8 (gf2-affine-from-expr '(logxor x (ash (wrap 8 x) -1)) 'x 8))
             (g8-inv (gf2-affine-invert g8))
             (ok t))
        (dotimes (v 256)
          (let* ((gv (gf2-affine-eval g8 v))
                 (want (logxor v (ash v -1)))
                 (back (gf2-affine-eval g8-inv gv)))
            (unless (and (= gv want) (= back v)) (setq ok nil))))
        (check "gf2-gray8-exhaustive-256" ok)))

    ;; 1b. Byte-swap conjugation & nested rotates collapse to strictly fewer ops!
    (let* ((e-bswap '(bswap 32 (logxor (bswap 32 x) #x12345678)))
           (s-bswap (ucas-gf2-simplify e-bswap 'x 32))
           (e-rot '(rotr 32 (rotl 32 (logxor (rotl 32 x 7) (rotr 32 x 9)) 9) 7))
           (s-rot (ucas-gf2-simplify e-rot 'x 32))
           (e-disj '(logior (wrap 32 (ash (logand x #x0000FFFF) 16))
                            (ash (wrap 32 (logand x #xFFFF0000)) -16)))
           (s-disj (ucas-gf2-simplify e-disj 'x 32))
           (e-cancel '(logxor (rotl 32 x 5) (lognot (rotl 32 x 5))))
           (s-cancel (ucas-gf2-simplify e-cancel 'x 32)))
      (check "gf2-bswap-conj"
             (and (equal s-bswap '(logxor x #x78563412))
                  (ucas-gf2-equiv-p e-bswap s-bswap 'x 32))
             s-bswap)
      (check "gf2-rot-chain-simplify"
             (and s-rot (< (ucas-expr-ops s-rot) (ucas-expr-ops e-rot))
                  (ucas-gf2-equiv-p e-rot s-rot 'x 32))
             s-rot)
      (check "gf2-disjoint-or-to-rotl16"
             (and (equal s-disj '(rotl 32 x 16))
                  (ucas-gf2-equiv-p e-disj s-disj 'x 32))
             s-disj)
      (check "gf2-xor-not-const"
             (and (eql s-cancel #xFFFFFFFF)
                  (ucas-gf2-equiv-p e-cancel s-cancel 'x 32))
             s-cancel))

    ;; 1c. Carry-less multiply (CLMUL) by constant is GF(2)-linear; overlapping LOGIOR refused!
    (let* ((c1 (gf2-affine-from-expr '(clmul x #x15) 'x 16))
           (c2 (gf2-affine-from-expr '(logxor x (wrap 16 (ash x 2)) (wrap 16 (ash x 4))) 'x 16))
           (bad-or (gf2-affine-from-expr '(logior (logand x #xF0) (logand x #x30)) 'x 8))
           (bad-add (gf2-affine-from-expr '(+ x 1) 'x 8)))
      (check "gf2-clmul-const-equiv" (and c1 c2 (gf2-affine-equal-p c1 c2)))
      (check "gf2-overlap-or-refused" (null bad-or))
      (check "gf2-nonlinear-add-refused" (null bad-add)))
    (format t "ucas-gf2: ok~%")

    ;; ========================================================================
    ;; 2. WORM (write-once-read-many) constant tables & lookup optimization
    ;; ========================================================================
    (let* ((trace
             (append
              ;; Table A: periodic 64-entry table with period 4: [10, 20, 30, 40, 10, 20, ...]
              (list '(:init :tab-periodic 64))
              (loop for i below 64 collect (list :write :tab-periodic i (* 10 (1+ (mod i 4)))))
              (list '(:read :tab-periodic 5) '(:read :tab-periodic 17))
              ;; Table B: 16-entry boolean mask (power-of-2 predicates) sealed before read
              (list '(:init :tab-bool 16))
              (loop for i below 16 collect (list :write :tab-bool i (if (member i '(1 2 4 8)) 1 0)))
              (list '(:seal :tab-bool) '(:read :tab-bool 4))
              ;; Table C: single-exception constant table (all 7 except idx 19 -> 99)
              (list '(:init :tab-exc 32 7) '(:write :tab-exc 19 99) '(:read :tab-exc 19))
              ;; Table D: MUTABLE (write-after-read!) -> MUST BE REJECTED!
              (list '(:init :tab-war 8) '(:write :tab-war 0 5) '(:read :tab-war 0) '(:write :tab-war 1 6))
              ;; Table E: MUTABLE (conflicting double-write!) -> MUST BE REJECTED!
              (list '(:init :tab-dbl 8) '(:write :tab-dbl 2 10) '(:write :tab-dbl 2 11))
              ;; Table F: MUTABLE (non-const write!) -> MUST BE REJECTED!
              (list '(:init :tab-dyn 8) '(:write :tab-dyn dyn-idx 42))))
           (env (ucas-worm-analyze trace))
           (m-zn4 (find-cost-model 'znver4))
           (ta (cdr (assoc :tab-periodic env)))
           (tb (cdr (assoc :tab-bool env)))
           (tc (cdr (assoc :tab-exc env)))
           (td (cdr (assoc :tab-war env)))
           (te (cdr (assoc :tab-dbl env)))
           (tf (cdr (assoc :tab-dyn env)))
           (pa (ucas-worm-promote ta :index-expr 'idx :model m-zn4))
           (pb (ucas-worm-promote tb :index-expr 'idx :model m-zn4))
           (pc (ucas-worm-promote tc :index-expr 'idx :model m-zn4)))
      (check "worm-status-valid"
             (and (eq (wt-status ta) :worm) (eq (wt-status tb) :worm) (eq (wt-status tc) :worm)))
      (check "worm-status-rejected"
             (and (eq (wt-status td) :mutable) (eq (first (wt-violation td)) :write-after-read)
                  (eq (wt-status te) :mutable) (eq (first (wt-violation te)) :overwrite-conflict)
                  (eq (wt-status tf) :mutable) (eq (first (wt-violation tf)) :non-const-write)))
      (check "worm-reject-no-promote"
             (and (null (ucas-worm-promote td)) (null (ucas-worm-promote te)) (null (ucas-worm-promote tf))))
      (check "worm-period-detected"
             (and (= (getf pa :period) 4) (getf pa :verified) (> (getf pa :saved) 0.0d0))
             pa)
      (check "worm-bool-promoted"
             (and (getf pb :verified) (> (getf pb :saved) 0.0d0))
             pb)
      (check "worm-exc-promoted"
             (and (getf pc :verified) (> (getf pc :saved) 0.0d0))
             pc)
      ;; Palindrome detector check
      (check "worm-palindrome-detect"
             (and (ucas-worm-palindrome-p #(1 4 9 9 4 1))
                  (not (ucas-worm-palindrome-p #(1 2 3 4)))))
      ;; IR rewriting promotes WORM reads and preserves mutable reads untouched!
      (multiple-value-bind (rew stats)
          (ucas-worm-rewrite-ir '(+ (worm-read :tab-periodic i)
                                    (worm-read :tab-bool j)
                                    (worm-read :tab-war k))
                                env :model m-zn4)
        (check "worm-rewrite-ir"
               (and (= (getf stats :promoted) 2)
                    (= (getf stats :skipped) 1)
                    (> (getf stats :saved-cycles) 0.0d0)
                    (equal (fourth rew) '(worm-read :tab-war k)))
               (list rew stats))))
    (format t "ucas-worm: ok~%")

    ;; ========================================================================
    ;; 3. Partial-const k * n strength reduction (shift-add/sub chains)
    ;; ========================================================================
    (let* ((fast-mul '(:mul-cost 3.0d0 :add-cost 1.0d0 :sub-cost 1.0d0 :shift-cost 1.0d0 :shift-add-cost 1.25d0 :max-ops 4))
           (slow-mul '(:mul-cost 8.0d0 :add-cost 1.0d0 :sub-cost 1.0d0 :shift-cost 1.0d0 :shift-add-cost 1.25d0 :max-ops 5))
           (very-fast-mul '(:mul-cost 1.0d0 :add-cost 1.0d0 :sub-cost 1.0d0 :shift-cost 1.0d0 :shift-add-cost 1.25d0 :max-ops 4))
           (test-ks '(0 1 -1 2 3 5 7 9 10 15 17 24 25 27 31 33 45 63 65 75 81 100 120 127 135 255 320 720 1080 1920 -15 -45))
           (all-exact t)
           (reduced-fast 0)
           (reduced-slow 0))
      ;; Verify CSD exactness across 0..511
      (let ((csd-ok t))
        (dotimes (k 512)
          (let* ((ds (ucas-mul-csd k))
                 (sum (loop for (s . sg) in ds sum (* sg (ash 1 s))))
                 (no-adj (loop for (a b) on ds while b always (> (- (car b) (car a)) 1))))
            (unless (and (= sum k) no-adj) (setq csd-ok nil))))
        (check "mul-csd-exhaustive-512" csd-ok))
      ;; Verify every synthesized chain evaluates identically to k * x across test vectors
      (dolist (k test-ks)
        (let ((pf (ucas-synth-const-mul k 'n :width 64 :profile fast-mul))
              (ps (ucas-synth-const-mul k 'n :width 64 :profile slow-mul)))
          (when (getf pf :reduced-p) (incf reduced-fast))
          (when (getf ps :reduced-p) (incf reduced-slow))
          (dolist (plan (list pf ps))
            (dolist (x '(0 1 2 7 13 255 65535 #x12345678 #xFFFFFFFF))
              (let ((got (ucas-mul-eval-ir (getf plan :ir) 'n x 64))
                    (want (dioph-mod-2w (* k x) 64)))
                (unless (= got want) (setq all-exact nil)))))))
      (check "mul-chains-exact-all-ks" all-exact)
      (check "mul-cost-gating-works"
             (and (> reduced-fast 10) (> reduced-slow reduced-fast))
             (list reduced-fast reduced-slow))
      ;; Under a 1-cycle multiplier, *45 must NOT be replaced by multi-op shift-add!
      (let ((p45-vf (ucas-synth-const-mul 45 'n :profile very-fast-mul))
            (p45-sl (ucas-synth-const-mul 45 'n :profile slow-mul)))
        (check "mul-cost-gate-refuses-expensive"
               (and (not (getf p45-vf :reduced-p))
                    (getf p45-sl :reduced-p)
                    (eq (getf p45-sl :method) :factored-2))
               (list p45-vf p45-sl)))
      ;; Partial-const affine & like-term combining: (* 5 (+ x 3)) and (+ (* 3 x) (* 6 x))
      (let* ((r-aff (ucas-mul-rewrite '(* 5 (+ x 3)) :profile fast-mul))
             (r-comb (ucas-mul-rewrite '(+ (* 3 x) (* 6 x)) :profile fast-mul))
             (r-sh (ucas-mul-rewrite '(* 5 (ash x 2)) :profile fast-mul)))
        (check "mul-partial-const-affine"
               (and r-aff
                    (loop for x in '(0 1 5 100 -7)
                          always (= (ucas-mul-eval-ir r-aff 'x x) (* 5 (+ x 3)))))
               r-aff)
        (check "mul-combine-like-terms"
               (and r-comb
                    (loop for x in '(0 1 9 42 -11)
                          always (= (ucas-mul-eval-ir r-comb 'x x) (* 9 x))))
               r-comb)
        (check "mul-shift-fold"
               (and r-sh
                    (loop for x in '(0 1 7 33)
                          always (= (ucas-mul-eval-ir r-sh 'x x) (* 20 x))))
               r-sh))
      ;; Real cost model pricing (znver4, skl, and defmodel-only :a57 fallback)
      (let* ((p-zn4 (ucas-mul-cost-profile (find-cost-model 'znver4)))
             (p-skl (ucas-mul-cost-profile :skl))
             (p-a57 (ucas-mul-cost-profile :a57))
             (r9 (ucas-synth-const-mul 9 'n :profile p-zn4)))
        (check "mul-real-model-profile"
               (and (> (getf p-zn4 :mul-cost) 0.0d0)
                    (> (getf p-skl :mul-cost) 0.0d0)
                    (> (getf p-a57 :mul-cost) 0.0d0)
                    (getf r9 :reduced-p))
               (list p-zn4 p-skl p-a57 r9))))
    (format t "ucas-mul: ok~%")

    ;; ========================================================================
    ;; 4. perm-select: lane-permutation + select fusion & butterfly-select lowering
    ;; ========================================================================
    ;; 4a. Static-mask select + inner permutes fuse into 1 canonical lperm!
    (let* ((s1 (ucas-perm-select-fuse '(vselect 32 4 #b1010 (vrev 32 4 a) (vrot 32 4 1 b))))
           (s2 (ucas-perm-select-fuse '(vselect 32 4 #b0000 a b)))
           (s3 (ucas-perm-select-fuse '(vselect 32 4 #b1111 a b)))
           (s4 (ucas-perm-select-fuse '(vselect 32 4 dyn-m a a)))
           ;; Common permute hoisting across dynamic select (2 shuffles -> 1!)
           (s5 (ucas-perm-select-fuse '(vselect 32 4 dyn-m (vrev 32 4 a) (vrev 32 4 b))))
           ;; Outer permute canceling inverse inner permutes with broadcast mask (3 shuffles -> 0!)
           (s6 (ucas-perm-select-fuse '(vrev 32 4 (vselect 32 4 (vbroadcast 32 4 0 m) (vrev 32 4 a) (vrev 32 4 b)))))
           ;; Outer permute canceling inverse inner permutes with dynamic mask (3 shuffles -> 1!)
           (s7 (ucas-perm-select-fuse '(vrot 32 4 1 (vselect 32 4 dyn-m (vrot 32 4 3 a) (vrot 32 4 3 b)))))
           ;; Outer permute reading only lanes from arm 0 drops arm 1 completely!
           (s8 (ucas-perm-select-fuse '(vbroadcast 32 4 0 (vselect 32 4 #b1010 a b)))))
      (multiple-value-bind (p1 ins1) (lperm-from-ir-node s1)
        (let ((ref1 (lperm-compose (lperm-blend 32 4 #b1010)
                                   (list (cons 0 (lperm-reverse 32 4 0))
                                         (cons 1 (lperm-rotate 32 4 1 1))))))
          (check "perm-select-static-fuse"
                 (and p1 (equal ins1 '(a b)) (lperm-equal-p p1 ref1))
                 s1)))
      (check "perm-select-trivial" (and (equal s2 'a) (equal s3 'b) (equal s4 'a)))
      (check "perm-select-hoist-common"
             (equal s5 '(vrev 32 4 (vselect 32 4 dyn-m a b)))
             s5)
      (check "perm-select-cancel-3to0"
             (equal s6 '(vselect 32 4 (vbroadcast 32 4 0 m) a b))
             s6)
      (check "perm-select-cancel-3to1"
             (equal s7 '(vselect 32 4 (vrot 32 4 1 dyn-m) a b))
             s7)
      (check "perm-select-dead-arm-drop"
             (equal s8 '(vbroadcast 32 4 0 a))
             s8))

    ;; 4b. Subgroup/vector lane-map butterfly-select lowering (ucas lperm algorithm!)
    (let* ((l-id (ucas-perm-select-lower '(0 1 2 3 4 5 6 7)))
           (l-bc (ucas-perm-select-lower '(5 5 5 5 5 5 5 5)))
           (l-xr (ucas-perm-select-lower '(3 2 1 0 7 6 5 4))) ; lane xor 3
           (l-qd (ucas-perm-select-lower '(2 2 2 2 6 6 6 6))) ; quad broadcast lane 2
           ;; Exact ucas example: f(lane) = lane xor ((lane & 1) << 1) = (0 3 2 1 4 7 6 5)
           (l-bs (ucas-perm-select-lower '(0 3 2 1 4 7 6 5)))
           ;; 4-lane rotate by 1: (1 2 3 0) -> masks {1, 3} separated by lane bit 0!
           (l-r1 (ucas-perm-select-lower '(1 2 3 0)))
           ;; 2-mask XOR + non-single-bit lane-mask select: masks {1, 2}
           (l-ms (ucas-perm-select-lower '(1 3 0 2 6 4 7 5)))
           ;; Truly irregular 3-mask map (XOR masks {1, 3, 6}) -> falls back cleanly to :general-shuffle
           (l-gn (ucas-perm-select-lower '(1 2 4 0 7 3 5 6))))
      (check "perm-lower-identity" (and (eq (getf l-id :kind) :identity) (getf l-id :verified) (= (getf l-id :cost) 0.0d0)))
      (check "perm-lower-broadcast" (and (eq (getf l-bc :kind) :broadcast) (getf l-bc :verified)))
      (check "perm-lower-xor" (and (eq (getf l-xr :kind) :xor-exchange) (getf l-xr :verified)))
      (check "perm-lower-quad" (and (eq (getf l-qd :kind) :quad-broadcast) (getf l-qd :verified)))
      (check "perm-lower-xor-bit-select"
             (and (eq (getf l-bs :kind) :xor-bit-select) (getf l-bs :verified) (> (getf l-bs :saved) 0.0d0))
             l-bs)
      (check "perm-lower-rot1-2xor-select"
             (and (eq (getf l-r1 :kind) :xor-bit-select) (getf l-r1 :verified) (> (getf l-r1 :saved) 0.0d0))
             l-r1)
      (check "perm-lower-xor-mask-select"
             (and (eq (getf l-ms :kind) :xor-mask-select) (getf l-ms :verified) (> (getf l-ms :saved) 0.0d0))
             l-ms)
      (check "perm-lower-general-fallback"
             (and (eq (getf l-gn :kind) :general-shuffle) (getf l-gn :verified))
             l-gn))
    (format t "ucas-perm-select: ok~%")

    ;; ========================================================================
    ;; 5. Exact < 2^24 integer representation in f32 (and f16 / f64)
    ;; ========================================================================
    ;; 5a. Exactness boundary checks: +/-2^24 exact, 2^24+1 REFUSED!
    (check "f32int-limits"
           (and (= (ucas-float-exact-int-limit :f16) 2048)
                (= (ucas-float-exact-int-limit :f32) 16777216)
                (= (ucas-float-exact-int-limit :f64) 9007199254740992)
                (ucas-int-exact-in-float-p -16777216 16777216 :f32)
                (not (ucas-int-exact-in-float-p 0 16777217 :f32))
                (not (ucas-int-exact-in-float-p -16777217 0 :f32))))

    ;; 5b. Round-trip elimination & boundary refusal
    (let* ((rt-ok (ucas-f32int-rewrite '(fcvt-to-int :f32 :rtz (int-to-f :f32 :rne (wrap 16 x)) -32768 65535)))
           (rt-sat (ucas-f32int-rewrite '(fcvt-to-int :f32 :rne (int-to-f :f32 :rne (wrap 16 x)) 0 255)))
           (rt-exact-24 (ucas-f32int-rewrite '(fcvt-to-int :f32 :rne (int-to-f :f32 :rne n) -16777216 16777216)
                                             :range-env '((n . (-16777216 . 16777216)))))
           ;; 2^24 + 1 = 16777217 rounds to 16777216 in f32 -> MUST REFUSE!
           (rt-over-24 (ucas-f32int-rewrite '(fcvt-to-int :f32 :rne (int-to-f :f32 :rne n) 0 33554432)
                                            :range-env '((n . (0 . 16777217)))))
           (rd-noop (ucas-f32int-rewrite '(fround-int :f32 :rdn (int-to-f :f32 :rne (sext 16 x)))))
           (unord-0 (ucas-f32int-rewrite '(funord :f32 (int-to-f :f32 :rne a) (int-to-f :f32 :rne b)))))
      (check "f32int-roundtrip-u16" (equal rt-ok '(wrap 16 x)) rt-ok)
      (check "f32int-roundtrip-saturate" (equal rt-sat '(saturate 0 255 (wrap 16 x))) rt-sat)
      (check "f32int-roundtrip-2p24-exact" (equal rt-exact-24 'n) rt-exact-24)
      (check "f32int-roundtrip-2p24p1-refused" (null rt-over-24) rt-over-24)
      (check "f32int-fround-noop" (equal rd-noop '(int-to-f :f32 :rne (sext 16 x))) rd-noop)
      (check "f32int-funord-zero" (eql unord-0 0) unord-0))

    ;; 5c. Arithmetic, comparison, cross-format, and STRICT IEEE -0.0 soundness!
    (let* ((env-pos '((a . (0 . 4095)) (b . (0 . 4095)) (c . (0 . 255))))
           (env-sgn '((a . (-1000 . 1000)) (b . (-1000 . 1000))))
           (env-nz  '((a . (1 . 1000)) (b . (-1000 . -1))))
           ;; Unsigned arithmetic: 4095 * 4095 = 16769025 < 2^24 -> exact!
           (r-add (ucas-f32int-rewrite '(fadd :f32 :rne (int-to-f :f32 :rne a) (int-to-f :f32 :rne b)) :range-env env-pos))
           (r-mul (ucas-f32int-rewrite '(fmul :f32 :rne (int-to-f :f32 :rne a) (int-to-f :f32 :rne b)) :range-env env-pos))
           (r-fma (ucas-f32int-rewrite '(ffma :f32 :rne (int-to-f :f32 :rne a) (int-to-f :f32 :rne b) (int-to-f :f32 :rne c))
                                       :range-env env-pos))
           (r-cmp (ucas-f32int-rewrite '(flt :f32 (int-to-f :f32 :rne a) (int-to-f :f32 :rne b)) :range-env env-sgn))
           (r-cvt (ucas-f32int-rewrite '(fcvt :f64 :f32 :rne (int-to-f :f32 :rne a)) :range-env env-sgn))
           ;; -0.0 traps: fadd under :rdn with cancelling signed ranges, fmul with 0 * negative, fneg with 0 in range!
           (bad-add-rdn (ucas-f32int-rewrite '(fadd :f32 :rdn (int-to-f :f32 :rne a) (int-to-f :f32 :rne b)) :range-env env-sgn))
           (bad-mul-sgn (ucas-f32int-rewrite '(fmul :f32 :rne (int-to-f :f32 :rne a) (int-to-f :f32 :rne b)) :range-env env-sgn))
           (bad-fneg-z  (ucas-f32int-rewrite '(fneg :f32 (int-to-f :f32 :rne a)) :range-env env-sgn))
           ;; When 0 is excluded, fmul & fneg ARE bit-exact!
           (ok-mul-nz   (ucas-f32int-rewrite '(fmul :f32 :rne (int-to-f :f32 :rne a) (int-to-f :f32 :rne b)) :range-env env-nz))
           (ok-fneg-nz  (ucas-f32int-rewrite '(fneg :f32 (int-to-f :f32 :rne a)) :range-env env-nz)))
      (check "f32int-fadd-exact" (equal r-add '(int-to-f :f32 :rne (+ a b))))
      (check "f32int-fmul-exact" (equal r-mul '(int-to-f :f32 :rne (* a b))))
      (check "f32int-ffma-exact" (equal r-fma '(int-to-f :f32 :rne (+ (* a b) c))))
      (check "f32int-flt-exact"  (equal r-cmp '(b2i (< a b))))
      (check "f32int-fcvt-exact" (equal r-cvt '(int-to-f :f64 :rne a)))
      (check "f32int-negzero-guards"
             (and (null bad-add-rdn) (null bad-mul-sgn) (null bad-fneg-z)))
      (check "f32int-nonzero-allowed"
             (and (equal ok-mul-nz '(int-to-f :f32 :rne (* a b)))
                  (equal ok-fneg-nz '(int-to-f :f32 :rne (- a)))))
      ;; Bit-exact reference cross-check against core:ieee-* across boundary values!
      (let ((bit-ok t))
        (dolist (av '(0 1 7 255 4095))
          (dolist (bv '(0 1 13 255 4095))
            (let ((env `((a . ,av) (b . ,bv) (c . 200))))
              (unless (= (ucas-f32int-eval-ir '(fadd :f32 :rne (int-to-f :f32 :rne a) (int-to-f :f32 :rne b)) env)
                         (ucas-f32int-eval-ir r-add env))
                (setq bit-ok nil))
              (unless (= (ucas-f32int-eval-ir '(fmul :f32 :rne (int-to-f :f32 :rne a) (int-to-f :f32 :rne b)) env)
                         (ucas-f32int-eval-ir r-mul env))
                (setq bit-ok nil))
              (unless (= (ucas-f32int-eval-ir '(ffma :f32 :rne (int-to-f :f32 :rne a) (int-to-f :f32 :rne b) (int-to-f :f32 :rne c)) env)
                         (ucas-f32int-eval-ir r-fma env))
                (setq bit-ok nil)))))
        (check "f32int-bit-exact-ieee-ref" bit-ok)))

    ;; 5d. Exact 2^23 magic-bias lowering verified bit-exact against core:ieee-from-int!
    (let* ((u-low (ucas-f32int-rewrite '(int-to-f :f32 :rne x) :range-env '((x . (0 . 8388607))) :bit-lower t))
           (s-low (ucas-f32int-rewrite '(int-to-f :f32 :rne x) :range-env '((x . (-4194304 . 4194303))) :bit-lower t))
           (u-ok t) (s-ok t))
      (dolist (v '(0 1 2 7 255 65535 1000000 8388606 8388607))
        (unless (= (ucas-f32int-eval-ir '(int-to-f :f32 :rne x) `((x . ,v)))
                   (ucas-f32int-eval-ir u-low `((x . ,v))))
          (setq u-ok nil)))
      (dolist (v '(-4194304 -4194303 -65536 -1 0 1 255 65535 4194302 4194303))
        (unless (= (ucas-f32int-eval-ir '(int-to-f :f32 :rne x) `((x . ,v)))
                   (ucas-f32int-eval-ir s-low `((x . ,v))))
          (setq s-ok nil)))
      (check "f32int-magic-bias-unsigned-exact" (and u-low u-ok) u-low)
      (check "f32int-magic-bias-signed-exact" (and s-low s-ok) s-low))
    (format t "ucas-f32int: ok~%")

    ;; ========================================================================
    ;; 6. End-to-end UCAS-OPT-SIMPLIFY & live core:rules hooks
    ;; ========================================================================
    ;; Live identity-rewrite hooks work directly!
    (check "rules-hook-vselect"
           (equal (identity-rewrite '(vselect 32 4 m (vrev 32 4 a) (vrev 32 4 b)))
                  '(vrev 32 4 (vselect 32 4 m a b))))
    (check "rules-hook-f32int-roundtrip"
           (equal (identity-rewrite '(fcvt-to-int :f32 :rtz (int-to-f :f32 :rne (wrap 16 x)) 0 65535))
                  '(wrap 16 x)))
    ;; Combined pipeline: float-wrapped u8 multiply-add collapses completely to strength-reduced int!
    (let* ((combined '(fcvt-to-int :f32 :rne
                       (fadd :f32 :rne
                             (fmul :f32 :rne (int-to-f :f32 :rne 9) (int-to-f :f32 :rne (wrap 8 x)))
                             (int-to-f :f32 :rne (wrap 8 y)))
                       0 65535))
           (opt (ucas-opt-simplify combined)))
      (check "ucas-opt-end-to-end-f32-to-shiftadd"
             (and (not (equal opt combined))
                  (loop for xv in '(0 1 17 128 255)
                        always (loop for yv in '(0 1 42 255)
                                     always (= (ucas-f32int-eval-ir combined `((x . ,xv) (y . ,yv)))
                                               (ucas-f32int-eval-ir opt `((x . ,xv) (y . ,yv)))))))
             opt))
    (format t "ucas-opt-simplify: ok~%")

    (format t "core_ucasopt failures: ~D~%" failures)
    (unless (= failures 0)
      (error "core_ucasopt failed with ~D failures" failures))))
