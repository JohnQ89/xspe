;;;; loopres.lisp - arch-neutral loop-nesting weight, scalar FP/integer register residency planner,
;;;;                and compare-branch condition algebra.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Keeps function-frame register residency decisions host-neutral across targets:
;;;;   1. Exponential loop-nesting weighting (8^depth, saturated below 2^19) so inner-loop
;;;;      variables dominate cold straight-line temporaries and outer-loop frame setup.
;;;;   2. Disjoint scalar-FP vs integer residency classification: guest registers whose uses
;;;;      in a function are purely floating-point (zero integer uses) are placed in the host
;;;;      scalar FP register pool without consuming integer alias slots; all remaining hot
;;;;      registers are ranked by total weighted use count into the host integer alias pool.
;;;;   3. Compare-and-branch condition algebra mapping comparison kind + branch polarity
;;;;      (branch-if-nonzero vs branch-if-zero) to canonical branch predicates, preserving
;;;;      IEEE-754 unordered (NaN) semantics.

(in-package :core)

(defun loopres-depth-weight (depth)
  "Exponential loop-nesting weight 8^DEPTH, saturated at 2^18 (262144) so summed u32 counts never overflow."
  (declare (type s32 depth))
  (if (<= depth 0)
      1
      (let ((sh (* 3 depth)))
        (declare (type s32 sh))
        (ash 1 (if (> sh 18) 18 sh)))))

(defun loopres-add-sat (cur delta)
  "Saturating u32 weight addition capped below 2^31."
  (declare (type u32 cur delta))
  (if (< cur #x70000000)
      (+ cur delta)
      cur))

(defun loopres-cmp-branch-cond (cmp-kind invert)
  "Map comparison kind CMP-KIND with branch polarity INVERT (0 = bnz / true, 1 = bz / false)
   to a canonical branch predicate code:
     Integer:
       0 = eq   1 = ne   2 = lts   3 = ges   4 = les   5 = gts
       6 = ltu  7 = geu  8 = leu   9 = gtu
     Floating-point (IEEE-754 NaN unordered: feq/flt/fle are 0 on NaN, fne is 1 on NaN):
      10 = feq  (ordered and equal)
      11 = fne  (unordered or not equal)
      12 = flt  (ordered and less-than)
      13 = fnlt (unordered or greater-or-equal)
      14 = fle  (ordered and less-or-equal)
      15 = fnle (unordered or greater-than)
     255 = unknown."
  (declare (type u8 cmp-kind invert))
  (let ((inv (if (/= invert 0) 1 0)))
    (declare (type u8 inv))
    (case cmp-kind
      (0  (if (= inv 0) 0  1))   ; eq  -> eq / ne
      (1  (if (= inv 0) 1  0))   ; ne  -> ne / eq
      (2  (if (= inv 0) 2  3))   ; lts -> lts / ges
      (3  (if (= inv 0) 4  5))   ; les -> les / gts
      (4  (if (= inv 0) 6  7))   ; ltu -> ltu / geu
      (5  (if (= inv 0) 8  9))   ; leu -> leu / gtu
      (10 (if (= inv 0) 10 11))  ; feq -> feq / fne
      (11 (if (= inv 0) 11 10))  ; fne -> fne / feq
      (12 (if (= inv 0) 12 13))  ; flt -> flt / fnlt
      (13 (if (= inv 0) 14 15))  ; fle -> fle / fnle
      (t 255))))

(defun loopres-select-regs (nregs fp-wts int-wts max-fp max-gpr min-weight fp-out gpr-out)
  "Partition guest registers 0..NREGS-1 into disjoint scalar-FP and integer residency plans.
   Pure-FP registers (FP-WTS[r] > 0 and INT-WTS[r] = 0 and FP-WTS[r] >= MIN-WEIGHT) are ranked
   descending into FP-OUT[0..MAX-FP-1] (unused slots filled with 65535).
   Remaining registers with (FP-WTS[r] + INT-WTS[r]) >= MIN-WEIGHT (not already in FP-OUT) are
   ranked descending into GPR-OUT[0..MAX-GPR-1] (unused slots filled with 65535).
   Mutates FP-WTS and INT-WTS to 0 for chosen entries. Returns (values nfp ngpr) packed as u32:
   low 16 bits = nfp, high 16 bits = ngpr."
  (declare (type u32 nregs max-fp max-gpr min-weight)
           (type (simple-array u32 (256)) fp-wts int-wts)
           (type (simple-array u16 (16)) fp-out gpr-out))
  (let ((nfp 0) (ngpr 0))
    (declare (type u32 nfp ngpr))
    (dotimes (k max-fp) (setf (aref fp-out k) 65535))
    (dotimes (k max-gpr) (setf (aref gpr-out k) 65535))
    ;; Pass 1: select pure-FP registers (fp-wt >= min-weight and int-wt == 0)
    (dotimes (k max-fp)
      (let ((best 65535) (most (if (> min-weight 0) (- min-weight 1) 0)))
        (declare (type u32 best most))
        (dotimes (r nregs)
          (let ((fw (aref fp-wts r)) (iw (aref int-wts r)))
            (declare (type u32 fw iw))
            (when (and (= iw 0) (> fw most))
              (setq best r most fw))))
        (when (< best 65535)
          (setf (aref fp-out k) best
                (aref fp-wts best) 0
                (aref int-wts best) 0)
          (setq nfp (+ nfp 1)))))
    ;; Pass 2: select remaining hot registers into GPR aliases (pure-FP chosen regs now have 0/0)
    (dotimes (k max-gpr)
      (let ((best 65535) (most (if (> min-weight 0) (- min-weight 1) 0)))
        (declare (type u32 best most))
        (dotimes (r nregs)
          (let ((tot (loopres-add-sat (aref fp-wts r) (aref int-wts r))))
            (declare (type u32 tot))
            (when (> tot most)
              (setq best r most tot))))
        (when (< best 65535)
          (setf (aref gpr-out k) best
                (aref fp-wts best) 0
                (aref int-wts best) 0)
          (setq ngpr (+ ngpr 1)))))
    (logior (logand nfp #xFFFF) (ash (logand ngpr #xFFFF) 16))))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun loopres-plan-alist (fp-alist int-alist &key (nregs 256) (max-fp 8) (max-gpr 8) (min-weight 2))
    "High-level non-mutating planner for Lisp callers and tests.
     FP-ALIST / INT-ALIST are lists of (reg . weight). Returns (:fp (...) :gpr (...))."
    (let ((fw (make-array 256 :element-type '(unsigned-byte 32) :initial-element 0))
          (iw (make-array 256 :element-type '(unsigned-byte 32) :initial-element 0))
          (fo (make-array 16 :element-type '(unsigned-byte 16) :initial-element 65535))
          (go (make-array 16 :element-type '(unsigned-byte 16) :initial-element 65535)))
      (dolist (e fp-alist)
        (when (< (car e) nregs)
          (setf (aref fw (car e)) (loopres-add-sat (aref fw (car e)) (cdr e)))))
      (dolist (e int-alist)
        (when (< (car e) nregs)
          (setf (aref iw (car e)) (loopres-add-sat (aref iw (car e)) (cdr e)))))
      (let* ((packed (loopres-select-regs nregs fw iw max-fp max-gpr min-weight fo go))
             (nfp (logand packed #xFFFF))
             (ngpr (ash packed -16)))
        (list :fp (loop for i below nfp collect (aref fo i))
              :gpr (loop for i below ngpr collect (aref go i)))))))
