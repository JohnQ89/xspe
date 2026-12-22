;;;; satkept.lisp - what isel_satkept runs (satkept.cmake): questions to the prover's solver, and A64 searches on
;;;; x86-64, their answers from the build's search cache or kept there (src/isel/prove.lisp, AIG-SAT-MEMO).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; ctil --set forge=NAME: before that, a file with a wrong answer is put there, whole and of its question:
;;;; `any', of the first question; `sample', of one that the solver is asked again without --cache-verify.
(in-package :isel)

(setq *sat-keep-conflicts* 0)           ; every answer kept, however cheap

(defun sk-mul (a b)
  "the product of literal vectors A and B, as wide as A, by shifts and sums"
  (let* ((w (length a)) (p (make-array w :initial-element 0)))
    (dotimes (i w p)
      (let ((c 0) (s (make-array w)))
        (dotimes (j w)
          (let ((x (svref p j)) (y (if (>= j i) (aig-and (svref a (- j i)) (svref b i)) 0)))
            (setf (svref s j) (aig-xor (aig-xor x y) c)
                  c (aig-or (aig-and x y) (aig-and c (aig-xor x y))))))
        (setq p s)))))

(defun sk-question (w k)
  "a new graph and the literal: A * B differs from B * A at W bits, and A is K"
  (aig-reset)
  (let ((a (make-array w)) (b (make-array w)) (d 0) (is 1))
    (dotimes (i w) (setf (svref a i) (aig-input) (svref b i) (aig-input)))
    (when k (dotimes (i w) (setq is (aig-and is (logxor (svref a i) (if (logbitp i k) 0 1))))))
    (let ((x (sk-mul a b)) (y (sk-mul b a)))
      (dotimes (i w) (setq d (aig-or d (aig-xor (svref x i) (svref y i))))))
    (aig-and is d)))

(defun sk-forge (w k budget)
  "the file of that question under BUDGET, with the other answer than the solver's"
  (multiple-value-bind (name hash) (sat-question (sk-question w k) budget)
    (%cache-write (format nil "~A/sat-~A" (%setting "search-cache") name)
                  (sat-answer-line name (vector (if (= budget 0) :unknown :unsat) 7 7) hash))))

(defun sk-ask (w k budget)
  (let ((r (aig-sat-memo (sk-question w k) budget)))
    (format t "~D bits~:[~;, a = ~:*~D~], ~:[~D conflicts~;no limit~*~]: ~(~A~) ~{~D~^ ~}~%" w k (= budget 0) budget r
            (rest (aig-stats)))))

(defun sk-sampled-p (w k)
  "is that question's kept answer asked of the solver again in any run? By its name, so another each time the
   solver's C is another"
  (= 0 (mod (parse-integer (nth-value 0 (sat-question (sk-question w k) 0)) :end 2 :radix 16) 64)))

(let ((plain (find-if-not (lambda (w) (sk-sampled-p w nil)) '(7 8)))
      (sampled (loop for k from 1 below 1024 when (sk-sampled-p 10 k) return k))
      (forge (%setting "forge")))
  (cond ((equal forge "any") (sk-forge plain nil 1000))
        ((equal forge "sample") (sk-forge 10 sampled 0)))
  ;; in a worker, as a search asks: an error there is a refusal, but not one of the search cache's
  (worker-map (lambda (w) (sk-ask w nil 1000)) (list plain)
              :failed (lambda (w message) (format t "refused: ~D bits: ~A~%" w message)))
  (sk-ask 7 nil 0)
  (sk-ask 6 nil 0)
  (sk-ask 10 sampled 0))

(multiple-value-bind (plans refusals)
    (guest-plans 'isa.a64::a64 (isel-host :x86)
                 :names '(isa.a64::srhadd-advsimd isa.a64::fmov-float-imm))
  (format t "~S~%~S~%" plans refusals))
(say-sat-answers "the test")
