;;;; satrand.lisp - random questions to the prover's solver, each answer held to the goal's truth table
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A question has 3 to 14 inputs, and each literal of its graph the table of its values over all of them, made from the
;;;; operands' tables, not by the solver: UNSAT is right when the goal's table is 0, a model when the table has a 1 there.
;;;; Seven kinds: circuits, clauses of 3 and of 2 literals, parities, factorisations, pigeonholes (UNSAT by their making,
;;;; no table), a miter of two adders. Half have a small room for learnt clauses (AIG-LIMIT), so that SATK-REDUCE runs; a
;;;; sixth a small budget. The golden output counts the answers of each kind and has a checksum of each question's answer,
;;;; conflicts, decisions, reductions and model: a change of the solver that takes the same steps keeps it.
(in-package :isel)

(defconstant +sr-questions+ 3000)
(defconstant +sr-ones+ (- (ash 1 512) 1))
(defvar *sr-seed* 1)
(defvar *sr-tables* (make-hash-table))  ; node -> table: words of 512 bits, bit K the value when input I is bit I of K
(defvar *sr-words* 1)

(defun sr-rnd (n)
  "0 to N - 1"
  (setq *sr-seed* (logand (+ (* *sr-seed* 6364136223846793005) 1442695040888963407) #xFFFFFFFFFFFFFFFF))
  (mod (ash *sr-seed* -33) n))

(defun sr-map (f a b)
  (let ((r (make-array *sr-words*))) (dotimes (i *sr-words* r) (setf (svref r i) (funcall f (svref a i) (svref b i))))))
(defun sr-not (a) (sr-map (lambda (x y) (declare (ignore y)) (logxor x +sr-ones+)) a a))
(defun sr-table (l) (let ((v (gethash (ash l -1) *sr-tables*))) (if (oddp l) (sr-not v) v)))
(defun sr-keep (l v)
  "literal L, whose table is V; an error when its node has another"
  (unless (gethash (ash l -1) *sr-tables*) (setf (gethash (ash l -1) *sr-tables*) (if (oddp l) (sr-not v) v)))
  (unless (every #'= (sr-table l) v) (error "satrand: literal ~D has another table than its operands give" l))
  l)
(defun sr-and (a b) (sr-keep (aig-and a b) (sr-map #'logand (sr-table a) (sr-table b))))
(defun sr-or (a b) (sr-keep (aig-or a b) (sr-map #'logior (sr-table a) (sr-table b))))
(defun sr-xor (a b) (sr-keep (aig-xor a b) (sr-map #'logxor (sr-table a) (sr-table b))))

(defun sr-inputs (n)
  (clrhash *sr-tables*)
  (setq *sr-words* (ash 1 (max 0 (- n 9))))
  (setf (gethash 0 *sr-tables*) (make-array *sr-words* :initial-element 0))
  (let ((in (make-array n)))
    (dotimes (i n in)
      (let ((l (aig-input)) (r (make-array *sr-words*)))
        (dotimes (k *sr-words*)
          (setf (svref r k)
                (cond ((>= i 9) (if (logbitp (- i 9) k) +sr-ones+ 0))
                      (t (let* ((p (ash 1 i)) (w (* (- (ash 1 p) 1) (ash 1 p))))
                           (loop for s = (* 2 p) then (* 2 s) while (< s 512) do (setq w (logior w (ash w s))))
                           w)))))
        (setf (gethash (ash l -1) *sr-tables*) r (svref in i) l)))))
(defun sr-lit (in) (logxor (svref in (sr-rnd (length in))) (sr-rnd 2)))

(defun sr-circuit (in)
  (let* ((n (length in)) (m (+ n 8 (sr-rnd 120))) (v (make-array m)) (goal 1))
    (dotimes (i n) (setf (svref v i) (svref in i)))
    (loop for i from n below m
          do (let ((a (logxor (svref v (sr-rnd i)) (sr-rnd 2)))
                   (b (logxor (svref v (if (= (sr-rnd 3) 0) (sr-rnd i) (- i 1 (sr-rnd (min i 8))))) (sr-rnd 2))))
               (setf (svref v i) (case (sr-rnd 4) (0 (sr-and a b)) (1 (sr-or a b)) (t (sr-xor a b))))))
    (dotimes (i (+ 1 (sr-rnd 12)) goal)
      (setq goal (sr-and goal (logxor (svref v (- m 1 (sr-rnd (min m 30)))) (sr-rnd 2)))))))

(defun sr-clauses (in k m)
  (let ((goal 1))
    (dotimes (i m goal)
      (let ((c 0)) (dotimes (j k) (setq c (sr-or c (sr-lit in)))) (setq goal (sr-and goal c))))))

(defun sr-parities (in m)
  (let ((goal 1))
    (dotimes (i m goal)
      (let ((x (sr-rnd 2))) (dotimes (j (+ 3 (sr-rnd 3))) (setq x (sr-xor x (sr-lit in)))) (setq goal (sr-and goal x))))))

(defun sr-factors (in)
  "is a random number the product of the two halves of IN"
  (let* ((n (floor (length in) 2)) (s (make-array (* 2 n) :initial-element 0)) (goal 1) (want (sr-rnd (ash 1 (* 2 n)))))
    (dotimes (i n)
      (let ((c 0))
        (dotimes (j n)
          (let* ((p (sr-and (svref in i) (svref in (+ n j)))) (x (svref s (+ i j))) (y (sr-xor x p)))
            (setf (svref s (+ i j)) (sr-xor y c) c (sr-or (sr-and x p) (sr-and y c)))))
        (setf (svref s (+ i n)) c)))
    (dotimes (i (* 2 n) goal) (setq goal (sr-and goal (logxor (svref s i) (if (logbitp i want) 0 1)))))))

(defun sr-adders (in)
  "do A + B by ripples and B + A by majorities differ, or, one time in two, with a wrong carry"
  (let* ((n (floor (length in) 2)) (c 0) (d 0) (goal 0) (bad (if (= (sr-rnd 2) 0) (sr-rnd n) n)))
    (dotimes (i n goal)
      (let ((a (svref in i)) (b (svref in (+ n i))))
        (setq goal (sr-or goal (sr-xor (sr-xor (sr-xor a b) c) (sr-xor b (sr-xor a d))))
              c (sr-or (sr-and a b) (sr-and c (sr-xor a b)))
              d (if (= i bad) (sr-or (sr-and b a) (sr-and d b)) (sr-or (sr-and b a) (sr-or (sr-and d b) (sr-and d a)))))))))

(defun sr-pigeons (h)
  "H + 1 pigeons in H holes, one in each"
  (let ((v (make-array (* (+ h 1) h))) (goal 1))
    (dotimes (p (+ h 1))
      (let ((c 0)) (dotimes (k h) (setq c (aig-or c (setf (svref v (+ (* p h) k)) (aig-input))))) (setq goal (aig-and goal c))))
    (dotimes (k h goal)
      (dotimes (p (+ h 1))
        (dotimes (q p)
          (setq goal (aig-and goal (logxor 1 (aig-and (svref v (+ (* p h) k)) (svref v (+ (* q h) k)))))))))))

(defun sr-ask (seed)
  "-> (values kind answer conflicts decisions reductions model)"
  (setq *sr-seed* (+ 88172645463325252 (* seed 2654435761)))
  (dotimes (i 3) (sr-rnd 2))
  (aig-reset)
  (let* ((kind (if (= (sr-rnd 40) 0) 6 (sr-rnd 6))) (n (+ 3 (sr-rnd 12))) (in (if (= kind 6) nil (sr-inputs n)))
         (goal (case kind
                 (0 (sr-circuit in)) (1 (sr-clauses in 3 (+ (* 4 n) (sr-rnd 12)))) (2 (sr-clauses in 2 (+ n (sr-rnd (* 2 n)))))
                 (3 (sr-parities in (+ n (sr-rnd 5)))) (4 (sr-factors in)) (5 (sr-adders in)) (t (sr-pigeons (+ 3 (sr-rnd 4))))))
         (budget (if (= (sr-rnd 6) 0) (+ 1 (sr-rnd 60)) 100000)))
    (if (= (sr-rnd 2) 0) (aig-limit (+ 6 (sr-rnd 60)) (+ 60 (sr-rnd 900))) (aig-limit 0 0))
    (let ((r (aig-solve goal budget)) (m 0) (can (and in (notevery #'zerop (sr-table goal)))))
      (when (and in (= r +sat-sat+)) (dotimes (i n) (setq m (logior m (ash (aig-value (svref in i)) i)))))
      (when (if (= r +sat-sat+) (not can) (and (= r +sat-unsat+) can))
        (error "satrand: question ~D of kind ~D: ~A, and by the table it can~A be true" seed kind
               (if (= r +sat-sat+) "SAT" "UNSAT") (if can "" "not")))
      (when (and (= r +sat-sat+) (not (logbitp (logand m 511) (svref (sr-table goal) (ash m -9)))))
        (error "satrand: question ~D of kind ~D: the goal is false under the model ~D" seed kind m))
      (values kind r (aig-conflicts) (aig-decisions) (aig-reductions) m))))

(let ((count (make-array 28 :initial-element 0)) (most (make-array 7 :initial-element 0)) (reduced (make-array 7 :initial-element 0))
      (sum 0))
  (dotimes (q +sr-questions+)
    (multiple-value-bind (kind r confl dec red m) (sr-ask q)
      (incf (svref count (+ (* 4 kind) r)))
      (when (> red 0) (incf (svref reduced kind)))
      (setf (svref most kind) (max (svref most kind) confl))
      (dolist (x (list r confl dec red m)) (setq sum (mod (+ (* sum 1000003) x 1) 2305843009213693951)))))
  (aig-limit 0 0)
  (loop for name in '("circuits" "clauses of 3" "clauses of 2" "parities" "factorisations" "adders" "pigeonholes") for k from 0
        do (format t "~A: unsat ~D, sat ~D, out of budget ~D, out of room ~D; reduced ~D; at most ~D conflicts~%" name
                   (svref count (* 4 k)) (svref count (+ (* 4 k) 1)) (svref count (+ (* 4 k) 2)) (svref count (+ (* 4 k) 3))
                   (svref reduced k) (svref most k)))
  (format t "~D questions, each answer as the table has it; the steps' checksum ~D~%" +sr-questions+ sum))
