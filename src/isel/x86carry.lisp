;;;; x86carry.lisp - the carry-chain and double-shift tiles of the x86 family, derived from DEFX86, SAT-proved.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#3427): x86's carries. Wanted: carrysh.lisp.
;;;; What carrysh.lisp derives from a DEFINSN host's semantics, from the two modes of DEFX86 (IA-32 and x86-64): ADC and
;;;; SBB behind what sets their carry, SHLD and SHRD. files.cmake loads it after host-x86.lisp, so a kit for another host
;;;; has none of it; carrysh.lisp finds it in the hosts' tables (:CARRY-CHAINS, :CARRY-TILES, :DSHIFT-TILES, :DSHIFT-PROOF).

(in-package :isel)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(unroll-bit-loops x86-dshift-tiles x86-mode-carry-tiles x86-mode-carry-chains)))

(eval-when (:compile-toplevel :load-toplevel :execute)

  (defun csh-sym (pkg name)
    "look up symbol NAME in package PKG if loaded, else nil (zero read-time ISA dependencies)"
    (let ((p (find-package pkg)))
      (and p (find-symbol name p))))

  (defun csh-call (pkg name &rest args)
    (let ((s (csh-sym pkg name)))
      (when (and s (fboundp s))
        (apply s args))))

  ;; ---- bit-loop symbolic unroller for SHLD / SHRD forms --
  ;; Intel SDM describes SHLD and SHRD with bit-by-bit (loop for i from A to/downto B do
  ;; (setq tempdest (dpb ...))) over COUNT = (wrap cw src2). For any concrete shift count k
  ;; in 0 .. W-1, UNROLL-BIT-LOOPS resolves COUNT = k, unfolds the constant-bound bit loops
  ;; into straight-line DPBs, and passes the result to SYMEXEC so PROVE-SAME can verify the
  ;; closed-form double-shift body bit-for-bit against the DEFX86 specification.

  (defun fold-const-int (x env)
    "evaluate integer arithmetic/comparison expression X under scalar constant alist ENV,
     or return (values nil nil) if X is not statically determined"
    (cond
      ((integerp x) (values x t))
      ((member x '(t nil)) (values x t))
      ((symbolp x)
       (let ((hit (assoc x env)))
         (if hit (values (cdr hit) t) (values nil nil))))
      ((and (consp x) (member (car x) '(+ - * wrap logand logior logxor ash = /= < <= > >=)))
       (let ((vals nil) (ok t))
         (dolist (a (cdr x))
           (multiple-value-bind (v k) (fold-const-int a env)
             (if k (push v vals) (setq ok nil))))
         (if ok
             (values (apply (case (car x)
                              (wrap (lambda (w v) (ldb (byte w 0) v)))
                              (t (car x)))
                            (nreverse vals))
                     t)
             (values nil nil))))
      (t (values nil nil))))

  (defun subst-sym-val (x sym val)
    "substitute integer VAL for symbol SYM inside expression X (respecting quote)"
    (cond ((eq x sym) val)
          ((atom x) x)
          ((eq (car x) 'quote) x)
          (t (cons (subst-sym-val (car x) sym val) (subst-sym-val (cdr x) sym val)))))

  (defun unroll-bit-loops (forms const-env)
    "unroll constant-bound (loop for VAR from A to/downto B do BODY...) forms and fold
     constant IF/WHEN/UNLESS guards in FORMS under initial scalar constant alist CONST-ENV"
    (let ((env (mapcar (lambda (p) (cons (car p) (cdr p))) const-env)))
      (labels ((walk (x)
                 (cond
                   ((atom x) x)
                   ((eq (car x) 'quote) x)
                   ((eq (car x) 'progn)
                    (cons 'progn (mapcar #'walk (cdr x))))
                   ((and (eq (car x) 'let) (listp (second x)))
                    (let ((saved (mapcar (lambda (p) (cons (car p) (cdr p))) env)))
                      (dolist (b (second x))
                        (when (and (consp b) (= (length b) 2))
                          (multiple-value-bind (v ok) (fold-const-int (second b) env)
                            (when ok (push (cons (first b) v) env)))))
                      (let ((res (list* 'let (second x) (mapcar #'walk (cddr x)))))
                        (setq env saved)
                        res)))
                   ((and (eq (car x) 'setq) (= (length x) 3) (symbolp (second x)))
                    (multiple-value-bind (v ok) (fold-const-int (third x) env)
                      (if ok
                          (progn
                            (let ((hit (assoc (second x) env)))
                              (if hit (setf (cdr hit) v) (push (cons (second x) v) env)))
                            (list 'setq (second x) v))
                          (progn
                            (setq env (remove (second x) env :key #'car))
                            (list 'setq (second x) (walk (third x)))))))
                   ((and (eq (car x) 'if) (>= (length x) 3))
                    (multiple-value-bind (c ok) (fold-const-int (second x) env)
                      (if ok
                          (if c (walk (third x)) (walk (fourth x)))
                          (cons 'if (mapcar #'walk (cdr x))))))
                   ((and (eq (car x) 'when) (>= (length x) 2))
                    (multiple-value-bind (c ok) (fold-const-int (second x) env)
                      (if ok
                          (if c (cons 'progn (mapcar #'walk (cddr x))) nil)
                          (cons 'when (mapcar #'walk (cdr x))))))
                   ((and (eq (car x) 'unless) (>= (length x) 2))
                    (multiple-value-bind (c ok) (fold-const-int (second x) env)
                      (if ok
                          (if c nil (cons 'progn (mapcar #'walk (cddr x))))
                          (cons 'unless (mapcar #'walk (cdr x))))))
                   ((and (eq (car x) 'loop) (>= (length x) 8)
                         (symbolp (second x)) (string= (symbol-name (second x)) "FOR")
                         (symbolp (third x))
                         (symbolp (fourth x)) (string= (symbol-name (fourth x)) "FROM")
                         (symbolp (sixth x))
                         (member (symbol-name (sixth x)) '("TO" "DOWNTO") :test #'string=)
                         (symbolp (eighth x)) (string= (symbol-name (eighth x)) "DO"))
                    (let ((var (third x))
                          (dir (symbol-name (sixth x)))
                          (body (nthcdr 8 x)))
                      (multiple-value-bind (a oka) (fold-const-int (fifth x) env)
                        (multiple-value-bind (b okb) (fold-const-int (seventh x) env)
                          (if (and oka okb (integerp a) (integerp b) (<= (abs (- a b)) 128))
                              (let ((steps nil))
                                (if (string= dir "TO")
                                    (loop for k from a to b do
                                      (dolist (bf body)
                                        (push (walk (subst-sym-val bf var k)) steps)))
                                    (loop for k from a downto b do
                                      (dolist (bf body)
                                        (push (walk (subst-sym-val bf var k)) steps))))
                                (if steps (cons 'progn (nreverse steps)) nil))
                              x)))))
                   (t (cons (car x) (mapcar #'walk (cdr x)))))))
        (mapcar #'walk forms))))

  (defun x86-bit-loop-form-p (f)
    "does DEFX86 form F have 3 scalar operands (dest, src1, count) and a bit-loop body?"
    (let ((ops (csh-call "ISA.X86" "X86F-OPERANDS" f))
          (body (csh-call "ISA.X86" "X86F-BODY" f))
          (gpr (csh-sym "ISA.X86" "GPR"))
          (imm (csh-sym "ISA.X86" "IMM")))
      (and (null (csh-call "ISA.X86" "X86F-UNREAD" f))
           (not (csh-call "ISA.X86" "X86F-FLOAT" f))
           body
           (= (length ops) 3)
           (eq (third (first ops)) gpr)
           (member (fourth (first ops)) '(32 64))
           (eq (third (second ops)) gpr)
           (eql (fourth (second ops)) (fourth (first ops)))
           (or (eq (third (third ops)) imm)
               (and (eq (third (third ops)) gpr) (eq (second (third ops)) :fixed)))
           (tree-has 'loop body)
           (tree-has 'dpb body))))

  (defun x86-eval-dshift-at-count (f k)
    "symbolically evaluate bit-loop DEFX86 form F at concrete shift count K (0 <= K < W)
     by unrolling its constant-bound loops and tracking bit slots in O(W) nodes (avoiding
     exponential DAG unfolding on chained 1-bit DPBs), returning the exact W-bit destination
     expression over (dest src1), or nil"
    (let* ((ops (csh-call "ISA.X86" "X86F-OPERANDS" f))
           (dest (first (first ops)))
           (src1 (first (second ops)))
           (src2 (first (third ops)))
           (w (fourth (first ops)))
           (unrolled (unroll-bit-loops (csh-call "ISA.X86" "X86F-BODY" f) (list (cons src2 k))))
           (bit-vecs (make-hash-table :test 'eq))
           (scalars (list (cons src2 k)))
           (ok t))
      (flet ((init-bits (sym)
               (let ((v (make-array w)))
                 (dotimes (i w v)
                   (setf (aref v i) `(bit-at (wrap ,w ,sym) ,i))))))
        (setf (gethash dest bit-vecs) (init-bits dest)
              (gethash src1 bit-vecs) (init-bits src1))
        (labels ((eval-bit (e)
                   (cond
                     ((and (consp e) (eq (car e) 'bit-at) (= (length e) 3) (symbolp (second e)))
                      (multiple-value-bind (pos pok) (fold-const-int (third e) scalars)
                        (let ((bv (gethash (second e) bit-vecs)))
                          (if (and pok bv (integerp pos) (>= pos 0) (< pos w))
                              (aref bv pos)
                              (progn (setq ok nil) nil)))))
                     (t (progn (setq ok nil) nil))))
                 (exec (form)
                   (cond
                     ((null form) nil)
                     ((atom form) nil)
                     ((eq (car form) 'progn) (dolist (s (cdr form)) (exec s)))
                     ((and (eq (car form) 'let) (listp (second form)))
                      (dolist (b (second form))
                        (when (and (consp b) (= (length b) 2) (integerp (second b)))
                          (push (cons (first b) (second b)) scalars)))
                      (dolist (s (cddr form)) (exec s)))
                     ((and (eq (car form) 'setq) (= (length form) 3) (symbolp (second form)))
                      (let ((lhs (second form)) (rhs (third form)))
                        (cond
                          ;; Skip flag / undefined writes; track dest and temporaries holding bit vectors
                          ((member (symbol-name lhs) '("CF" "OF" "PF" "AF" "ZF" "SF") :test #'string=)
                           nil)
                          ((integerp rhs)
                           (push (cons lhs rhs) scalars))
                          ((and (symbolp rhs) (gethash rhs bit-vecs))
                           (let ((src (gethash rhs bit-vecs))
                                 (dst (make-array w)))
                             (dotimes (i w) (setf (aref dst i) (aref src i)))
                             (setf (gethash lhs bit-vecs) dst)))
                          ((and (consp rhs) (eq (car rhs) 'dpb) (= (length rhs) 4)
                                (consp (third rhs)) (eq (car (third rhs)) 'byte)
                                (eql (second (third rhs)) 1)
                                (symbolp (fourth rhs)) (gethash (fourth rhs) bit-vecs))
                           (multiple-value-bind (pos pok) (fold-const-int (third (third rhs)) scalars)
                             (let ((bval (eval-bit (second rhs)))
                                   (bv (gethash (fourth rhs) bit-vecs)))
                               (if (and pok (integerp pos) (>= pos 0) (< pos w) bval)
                                   (progn
                                     (unless (eq lhs (fourth rhs))
                                       (let ((cp (make-array w)))
                                         (dotimes (i w) (setf (aref cp i) (aref bv i)))
                                         (setf (gethash lhs bit-vecs) cp)
                                         (setq bv cp)))
                                     (setf (aref bv pos) bval))
                                   (setq ok nil)))))
                          (t (setq ok nil)))))
                     ((member (car form) '(if when unless))
                      ;; Any remaining non-folded branch on flags (e.g. unless (= count 0) flag updates)
                      nil)
                     (t nil))))
          (dolist (s unrolled) (exec s))
          (let ((out-bv (and ok (gethash dest bit-vecs))))
            (when out-bv
              `(wrap ,w (logior ,@(loop for i below w
                                        collect (if (= i 0)
                                                    (aref out-bv 0)
                                                    `(ash ,(aref out-bv i) ,i)))))))))))

  (defun x86-dshift-verify-counts (f dir w counts)
    "SAT-prove DEFX86 bit-loop form F equals DSHIFT-CLOSED-BODY(DIR, W) for every count k in COUNTS.
     Returns (values proved-count total-count)."
    (let* ((ops (csh-call "ISA.X86" "X86F-OPERANDS" f))
           (dest (first (first ops)))
           (src1 (first (second ops)))
           (proved 0)
           (total (length counts)))
      (dolist (k counts (values proved total))
        (let* ((raw (x86-eval-dshift-at-count f k))
               (closed (simp (dshift-closed-body dir w dest src1 k)))
               (res (and raw
                         (prove-same raw closed
                                     :fields (list (cons dest w) (cons src1 w))
                                     :reg-width w))))
          (when (and res (eq (car res) :proved))
            (incf proved))))))

  (defun x86-mode-form-helpers (mode)
    "-> (values form-list usable-fn op-kind-fn gpr-width) for x86 MODE (:i386 or :x86), or nil if unloaded"
    (let ((gpr (csh-sym "ISA.X86" "GPR"))
          (imm (csh-sym "ISA.X86" "IMM")))
      (when (and gpr imm)
        (ecase mode
          (:i386
           (when (csh-sym "ISA.I386" "I386-FORM-LIST")
             (values (csh-call "ISA.I386" "I386-FORM-LIST")
                     (lambda (f) (and (csh-call "ISA.I386" "I386-FORM-IN-MODEL-P" f)
                                      (csh-call "ISA.I386" "I386-FORM-CLASS" f) t))
                     (lambda (o)
                       (destructuring-bind (name role class width access &rest opts) o
                         (declare (ignore name access))
                         (cond ((and (eq class gpr) (member width '(8 16 32))
                                     (member role '(:reg :rm :opreg :fixed))) :i64)
                               ((and (eq class imm) (<= width 32))
                                (list :imm width (if (member :sext opts) :sext :zext)))
                               (t nil))))
                     32)))
          (:x86
           (when (csh-sym "ISA.X86" "X86-FORM-LIST")
             (let* ((fl (csh-call "ISA.X86" "X86-FORM-LIST"))
                    (fl (or fl (let ((v (csh-sym "ISA.X86" "*X86-FORM-LIST*")))
                                 (and v (boundp v) (reverse (symbol-value v)))))))
               (values fl
                     (lambda (f)
                       (let ((cm (and (boundp '*cost-cpu*) (find-cost-model *cost-cpu*))))
                         (and (or (not (csh-sym "ISA.X86" "X86-FORM-HOST-P"))
                                  (csh-call "ISA.X86" "X86-FORM-HOST-P" f))
                              (or (null cm) (not (eq (costm-isa cm) :x86))
                                  (csh-call "ISA.X86" "X86-FORM-COST-UNITS"
                                            (csh-call "ISA.X86" "X86F-NAME" f)))
                              t)))
                     (lambda (o)
                       (destructuring-bind (name role class width access &rest opts) o
                         (declare (ignore name access))
                         (cond ((and (eq class gpr) (member width '(8 16 32 64))
                                     (member role '(:reg :rm :vvvv :opreg :fixed))) :i64)
                               ((and (eq class imm) (<= width 32))
                                (list :imm width (if (member :sext opts) :sext :zext)))
                               (t nil))))
                     64))))))))

  (defvar *x86-dshift-cache* (make-hash-table :test 'equal)
    "cache of (mode . form-list-head) -> derived double-width shift tiles")

  (defun x86-dshift-tiles (mode &key (prove-counts nil))
    "derive SAT-proved double-width shift tiles (SHLD / SHRD, both imm8 and CL) for x86 MODE
     (:i386 or :x86) directly from the mode's DEFX86 bit-loop descriptions"
    (multiple-value-bind (forms usable-fn okind-fn gpr-w) (x86-mode-form-helpers mode)
      (declare (ignore gpr-w))
      (when forms
        (let* ((cache-key (list mode (length forms) (csh-call "ISA.X86" "X86F-NAME" (first forms))))
               (hit (and (null prove-counts) (gethash cache-key *x86-dshift-cache*))))
          (if hit
              hit
              (let ((out nil))
                (dolist (f forms)
                  (when (and (x86-bit-loop-form-p f) (funcall usable-fn f))
                    (let* ((ops (csh-call "ISA.X86" "X86F-OPERANDS" f))
                           (dest (first (first ops)))
                           (src1 (first (second ops)))
                           (src2 (first (third ops)))
                           (w (fourth (first ops)))
                           (cw (if (= w 64) 6 5))
                           (okinds (mapcar okind-fn ops)))
                      (when (every #'identity okinds)
                        ;; Probe direction (:left vs :right) by SAT at count = 1, then prove
                        ;; edge counts (0, 1, 7, W/2, W-1) directly against the DEFX86 bit loops
                        (let ((dir (dolist (d '(:left :right) nil)
                                     (multiple-value-bind (p tot) (x86-dshift-verify-counts f d w '(1))
                                       (when (= p tot) (return d))))))
                          (when dir
                            (let ((check-ks (or prove-counts
                                                (if (= w 64) '(0 1 7 31 32 63) '(0 1 7 15 16 31)))))
                              (multiple-value-bind (p tot) (x86-dshift-verify-counts f dir w check-ks)
                                (when (= p tot)
                                  (let* ((cnt `(wrap ,cw ,src2))
                                         (body (dshift-closed-body dir w dest src1 cnt))
                                         (fixed (loop for o in ops
                                                      when (eq (second o) :fixed)
                                                        collect (cons (first o) (getf (nthcdr 5 o) :fixed)))))
                                    (push (list :op (csh-call "ISA.X86" "X86F-NAME" f)
                                                :rkind :i64
                                                :dshift dir
                                                :dshift-width w
                                                :cover-only t
                                                :search-only t
                                                :params (list dest src1 src2)
                                                :okinds okinds
                                                :fixed fixed
                                                :body body
                                                :proved-counts check-ks)
                                          out)))))))))))
                (let ((res (nreverse out)))
                  (unless prove-counts
                    (setf (gethash cache-key *x86-dshift-cache*) res))
                  res)))))))

  ;; ---- universal carry-in / carry-out tile & chain derivation (DEFX86) -----------------
  ;; Generalises x86.lisp's (:cf producer consumer) / (:cfout ...) / (:ofout ...) /
  ;; (:cfout1 ...) / (:ofout1 ...) derivation to any DEFX86 mode (both IA-32 and x86-64)
  ;; AND derives SAT-proved multi-limb arithmetic carry chains (ADD+ADC, SUB+SBB, ADC+ADC,
  ;; SBB+SBB) directly from the DEFX86 bodies.

  (defun x86-mode-cf-sym-p (x) (and (symbolp x) (string= (symbol-name x) "CF")))

  (defun x86-mode-of-sym-p (x) (and (symbolp x) (string= (symbol-name x) "OF")))

  (defun x86-mode-implicit-gpr-p (mode x)
    (and (symbolp x)
         (member (symbol-name x)
                 (if (eq mode :i386)
                     '("EAX" "ECX" "EDX" "EBX" "ESP" "EBP" "ESI" "EDI")
                     '("RAX" "RCX" "RDX" "RBX" "RSI" "RDI"))
                 :test #'string=)))

  (defun x86-mode-mentions-name-p (x name)
    (cond ((symbolp x) (string= (symbol-name x) name))
          ((consp x) (and (not (eq (car x) 'quote))
                          (some (lambda (y) (x86-mode-mentions-name-p y name)) x)))
          (t nil)))

  (defun x86-mode-shape (x)
    "normalise nested sums ((+ (+ a b) c) -> (+ a b c)) and strip redundant w-bit sexts
     on the direct operands of carry-out/borrow-out/add-overflow/sub-overflow (keeping
     wrap views intact for narrow/modular host-operand matching and CMP vs SUB distinction)"
    (cond ((atom x) x)
          ((eq (car x) 'quote) x)
          (t (let ((x (cons (car x) (mapcar #'x86-mode-shape (cdr x)))))
               (cond
                 ((eq (car x) '+)
                  (cons '+ (flatten-args '+ (cdr x))))
                 ((and (member (car x) '(carry-out borrow-out add-overflow sub-overflow))
                       (>= (length x) 4) (integerp (second x)))
                  (let ((w (second x)))
                    (list* (car x) w
                           (mapcar (lambda (a)
                                     (if (and (consp a) (eq (car a) 'sext)
                                              (= (length a) 3) (eql (second a) w))
                                         (third a)
                                         a))
                                   (cddr x)))))
                 (t x))))))

  (defun x86-mode-results (f mode gpr-w &optional (dw gpr-w))
    "-> ((name expr width) ...) of scalar register DEFX86 form F in MODE at width GPR-W"
    (let ((ops (csh-call "ISA.X86" "X86F-OPERANDS" f))
          (gpr (csh-sym "ISA.X86" "GPR")))
      (multiple-value-bind (w env)
          (symexec (csh-call "ISA.X86" "X86F-BODY" f) (mapcar (lambda (o) (cons (first o) (first o))) ops))
        (unless (some (lambda (p) (or (eq (car p) :unsupported)
                                      (and (consp (car p)) (eq (car (car p)) :effect))))
                      w)
          (let ((narrow (loop for o in ops
                              when (and (eq (third o) gpr) (< (fourth o) gpr-w)
                                        (not (member (fifth o) '(:w :rw))))
                                collect (cons (first o) `(wrap ,(fourth o) ,(first o)))))
                (*uwidth-leaf* (lambda (x)
                                 (and (symbolp x)
                                      (or (find x ops :key #'first) (x86-mode-implicit-gpr-p mode x))
                                      gpr-w)))
                (out nil))
            (flet ((tidy (e width)
                     (simp (x86-mode-shape
                            (strip-operand-wraps (simp (if (= width 1) e `(wrap ,gpr-w ,e)))
                                                 (mapcar #'first ops)))))
                   (usable (e) (and e (not (eq e :unknown)) (not (mentions-p e '(:unknown)))
                                    (not (x86-mode-mentions-name-p e "UNDEFINED")))))
              (dolist (o ops)
                (when (and (member (fifth o) '(:w :rw)) (eq (third o) gpr)
                           (or (eql (fourth o) dw) (and (= dw 64) (eql (fourth o) 32))))
                  (let ((e (second (assoc (first o) env))))
                    (when (and (usable e) (not (eq e (first o))))
                      (let ((e (sublis narrow e)))
                        (when (< (fourth o) gpr-w)
                          (setq e `(wrap ,(fourth o) ,(sublis (list (cons (first o) `(wrap ,(fourth o) ,(first o)))) e))))
                        (push (list (first o) (tidy e gpr-w) gpr-w) out))))))
              (loop for (k . v) in w
                    do (cond ((and (x86-mode-implicit-gpr-p mode k) (usable v))
                              (push (list k (tidy (sublis narrow v) gpr-w) gpr-w) out))
                             ((and (or (x86-mode-cf-sym-p k) (x86-mode-of-sym-p k)) (usable v))
                              (push (list k (tidy (sublis narrow v) 1) 1) out))))
              (nreverse out)))))))

  (defun x86-mode-reg-form-p (f usable-fn okind-fn)
    (let ((ops (csh-call "ISA.X86" "X86F-OPERANDS" f))
          (mem (csh-sym "ISA.X86" "MEM")))
      (and (null (csh-call "ISA.X86" "X86F-UNREAD" f)) (not (csh-call "ISA.X86" "X86F-FLOAT" f))
           (csh-call "ISA.X86" "X86F-BODY" f)
           (not (and (fboundp 'x86-weakly-ordered-p) (x86-weakly-ordered-p f)))
           (every (lambda (o) (and (funcall okind-fn o) (not (eq (second o) :fixed)))) ops)
           (notany (lambda (o) (eq (third o) mem)) ops)
           (funcall usable-fn f))))

  (defun x86-mode-only-flags-p (f usable-fn okind-fn)
    (let ((ops (csh-call "ISA.X86" "X86F-OPERANDS" f)))
      (and (x86-mode-reg-form-p f usable-fn okind-fn)
           (notany (lambda (o) (member (fifth o) '(:w :rw))) ops)
           (= (length ops) 2))))

  (defun x86-mode-carry-tiles (mode &key (search-only t))
    "derive (:cf prod cons), (:cfout prod cons), (:ofout prod cons), (:cfout1 form), and
     (:ofout1 form) tiles generically for any DEFX86 MODE (:i386 or :x86)"
    (multiple-value-bind (forms usable-fn okind-fn gpr-w) (x86-mode-form-helpers mode)
      (when forms
        (let ((producers nil) (consumers nil) (out nil)
              (extra (when search-only '(:search-only t))))
          (dolist (p forms)
            (when (x86-mode-only-flags-p p usable-fn okind-fn)
              (let ((cf (cdr (find-if #'x86-mode-cf-sym-p (x86-flag-values p) :key #'car))))
                (when (and cf (not (x86-mode-mentions-name-p cf "UNDEFINED")) (not (free-flags-p cf)))
                  (push (cons p cf) producers)))))
          (dolist (c forms)
            (when (x86-mode-reg-form-p c usable-fn okind-fn)
              (let* ((rs (x86-mode-results c mode gpr-w))
                     (v (find-if (lambda (r) (and (eql (third r) gpr-w)
                                                  (not (x86-mode-implicit-gpr-p mode (first r)))))
                                 rs))
                     (cfo (find-if #'x86-mode-cf-sym-p rs :key #'first))
                     (ofo (find-if #'x86-mode-of-sym-p rs :key #'first))
                     (ops (csh-call "ISA.X86" "X86F-OPERANDS" c)))
                ;; Single-form carry/overflow out tiles (:cfout1 / :ofout1)
                (when (<= (length ops) 2)
                  (dolist (pair (list (cons :cfout1 cfo) (cons :ofout1 ofo)))
                    (let* ((kind (car pair)) (r (cdr pair)) (e (and r (second r))))
                      (when (and e (not (free-flags-p e))
                                 (notany (lambda (sym) (x86-mode-implicit-gpr-p mode sym)) (flatten-symbols e))
                                 (consp e) (member (car e) '(carry-out borrow-out add-overflow sub-overflow)))
                        (let* ((params (remove-if-not (lambda (o) (mentions-p e (list (first o)))) ops))
                               (okinds (mapcar okind-fn params)))
                          (unless (find-if (lambda (tl) (and (eq (car (getf tl :op)) kind)
                                                             (equal (getf tl :body) e)
                                                             (equal (getf tl :okinds) okinds)))
                                           out)
                            (push (append (list :op (list kind (csh-call "ISA.X86" "X86F-NAME" c))
                                                :rkind :i64 :cover-only t)
                                          extra
                                          (list :params (mapcar #'first params)
                                                :okinds okinds
                                                :body e))
                                  out)))))))
                ;; Carry-in consumer forms (ADC, SBB, ...)
                (when (and v (= (count-if (lambda (r) (eql (third r) gpr-w)) rs) 1)
                           (x86-mode-mentions-name-p (second v) "CF")
                           (notany (lambda (sym) (x86-mode-implicit-gpr-p mode sym)) (flatten-symbols (second v)))
                           (let ((cfs (find-if #'x86-mode-cf-sym-p (flatten-symbols (second v)))))
                             (and cfs (not (free-flags-p (subst 0 cfs (second v)))))))
                  (push (list c (second v) (and cfo (second cfo)) (and ofo (second ofo))) consumers)))))
          (dolist (p (reverse producers) (nreverse out))
            (let* ((pops (csh-call "ISA.X86" "X86F-OPERANDS" (car p)))
                   (rename (list (cons (first (first pops)) 'pa) (cons (first (second pops)) 'pb)))
                   (cfv (sublis rename (cdr p)))
                   (pkinds (mapcar okind-fn pops)))
              (dolist (c (reverse consumers))
                (destructuring-bind (cf ve co oo) c
                  (let* ((cops (csh-call "ISA.X86" "X86F-OPERANDS" cf))
                         (put (lambda (e)
                                (let ((cfs (find-if #'x86-mode-cf-sym-p (flatten-symbols e))))
                                  (x86-mode-shape (simp (sublis (list (cons cfs cfv)) e)))))))
                    (flet ((add (kind e)
                             (let* ((cparams (remove-if-not (lambda (o) (mentions-p e (list (first o)))) cops))
                                    (okinds (append pkinds (mapcar okind-fn cparams))))
                               (unless (or (free-flags-p e)
                                           (find-if (lambda (tl) (and (eq (car (getf tl :op)) kind)
                                                                      (equal (getf tl :body) e)
                                                                      (equal (getf tl :okinds) okinds)))
                                                    out))
                                 (push (append (list :op (list kind (csh-call "ISA.X86" "X86F-NAME" (car p))
                                                               (csh-call "ISA.X86" "X86F-NAME" cf))
                                                     :rkind :i64 :cover-only t)
                                               extra
                                               (list :params (append '(pa pb) (mapcar #'first cparams))
                                                     :okinds okinds
                                                     :body e))
                                       out)))))
                      (add :cf (funcall put ve))
                      (when co (add :cfout (funcall put co)))
                      (when oo (add :ofout (funcall put oo)))))))))))))

  (defvar *x86-carry-chain-cache* (make-hash-table :test 'equal)
    "cache of (mode . form-list-head) -> derived SAT-proved carry chains")

  (defun x86-mode-carry-chains (mode)
    "derive SAT-proved arithmetic carry chains (ADD+ADC, SUB+SBB, ADC+ADC, SBB+SBB) from
     DEFX86 register-register forms of MODE (:i386 at 8, 16 and 32 bits; :x86 at 64 bits too)"
    (multiple-value-bind (forms usable-fn okind-fn gpr-w) (x86-mode-form-helpers mode)
      (when forms
        (let* ((cache-key (list mode (length forms) (csh-call "ISA.X86" "X86F-NAME" (first forms))))
               (hit (gethash cache-key *x86-carry-chain-cache*))
               (gpr (csh-sym "ISA.X86" "GPR")))
          (if hit
              hit
              (let ((widths (remove-if (lambda (w) (> w gpr-w)) '(8 16 32 64)))
                    (producers nil)
                    (consumers nil)
                    (out nil))
                (dolist (f forms)
                  (when (x86-mode-reg-form-p f usable-fn okind-fn)
                    (let ((ops (csh-call "ISA.X86" "X86F-OPERANDS" f)))
                      (when (and (= (length ops) 2)
                                 (eq (third (first ops)) gpr)
                                 (eq (third (second ops)) gpr)
                                 (member (fourth (first ops)) widths)
                                 (eql (fourth (first ops)) (fourth (second ops)))
                                 (member (fifth (first ops)) '(:w :rw)))
                        (let* ((w (fourth (first ops)))
                               (rs (x86-mode-results f mode gpr-w (if (< w 32) w gpr-w)))
                               (vr (find (first (first ops)) rs :key #'first))
                               (cfr (find-if #'x86-mode-cf-sym-p rs :key #'first)))
                          (when (and vr cfr)
                            (let* ((ve (second vr))
                                   (ce (second cfr))
                                   (cf-in-v (find-if #'x86-mode-cf-sym-p (flatten-symbols ve)))
                                   (cf-in-c (find-if #'x86-mode-cf-sym-p (flatten-symbols ce)))
                                   (reads-cf (or cf-in-v cf-in-c))
                                   (clean-v (if cf-in-v (subst 'hw-cin cf-in-v ve) ve))
                                   (clean-c (if cf-in-c (subst 'hw-cin cf-in-c ce) ce)))
                              (when (and (not (free-flags-p clean-v)) (not (free-flags-p clean-c)))
                                (let ((entry (list f w (first (first ops)) (first (second ops))
                                                   clean-v clean-c (and reads-cf t))))
                                  (if reads-cf
                                      (progn (push entry consumers) (push entry producers))
                                      (push entry producers)))))))))))
                (dolist (w widths)
                  (dolist (kind '(:add :sub))
                    (dolist (chained '(nil t))
                      (block found-chain
                        (dolist (p (reverse producers))
                          (when (and (= (second p) w) (eq (seventh p) chained))
                            (dolist (c (reverse consumers))
                              (when (= (second c) w)
                                (let* ((lo-sub (list (cons (third p) 'lo-a) (cons (fourth p) 'lo-b)))
                                       (hi-sub (list (cons (third c) 'hi-a) (cons (fourth c) 'hi-b)))
                                       (pr (prove-carry-chain-pair kind w
                                                                   (sublis lo-sub (fifth p))
                                                                   (sublis lo-sub (sixth p))
                                                                   (sublis hi-sub (fifth c))
                                                                   (sublis hi-sub (sixth c))
                                                                   :chained-in chained)))
                                  (when pr
                                    (push (list :host mode :kind kind :width w
                                                :chained-in chained
                                                :chained-out (getf pr :chained-out)
                                                :lo-op (csh-call "ISA.X86" "X86F-NAME" (first p))
                                                :hi-op (csh-call "ISA.X86" "X86F-NAME" (first c))
                                                :lo-body (getf pr :lo-body)
                                                :hi-body (getf pr :hi-body)
                                                :cout-body (getf pr :cout-body)
                                                :proved t)
                                          out)
                                    (return-from found-chain)))))))))))
                (setf (gethash cache-key *x86-carry-chain-cache*) (nreverse out))))))))

  (defun x86-prove-dshift-tile (tile ks)
    "TILE, an SHLD or SHRD of either mode, proved at each count of KS -> (:proved n) or (:refuted n of), NIL when no form
     has its name"
    (let* ((op (getf tile :op))
           (f (or (and (find-package "ISA.X86") (eq (symbol-package op) (find-package "ISA.X86"))
                       (csh-call "ISA.X86" "FIND-X86-FORM" op))
                  (and (find-package "ISA.I386")
                       (csh-call "ISA.I386" "I386-FORM" op)))))
      (when f
        (multiple-value-bind (p tot) (x86-dshift-verify-counts f (getf tile :dshift) (getf tile :dshift-width) ks)
          (if (= p tot)
              (list :proved p)
              (list :refuted p tot))))))

  (dolist (mode '(:x86 :i386))
    (define-isel-host-entry mode :carry-chains 'x86-mode-carry-chains)
    (define-isel-host-entry mode :carry-tiles 'x86-mode-carry-tiles)
    (define-isel-host-entry mode :dshift-tiles 'x86-dshift-tiles))
  (define-isel-host-entry :x86 :dshift-proof 'x86-prove-dshift-tile))
