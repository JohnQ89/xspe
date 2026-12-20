;;;; loopres.lisp - unit tests for arch-neutral loop-nesting weight, FP/integer residency planner,
;;;;                and compare-branch condition algebra (src/core/loopres.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(let ((fails 0))
  (flet ((check (name cond)
           (unless cond
             (incf fails)
             (format t "FAIL: ~A~%" name))))
    ;; 1. Exponential loop-nesting weights 8^depth with saturation at 2^18
    (check "depth-0" (= (loopres-depth-weight 0) 1))
    (check "depth-neg" (= (loopres-depth-weight -2) 1))
    (check "depth-1" (= (loopres-depth-weight 1) 8))
    (check "depth-2" (= (loopres-depth-weight 2) 64))
    (check "depth-3" (= (loopres-depth-weight 3) 512))
    (check "depth-6" (= (loopres-depth-weight 6) 262144))
    (check "depth-sat" (= (loopres-depth-weight 99) 262144))
    (check "add-sat" (= (loopres-add-sat #x70000005 100) #x70000005))

    ;; 2. Disjoint pure-FP vs integer residency planning (nbody-like workload)
    ;; Pure-FP locals r82..r86 live inside depth-3 loop; integer locals r22, r23, r80, r81
    ;; plus mixed temps r16..r19 compete for GPR slots without being displaced by r82..r86.
    (let* ((plan (loopres-plan-alist
                  '((82 . 1024) (83 . 2048) (84 . 2048) (85 . 2048) (86 . 1536)
                    (16 . 512) (17 . 512))
                  '((16 . 256) (17 . 256) (22 . 4096) (23 . 4096) (80 . 1024) (81 . 512) (255 . 6))
                  :max-fp 8 :max-gpr 6 :min-weight 2))
           (fp (getf plan :fp))
           (gpr (getf plan :gpr)))
      (check "fp-pure-only" (equal (sort (copy-list fp) #'<) '(82 83 84 85 86)))
      (check "mixed-not-in-fp" (and (not (member 16 fp)) (not (member 17 fp))))
      (check "disjoint-sets" (null (intersection fp gpr)))
      (check "inner-gpr-beats-cold-sp"
             (and (member 22 gpr) (member 23 gpr) (member 80 gpr) (member 81 gpr)
                  (not (member 255 gpr)))))

    ;; 3. Pure-FP overflow beyond max-fp spills cleanly into GPR pool if hot enough
    (let* ((plan (loopres-plan-alist
                  '((80 . 100) (81 . 90) (82 . 80))
                  '((20 . 10))
                  :max-fp 2 :max-gpr 2 :min-weight 2))
           (fp (getf plan :fp))
           (gpr (getf plan :gpr)))
      (check "fp-cap" (equal fp '(80 81)))
      (check "fp-overflow-to-gpr" (equal gpr '(82 20))))

    ;; 4. Min-weight filter drops single-use cold registers
    (let* ((plan (loopres-plan-alist '((90 . 1)) '((91 . 1) (92 . 2)) :max-fp 4 :max-gpr 4 :min-weight 2)))
      (check "min-weight-fp" (null (getf plan :fp)))
      (check "min-weight-gpr" (equal (getf plan :gpr) '(92))))

    ;; 5. Compare-and-branch condition algebra (integer + IEEE-754 unordered NaN inversions)
    (check "eq-bnz"   (= (loopres-cmp-branch-cond 0 0) 0))
    (check "eq-bz"    (= (loopres-cmp-branch-cond 0 1) 1))
    (check "ne-bz"    (= (loopres-cmp-branch-cond 1 1) 0))
    (check "lts-bnz"  (= (loopres-cmp-branch-cond 2 0) 2))
    (check "lts-bz"   (= (loopres-cmp-branch-cond 2 1) 3))
    (check "les-bz"   (= (loopres-cmp-branch-cond 3 1) 5))
    (check "ltu-bz"   (= (loopres-cmp-branch-cond 4 1) 7))
    (check "leu-bz"   (= (loopres-cmp-branch-cond 5 1) 9))
    (check "feq-bnz"  (= (loopres-cmp-branch-cond 10 0) 10))
    (check "feq-bz"   (= (loopres-cmp-branch-cond 10 1) 11))
    (check "fne-bz"   (= (loopres-cmp-branch-cond 11 1) 10))
    (check "flt-bnz"  (= (loopres-cmp-branch-cond 12 0) 12))
    (check "flt-bz"   (= (loopres-cmp-branch-cond 12 1) 13))
    (check "fle-bz"   (= (loopres-cmp-branch-cond 13 1) 15))
    (check "unknown"  (= (loopres-cmp-branch-cond 99 0) 255)))
  (if (= fails 0)
      (format t "core_loopres: PASS~%")
      (error "core_loopres: ~D failures" fails)))
