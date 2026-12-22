;;;; carrysh.lisp - universal carry-chain and double-width shift tile derivation from DEFINSN, SAT-proved.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Host-neutral derivation of carry-in/carry-out arithmetic tiles (ADDS/ADCS/SUBS/SBCS on A64,
;;;; addc/adde/subfc/subfe on PowerPC/PPU) and double-width shift tiles (EXTR on A64) directly from each
;;;; ISA's declarative DEFINSN semantics via GUEST-WRITES / SYMEXEC, with bit-exact SAT verification
;;;; (PROVE-SAME). The x86 family's, from DEFX86 (ADC/SBB, SHLD/SHRD), are in x86carry.lisp, which its
;;;; host layers load; HOST-CARRY-CHAINS and the others find them in the hosts' tables.
;;;;
;;;; Also provides FUSE-WIDE-LIMB-CHAIN to fuse split wide-guest expressions (64-bit PPU/MIPS/A64 or
;;;; 128-bit SPU/VU from split.lisp) onto any host's derived carry-chain or double-shift tiles
;;;; (falling back cleanly to software carry on flagless hosts such as RV64 and CDC 6600).

(in-package :isel)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(dshift-unify-hook unroll-bit-loops
            definsn-dshift-tiles host-dshift-tiles prove-dshift-tile definsn-carry-chains
            host-carry-chains host-carry-tiles
            fuse-wide-limb-chain)))

