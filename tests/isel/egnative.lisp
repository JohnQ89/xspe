;; The e-graph's store as ctil runs it, the C it lowered from src/isel/egcore.lisp (docs/ctil.md, "Engines"),
;; against the same store evaluated as Lisp (%NATIVES off): the same random e-graphs built, saturated, seeded
;; and read both ways, every answer compared, the order of each list included, and what each store holds then.
(in-package :isel)
#-ctil (defun %natives (on) (declare (ignore on)) t)

(defvar *eg-seed* 4242)
(defun eg-rnd (n) (setq *eg-seed* (mod (+ (* *eg-seed* 1103515245) 12345) 2147483648)) (mod (ash *eg-seed* -8) n))

(defun eg-random-leaf ()
  (case (eg-rnd 7)
    (0 (list :reg (nth (eg-rnd 3) '(isa.ppc::ra isa.ppc::rb isa.ppc::rs))))
    (1 (nth (eg-rnd 8) '(0 1 2 7 32 255 -8 1099511627776)))
    (2 'imm)
    (3 ''(:quoted 3))
    (t (list :reg 'isa.ppc::rt))))

(defun eg-random-expr (depth)
  (if (or (= depth 0) (= (eg-rnd 4) 0))
      (eg-random-leaf)
      (let ((a (eg-random-expr (1- depth))) (b (eg-random-expr (1- depth))))
        (case (eg-rnd 13)
          (0 `(+ ,a ,b)) (1 `(- ,a ,b)) (2 `(logand ,a ,b)) (3 `(logior ,a ,b)) (4 `(logxor ,a ,b))
          (5 `(lognot ,a)) (6 `(wrap ,(nth (eg-rnd 3) '(8 32 64)) ,a)) (7 `(ash ,a ,(eg-rnd 4)))
          (8 `(sext ,(nth (eg-rnd 2) '(8 16)) ,a)) (9 `(mem-read 32 ,a)) (10 `(if ,a ,b 0))
          (11 `(ldb (byte 16 0) ,a))
          (t `(+ ,a ,b ,(eg-random-expr 0)))))))

(defparameter *eg-patterns*
  '(((+ a b) (a b)) ((logand (lognot a) b) (a b)) ((wrap w x) (w x)) ((ash x 1) (x)) (7 ()) (:reg ())
    ((wrap 32 (+ a b)) (a b)) (imm ())))

(defun eg-hook (pat term vars b)
  "a unify hook that binds the pattern's first variable not yet bound to the term, for a static class"
  (declare (ignore pat))
  (let ((v (find-if-not (lambda (x) (assoc x b)) vars)))
    (if v (list (cons v term)) :none)))

(defun eg-read (g)
  "all the e-graph answers: its classes, each one's term, constant, width, static, nodes, root, matches"
  (list (eg-stats g) (eg-classes g)
        (mapcar (lambda (c)
                  (list c (eg-term g c) (multiple-value-list (eg-const g c))
                        (multiple-value-list (eg-uwidth g c)) (multiple-value-list (eg-static-p g c))
                        (eg-class-nodes g c) (eg-find g c)
                        (mapcar (lambda (p) (ematch g (first p) c (second p))) *eg-patterns*)
                        (let ((*unify-hook* #'eg-hook))
                          (mapcar (lambda (p) (tmatch g (first p) c (second p))) *eg-patterns*))
                        (eg-op-classes g '+)))
                (eg-classes g))))

(defun eg-workload (n)
  "N random e-graphs saturated and seeded, and all they answer"
  (setq *eg-seed* 4242)
  (loop repeat n
        collect (let* ((*field-widths* '((imm . 16)))
                       (g (eg-new :fields '((imm . 16))))
                       (roots (loop repeat (1+ (eg-rnd 3)) collect (eg-add g (eg-random-expr 3)))))
                  (when (cdr roots) (eg-union g (first roots) (second roots)))
                  (eg-add g '(+ imm (:reg isa.ppc::ra)))
                  (let* ((rounds (eg-saturate g :rounds 3 :limit 400)) (saturated (eg-read g)))
                    (eg-seed g :i64)
                    ;; what the store holds; the operations are egraph.lisp's count, of every e-graph so far
                    (list rounds saturated (eg-read g) (remove '+eg-ops+ (eg-store-use) :key #'first))))))

(let* ((native (progn (%natives t) (eg-workload 40)))
       (lisp (progn (%natives nil) (prog1 (eg-workload 40) (%natives t))))
       (differ (count nil (mapcar #'equal native lisp))))
  (format t "~D e-graphs, ~D classes, ~D matches: ~D differ between ctil's C of the store and its Lisp~%"
          (length native) (reduce #'+ (mapcar (lambda (x) (length (second (third x)))) native))
          (reduce #'+ (mapcar (lambda (x) (reduce #'+ (mapcar (lambda (c) (+ (reduce #'+ (mapcar #'length (eighth c)))
                                                                              (reduce #'+ (mapcar #'length (ninth c)))))
                                                              (third (third x)))))
                              native))
          differ))

;; Repeated operands share nodes but still take one edge per use. Six slots
;; hold three roots and their two variables. The fourth root runs out of
;; edges first. Changing the variable order must change the binding slots.
(defun eg-test-batches ()
  (let* ((tiles (loop for i below 7
                      collect (list :op i :rkind :i64 :body '(+ a b)
                                    :params (if (= i 6) '(b a) '(a b)))))
         (*tile-source* (lambda () tiles))
         (g (eg-new)) (c (eg-add g '(+ (:reg x) (:reg y)))))
    (eg-forget)
    (ematch g '(+ a b) c '(a b)) ; start with an occupied store
    (let ((split (eg-tile-hits g c '+ :i64 6)))
      (unless (and (zerop (egc-patterns)) (zerop (egc-kids)))
        (error "e-graph: a partial group stayed in the store"))
      (let ((whole (eg-tile-hits g c '+ :i64)))
        (unless (and (equal (mapcar #'car split) tiles) (equal split whole)
                     (equal whole (eg-tile-hits g c '+ :i64))
                     (= (egc-patterns) 11) (= (egc-kids) 14)
                     (every (lambda (hit)
                              (let ((b (second hit)))
                                (and (eql (cdr (assoc 'a b)) (eg-add g '(:reg x)))
                                     (eql (cdr (assoc 'b b)) (eg-add g '(:reg y))))))
                            whole))
          (error "e-graph: tile order, sharing or bindings changed across batches"))))))

;; A unify hook's answer is taken again for a binding that agrees on its pattern's variables, and for no other. K is
;; bound two ways before the hook is asked, and it binds I for one of them only; the second part heads no node.
(defun eg-test-answers ()
  (dolist (part '((gee k i) ((gee) k i)))
    (dolist (order '(((:reg x) (:reg y)) ((:reg y) (:reg x))))
      (let* ((g (eg-new)) (a (eg-add g (cons 'logand order))) (b (eg-add g (cons 'logand (reverse order)))))
        (eg-union g a b)
        (eg-rebuild g)
        (let* ((*unify-hook* (lambda (pat term vars b)
                               (declare (ignore vars))
                               (if (and (equal pat part) (equal (cdr (assoc 'k b)) '(:reg y))) (acons 'i term b) :none)))
               (c (eg-add g `(+ (:class ,a) 5)))
               (m (mapcar (lambda (b) (mapcar (lambda (v) (let ((x (cdr (assoc v b)))) (if (integerp x) (eg-term g x) x))) '(k a i)))
                          (tmatch g `(+ (logand k a) ,part) c '(k a i)))))
          (unless (equal m '(((:reg y) (:reg x) (:term 5))))
            (error "e-graph: a hook's answer on ~S was taken for another binding: ~S" part m)))))))

;; A match starts again after each answer. Forty questions take as much of the arena as the last pass alone.
(defun eg-test-arena ()
  (let* ((g (eg-new)) (n 40) (asked 0)
         (cs (loop for i below n collect (eg-add g `(logand (:reg ,i) 7)))))
    (dolist (c (cdr cs)) (eg-union g (first cs) c))
    (eg-rebuild g)
    (let* ((*unify-hook* (lambda (pat term vars b)
                           (declare (ignore vars))
                           (if (equal pat '(gee k i)) (progn (incf asked) (acons 'i term b)) :none)))
           (c (eg-add g `(+ (:class ,(first cs)) 5)))
           (hits (length (tmatch g '(+ (logand k 7) (gee k i)) c '(k i))))
           (used (second (assoc '+eg-arena+ (eg-store-use)))))
      (unless (and (= hits n) (= asked n) (< used (* 8 n)))
        (error "e-graph: ~D matches, ~D questions, ~D of the arena in use" hits asked used)))))

(%natives t)
(eg-test-batches)
(eg-test-answers)
(eg-test-arena)
(%natives nil)
(eg-test-batches)
(eg-test-answers)
(eg-test-arena)
(%natives t)
