;;;; consttab.lisp - unit tests for arch-neutral constant-table-to-bit-hack solver,
;;;;                 coalesced wide-word table planner, vector LUT selector, and perfect-hash
;;;;                 synthesizer (src/core/consttab.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(defun ct-assert (cond label)
  (unless cond (error "consttab test failed: ~A" label)))

(defun ct-assert-eq (got want label)
  (unless (equal got want)
    (error "consttab ~A: got ~S, expected ~S" label got want)))

(defparameter *ct-models* '(:core2 :skl :znver4 :znver5 :a57 :a78c :g4 :generic))

;;; 1. Exhaustive verification of ALL 6+ synthesis strategies on canonical tables
(let ((cases
        (list
          ;; Strategy 1: const, identity, shift-scale, affine, shift-div
          (list "const"       #(42 42 42 42 42 42 42 42) '(:const))
          (list "identity"    #(0 1 2 3 4 5 6 7) '(:identity))
          (list "shift-scale" #(0 8 16 24 32 40 48 56) '(:shift-scale))
          (list "affine"      #(10 13 16 19 22 25 28 31) '(:affine))
          (list "rev-affine"  #(7 6 5 4 3 2 1 0) '(:affine))
          (list "astc-cem"    #(2 2 2 2 4 4 4 4 6 6 6 6 8 8 8 8) '(:shift-div :mul-shift-magic))
          ;; Strategy 2: 1-bit & 2-value bitmask (up to 64 entries)
          (list "bool-32"     #(0 0 1 1 0 1 0 1 0 0 0 1 0 1 0 0
                                0 1 0 1 0 0 0 1 0 0 0 0 0 1 0 1) '(:bitmask-bool))
          (list "bool-64"     #(1 0 0 1 0 1 0 0 1 0 1 0 0 0 1 0
                                0 1 0 0 0 1 0 1 0 0 0 0 1 0 0 1
                                0 1 0 0 1 0 0 0 1 0 1 0 0 1 0 0
                                0 0 1 0 0 1 0 1 0 0 0 1 0 0 1 0) '(:bitmask-bool))
          (list "two-val-16"  #(17 17 99 17 99 99 17 99 17 99 17 17 99 17 99 17) '(:bitmask-2val))
          ;; Strategy 3: packed single-constant bit-tables (32-bit & 64-bit, affine norm, signed)
          (list "u8-4"        #(3 17 5 42) '(:packed-const-32 :coalesced-word-load))
          (list "astc-low-w"  #(1 2 3 4 5 7) '(:packed-const-32 :packed-const-64 :mul-shift-magic))
          (list "astc-high-w" #(9 11 15 19 23 31) '(:packed-const-32 :packed-const-64 :mul-shift-magic))
          (list "etc2-dist"   #(3 6 11 16 23 32 41 64) '(:packed-const-64 :packed-const-32 :coalesced-word-load))
          (list "signed-8"    #(-15 -9 -6 -3 2 5 8 14) '(:packed-const-64 :coalesced-word-load :vec-lut))
          (list "scaled-norm" #(1000 1004 1012 1020 1028 1044 1008 1036) '(:packed-const-32 :packed-const-64))
          ;; Strategy 4: bitwise closed forms, piecewise clamp, mul-shift magic, mod-poly
          (list "popcnt-16"   #(0 1 1 2 1 2 2 3 1 2 2 3 2 3 3 4) '(:bitwise-closed :packed-const-64))
          (list "gray-16"     #(0 1 3 2 6 7 5 4 12 13 15 14 10 11 9 8) '(:bitwise-closed))
          (list "xor-16"      #(5 4 7 6 1 0 3 2 13 12 15 14 9 8 11 10) '(:bitwise-closed))
          (list "clamp-step"  #(10 10 10 10 10 99 99 99 99 99) '(:piecewise-clamp :bitmask-2val))
          (list "clamp-lin"   #(0 3 6 9 12 12 12 12) '(:piecewise-clamp :packed-const-32))
          (list "mul-div3"    #(0 0 0 1 1 1 2 2 2 3 3 3 4 4 4 5) '(:mul-shift-magic :packed-const-64))
          (list "quad-poly"   #(1 2 5 10 17 26 37 50 65 82 101 122 145 170 197 226) '(:mod-poly))
          (list "tri-poly"    #(0 1 3 6 10 15 21 28 36 45 55 66 78 91 105 120) '(:mod-poly))
          (list "cubic-poly"  #(0 1 8 27 64 125 216 343 512 729 1000 1331 1728 2197 2744 3375) '(:mod-poly :table-load)))))
  (dolist (c cases)
    (destructuring-bind (name tbl expected-strats) c
      (let* ((res (consttab-synthesize tbl 'x :model :znver4))
             (strat (getf res :strategy))
             (ir (getf res :ir)))
        (ct-assert (getf res :verified) (format nil "~A verified" name))
        (ct-assert (consttab-verify-ir tbl ir 'x) (format nil "~A exhaustive recheck" name))
        (ct-assert (member strat expected-strats)
                   (format nil "~A got ~S, expected one of ~S (ir=~S)" name strat expected-strats ir))
        (ct-assert (<= (getf res :cost) (+ (getf res :baseline-cost) 1.0d-6))
                   (format nil "~A cost <= baseline" name))))))

;;; 2. Coalesced wide-word loads (Liz's classic u8 -> u32/u64 coalescing) & Vector LUTs
(let* ((u8-4 #(3 17 5 42))
       (u8-20 #(11 220 37 91 144 5 203 78 62 199 13 241 88 150 4 177 33 129 66 250))
       (res-c4 (consttab-synthesize u8-4 'x :model :a57))
       (has-coal-4 (find :coalesced-word-load (getf res-c4 :candidates) :key (lambda (c) (getf c :strategy))))
       (res-c20 (consttab-synthesize u8-20 'x :model :znver4))
       (has-coal-20 (find :coalesced-word-load (getf res-c20 :candidates) :key (lambda (c) (getf c :strategy))))
       ;; 16-entry u8 LUT in vector domain (:prefer-vector-p t) should pick :vec-lut on vector-capable CPUs
       (u8-16 #(17 91 203 44 128 7 251 63 142 19 88 215 3 174 99 120))
       (res-vec-zn4 (consttab-synthesize u8-16 'x :model :znver4 :prefer-vector-p t))
       (res-vec-a57 (consttab-synthesize u8-16 'x :model :a57 :prefer-vector-p t))
       ;; 64-entry u8 LUT on 512-bit model (:znver4) vs baseline (:core2)
       (u8-64 (coerce (loop for i below 64 collect (mod (+ (* i 37) 13) 251)) 'vector))
       (res-v64-zn4 (consttab-synthesize u8-64 'x :model :znver4 :prefer-vector-p t))
       (res-v64-c2  (consttab-synthesize u8-64 'x :model :core2  :prefer-vector-p t)))
  (ct-assert (and has-coal-4 (consttab-verify-ir u8-4 (getf has-coal-4 :ir) 'x)) "u8-4 coalesced candidate proved")
  (ct-assert (and has-coal-20 (consttab-verify-ir u8-20 (getf has-coal-20 :ir) 'x)) "u8-20 coalesced candidate proved")
  (ct-assert-eq (getf res-vec-zn4 :strategy) :vec-lut "u8-16 vector-domain prefers :vec-lut on znver4")
  (ct-assert-eq (getf res-vec-a57 :strategy) :vec-lut "u8-16 vector-domain prefers :vec-lut on a57")
  (ct-assert-eq (getf res-v64-zn4 :strategy) :vec-lut "u8-64 vector-domain uses 512b :vec-lut on znver4")
  (ct-assert (not (eq (getf res-v64-c2 :strategy) :vec-lut)) "u8-64 does NOT use 512b :vec-lut on core2")
  (ct-assert (consttab-verify-ir u8-64 (getf res-v64-zn4 :ir) 'x) "u8-64 vec-lut verified"))

;;; 3. Model-sensitive differentiation across ALL 7 CPU models + :generic + :gpu
(let ((etc2-dist #(3 6 11 16 23 32 41 64))
      (costs nil))
  (dolist (m (append *ct-models* '(:gpu)))
    (let* ((prof (consttab-model-profile m))
           (res (consttab-synthesize etc2-dist 'x :model m)))
      (ct-assert (getf res :verified) (format nil "model ~S verified" m))
      (ct-assert (consttab-verify-ir etc2-dist (getf res :ir) 'x) (format nil "model ~S recheck" m))
      (push (cons m (getf res :cost)) costs)
      ;; Baseline :generic must stay safe (no 256/512-bit vector assumptions)
      (when (eq m :generic)
        (ct-assert (not (getf prof :has-vec-lut-32)) "generic safe: no 256b vec-lut")
        (ct-assert (not (getf prof :has-vec-lut-64)) "generic safe: no 512b vec-lut"))))
  ;; Fixed-width RISC (:a57) has higher 64-bit immediate materialization cost than variable-length (:znver4)
  (let ((p-zn4 (consttab-model-profile :znver4))
        (p-a57 (consttab-model-profile :a57))
        (p-gpu (consttab-model-profile :gpu))
        (gpu-cubic (consttab-synthesize #(0 1 8 27 64 125 216 343 512 729 1000 1331 1728 2197 2744 3375) 'x :model :gpu)))
    (ct-assert (> (getf p-a57 :imm64-cost) (getf p-zn4 :imm64-cost)) "a57 imm64-cost > znver4")
    (ct-assert (> (getf p-gpu :load-lat) (getf p-zn4 :load-lat)) "gpu load-lat > znver4")
    (ct-assert-eq (getf gpu-cubic :strategy) :mod-poly "cubic-poly picks :mod-poly on high-load-lat :gpu")))

;;; 4. Formal soundness rejection (zero formal holes!)
(let ((tbl #(3 6 11 16 23 32 41 64)))
  (multiple-value-bind (ok mismatch)
      (consttab-verify-ir tbl '(+ (* x 8) 3) 'x)
    (ct-assert (not ok) "bad formula rejected")
    (ct-assert (and (consp mismatch) (= (first mismatch) 1)) "exact first mismatch reported")))

;;; 5. Perfect hash solver (consttab-find-phash): bit-extract, mul-shift, xor-mul-shift
(let* ((keys-pow2 #(16 32 48 64 80 96 112 128))
       (ph1 (consttab-find-phash keys-pow2 :model :znver4))
       (keys-sparse #(#x01 #x05 #x13 #x29 #x44 #x7F #x9A #xC3 #xE1 #xFF #x123 #x456))
       (ph2 (consttab-find-phash keys-sparse :model :znver4))
       (keys-fourcc #(#x52494646 #x57415645 #x666D7420 #x64617461 #x4C495354 #x494E464F #x4A554E4B #x50414420))
       (ph3 (consttab-find-phash keys-fourcc :model :skl)))
  (ct-assert (and (getf ph1 :ok) (eq (getf ph1 :form) :bit-extract)) "pow2 keys use 0-mul :bit-extract")
  (ct-assert (getf ph2 :ok) "sparse 12-key phash found")
  (ct-assert (getf ph3 :ok) "FourCC 8-key phash found")
  ;; Exhaustively verify zero collisions on all 3 perfect hashes
  (dolist (pair (list (cons keys-pow2 ph1) (cons keys-sparse ph2) (cons keys-fourcc ph3)))
    (let* ((ks (car pair))
           (ph (cdr pair))
           (ir (getf ph :ir))
           (m (getf ph :table-size))
           (seen (make-array m :initial-element nil)))
      (dotimes (i (length ks))
        (let ((h (consttab-eval-ir ir 'k (svref ks i) :target-bits 32)))
          (ct-assert (and (>= h 0) (< h m)) "phash index in bounds")
          (ct-assert (null (svref seen h)) "phash strictly injective")
          (setf (svref seen h) t))))))

;;; 6. Live core:rules hook (identity-rewrite on CONST-LUT) & DEFINE-CONST-LUT macro
(let* ((rew (identity-rewrite '(const-lut #(3 6 11 16 23 32 41 64) x)))
       (rew-cem (identity-rewrite '(const-lut #(2 2 2 2 4 4 4 4 6 6 6 6 8 8 8 8) x))))
  (ct-assert rew "identity-rewrite handles const-lut etc2-dist")
  (ct-assert (consttab-verify-ir #(3 6 11 16 23 32 41 64) rew 'x) "identity-rewrite etc2-dist proved")
  (ct-assert rew-cem "identity-rewrite handles const-lut astc-cem")
  (ct-assert (consttab-verify-ir #(2 2 2 2 4 4 4 4 6 6 6 6 8 8 8 8) rew-cem 'x) "identity-rewrite astc-cem proved"))

(define-const-lut test-etc2-dist (i :model :znver4) #(3 6 11 16 23 32 41 64))
(define-const-lut test-astc-low-w (i :model :a57 :target-bits 32) #(1 2 3 4 5 7))
(let ((w1 #(3 6 11 16 23 32 41 64))
      (w2 #(1 2 3 4 5 7)))
  (dotimes (i 8) (ct-assert-eq (test-etc2-dist i) (svref w1 i) "define-const-lut etc2-dist"))
  (dotimes (i 6) (ct-assert-eq (test-astc-low-w i) (svref w2 i) "define-const-lut astc-low-w")))

(format t "core_consttab: PASS~%")