(eval-when (:compile-toplevel :load-toplevel :execute)

  ;; ---- universal carry/borrow-chain algebraic rewrites (all hosts, SAT-proved) ---------
  ;; Bridge split.lisp's unsigned-compare carry/borrow spellings ((b2i (< s0 a0)) and
  ;; (b2i (< a0 b0))) to host carry-chain and (:cf ...) tile bodies ((carry-out ...),
  ;; (borrow-out ...), and x86/IA-32 SBB's (- dest (+ src cf))).

  (defrewrite add-lt-is-borrow (w a b c d)
    (wrap w (+ a b (b2i (< c d))))
    (wrap w (+ a b (borrow-out w c d)))
    :widths ((c w) (d w)))

  (defrewrite add-carry-lt-is-carry-out (w a b c d)
    (wrap w (+ a b (b2i (< (wrap w (+ c d)) c))))
    (wrap w (+ a b (carry-out w c d)))
    :widths ((c w)))

  (defrewrite sub-lt-is-borrow-flat (w a b c d)
    (wrap w (- a b (b2i (< c d))))
    (wrap w (- a b (borrow-out w c d)))
    :widths ((c w) (d w)))

  (defrewrite sub-lt-is-borrow-group (w a b c d)
    (wrap w (- a b (b2i (< c d))))
    (wrap w (- a (+ b (borrow-out w c d))))
    :widths ((c w) (d w)))

  ;; ---- host-neutral unification helper for double-shift count expressions ---------------
  ;; Double-width shifts repeat their shift count variable under a view and an arithmetic
  ;; offset, e.g. (wrap 5 k) alongside (- (wrap 5 k) 32) or (- 32 (wrap 5 k)). For a constant
  ;; shift amount (say k = 13), SIMP folds (- 13 32) to -19 and (- 32 13) to 19; this helper
  ;; unifies both repeated viewed variables and constant-offset count terms consistently.

  (defun dshift-count-wrap-p (x vars)
    "is X a double-shift count wrapper (wrap cw var) with cw in (5 6) and var in VARS?"
    (and (consp x) (eq (car x) 'wrap) (= (length x) 3)
         (member (second x) '(5 6))
         (member (third x) vars)))

  (defun dshift-unify-hook (pattern subject vars bindings)
    "unify double-shift count patterns (wrap cw k), (- (wrap cw k)), (- (wrap cw k) 2^cw),
     and (- 2^cw (wrap cw k)) (cw in 5, 6) against integer or static count subjects, checking
     consistency when k is already bound. Never matches bare arithmetic tiles like DEC (- x 1)."
    (flet ((bind-count (w var val)
             (let ((b (assoc var bindings)))
               (cond
                 ((integerp val)
                  (if (and (>= val 0) (< val (ash 1 w)))
                      (cond ((null b) (acons var val bindings))
                            ((eql (cdr b) val) bindings)
                            (t :none))
                      :none))
                 ((static-p val)
                  (multiple-value-bind (lo hi) (const-range val)
                    (if (and lo hi (>= lo 0) (< hi (ash 1 w)))
                        (cond ((null b) (acons var val bindings))
                              ((equal (cdr b) val) bindings)
                              (t :none))
                        :none)))
                 ((or (and (uwidth val) (<= (uwidth val) w))
                      (modular-wrap-fit-p val w))
                  (cond ((null b) (acons var val bindings))
                        ((equal (cdr b) val) bindings)
                        (t :none)))
                 (t :none)))))
      (cond
        ((and (consp pattern) (eq (car pattern) '-) (= (length pattern) 3) (integerp subject))
         (cond ((and (dshift-count-wrap-p (second pattern) vars)
                     (eql (third pattern) (ash 1 (second (second pattern)))))
                (bind-count (second (second pattern)) (third (second pattern))
                            (+ subject (third pattern))))
               ((and (dshift-count-wrap-p (third pattern) vars)
                     (eql (second pattern) (ash 1 (second (third pattern)))))
                (bind-count (second (third pattern)) (third (third pattern))
                            (- (second pattern) subject)))
               (t :none)))
        ((and (consp pattern) (eq (car pattern) '-) (= (length pattern) 2) (integerp subject)
              (dshift-count-wrap-p (second pattern) vars))
         (bind-count (second (second pattern)) (third (second pattern)) (- subject)))
        ((and (consp pattern) (eq (car pattern) 'wrap) (= (length pattern) 3)
              (integerp (second pattern)) (member (third pattern) vars))
         (bind-count (second pattern) (third pattern) subject))
        (t :none))))

  (defun dshift-unify-hook-opens (pattern vars)
    "may DSHIFT-UNIFY-HOOK bind PATTERN: a difference or a negation, or (wrap w v)"
    (and (consp pattern)
         (or (and (eq (car pattern) '-) (member (length pattern) '(2 3)))
             (and (eq (car pattern) 'wrap) (= (length pattern) 3) (integerp (second pattern))
                  (member (third pattern) vars) t))))

  (define-unify-hook-opens dshift-unify-hook dshift-unify-hook-opens)

  ;; ---- bit-loop symbolic unroller for double-shift forms (x86carry.lisp: SHLD / SHRD) --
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

  (defun csh-sym (pkg name)
    "look up symbol NAME in package PKG if loaded, else nil (zero read-time ISA dependencies)"
    (let ((p (find-package pkg)))
      (and p (find-symbol name p))))

  (defun csh-call (pkg name &rest args)
    (let ((s (csh-sym pkg name)))
      (when (and s (fboundp s))
        (apply s args))))

  (defun csh-loaded-isa (pkg name)
    (let ((s (csh-sym pkg name)))
      (and s (core::find-regs s nil) (isa-insn-list s) s)))

  (defun dshift-closed-body (dir w dest src1 count-expr)
    "canonical closed-form W-bit double-width shift expression:
       :left  -> (wrap W (logior (ash dest count) (ash (wrap W src1) (- count W))))
       :right -> (wrap W (logior (ash (wrap W dest) (- count)) (ash src1 (- W count))))"
    (ecase dir
      (:left  `(wrap ,w (logior (ash ,dest ,count-expr) (ash (wrap ,w ,src1) (- ,count-expr ,w)))))
      (:right `(wrap ,w (logior (ash (wrap ,w ,dest) (- ,count-expr)) (ash ,src1 (- ,w ,count-expr)))))))

  ;; ---- universal DEFINSN double-width shift tile derivation (A64 EXTR, etc.) ------------
  ;; Scans any DEFINSN ISA for 3-operand (hi, lo, imm) extract instructions whose GUEST-WRITES
  ;; combines two distinct GPR operands shifted by an immediate count (A64 EXTR-32 / EXTR-64).
  ;; Proves both :right (0 <= k < W) and :left (1 <= k < W, via imms = W - k) by SAT directly
  ;; against GUEST-WRITES.

  (defun definsn-dshift-tiles (isa)
    "derive SAT-proved double-width shift tiles (:right and :left) from any DEFINSN ISA's
     extract instructions (e.g. A64 EXTR-32 and EXTR-64 with distinct Rn and Rm)"
    (let ((out nil))
      (dolist (insn (isa-insn-list isa) (nreverse out))
        (when (insn-body insn)
          (let* ((fields (insn-fields insn))
                 (fnames (mapcar #'first fields))
                 (base0 (guest-assumptions insn)))
            ;; Look for instructions whose body mentions bit-field + ash + logior over two GPRs
            (when (and (tree-has 'logior (insn-canon insn))
                       (tree-has 'ash (insn-canon insn))
                       (>= (length fnames) 4)
                       (<= (length fnames) 6))
              ;; Try each 1-bit mode field (e.g. A64 N = 0 or 1) if present
              (let* ((mode-fields (remove-if-not (lambda (f) (= (third f) 1)) fields))
                     (mode-assigns (if (= (length mode-fields) 1)
                                       (list (list (cons (first (first mode-fields)) 0))
                                             (list (cons (first (first mode-fields)) 1)))
                                       (list nil))))
                (dolist (mfix mode-assigns)
                  (let* ((base (remove-if (lambda (a) (assoc (car a) mfix)) base0))
                         (assume (append mfix base)))
                    (multiple-value-bind (w0 traps) (tile-writes insn assume)
                      (let* ((writes (latest-writes w0))
                             (w1 (and (= (length writes) 1) (first writes)))
                             (key (and w1 (result-key w1 isa)))
                             (rhs (and w1 (cdr w1))))
                        (when (and (consp key) (eq (car key) :reg) (not (eq rhs :unknown))
                                   (not (reads-other-state-p rhs isa)))
                          ;; Collect distinct GPR source fields and single immediate field
                          (let* ((rsrcs (loop for f in fields
                                              when (and (not (eq (first f) (second key)))
                                                        (not (assoc (first f) mfix))
                                                        (tree-has (list :reg (first f)) rhs))
                                                collect (first f)))
                                 (imms (loop for f in fields
                                             when (and (not (eq (first f) (second key)))
                                                       (not (member (first f) rsrcs))
                                                       (not (assoc (first f) mfix))
                                                       (tree-has (first f) rhs))
                                               collect f)))
                            (when (and (= (length rsrcs) 2) (= (length imms) 1))
                              (let* ((r0 (first rsrcs))
                                     (r1 (second rsrcs))
                                     (imf (first imms))
                                     (imname (first imf))
                                     (imw (third imf))
                                     ;; Determine effective width W (32 vs 64) from live traps or imms width
                                     (w-cands (remove-duplicates (list (if (and mfix (= (cdar mfix) 0)) 32 64) 64 32))))
                                (dolist (w w-cands)
                                  (let* ((wb (if (= w 64) 6 5))
                                         (raw-sub (append (list (cons (list :reg r0) 's0)
                                                                (cons (list :reg r1) 's1)
                                                                (cons imname 'k))
                                                          mfix))
                                         (raw-expr (simp (let-inline (sublis raw-sub rhs :test #'equal))))
                                         ;; Check no trap fires for 0 <= k < W
                                         (trap-ok (every (lambda (tr)
                                                           (let ((te (simp (let-inline (sublis raw-sub tr :test #'equal)))))
                                                             (eq (car (prove-same `(b2i ,te) 0
                                                                                  :fields `((k . ,wb))
                                                                                  :reg-width w
                                                                                  :isa isa))
                                                                 :proved)))
                                                         traps)))
                                    (when (and trap-ok (<= wb imw))
                                      ;; Try both (hi=s0, lo=s1) and (hi=s1, lo=s0) for double-shift right
                                      (dolist (ord '((s0 s1) (s1 s0)))
                                        (let* ((hi (first ord))
                                               (lo (second ord))
                                               (rbody (dshift-closed-body :right w lo hi `(wrap ,wb k)))
                                               (pr (prove-same `(wrap ,w ,raw-expr) rbody
                                                               :fields `((s0 . ,w) (s1 . ,w) (k . ,wb))
                                                               :reg-width w :isa isa)))
                                          (when (eq (car pr) :proved)
                                            ;; Proved :right tile!
                                            (let* ((hi-f (if (eq hi 's0) r0 r1))
                                                   (lo-f (if (eq lo 's0) r0 r1))
                                                   (op-r (list :dshift :right (insn-name insn) w))
                                                   (op-l (list :dshift :left (insn-name insn) w)))
                                              (unless (find op-r out :key (lambda (tl) (getf tl :op)) :test #'equal)
                                                (push (list :op op-r
                                                            :rkind :i64
                                                            :dshift :right
                                                            :dshift-width w
                                                            :cover-only t
                                                            :search-only t
                                                            :params (list lo hi 'k)
                                                            :okinds (list :i64 :i64 (list :imm wb :zext))
                                                            :body rbody
                                                            :raw raw-expr
                                                            :insn (insn-name insn)
                                                            :fixed mfix
                                                            :fields (list lo-f hi-f imname))
                                                      out))
                                              ;; Also derive & SAT-prove :left via imms = (- W k) for 1 <= k < W!
                                              (let* ((raw-l (subst `(- ,w k) 'k raw-expr))
                                                     (lbody (dshift-closed-body :left w hi lo `(wrap ,wb k)))
                                                     (pl (prove-same `(wrap ,w ,raw-l) lbody
                                                                     :fields `((s0 . ,w) (s1 . ,w) (k . ,wb))
                                                                     :assume `(and (>= k 1) (< k ,w))
                                                                     :reg-width w :isa isa)))
                                                (when (and (eq (car pl) :proved)
                                                           (not (find op-l out :key (lambda (tl) (getf tl :op)) :test #'equal)))
                                                  (push (list :op op-l
                                                              :rkind :i64
                                                              :dshift :left
                                                              :dshift-width w
                                                              :count-min 1
                                                              :cover-only t
                                                              :search-only t
                                                              :params (list hi lo 'k)
                                                              :okinds (list :i64 :i64 (list :imm wb :zext))
                                                              :body lbody
                                                              :raw raw-l
                                                              :insn (insn-name insn)
                                                              :fixed mfix
                                                              :fields (list hi-f lo-f 'k)
                                                              :exprs (list (cons imname `(- ,w k))))
                                                        out))))
                                            (return))))))))))))))))))))))

  (defun prove-dshift-tile (tile &key host-isa full-counts)
    "exhaustively SAT-prove double-shift TILE against its underlying DEFX86 or DEFINSN semantics.
     For DEFX86 forms, proves every count 0..W-1 when FULL-COUNTS is true (else edge counts).
     Returns (:proved count) or (:refuted ...)."
    (let ((w (getf tile :dshift-width))
          (dir (getf tile :dshift))
          (insn-name (getf tile :insn)))
      (cond
        ;; DEFINSN tile (e.g. A64 EXTR)
        (insn-name
         (let* ((wb (if (= w 64) 6 5))
                (raw (getf tile :raw))
                (body (getf tile :body))
                (cmin (or (getf tile :count-min) 0))
                (res (prove-same `(wrap ,w ,raw) body
                                 :fields `((s0 . ,w) (s1 . ,w) (k . ,wb))
                                 :assume (when (> cmin 0) `(and (>= k ,cmin) (< k ,w)))
                                 :reg-width w :isa host-isa)))
           (if (eq (car res) :proved) (list :proved 1) res)))
        ;; a host layer's own (x86carry.lisp: SHLD/SHRD)
        (t
         (let ((ks (if full-counts
                       (loop for k below w collect k)
                       (or (getf tile :proved-counts) '(0 1 7 15 16 31)))))
           (dolist (e *isel-host-entries* (list :unsupported (getf tile :op)))
             (when (eq (second e) :dshift-proof)
               (let ((r (funcall (third e) tile ks)))
                 (when r (return r))))))))))

  (defun host-carry-tiles-of (host-key key)
    "what the host layer of HOST-KEY derives under KEY of its table (DEFINE-ISEL-HOST-ENTRY): :CARRY-CHAINS, :CARRY-TILES
     or :DSHIFT-TILES, each a function of the host's name. NIL when it attached none"
    (let* ((host (if (eq host-key :x86-64) :x86 host-key))
           (e (find-if (lambda (e) (and (eq (first e) host) (eq (second e) key))) *isel-host-entries*)))
      (and e (funcall (third e) host))))

  (defun host-dshift-tiles (host-key)
    "unified entry point returning SAT-proved double-width shift tiles for HOST-KEY
     (:i386, :x86, :a64, :ppc, :rv64, :cdc6600)"
    (case host-key
      (:a64  (let ((isa (csh-loaded-isa "ISA.A64" "A64")))
               (when isa (definsn-dshift-tiles isa))))
      (t (host-carry-tiles-of host-key :dshift-tiles))))

  ;; ---- universal SAT-proved carry-chain pair derivation (DEFX86 & DEFINSN) --------------
  ;; A carry-chain entry describes a SAT-proved two-limb (or chained middle-limb) pair
  ;;   (:kind :add/:sub :width W :chained-in NIL/T :chained-out NIL/T
  ;;    :lo-op OP1 :hi-op OP2 :lo-order (a b) :hi-order (a b)
  ;;    :lo-body E1 :hi-body E2 :cout-body EC :proved T)
  ;; derived strictly by substituting the producer's carry-flag expression into the
  ;; consumer's GPR write and proving bit-exact equivalence against the canonical multi-limb
  ;; add/sub semantics via PROVE-SAME.

  (defun canonical-carry-chain-spec (kind w chained-in)
    "-> (values lo-want hi-want cout-want) for KIND (:add or :sub) at limb width W,
     with optional input carry CIN (1-bit) when CHAINED-IN is true"
    (let ((cin (if chained-in 'cin 0)))
      (ecase kind
        (:add
         (values `(wrap ,w (+ lo-a lo-b ,cin))
                 `(wrap ,w (+ hi-a hi-b (carry-out ,w lo-a lo-b ,cin)))
                 `(carry-out ,w hi-a hi-b (carry-out ,w lo-a lo-b ,cin))))
        (:sub
         (values `(wrap ,w (- lo-a lo-b ,cin))
                 `(wrap ,w (- hi-a hi-b (borrow-out ,w lo-a lo-b ,cin)))
                 `(borrow-out ,w hi-a hi-b (borrow-out ,w lo-a lo-b ,cin)))))))

  (defun prove-carry-chain-pair (kind w lo-raw lo-cf hi-raw hi-cf &key isa chained-in)
    "SAT-prove that (LO-RAW, LO-CF) composed with (HI-RAW, HI-CF) equals the canonical
     multi-limb KIND (:add or :sub) at width W. Handles both carry/borrow (x86) and
     carry/not-borrow (A64, PPU) conventions automatically without ISA-specific rules."
    (multiple-value-bind (lo-want hi-want cout-want) (canonical-carry-chain-spec kind w chained-in)
      (let* ((fields (append `((lo-a . ,w) (lo-b . ,w) (hi-a . ,w) (hi-b . ,w))
                             (when chained-in '((cin . 1)))))
             ;; For chained-in subtraction on inverted-borrow ISAs (A64/PPU), hw carry-in = 1 - borrow-in
             (cin-choices (if chained-in
                              (if (eq kind :sub) '(cin (- 1 cin)) '(cin))
                              '(0))))
        (dolist (cin-val cin-choices nil)
          (let* ((lo-e (if chained-in (subst cin-val 'hw-cin lo-raw) lo-raw))
                 (lo-c (if chained-in (subst cin-val 'hw-cin lo-cf) lo-cf))
                 (hi-e (subst lo-c 'hw-cin hi-raw))
                 (hi-c (and hi-cf (subst lo-c 'hw-cin hi-cf)))
                 (p-lo (prove-same `(wrap ,w ,lo-e) lo-want :fields fields :reg-width w :isa isa)))
            (when (eq (car p-lo) :proved)
              (let ((p-hi (prove-same `(wrap ,w ,hi-e) hi-want :fields fields :reg-width w :isa isa)))
                (when (eq (car p-hi) :proved)
                  (let ((cout-ok (and hi-c
                                      (or (eq (car (prove-same `(wrap 1 ,hi-c) cout-want
                                                               :fields fields :reg-width w :isa isa))
                                              :proved)
                                          (and (eq kind :sub)
                                               (eq (car (prove-same `(wrap 1 (- 1 (wrap 1 ,hi-c))) cout-want
                                                                    :fields fields :reg-width w :isa isa))
                                                   :proved))))))
                    (return (list :proved t :lo-body lo-want :hi-body hi-want
                                  :cout-body (when cout-ok cout-want)
                                  :chained-out (and cout-ok t)
                                  :invert-cin (and chained-in (not (eq cin-val 'cin))))))))))))))

  ;; ---- universal DEFINSN carry-chain derivation (A64 ADDS/ADCS/SUBS/SBCS, PPU addc/adde/subfc/subfe)
  ;; Discovers the ISA's carry flag place, carry producers (writing GPR + carry flag) and carry
  ;; consumers (reading carry flag into a GPR sum/diff) strictly from GUEST-WRITES, tests both
  ;; operand orderings (covering PowerPC's subf rb - ra automatically!), and SAT-proves every chain.

  (defun find-flag-reads (x)
    "collect unique (:flag R F) places read inside expression X"
    (let ((out nil))
      (labels ((walk (e)
                 (cond ((atom e) nil)
                       ((eq (car e) 'quote) nil)
                       ((eq (car e) :flag) (pushnew e out :test #'equal))
                       (t (mapc #'walk (cdr e))))))
        (walk x))
      (nreverse out)))

  (defun definsn-carry-fixed (insn)
    "fixed control/mode fields (zero-shift, oe=0, rc=0) for scanning DEFINSN carry instructions"
    (let ((fnames (mapcar #'first (insn-fields insn)))
          (fix nil))
      (dolist (f fnames (nreverse fix))
        (let ((n (symbol-name f)))
          (when (member n '("SHIFT" "IMM6" "OE" "RC") :test #'string=)
            (push (cons f 0) fix))))))

  (defun definsn-carry-candidates (isa)
    "scan ISA's DEFINSN list via GUEST-WRITES to discover all 2-GPR carry producers and
     carry consumers, returning (values producers consumers)"
    (let* ((*pure-fns* (guest-readers isa))
           (producers nil)
           (consumers nil))
      (dolist (insn (isa-insn-list isa) (values (nreverse producers) (nreverse consumers)))
        (when (insn-body insn)
          (let* ((fields (insn-fields insn))
                 (fix (definsn-carry-fixed insn))
                 (free (remove-if (lambda (f) (assoc (first f) fix)) fields)))
            ;; 3 free fields = 1 dest GPR + 2 source GPRs
            (when (= (length free) 3)
              (let* ((base (remove-if (lambda (a) (assoc (car a) fix)) (guest-assumptions insn)))
                     (assume (append fix base)))
                (multiple-value-bind (w0 traps) (tile-writes insn assume)
                  (let* ((ws (latest-writes w0))
                         (gpr-ws (remove-if-not (lambda (p) (and (consp (car p)) (eq (caar p) :reg))) ws))
                         (flag-ws (remove-if-not (lambda (p)
                                                   (and (consp (car p)) (eq (caar p) :place)
                                                        (consp (second (car p)))
                                                        (eq (car (second (car p))) :flag)))
                                                 ws)))
                    (when (and (= (length gpr-ws) 1) (not (member :unknown traps)))
                      (let* ((dst-key (car (first gpr-ws)))
                             (raw-v (cdr (first gpr-ws)))
                             (sub-fix (mapcar (lambda (kv) (cons (car kv) (cdr kv))) fix))
                             (ve (simp (let-inline (sublis sub-fix raw-v :test #'equal))))
                             (rsrcs (loop for f in free
                                          when (and (not (eq (first f) (second dst-key)))
                                                    (tree-has (list :reg (first f)) ve))
                                            collect (first f)))
                             (freads (find-flag-reads ve)))
                        (when (and (= (length rsrcs) 2) (not (eq ve :unknown)) (not (mentions-p ve '(:unknown))))
                          ;; Infer operation width from top-level (wrap W ...) or GPR slot width
                          (let* ((w (if (and (consp ve) (eq (car ve) 'wrap) (integerp (second ve)))
                                        (second ve)
                                        (or (gpr-slot-width insn) 64)))
                                 ;; Identify carry flag write: one whose expression uses carry-out / borrow-out
                                 (cf-w (find-if (lambda (fw)
                                                  (let ((fe (simp (let-inline (sublis sub-fix (cdr fw) :test #'equal)))))
                                                    (or (mentions-p fe '(carry-out borrow-out))
                                                        (member (symbol-name (third (second (car fw))))
                                                                '("C" "CA" "CF") :test #'string=))))
                                                flag-ws))
                                 (cf-place (and cf-w (second (car cf-w))))
                                 (cf-expr (and cf-w (simp (let-inline (sublis sub-fix (cdr cf-w) :test #'equal))))))
                            (cond
                              ;; Consumer: reads exactly 1 flag in GPR write (ADC/ADCS/SBC/SBCS/adde/subfe)
                              ((= (length freads) 1)
                               (let* ((in-flag (first freads))
                                      (clean-v (subst 'hw-cin in-flag ve :test #'equal))
                                      (clean-c (and cf-expr (equal cf-place in-flag)
                                                    (subst 'hw-cin in-flag cf-expr :test #'equal))))
                                 (when (and (not (reads-other-state-p clean-v isa))
                                            (or (null clean-c) (not (reads-other-state-p clean-c isa))))
                                   (let ((entry (list insn w (first rsrcs) (second rsrcs)
                                                      clean-v clean-c in-flag t fix)))
                                     (push entry consumers)
                                     (when clean-c (push entry producers))))))
                              ;; Producer (no carry-in): writes GPR + carry flag (ADDS/SUBS/addc/subfc)
                              ((and (null freads) cf-expr
                                    (not (reads-other-state-p ve isa))
                                    (not (reads-other-state-p cf-expr isa)))
                               (push (list insn w (first rsrcs) (second rsrcs)
                                           ve cf-expr cf-place nil fix)
                                     producers))))))))))))))))

  (defvar *definsn-carry-cache* (make-hash-table :test 'eq)
    "cache of ISA -> derived SAT-proved carry chains")

  (defun definsn-carry-chains (isa)
    "derive SAT-proved multi-limb carry chains (e.g. A64 ADDS+ADC/ADCS, SUBS+SBC/SBCS at 32/64-bit;
     PPU addc+adde, subfc+subfe at 64-bit) strictly from ISA's DEFINSN GUEST-WRITES semantics"
    (or (gethash isa *definsn-carry-cache*)
        (setf (gethash isa *definsn-carry-cache*)
              (multiple-value-bind (producers consumers) (definsn-carry-candidates isa)
                (let* ((widths (sort (remove-duplicates (mapcar #'second producers)) #'<))
                       (out nil))
                  (dolist (w widths (nreverse out))
                    (dolist (kind '(:add :sub))
                      (dolist (chained '(nil t))
                        (block found
                          ;; Prefer flag-setting consumer (ADCS/SBCS/adde/subfe) when chained-out is useful,
                          ;; or any SAT-proved consumer; test both operand orders (a,b) and (b,a) so
                          ;; reversed-operand ISAs (PowerPC subfc/subfe: rb - ra) work automatically!
                          (let ((ordered-cons (stable-sort (copy-list consumers)
                                                           (lambda (a b) (and (sixth a) (not (sixth b)))))))
                            (dolist (p producers)
                              (when (and (= (second p) w) (eq (eighth p) chained))
                                (dolist (c ordered-cons)
                                  (when (and (= (second c) w) (equal (seventh p) (seventh c)))
                                    (dolist (lo-ord '((0 1) (1 0)))
                                      (dolist (hi-ord '((0 1) (1 0)))
                                        (let* ((p0 (if (= (first lo-ord) 0) (third p) (fourth p)))
                                               (p1 (if (= (second lo-ord) 0) (third p) (fourth p)))
                                               (c0 (if (= (first hi-ord) 0) (third c) (fourth c)))
                                               (c1 (if (= (second hi-ord) 0) (third c) (fourth c)))
                                               (lo-sub (list (cons (list :reg p0) 'lo-a) (cons (list :reg p1) 'lo-b)))
                                               (hi-sub (list (cons (list :reg c0) 'hi-a) (cons (list :reg c1) 'hi-b)))
                                               (pr (prove-carry-chain-pair kind w
                                                                           (sublis lo-sub (fifth p) :test #'equal)
                                                                           (sublis lo-sub (sixth p) :test #'equal)
                                                                           (sublis hi-sub (fifth c) :test #'equal)
                                                                           (and (sixth c) (sublis hi-sub (sixth c) :test #'equal))
                                                                           :isa isa :chained-in chained)))
                                          (when pr
                                            (push (list :host isa :kind kind :width w
                                                        :carry-flag (seventh p)
                                                        :chained-in chained
                                                        :chained-out (getf pr :chained-out)
                                                        :lo-op (insn-name (first p))
                                                        :hi-op (insn-name (first c))
                                                        :lo-fields (list p0 p1)
                                                        :hi-fields (list c0 c1)
                                                        :lo-fixed (ninth p)
                                                        :hi-fixed (ninth c)
                                                        :lo-body (getf pr :lo-body)
                                                        :hi-body (getf pr :hi-body)
                                                        :cout-body (getf pr :cout-body)
                                                        :proved t)
                                                  out)
                                            (return-from found)))))))))))))))))))

  (defun definsn-carry-tiles (isa)
    "turn ISA's derived SAT-proved DEFINSN carry chains into matcher tiles (:cf-chain lo hi w kind)
     for high-limb carry-add and borrow-sub expressions"
    (loop for ch in (definsn-carry-chains isa)
          unless (getf ch :chained-in)
            collect (list :op (list :cf-chain (getf ch :lo-op) (getf ch :hi-op) (getf ch :width) (getf ch :kind))
                          :rkind :i64
                          :cover-only t
                          :search-only t
                          :params '(lo-a lo-b hi-a hi-b)
                          :okinds '(:i64 :i64 :i64 :i64)
                          :body (getf ch :hi-body)
                          :lo-body (getf ch :lo-body)
                          :insn (getf ch :lo-op)
                          :consumer (getf ch :hi-op)
                          :carry-width (getf ch :width)
                          :carry-kind (getf ch :kind))))

  (defun host-carry-chains (host-key)
    "unified entry point returning SAT-proved carry-chain descriptors for HOST-KEY
     (:i386, :x86, :a64, :ppc; flagless hosts :rv64 / :cdc6600 return nil)"
    (case host-key
      (:a64  (let ((isa (csh-loaded-isa "ISA.A64" "A64")))
               (when isa (definsn-carry-chains isa))))
      ((:ppc :ppu)
       (let ((isa (csh-loaded-isa "ISA.PPC" "PPU")))
         (when isa (definsn-carry-chains isa))))
      (t (host-carry-tiles-of host-key :carry-chains))))

  (defun host-carry-tiles (host-key)
    "unified entry point returning single-result carry tiles for HOST-KEY"
    (case host-key
      (:a64  (let ((isa (csh-loaded-isa "ISA.A64" "A64")))
               (when isa (definsn-carry-tiles isa))))
      ((:ppc :ppu)
       (let ((isa (csh-loaded-isa "ISA.PPC" "PPU")))
         (when isa (definsn-carry-tiles isa))))
      (t (host-carry-tiles-of host-key :carry-tiles))))

  ;; ---- universal wide-guest multi-limb fusion (carry chains & double-width shifts) ------
  ;; Given any wide guest expression (e.g. 64-bit PPU/MIPS/A64/R5900 or 128-bit SPU/VU
  ;; add, sub, or shift across limb boundaries) and any target host (:i386, :x86, :a64,
  ;; :ppu, :rv64, :cdc6600), splits the expression via split.lisp's WIDE-SPLIT at the
  ;; host's limb width L, selects the host's SAT-proved carry-chain or double-shift tiles
  ;; (or software carry fallback on flagless hosts), and SAT-proves the reassembled N-limb
  ;; host chain against the full wide guest expression!

  (defun host-limb-width (host-key &optional guest-width)
    "limb width L for HOST-KEY (derived from DEFREGS where available): 32 on IA-32, 64 on
     x86-64/A64/PPU/RV64, 32 on 60-bit CDC 6600 for power-of-two wide guests"
    (let ((hw (case host-key
                (:i386 32)
                (:cdc6600 60)
                (t 64))))
      (if guest-width
          (wide-limb-spec guest-width hw)
          hw)))

  (defun find-host-carry-chain (chains kind width chained-in)
    (find-if (lambda (ch)
               (and (eq (getf ch :kind) kind)
                    (= (getf ch :width) width)
                    (eq (not (null (getf ch :chained-in))) (not (null chained-in)))))
             chains))

  (defun find-host-dshift (dshifts dir width &optional imm-p)
    (or (find-if (lambda (tl)
                   (and (eq (getf tl :dshift) dir)
                        (= (getf tl :dshift-width) width)
                        (if imm-p
                            (some #'consp (getf tl :okinds))
                            (notany #'consp (getf tl :okinds)))))
                 dshifts)
        (find-if (lambda (tl)
                   (and (eq (getf tl :dshift) dir)
                        (= (getf tl :dshift-width) width)))
                 dshifts)))

  (defun fuse-wide-limb-chain (expr guest-width host-key &key (verify t) (reg-stride 32)
                                                           limb-width (reg-fields '(a b)))
    "Fuse a wide guest expression EXPR of width GUEST-WIDTH (e.g. 64 or 128 bits) onto
     HOST-KEY (:i386, :x86, :a64, :ppu, :rv64, :cdc6600) using its SAT-proved derived
     carry-chain or double-width shift tiles (or software carry fallback on flagless hosts).
     Returns a plist describing the fused limb sequence, instruction count vs naive split,
     host ops, and SAT proof of the reassembled wide result."
    (multiple-value-bind (auto-l auto-n) (wide-limb-spec guest-width (host-limb-width host-key))
      (let* ((l (or limb-width auto-l))
             (n (if limb-width (ceiling guest-width l) auto-n))
             (parts (wide-split expr :limb-width l :limbs n :reg-stride reg-stride)))
        (when (and parts (>= n 2) (not (wide-split-none-p parts)))
          (let* ((head (if (and (consp expr) (eq (car expr) 'wrap)) (third expr) expr))
                 (op (and (consp head) (car head)))
                 (chains (host-carry-chains host-key))
                 (dshifts (host-dshift-tiles host-key))
                 (view (loop for f in reg-fields
                             collect (cons (list :reg f)
                                           (wide-reassemble
                                            (loop for k below n collect (wide-reg-limb f k reg-stride))
                                            l))))
                 (want `(wrap ,guest-width ,(sublis view expr :test #'equal))))
            (cond
              ;; Case 1: Multi-limb wide addition or subtraction -> HW carry chain or SW carry fallback
              ((and (member op '(+ -)) (= (length head) 3))
               (let* ((kind (if (eq op '+) :add :sub))
                      (lo-ch (find-host-carry-chain chains kind l nil))
                      (mid-ch (and (> n 2) (find-host-carry-chain chains kind l t)))
                      (hw-ok (and lo-ch (or (= n 2) mid-ch)))
                      (a-limbs (wide-split (second head) :limb-width l :limbs n :reg-stride reg-stride))
                      (b-limbs (wide-split (third head) :limb-width l :limbs n :reg-stride reg-stride)))
                 (when (and a-limbs b-limbs)
                   ;; Build the exact reassembled N-limb host expression from the derived carry ops
                   (let* ((c-op (if (eq kind :add) 'carry-out 'borrow-out))
                          (a-op (if (eq kind :add) '+ '-))
                          (cin 0)
                          (host-limbs nil)
                          (host-ops nil))
                     (dotimes (k n)
                       (let* ((ak `(wrap ,l ,(nth k a-limbs)))
                              (bk `(wrap ,l ,(nth k b-limbs)))
                              (rk (if (= k 0)
                                      `(wrap ,l (,a-op ,ak ,bk))
                                      `(wrap ,l (,a-op ,ak ,bk ,cin))))
                              (ck (if (= k 0)
                                      `(,c-op ,l ,ak ,bk)
                                      `(,c-op ,l ,ak ,bk ,cin))))
                         (push rk host-limbs)
                         (setq cin ck)
                         (cond
                           (hw-ok
                            (push (cond ((= k 0) (getf lo-ch :lo-op))
                                        ((= k 1) (getf lo-ch :hi-op))
                                        (t (getf mid-ch :hi-op)))
                                  host-ops))
                           (t
                            (push (if (eq kind :add) :sw-add :sw-sub) host-ops)
                            (when (< k (1- n))
                              (push :sw-carry-extract host-ops)
                              (push (if (eq kind :add) :sw-add-carry :sw-sub-borrow) host-ops))))))
                     (setq host-limbs (nreverse host-limbs)
                           host-ops (nreverse host-ops))
                     (let* ((got (wide-reassemble host-limbs l))
                            (proof (if verify
                                       (prove-same want got :reg-width l)
                                       '(:proved)))
                            ;; Naive split cost without hardware carry: 1 insn for limb 0 + 4 per upper limb
                            (naive-insns (+ 1 (* 4 (1- n))))
                            (fused-insns (length host-ops)))
                       (when (eq (car proof) :proved)
                         (list :fusion-kind (if hw-ok :wide-hw-carry-chain :wide-sw-carry-chain)
                               :host host-key
                               :op kind
                               :guest-width guest-width
                               :limb-width l
                               :limbs n
                               :host-ops host-ops
                               :naive-insns naive-insns
                               :fused-insns fused-insns
                               :proved t
                               :proof proof)))))))

              ;; Case 2: Cross-limb wide constant shift -> SHLD / SHRD / EXTR + final limb shift
              ((and (eq op 'ash) (= (length head) 3) (integerp (third head))
                    (/= (third head) 0) (< (abs (third head)) l))
               (let* ((amt (third head))
                      (dir (if (> amt 0) :left :right))
                      (s (abs amt))
                      (signed (and (consp (second head)) (eq (car (second head)) 'sext)))
                      (dtl (find-host-dshift dshifts dir l t))
                      (a-limbs (wide-split (second head) :limb-width l :limbs n :reg-stride reg-stride)))
                 (when (and dtl a-limbs)
                   (let ((host-limbs nil)
                         (host-ops nil))
                     (if (eq dir :left)
                         (dotimes (k n)
                           (if (= k 0)
                               (progn
                                 (push `(wrap ,l (ash ,(nth 0 a-limbs) ,s)) host-limbs)
                                 (push :shl-limb host-ops))
                               (progn
                                 (push (dshift-closed-body :left l (nth k a-limbs) (nth (1- k) a-limbs) s)
                                       host-limbs)
                                 (push (getf dtl :op) host-ops))))
                         (dotimes (k n)
                           (if (= k (1- n))
                               (progn
                                 (let ((top `(wrap ,l ,(nth k a-limbs))))
                                   (push `(wrap ,l (ash ,(if signed `(sext ,l ,top) top) ,(- s))) host-limbs))
                                 (push (if signed :sar-limb :shr-limb) host-ops))
                               (progn
                                 (push (dshift-closed-body :right l (nth k a-limbs) (nth (1+ k) a-limbs) s)
                                       host-limbs)
                                 (push (getf dtl :op) host-ops)))))
                     (setq host-limbs (nreverse host-limbs)
                           host-ops (nreverse host-ops))
                     (let* ((got (wide-reassemble host-limbs l))
                            (proof (if verify
                                       (prove-same want got :reg-width l)
                                       '(:proved)))
                            ;; Naive cross-limb shift: 3 insns (shl + shr + or) per cross-limb + 1 edge shift
                            (naive-insns (+ 1 (* 3 (1- n))))
                            (fused-insns (length host-ops)))
                       (when (eq (car proof) :proved)
                         (list :fusion-kind :wide-dshift
                               :host host-key
                               :dir dir
                               :shift-amount s
                               :guest-width guest-width
                               :limb-width l
                               :limbs n
                               :host-ops host-ops
                               :naive-insns naive-insns
                               :fused-insns fused-insns
                               :proved t
                               :proof proof)))))))

              (t nil))))))))
