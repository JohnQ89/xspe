;;;; flagx86.lisp - x86-64 guest steps for flagfuse.lisp, from DEFX86.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isel)

(eval-when (:compile-toplevel :load-toplevel :execute)

  (defun extract-x86-step-semantics (form &key regs same-reg imm-val op-label)
    "Extract uniform semantic descriptor from a DEFX86 FORM via SYMEXEC.
     REGS: optional alist mapping operand symbol-name (e.g. \"DEST\" \"SRC\") to
     guest register index (0..15). SAME-REG: if true, binds both operands to the
     same register leaf (e.g. TEST rax, rax)."
    (let* ((mode (isa.x86::x86-mode :x86))
           (isa (isa.x86::x86-mode-state mode))
           (fname (isa.x86:x86f-name form))
           (ops (isa.x86:x86f-operands form))
           (body (isa.x86:x86f-body form))
           (opsize (isa.x86::x86f-opsize form))
           (gpr-w (host-gpr-width isa))
           (flag-syms (core::rf-codes (find :flags (core::find-regs isa) :key #'core::rf-role)))
           (flag-names (mapcar #'symbol-name flag-syms))
           (pc (isa.x86::x86-mode-pc mode))
           (env nil)
           (fields nil)
           (op-leaves nil)
           (width (or (and ops (> (fourth (first ops)) 0) (fourth (first ops)))
                      (and (> opsize 0) opsize)
                      gpr-w))
           (first-reg-leaf nil))
      ;; Bind instruction operands in SYMEXEC env
      (loop for o in ops
            for idx from 0
            do (let* ((osym (first o))
                      (oclass (third o))
                      (ow (fourth o))
                      (reg-hit (cdr (assoc (symbol-name osym) regs :test #'string=))))
                 (cond
                   ((member oclass '(isa.x86::imm isa.x86::rel))
                    (if (and imm-val (= idx (1- (length ops))))
                        (progn
                          (push (cons osym imm-val) env)
                          (push (cons osym imm-val) op-leaves))
                        (progn
                          (push (cons osym osym) env)
                          (push (cons osym ow) fields)
                          (push (cons osym osym) op-leaves))))
                   (t
                    (let* ((rleaf (cond (reg-hit (list :reg reg-hit))
                                        ((and same-reg first-reg-leaf) first-reg-leaf)
                                        (t (list :reg idx))))
                           (val (if (< ow 64) `(wrap ,ow ,rleaf) rleaf)))
                      (unless first-reg-leaf (setq first-reg-leaf rleaf))
                      (push (cons osym val) env)
                      (push (cons osym rleaf) op-leaves))))))
      ;; Bind architectural RFLAGS bits and RIP
      (dolist (fsym flag-syms)
        (push (cons fsym (list :flag 'rflags (liveness-sym fsym))) env))
      (push (cons pc '(:slot rip)) env)
      (let* ((env (nreverse env))
             (fields (nreverse fields))
             (op-leaves (nreverse op-leaves))
             (reads nil) (writes nil) (clobbers nil)
             (flag-writes nil) (reg-writes nil)
             (consumer-kind nil) (cond-expr nil)
             (select-true nil) (select-false nil))
        (multiple-value-bind (ws final-env) (symexec body env)
          (let ((all-pairs nil)
                (seen-k nil))
            (dolist (e final-env)
              (push (cons (first e) (second e)) all-pairs)
              (push (first e) seen-k))
            (dolist (p ws)
              (unless (member (car p) seen-k :test #'equal)
                (push p all-pairs)
                (push (car p) seen-k)))
            (setq all-pairs (nreverse all-pairs))
            (flet ((add-r (a) (pushnew a reads :test #'equal))
                   (add-w (a) (pushnew a writes :test #'equal))
                   (add-c (a) (pushnew a clobbers :test #'equal)))
              ;; Extract writes & reads from SYMEXEC final-env + writes
              (dolist (pair all-pairs)
                (let* ((k (car pair))
                       (raw-v (cdr pair))
                       (v (simp raw-v))
                       (kname (and (symbolp k) (symbol-name k)))
                       (init-v (cdr (assoc k env))))
                  (cond
                    ;; Flag write
                    ((and kname (member kname flag-names :test #'string=))
                     (let ((fatom (list :flag 'rflags (liveness-sym k))))
                       (unless (equal v fatom)
                         (push (cons fatom v) flag-writes)
                         (add-w fatom)
                         (add-c fatom)
                         (dolist (fa (expr-flag-atoms v)) (add-r fa))
                         (dolist (ra (expr-reg-leaves v)) (add-r ra)))))
                    ;; Control write (RIP -> conditional branch!)
                    ((eq k pc)
                     (unless (equal v init-v)
                       (dolist (fa (expr-flag-atoms v)) (add-r fa))
                       (dolist (ra (expr-reg-leaves v)) (add-r ra))
                       (multiple-value-bind (c th el) (extract-if-cond v)
                         (declare (ignore th el))
                         (when (and c (expr-contains-flag-p c))
                           (setq consumer-kind :branch cond-expr c)))))
                    ;; Operand register write
                    ((and kname (assoc k op-leaves))
                     (let ((rleaf (cdr (assoc k op-leaves))))
                       (unless (equal v init-v)
                         (push (cons rleaf v) reg-writes)
                         (add-w rleaf)
                         (dolist (fa (expr-flag-atoms v)) (add-r fa))
                         (dolist (ra (expr-reg-leaves v)) (add-r ra))
                         ;; Check if SETcc / CMOVcc / carry-in op
                         (multiple-value-bind (c th el) (extract-if-cond v)
                           (cond
                             ((and c (expr-contains-flag-p c)
                                   (eql th 1) (eql el 0))
                              (setq consumer-kind :setcc cond-expr c)
                              (add-c rleaf))
                             ((and c (expr-contains-flag-p c))
                              (setq consumer-kind :cmov cond-expr c
                                    select-true th select-false el))
                             (t (add-c rleaf))))))))))
              ;; Also ensure read-only register operands (e.g. CMP, TEST) are in READS
              (dolist (ol op-leaves)
                (when (and (consp (cdr ol)) (eq (car (cdr ol)) :reg))
                  (add-r (cdr ol))))
              ;; Extract lhs / rhs expressions for binary ops
              (let* ((lhs-expr (and (>= (length op-leaves) 1) (cdr (assoc (car (first op-leaves)) env))))
                     (rhs-expr (and (>= (length op-leaves) 2) (cdr (assoc (car (second op-leaves)) env))))
                     (primary-res (and reg-writes (cdr (first reg-writes)))))
                (step-descriptor :op (or op-label fname)
                                 :isa isa
                                 :width width
                                 :reg-width gpr-w
                                 :reads (nreverse reads)
                                 :writes (nreverse writes)
                                 :clobbers (nreverse clobbers)
                                 :flag-writes (nreverse flag-writes)
                                 :reg-writes (nreverse reg-writes)
                                 :lhs lhs-expr
                                 :rhs rhs-expr
                                 :result primary-res
                                 :operands op-leaves
                                 :fields fields
                                 :consumer-kind consumer-kind
                                 :cond-expr cond-expr
                                 :select-true select-true
                                 :select-false select-false))))))))

  (defun x86-form-semantics (step)
    "the descriptor of the x86-64 form of STEP (:FORM name ...), nil when there is none"
    (let ((form (isa.x86::x86-form-named (getf step :form))))
      (and form
           (extract-x86-step-semantics form :regs (getf step :regs) :same-reg (getf step :same-reg)
                                            :imm-val (getf step :imm) :op-label (getf step :op)))))

  (setq *form-semantics* 'x86-form-semantics))
