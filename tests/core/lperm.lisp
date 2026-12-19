;;;; Symbolic lane-permutation algebra, pipeline tracking and synthesis tests.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :core)

(defun assert-true (cond fmt &rest args)
  (unless cond
    (apply #'error fmt args)))

(defun assert-lperm-eq (got want label)
  (unless (lperm-equal-p got want)
    (error "~A: lane-perm mismatch:~%  got:  ~S~%  want: ~S" label got want)))

;;; 1. Canonical representation, multi-width lanes (N = 2, 4, 8, 16, 32, 64), coarsen & refine.
(dolist (spec '((64 2) (32 4) (16 8) (8 16) (8 32) (8 64)))
  (let* ((w (first spec))
         (n (second spec))
         (id (lperm-identity w n))
         (rev (lperm-reverse w n))
         (rot (lperm-rotate w n 1)))
    (assert-true (= (lperm-count id) n) "count ~D" n)
    (assert-true (= (lperm-vec-bits id) (* w n)) "vec-bits ~D" (* w n))
    (assert-true (lperm-identity-p id) "identity ~Dx~Db" n w)
    (assert-true (lperm-bijective-p rev) "rev bijective ~Dx~Db" n w)
    (assert-true (lperm-identity-p (lperm-compose rev rev)) "rev o rev = id ~Dx~Db" n w)
    (assert-true (lperm-identity-p (lperm-compose (lperm-inverse rot) rot)) "rot^-1 o rot = id ~Dx~Db" n w)))

;; Coarsen & refine round-trip: 64-byte block swap of four 128-bit chunks coarsens to 128-bit lanes.
(let* ((bp8 (lperm-block-perm 8 64 128 '(3 2 1 0)))
       (coarsed (lperm-coarsen bp8))
       (refined (lperm-refine coarsed 8)))
  (assert-true (= (lperm-lane-bits coarsed) 128) "coarsen block-perm to 128b: got ~D" (lperm-lane-bits coarsed))
  (assert-true (= (lperm-count coarsed) 4) "coarsen block-perm count 4")
  (assert-lperm-eq refined bp8 "refine(coarsen(bp8)) = bp8"))

;; Wildcard :undef matching with lperm-satisfies-p.
(let* ((target (lperm-make 32 '(3 :undef :zero 0)))
       (actual (lperm-make 32 '(3 1 :zero 0)))
       (wrong  (lperm-make 32 '(3 1 2 0))))
  (assert-true (lperm-satisfies-p actual target) "actual satisfies target with :undef")
  (assert-true (not (lperm-satisfies-p wrong target)) "wrong violates :zero lane"))

;; Non-bijective permutations have no inverse.
(assert-true (null (lperm-inverse (lperm-broadcast 32 4 0))) "broadcast has no inverse")
(assert-true (null (lperm-inverse (lperm-zero-mask 32 4 #b1010))) "zero-mask has no inverse")

(format t "ALGEBRA widths=6 coarsen=128b undef-ok=T~%")

;;; 2. Exact composition, inverses & algebraic chain fusion.
;; bswap o bswap = id across 128b, 256b, 512b.
(dolist (vb '(128 256 512))
  (let ((bs (lperm-bswap vb :group-bits 128)))
    (multiple-value-bind (fused id-p orig red) (lperm-simplify-chain (list bs bs))
      (declare (ignore fused))
      (assert-true (and id-p (= orig 2) (= red 0)) "bswap^2 = id (~Db)" vb))))

;; AES ShiftRows o InvShiftRows = id (1, 2, 4 parallel blocks) and ShiftRows^4 = id.
(dolist (blks '(1 2 4))
  (let ((sr (lperm-aes-shift-rows :blocks blks :dir 1))
        (isr (lperm-aes-shift-rows :blocks blks :dir -1)))
    (assert-lperm-eq (lperm-inverse sr) isr "inv(ShiftRows) = InvShiftRows")
    (multiple-value-bind (f1 id1 o1 r1) (lperm-simplify-chain (list sr isr))
      (declare (ignore f1))
      (assert-true (and id1 (= o1 2) (= r1 0)) "ShiftRows o InvShiftRows = id (~D blk)" blks))
    (multiple-value-bind (f4 id4 o4 r4) (lperm-simplify-chain (list sr sr sr sr))
      (declare (ignore f4))
      (assert-true (and id4 (= o4 4) (= r4 0)) "ShiftRows^4 = id (~D blk)" blks))))

;; 2x2, 4x4, 8x8 matrix transpose involutions (T o T = id).
(dolist (dim '((2 32) (4 32) (8 8)))
  (let* ((d (first dim))
         (w (second dim))
         (tr (lperm-transpose d d w)))
    (assert-true (lperm-bijective-p tr) "~Dx~D transpose bijective" d d)
    (multiple-value-bind (f id-p orig red) (lperm-simplify-chain (list tr tr))
      (declare (ignore f))
      (assert-true (and id-p (= orig 2) (= red 0)) "~Dx~D transpose^2 = id" d d))))

;; 4-shuffle chain collapsing to 1 canonical permutation, and to 0 when composed with its inverse.
(let* ((p1 (lperm-bswap 128))
       (p2 (lperm-aes-shift-rows :blocks 1 :dir 1))
       (p3 (lperm-rotate 8 16 4))
       (p4 (lperm-transpose 4 4 8)))
  (multiple-value-bind (fused id-p orig red) (lperm-simplify-chain (list p1 p2 p3 p4))
    (assert-true (and (not id-p) (= orig 4) (= red 1)) "4-chain collapses to 1")
    (let ((inv (lperm-inverse fused)))
      (assert-true (lperm-p inv) "4-chain fused is bijective")
      (multiple-value-bind (f2 id2 o2 r2) (lperm-simplify-chain (list p1 p2 p3 p4 inv))
        (declare (ignore f2))
        (assert-true (and id2 (= o2 5) (= r2 0)) "4-chain + inv cancels to 0")))))

;; Binary zip/unzip round-trip: unzip-even(zip-lo(a,b), zip-hi(a,b)) = a; unzip-odd = b.
(let* ((zlo (lperm-zip 32 4 :part :lo :src0 0 :src1 1))
       (zhi (lperm-zip 32 4 :part :hi :src0 0 :src1 1))
       (uev (lperm-unzip 32 4 :part :even :src0 0 :src1 1))
       (uod (lperm-unzip 32 4 :part :odd :src0 0 :src1 1))
       (rec-a (lperm-compose uev zlo zhi))
       (rec-b (lperm-compose uod zlo zhi)))
  (assert-true (lperm-identity-p rec-a :src 0) "unzip-even(zip-lo, zip-hi) = src0")
  (assert-true (lperm-identity-p rec-b :src 1) "unzip-odd(zip-lo, zip-hi) = src1"))

;; Block-factorization of fused cross-block + in-block permutation (blk-interleave o bswap128).
(let* ((bs128 (lperm-bswap 512 :group-bits 128))
       (inter (lperm-block-perm 8 64 128 '(0 2 1 3)))
       (fused (lperm-compose inter bs128)))
  (multiple-value-bind (bp ilp) (lperm-factor-block fused 128)
    (assert-true (and bp ilp) "factor-block succeeded")
    (assert-lperm-eq bp inter "factored block-perm matches interleave")
    (assert-lperm-eq ilp bs128 "factored in-block-perm matches bswap128")
    (assert-lperm-eq (lperm-compose bp ilp) fused "bp o ilp = fused")))

(format t "FUSION bswap2=0 sr-isr=0 sr4=0 tr248=0 chain4=1 zip-unzip=id~%")

;;; 3. Pipeline lane-tracking pass on lengthy zero-copy AES-CTR / AES-XTS pipelines.
;; 3A. Full 4x128-bit (512-bit) zero-copy AES-CTR decrypt pipeline:
;;   ctr-le -> bswap128 -> interleave4 -> xor(rk0) -> 9x aesenc(rk1..9) -> aesenclast(rk10)
;;   -> deinterleave4 -> bswap128 -> bswap128 -> xor(ct-in) -> output.
(let* ((bs128 (lperm-bswap 512 :group-bits 128))
       (inter4 (lperm-block-perm 8 64 128 '(0 2 1 3)))
       (deinter4 (lperm-inverse inter4))
       (pipe
        (append
         (list '(:id ctr-le :op :input :vec-bits 512)
               '(:id ct-in :op :input :vec-bits 512)
               '(:id rk0 :op :const :vec-bits 512 :tag :rk0))
         (loop for r from 1 to 10
               collect (list :id (intern (format nil "RK~D" r) :core)
                             :op :const :vec-bits 512 :tag r))
         (list (list :id 'c-be :op :perm :arg 'ctr-le :perm bs128)
               (list :id 'c-int :op :perm :arg 'c-be :perm inter4)
               '(:id s0 :op :xor :args (c-int rk0) :vec-bits 512))
         (loop for r from 1 to 9
               collect (list :id (intern (format nil "S~D" r) :core)
                             :op :aesenc
                             :args (list (intern (format nil "S~D" (1- r)) :core)
                                         (intern (format nil "RK~D" r) :core))
                             :vec-bits 512))
         (list '(:id s10 :op :aesenclast :args (s9 rk10) :vec-bits 512)
               (list :id 'ks-ord :op :perm :arg 's10 :perm deinter4)
               (list :id 'ks-tmp :op :perm :arg 'ks-ord :perm bs128)
               (list :id 'ks-fin :op :perm :arg 'ks-tmp :perm bs128)
               '(:id pt :op :xor :args (ks-fin ct-in) :vec-bits 512)
               '(:id out :op :output :arg pt :vec-bits 512))))
       (res (lperm-track-pipeline pipe)))
  (assert-true (= (getf res :before-perms) 5) "CTR before-perms=5, got ~D" (getf res :before-perms))
  (assert-true (= (getf res :after-perms) 1) "CTR after-perms=1, got ~D" (getf res :after-perms))
  (assert-true (= (getf res :eliminated) 4) "CTR eliminated=4")
  (assert-true (>= (getf res :const-folded) 11) "CTR const-folded>=11, got ~D" (getf res :const-folded))
  (assert-true (getf res :verified) "CTR pipeline symbolically verified")
  (format t "PIPE-AES-CTR before=~D after=~D eliminated=~D const-folded=~D verified=~A~%"
          (getf res :before-perms) (getf res :after-perms)
          (getf res :eliminated) (getf res :const-folded) (getf res :verified)))

;; 3B. Full 2x128-bit (256-bit) zero-copy AES-XTS decrypt pipeline:
;;   swap(ct-in) XOR swap(tweak) -> 10x aesdec/aesdeclast -> XOR swap(tweak) -> swap back -> output.
;;   All 3 block swaps cancel to 0 runtime shuffles!
(let* ((swap2 (lperm-block-perm 8 32 128 '(1 0)))
       (pipe
        (append
         (list '(:id ct-in :op :input :vec-bits 256)
               '(:id tweak-in :op :input :vec-bits 256))
         (loop for r from 0 to 10
               collect (list :id (intern (format nil "DK~D" r) :core)
                             :op :const :vec-bits 256 :tag r))
         (list (list :id 'ct-sw :op :perm :arg 'ct-in :perm swap2)
               (list :id 'tw-sw :op :perm :arg 'tweak-in :perm swap2)
               '(:id x0 :op :xor :args (ct-sw tw-sw) :vec-bits 256)
               '(:id d0 :op :xor :args (x0 dk0) :vec-bits 256))
         (loop for r from 1 to 9
               collect (list :id (intern (format nil "D~D" r) :core)
                             :op :aesdec
                             :args (list (intern (format nil "D~D" (1- r)) :core)
                                         (intern (format nil "DK~D" r) :core))
                             :vec-bits 256))
         (list '(:id d10 :op :aesdeclast :args (d9 dk10) :vec-bits 256)
               '(:id x1 :op :xor :args (d10 tw-sw) :vec-bits 256)
               (list :id 'pt :op :perm :arg 'x1 :perm swap2)
               '(:id out :op :output :arg pt :vec-bits 256))))
       (res (lperm-track-pipeline pipe)))
  (assert-true (= (getf res :before-perms) 3) "XTS before-perms=3, got ~D" (getf res :before-perms))
  (assert-true (= (getf res :after-perms) 0) "XTS after-perms=0, got ~D" (getf res :after-perms))
  (assert-true (getf res :verified) "XTS pipeline symbolically verified")
  (format t "PIPE-AES-XTS before=~D after=~D eliminated=~D const-folded=~D verified=~A~%"
          (getf res :before-perms) (getf res :after-perms)
          (getf res :eliminated) (getf res :const-folded) (getf res :verified)))

;; 3C. SubBytes commutes with ShiftRows -> ShiftRows + SubBytes + InvShiftRows cancels to 0 perms.
(let* ((sr (lperm-aes-shift-rows :blocks 1 :dir 1))
       (isr (lperm-aes-shift-rows :blocks 1 :dir -1))
       (pipe (list '(:id st :op :input :vec-bits 128)
                   (list :id 'a :op :perm :arg 'st :perm sr)
                   '(:id b :op :aes-sub-bytes :arg a :vec-bits 128)
                   (list :id 'c :op :perm :arg 'b :perm isr)
                   '(:id out :op :output :arg c :vec-bits 128)))
       (res (lperm-track-pipeline pipe)))
  (assert-true (= (getf res :before-perms) 2) "SubBytes before=2")
  (assert-true (= (getf res :after-perms) 0) "SubBytes after=0")
  (assert-true (getf res :verified) "SubBytes verified"))

;; 3D. Soundness guard: byte-level ShiftRows MUST NOT commute with :aesenc, and verifier catches bad rewrites.
(let ((sr (lperm-aes-shift-rows :blocks 1 :dir 1)))
  (assert-true (not (lperm-commutes-with-op-p sr :aesenc)) "ShiftRows must not commute with :aesenc")
  (assert-true (not (lperm-pipeline-verify
                     (list '(:id x :op :input :vec-bits 128)
                           '(:id k :op :const :vec-bits 128)
                           (list :id 'p :op :perm :arg 'x :perm sr)
                           '(:id r :op :aesenc :args (p k) :vec-bits 128)
                           '(:id out :op :output :arg r :vec-bits 128))
                     (list '(:id x :op :input :vec-bits 128)
                           '(:id k :op :const :vec-bits 128)
                           '(:id r :op :aesenc :args (x k) :vec-bits 128)
                           (list :id 'p :op :perm :arg 'r :perm sr)
                           '(:id out :op :output :arg p :vec-bits 128))))
               "verifier must reject illegal byte-perm commutation across :aesenc"))

;;; 4. Cost-guided minimal-depth synthesis across narrow-128, split-256, and wide-512 profiles.
(let ((p128 (lperm-profile-narrow-128))
      (p256 (lperm-profile-split-256))
      (p512 (lperm-profile-wide-512)))

  ;; 4A. Identity -> 0 steps, cost 0.
  (let ((r (lperm-synthesize (lperm-identity 8 16) p128)))
    (assert-true (and (getf r :found) (= (length (getf r :steps)) 0) (= (getf r :cost) 0.0d0) (getf r :verified))
                 "identity 0-step"))

  ;; 4B. In-lane 128-bit bswap stays 1 cheap in-lane step across narrow-128, split-256, and wide-512.
  (dolist (pair (list (cons 128 p128) (cons 256 p256) (cons 512 p512)))
    (let* ((vb (car pair))
           (prof (cdr pair))
           (r (lperm-synthesize (lperm-bswap vb :group-bits 128) prof)))
      (assert-true (and (getf r :found) (getf r :verified) (= (length (getf r :steps)) 1)
                        (eq (getf (first (getf r :steps)) :kind) :in-lane-perm))
                   "bswap-128 on ~S: ~S" (getf prof :name) r)))

  ;; 4C. Full 256-bit byte reverse on split-256 (no cross-lane byte perm):
  ;;     synthesizes exact 2-step block-perm-128 + in-lane-byte-perm!
  (let ((r (lperm-synthesize (lperm-bswap 256 :group-bits 256) p256)))
    (assert-true (and (getf r :found) (getf r :verified) (= (length (getf r :steps)) 2)
                      (eq (getf (first (getf r :steps)) :kind) :block-perm)
                      (eq (getf (second (getf r :steps)) :kind) :in-lane-perm))
                 "split-256 full bswap -> 2 steps: ~S" r)
    (format t "SYNTH split-256 bswap256 steps=~D ops=~S verified=~A~%"
            (length (getf r :steps))
            (mapcar (lambda (s) (getf s :op)) (getf r :steps))
            (getf r :verified)))

  ;; 4D. Full 512-bit byte reverse on wide-512:
  ;;     picks 1-step native cross-lane-byte-perm (cost 3.51) over 2-step (cost 3.52).
  (let ((r (lperm-synthesize (lperm-bswap 512 :group-bits 512) p512)))
    (assert-true (and (getf r :found) (getf r :verified) (= (length (getf r :steps)) 1)
                      (eq (getf (first (getf r :steps)) :kind) :cross-lane-perm))
                 "wide-512 full bswap -> 1 step: ~S" r)
    (format t "SYNTH wide-512 bswap512 steps=~D ops=~S verified=~A~%"
            (length (getf r :steps))
            (mapcar (lambda (s) (getf s :op)) (getf r :steps))
            (getf r :verified)))

  ;; 4E. 4x4 32-bit matrix transpose (512-bit = 16x32b) passed at 8-bit granularity:
  ;;     synthesizer recognizes 32-bit alignment and picks cheaper :cross-lane-32-perm over byte perm!
  ;;     And 8x8 byte transpose (512-bit = 64x8b) uses :cross-lane-byte-perm in 1 verified step!
  (let* ((tr512-bytes (lperm-refine (lperm-transpose 4 4 32) 8))
         (r (lperm-synthesize tr512-bytes p512))
         (tr8x8 (lperm-transpose 8 8 8))
         (r8 (lperm-synthesize tr8x8 p512))
         (p512-no-xbyte (lperm-make-profile
                         512
                         (remove :cross-lane-byte-perm (getf p512 :primitives)
                                 :key (lambda (p) (getf p :name)))
                         :name :wide-512-no-xbyte))
         (r-fb (lperm-synthesize (lperm-bswap 512 :group-bits 512) p512-no-xbyte)))
    (assert-true (and (getf r :found) (getf r :verified) (= (length (getf r :steps)) 1)
                      (eq (getf (first (getf r :steps)) :op) :cross-lane-32-perm))
                 "wide-512 4x4 transpose prefers 32-bit perm: ~S" r)
    (assert-true (and (getf r8 :found) (getf r8 :verified) (= (length (getf r8 :steps)) 1)
                      (eq (getf (first (getf r8 :steps)) :op) :cross-lane-byte-perm))
                 "wide-512 8x8 byte transpose -> 1 step: ~S" r8)
    (assert-true (and (getf r-fb :found) (getf r-fb :verified) (= (length (getf r-fb :steps)) 2)
                      (eq (getf (first (getf r-fb :steps)) :kind) :block-perm)
                      (eq (getf (second (getf r-fb :steps)) :kind) :in-lane-perm))
                 "wide-512 without xbyte falls back to 2-step bswap512: ~S" r-fb))

  ;; 4F. Two-source byte mix:
  ;;     on narrow-128 (no 2-source perm) -> 3 steps (2x in-lane-perm + bitwise-or/blend);
  ;;     on wide-512 (has 2-source byte perm) -> 1 step (:two-src-byte-perm).
  (let* ((mix128 (lperm-make 8 (loop for i below 16
                                     collect (cons (mod i 2) (- 15 i)))))
         (r128 (lperm-synthesize mix128 p128 :max-steps 3))
         (mix512 (lperm-make 8 (loop for i below 64
                                     collect (cons (mod i 2) (- 63 i)))))
         (r512 (lperm-synthesize mix512 p512 :max-steps 3)))
    (assert-true (and (getf r128 :found) (getf r128 :verified) (= (length (getf r128 :steps)) 3))
                 "narrow-128 2-src mix -> 3 steps: ~S" r128)
    (assert-true (and (getf r512 :found) (getf r512 :verified) (= (length (getf r512 :steps)) 1)
                      (eq (getf (first (getf r512 :steps)) :kind) :two-src-perm))
                 "wide-512 2-src mix -> 1 step: ~S" r512)
    (format t "SYNTH 2src-mix narrow-128=~D-steps wide-512=~D-steps~%"
            (length (getf r128 :steps)) (length (getf r512 :steps))))

  ;; 4G. Arbitrary cross-half 256-bit byte rotation by 3 on split-256 (each 128b output half reads
  ;;     bytes from BOTH input halves!): decomposes into verified 4-step split + block-swap + merge!
  (let* ((rot3 (lperm-rotate 8 32 3))
         (r (lperm-synthesize rot3 p256 :max-steps 4)))
    (assert-true (and (getf r :found) (getf r :verified) (<= (length (getf r :steps)) 4))
                 "split-256 cross-half byte rot-3: ~S" r)
    (format t "SYNTH split-256 byte-rot3 steps=~D ops=~S verified=~A~%"
            (length (getf r :steps))
            (mapcar (lambda (s) (getf s :op)) (getf r :steps))
            (getf r :verified)))

  ;; 4H. Masked/zero-lane in-lane shuffle and single-step unpack/zip/blend/broadcast/rotate.
  (let ((rz (lperm-synthesize (lperm-make 8 '(15 14 :zero :zero 11 10 9 8 :zero :zero 5 4 3 2 1 0)) p128))
        (ru (lperm-synthesize (lperm-unpack-lo 32 4 :src0 0 :src1 1) p128))
        (rb (lperm-synthesize (lperm-broadcast 32 4 2) p128))
        (rr (lperm-synthesize (lperm-rotate 32 4 1) p128))
        (rl (lperm-synthesize (lperm-blend 32 4 #b1010) p128)))
    (dolist (res (list rz ru rb rr rl))
      (assert-true (and (getf res :found) (getf res :verified) (= (length (getf res :steps)) 1))
                   "1-step primitive match failed: ~S" res))))

;;; 5. Integration with core:portcost across real CPU models.
;; A 2-shuffle sequence (split-256 full bswap) incurs lower port pressure on znver5 (4 shuffle pipes)
;; than on skl (single shuffle pipe p5).
(let* ((t256 (lperm-bswap 256 :group-bits 256))
       (r-skl (lperm-synthesize t256 (lperm-profile-split-256 :model :skl)))
       (r-z4  (lperm-synthesize t256 (lperm-profile-split-256 :model :znver4)))
       (r-z5  (lperm-synthesize t256 (lperm-profile-split-256 :model :znver5)))
       (r-a78 (lperm-synthesize t256 (lperm-profile-split-256 :model :a78c))))
  (assert-true (and (getf r-skl :verified) (getf r-z4 :verified)
                    (getf r-z5 :verified) (getf r-a78 :verified))
               "model-priced syntheses verified")
  (assert-true (> (getf r-skl :port-cycles) (getf r-z5 :port-cycles))
               "skl port-cycles (~F) > znver5 (~F)"
               (getf r-skl :port-cycles) (getf r-z5 :port-cycles))
  (assert-true (> (getf r-skl :cost) (getf r-z5 :cost))
               "skl cost (~F) > znver5 (~F)"
               (getf r-skl :cost) (getf r-z5 :cost))
  (format t "MODEL-PORT skl=~,2F znver4=~,2F znver5=~,2F a78c=~,2F~%"
          (getf r-skl :port-cycles) (getf r-z4 :port-cycles)
          (getf r-z5 :port-cycles) (getf r-a78 :port-cycles)))

(format t "OK~%")
