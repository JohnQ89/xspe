;;;; bodies.lisp - every GCN ALU opcode's lane semantics against vectors.lisp, a second reading of the guides (gcn_bodies).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; vectors.lisp is what ref.py prints: Python that shares no code with the kit, but the same author's reading
;;;; of the same guides, so a misreading could be in both. The guide's worked examples (examples.lisp) are not his.
;;;; Each output is compared, and one the opcode does not write must stay unwritten.

(in-package :isa.gcn)

(defun gb-fn (sem)
  "the lane body of SEM as a function (s0 s1 s2 d scc vcc exec k lane) -> (d scc vcc exec), nil for what it does not write"
  (let* ((fmt (if (= (gcns-width sem) 64) :f64 :f32)) (one (ecase fmt (:f32 #x3F800000) (:f64 #x3FF0000000000000))))
    (eval `(lambda (s0 s1 s2 d scc vcc exec k lane)
             (declare (ignorable s0 s1 s2 d scc vcc exec k lane))
             (let ((nd nil) (nscc nil) (nvcc nil) (nexec nil))
               (macrolet ((gcn-s (i) (ecase i (0 's0) (1 's1) (2 's2)))
                          (gcn-d (&optional (v nil vp)) (if vp `(setq nd ,v) 'd))
                          (gcn-scc () 'scc) (gcn-vcc () 'vcc) (gcn-exec () 'exec) (gcn-simm16 () 's1) (gcn-k () 'k)
                          (gcn-lane-id () 'lane)
                          (gcn-log2 (x) x)      ; no exact result: only what a body does to it is tested
                          (gcn-set-scc (v) `(setq nscc ,v)) (gcn-set-vcc (v) `(setq nvcc ,v))
                          (gcn-set-exec (v) `(setq nexec ,v))
                          ;; x * 2^e, one rounding; a zero keeps its sign
                          (gcn-ldexp (x e)
                            (list 'gb-ldexp ,fmt ,one x e)))
                 ,@(gcns-body sem))
               (list nd nscc nvcc nexec))))))
(defmacro gb-ldexp (fmt one x e)
  `(let ((x ,x)) (if (fzero-p ,fmt x) x (ffma-scale ,fmt :rne x ,one 0 (sext 32 (wrap 32 ,e))))))

;; V_LOG_CLAMP_F32 ([AMDCI] 12.8, "clamp -infinity to -max_float"), S0 standing for its own logarithm
(dolist (c '((#xFF800000 #xFF7FFFFF) (#x7F800000 #x7F800000) (#xC0000000 #xC0000000)))
  (let ((got (first (funcall (gb-fn (find-gcn-sem 'v_log_clamp_f32)) (first c) 0 0 0 0 0 0 0 0))))
    (unless (= got (second c)) (error "v_log_clamp_f32 of a logarithm ~X gives ~X, not ~X" (first c) got (second c)))))

;; not here, for the guides give it by a table of 2/pi and no body computes it yet
(defparameter *gb-later* '(v_trig_preop_f64))

(let ((n 0) (bad 0))
  (dolist (e *gcn-examples*)
    (let ((fn (gb-fn (find-gcn-sem (first e)))))
      (dolist (row (cddr e))
        (let* ((want (first (last row))) (in (butlast row))
               (got (first (funcall fn (first in) (or (second in) 0) 0 0 0 0 0 0 0))))
          (incf n)
          (unless (if (= want #xFFC00000) (fnan-p :f32 got) (= got want))
            (incf bad)
            (format t "~(~A~) [RDNA1ISA] ~A: (~{~X~^ ~}) should give ~X and gives ~X~%" (first e) (second e) in want got))))))
  (format t "~D of the guide's worked examples: ~D differ~%" n bad))

(let ((bad 0) (rows 0) (ops 0))
  (dolist (want *gcn-wants*)
    (destructuring-bind (name sig &key d scc vcc exec) want
      (unless (member name *gb-later*)
        (let ((fn (gb-fn (or (find-gcn-sem name) (error "~A has no semantics" name)))) (wrong 0) (first nil) (n 0))
          (flet ((at (w i) (cond ((null w) nil) ((listp w) (nth i w)) ((logbitp i w) 1) (t 0))))
            (dolist (row (rest (assoc sig *gcn-rows*)))
              (let* ((in (loop for i below 9 collect (or (nth i row) 0))) (got (apply fn in))
                     (exp (list (at d n) (at scc n) (at vcc n) (at exec n))))
                (unless (equal got exp)
                  (when (= wrong 0) (setq first (list in exp got)))
                  (incf wrong))
                (incf n))))
          (incf rows n) (incf ops)
          (when (> wrong 0)
            (incf bad)
            (format t "~(~A~): ~D of ~D rows, first (~{~X~^ ~}) should give (~{~X~^ ~}) and gives (~{~X~^ ~})~%"
                    name wrong n (first first) (second first) (third first)))))))
  (format t "~D opcodes, ~D rows: ~D opcodes differ; later: ~(~{~A~^ ~}~)~%" ops rows bad *gb-later*))
