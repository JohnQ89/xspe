;;;; shaplan.lisp - discover SHA-256 and SHA-1 round/schedule tiles from DEFINSN semantics and price block loops.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Architecture-neutral semantic discovery (FIPS 180-4) over any host ISA's DEFINSN
;;;; bodies and cost models (src/core/model.lisp, src/core/cost.lisp).
;;;;
;;;; Discovered tile kinds:
;;;;   SHA-256:
;;;;     :sha256-rnds2  2-round stateful compression (Sigma0 + Sigma1 + Ch + Maj, 2 rounds)
;;;;     :sha256-h1     4-round split-half compression writing the first 4 words (a..d)
;;;;     :sha256-h2     4-round split-half compression writing the second 4 words (e..h)
;;;;     :sha256-msg0   4-word sigma0 (rotr 7, 18, shr 3) schedule update (2 operands)
;;;;     :sha256-msg2   4-word sigma1 (rotr 17, 19, shr 10) schedule update (2 operands)
;;;;     :sha256-su1    4-word sigma1 + W[t-7] fused schedule update (3 operands)
;;;;   SHA-1:
;;;;     :sha1-rnds4    4-round mode-parameterized compression with embedded FIPS 180-4 K constants
;;;;     :sha1-nexte    rotl(a, 30) added into top word of 4-word message vector
;;;;     :sha1-msg1     4-word XOR message-schedule step 1 (2 operands)
;;;;     :sha1-msg2     4-word XOR + serial rotl 1 message-schedule step 2 (2 operands)
;;;;     :sha1-c        4-round compression with Ch(b,c,d)
;;;;     :sha1-p        4-round compression with Parity(b,c,d)
;;;;     :sha1-m        4-round compression with Maj(b,c,d)
;;;;     :sha1-h        single-word rotl(a, 30)
;;;;     :sha1-su0      4-word XOR schedule step 0 (3 operands)
;;;;     :sha1-su1      4-word XOR + rotl 1 with lane-3 rotl 2 feedback schedule step 1 (2 operands)

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(sha-round-tiles sha256-block-plan sha1-block-plan sha256-k-constants sha1-k-constants))

  (defconstant +sha1-k0+ #x5A827999)
  (defconstant +sha1-k1+ #x6ED9EBA1)
  (defconstant +sha1-k2+ #x8F1BBCDC)
  (defconstant +sha1-k3+ #xCA62C1D6)

  (defun sha256-k-constants ()
    "The 64 FIPS 180-4 SHA-256 round constants (first 32 bits of fractional cube roots of first 64 primes)."
    (let ((ps nil) (k 2))
      (loop while (< (length ps) 64) do
        (when (loop for p in ps never (= 0 (mod k p))) (setq ps (append ps (list k))))
        (setq k (+ k 1)))
      (mapcar (lambda (p)
                (let* ((x (* p (expt 2 96))) (lo 0) (hi (+ x 1)))
                  (loop while (< (+ lo 1) hi) do
                    (let ((mid (floor (+ lo hi) 2)))
                      (if (<= (* mid mid mid) x) (setq lo mid) (setq hi mid))))
                  (ldb (byte 32 0) lo)))
              ps)))

  (defun sha1-k-constants ()
    "The 4 FIPS 180-4 SHA-1 round constants."
    (list +sha1-k0+ +sha1-k1+ +sha1-k2+ +sha1-k3+))

  (defun sha-expand-macro-p (op)
    "Expand ISA-local macros (like cost-sem-expand-p), keeping CL and CORE primitives intact."
    (and (symbolp op)
         (macro-function op)
         (let ((pkg (symbol-package op)))
           (and pkg (not (member (package-name pkg) '("COMMON-LISP" "CORE") :test #'string=))))))

  (defun sha-expand-form (x &optional (depth 0))
    "Recursively expand ISA-local macros inside expression positions of X up to DEPTH 24,
     without treating binding lists or special-form clauses as calls."
    (cond ((or (> depth 24) (atom x)) x)
          ((member (car x) '(quote declare)) x)
          ((member (car x) '(let let*))
           (list* (car x)
                  (mapcar (lambda (b)
                            (if (consp b)
                                (cons (car b) (mapcar (lambda (e) (sha-expand-form e (+ depth 1))) (cdr b)))
                                b))
                          (second x))
                  (mapcar (lambda (f) (sha-expand-form f (+ depth 1))) (cddr x))))
          ((member (car x) '(dotimes dolist))
           (list* (car x)
                  (if (consp (second x))
                      (cons (car (second x))
                            (mapcar (lambda (e) (sha-expand-form e (+ depth 1))) (cdr (second x))))
                      (second x))
                  (mapcar (lambda (f) (sha-expand-form f (+ depth 1))) (cddr x))))
          ((eq (car x) 'cond)
           (cons 'cond
                 (mapcar (lambda (c)
                           (if (consp c)
                               (mapcar (lambda (e) (sha-expand-form e (+ depth 1))) c)
                               c))
                         (cdr x))))
          ((member (car x) '(case ecase))
           (list* (car x)
                  (sha-expand-form (second x) (+ depth 1))
                  (mapcar (lambda (c)
                            (if (consp c)
                                (cons (car c) (mapcar (lambda (e) (sha-expand-form e (+ depth 1))) (cdr c)))
                                c))
                          (cddr x))))
          ((eq (car x) 'lambda)
           (list* 'lambda (second x)
                  (mapcar (lambda (f) (sha-expand-form f (+ depth 1))) (cddr x))))
          ((eq (car x) 'macrolet) x)
          ((sha-expand-macro-p (car x))
           (sha-expand-form (macroexpand-1 x) (+ depth 1)))
          (t (cons (car x)
                   (mapcar (lambda (a) (sha-expand-form a (+ depth 1))) (cdr x))))))

  (defun sha-candidate-form-p (x)
    "Quick arch-neutral prefilter: true when unexpanded body X contains a core bit/register
     primitive used by SHA round/schedule semantics, or is a 1-keyword ISA macro invocation."
    (or (and (consp x) (= (length x) 2) (sha-expand-macro-p (car x)) (keywordp (second x)))
        (labels ((walk (e)
                   (cond ((atom e) nil)
                         ((eq (car e) 'quote) nil)
                         ((member (car e) '(set-reg dpb rotr rotl logxor)) t)
                         (t (or (walk (car e)) (walk (cdr e)))))))
          (walk x))))

  (defun sha-unwrap-body (insn)
    "Single expanded body form of INSN, stripping any leading (block _ body 0) exception wrapper."
    (let* ((forms (insn-body insn))
           (raw (and (null (cdr forms)) (car forms))))
      (when (and (consp raw) (eq (car raw) 'block) (= (length raw) 4) (eql (fourth raw) 0))
        (setq raw (third raw)))
      (when (and raw (sha-candidate-form-p raw))
        (sha-expand-form raw))))

  (defun sha-rot32-of (x)
    "If X is a 32-bit rotate expression, return right-rotation amount in 1..31, else NIL."
    (when (consp x)
      (let ((op (car x)))
        (cond
          ((and (eq op 'rotr) (= (length x) 4) (eql (second x) 32) (integerp (fourth x)))
           (let ((k (mod (fourth x) 32))) (and (> k 0) k)))
          ((and (eq op 'rotl) (= (length x) 4) (eql (second x) 32) (integerp (fourth x)))
           (let ((k (mod (- 32 (fourth x)) 32))) (and (> k 0) k)))
          ((and (eq op 'logior) (= (length x) 3)
                (consp (second x)) (eq (car (second x)) 'ash) (= (length (second x)) 3)
                (consp (third x)) (eq (car (third x)) 'ash) (= (length (third x)) 3)
                (equal (second (second x)) (second (third x)))
                (integerp (third (second x))) (integerp (third (third x))))
           (let ((a (third (second x))) (b (third (third x))))
             (cond ((and (< a 0) (> b 0) (= (- b a) 32)) (- a))
                   ((and (> a 0) (< b 0) (= (- a b) 32)) (- b))
                   (t nil))))
          (t nil)))))

  (defun sha-analyze-body (form)
    "Extract pure arithmetic facts from expanded body FORM:
     :rotrs (right-rot amounts 1..31), :rshifts (non-rotate right-shift amounts),
     :consts (32-bit constants), :ops (operator names), :dotimes4, :ch, :maj, :parity3,
     :sigma1-count, :sigma0-count, :s0-count, :s1-count, :xor-count, :add-count, :dpb-count."
    (let ((rotrs nil) (rshifts nil) (consts nil) (dotimes4 nil)
          (has-ch nil) (has-maj nil) (has-parity3 nil)
          (s1-big 0) (s0-big 0) (s0-small 0) (s1-small 0)
          (xor-count 0) (add-count 0) (dpb-count 0))
      (labels ((xor-terms (e)
                 (if (and (consp e) (eq (car e) 'logxor))
                     (loop for a in (cdr e) append (xor-terms a))
                     (list e)))
               (ior-terms (e)
                 (if (and (consp e) (eq (car e) 'logior))
                     (loop for a in (cdr e) append (ior-terms a))
                     (list e)))
               (unwrap-wrap (e)
                 (if (and (consp e) (eq (car e) 'wrap) (= (length e) 3))
                     (third e)
                     e))
               (and-pair-p (e)
                 (and (consp e) (eq (car e) 'logand) (= (length e) 3)))
               (negated-p (e)
                 (let ((u (unwrap-wrap e)))
                   (and (consp u)
                        (or (eq (car u) 'lognot)
                            (and (eq (car u) 'logxor) (= (length u) 3)
                                 (or (eql (second u) #xFFFFFFFF) (eql (third u) #xFFFFFFFF)))))))
               (check-xor-group (e)
                 (let* ((terms (xor-terms e))
                        (ts-rotrs nil) (ts-rsh nil))
                   (dolist (tm terms)
                     (let* ((u (unwrap-wrap tm))
                            (r (sha-rot32-of u)))
                       (cond (r (pushnew r ts-rotrs))
                             ((and (consp u) (eq (car u) 'ash) (= (length u) 3)
                                   (integerp (third u)) (< (third u) 0))
                              (pushnew (- (third u)) ts-rsh)))))
                   (when (and (= (length terms) 3)
                              (member 6 ts-rotrs) (member 11 ts-rotrs) (member 25 ts-rotrs))
                     (incf s1-big))
                   (when (and (= (length terms) 3)
                              (member 2 ts-rotrs) (member 13 ts-rotrs) (member 22 ts-rotrs))
                     (incf s0-big))
                   (when (and (= (length terms) 3)
                              (member 7 ts-rotrs) (member 18 ts-rotrs) (member 3 ts-rsh))
                     (incf s0-small))
                   (when (and (= (length terms) 3)
                              (member 17 ts-rotrs) (member 19 ts-rotrs) (member 10 ts-rsh))
                     (incf s1-small))
                   ;; Ch(x,y,z) = (x & y) ^ (~x & z)  OR  ((y ^ z) & x) ^ z
                   (when (and (= (length terms) 2)
                              (and-pair-p (first terms)) (and-pair-p (second terms))
                              (or (negated-p (second (first terms))) (negated-p (third (first terms)))
                                  (negated-p (second (second terms))) (negated-p (third (second terms)))))
                     (setq has-ch t))
                   (when (and (= (length terms) 2)
                              (and-pair-p (first terms))
                              (symbolp (second terms))
                              (consp (second (first terms)))
                              (eq (car (second (first terms))) 'logxor)
                              (member (second terms) (cdr (second (first terms))) :test #'eq))
                     (setq has-ch t))
                   ;; Maj(x,y,z) = (x & y) ^ (x & z) ^ (y & z)
                   (when (and (= (length terms) 3) (every #'and-pair-p terms))
                     (setq has-maj t))
                   ;; Parity(x,y,z) = x ^ y ^ z (3 distinct variable symbols)
                   (when (and (= (length terms) 3) (every #'symbolp terms)
                              (= (length (remove-duplicates terms :test #'eq)) 3))
                     (setq has-parity3 t))))
               (check-ior-group (e)
                 (let ((terms (ior-terms e)))
                   ;; Ch(x,y,z) = (x & y) | (~x & z)
                   (when (and (= (length terms) 2)
                              (and-pair-p (first terms)) (and-pair-p (second terms))
                              (or (negated-p (second (first terms))) (negated-p (third (first terms)))
                                  (negated-p (second (second terms))) (negated-p (third (second terms)))))
                     (setq has-ch t))
                   ;; Maj(x,y,z) = (x & y) | (x & z) | (y & z) OR (x & y) | ((x | y) & z)
                   (when (and (= (length terms) 3) (every #'and-pair-p terms))
                     (setq has-maj t))
                   (when (and (= (length terms) 2)
                              (and-pair-p (first terms)) (and-pair-p (second terms))
                              (or (and (consp (second (second terms))) (eq (car (second (second terms))) 'logior))
                                  (and (consp (third (second terms))) (eq (car (third (second terms))) 'logior))))
                     (setq has-maj t))))
               (walk (x)
                 (cond
                   ((integerp x)
                    (when (member x (list +sha1-k0+ +sha1-k1+ +sha1-k2+ +sha1-k3+))
                      (pushnew x consts)))
                   ((atom x) nil)
                   ((eq (car x) 'quote) nil)
                   ((consp (car x))
                    (walk (car x))
                    (dolist (a (cdr x)) (walk a)))
                   (t
                    (let ((op (car x))
                          (r (sha-rot32-of x)))
                      (cond
                        (r
                         (pushnew r rotrs)
                         ;; Walk rotated value only (not the rotate's own ash shift)
                         (if (member op '(rotr rotl))
                             (walk (third x))
                             (walk (second (second x)))))
                        (t
                         (when (and (eq op 'dotimes) (consp (second x)) (eql (second (second x)) 4))
                           (setq dotimes4 t))
                         (when (eq op 'logxor)
                           (incf xor-count)
                           (check-xor-group x))
                         (when (eq op 'logior)
                           (check-ior-group x))
                         (when (eq op '+)
                           (incf add-count))
                         (when (eq op 'dpb)
                           (incf dpb-count))
                         (when (and (eq op 'ash) (= (length x) 3)
                                    (integerp (third x)) (< (third x) 0))
                           (pushnew (- (third x)) rshifts))
                         (dolist (a (cdr x)) (walk a)))))))))
        (walk form)
        (list :rotrs rotrs :rshifts rshifts :consts consts :dotimes4 dotimes4
              :ch has-ch :maj has-maj :parity3 has-parity3
              :s1-big s1-big :s0-big s0-big :s0-small s0-small :s1-small s1-small
              :xor-count xor-count :add-count add-count :dpb-count dpb-count))))

  (defun sha-operand-arity (insn body)
    "Count distinct non-immediate register/vector operand inputs of INSN (2 or 3 for schedule ops)."
    (let ((ops (insn-operands insn)))
      (if ops
          (count-if (lambda (o)
                      (and (consp o)
                           (not (and (symbolp (third o))
                                     (member (symbol-name (third o)) '("IMM" "REL" "ONE") :test #'string=)))
                           (not (member :fixed o))))
                    ops)
          ;; Fixed-width ISA without :operands: count distinct encoding fields referenced inside BODY.
          (let ((fields (mapcar #'first (insn-fields insn)))
                (seen nil))
            (labels ((walk (x)
                       (cond ((symbolp x) (when (member x fields :test #'eq) (pushnew x seen :test #'eq)))
                             ((and (consp x) (not (eq (car x) 'quote)))
                              (walk (car x)) (walk (cdr x))))))
              (walk body)
              (length seen))))))

  (defun sha256-4r-part1-p (body)
    "Distinguish SHA-256 4-round part1 (writes a..d, updated with Maj/Sigma0) from part2 (writes e..h).
     Walks the final register write value to find the lane-0 output variable, then checks whether
     its SETQ source inside the loop is bound to an expression containing Maj/Sigma0."
    (let ((lane0-var nil) (loop-setqs nil) (let-bindings nil))
      (labels ((find-lane0 (x)
                 ;; Look for (logior v0 (ash v1 32) (ash v2 64) (ash v3 96))
                 (cond ((atom x) nil)
                       ((and (eq (car x) 'logior) (= (length x) 5) (symbolp (second x))
                             (consp (third x)) (eq (car (third x)) 'ash) (eql (third (third x)) 32))
                        (setq lane0-var (second x)))
                       (t (dolist (a (cdr x)) (find-lane0 a)))))
               (collect (x)
                 (when (and (consp x) (not (eq (car x) 'quote)))
                   (case (car x)
                     ((let let*)
                      (dolist (b (second x))
                        (when (and (consp b) (symbolp (car b)))
                          (push (cons (car b) (second b)) let-bindings)))
                      (dolist (f (cddr x)) (collect f)))
                     (setq
                      (loop for (var val) on (cdr x) by #'cddr
                            do (push (cons var val) loop-setqs)
                               (collect val)))
                     (t (dolist (a (cdr x)) (collect a)))))))
        (find-lane0 body)
        (collect body)
        (when lane0-var
          (let* ((assigned (cdr (assoc lane0-var loop-setqs)))
                 (expr (and (symbolp assigned) (cdr (assoc assigned let-bindings)))))
            (and expr
                 (> (getf (sha-analyze-body expr) :s0-big) 0)))))))

  (defun sha-insn-kind (insn)
    "Classify INSN purely from its expanded semantics into a SHA-256 or SHA-1 tile keyword, or NIL."
    (let ((body (sha-unwrap-body insn)))
      (when (consp body)
        (let* ((info (sha-analyze-body body))
               (rotrs (getf info :rotrs))
               (rshifts (getf info :rshifts))
               (consts (getf info :consts))
               (dot4 (getf info :dotimes4))
               (ch (getf info :ch))
               (maj (getf info :maj))
               (par (getf info :parity3))
               (s1b (getf info :s1-big))
               (s0b (getf info :s0-big))
               (s0s (getf info :s0-small))
               (s1s (getf info :s1-small))
               (arity (sha-operand-arity insn body)))
          (cond
            ;; ---- SHA-256 compression ----
            ((and (> s1b 0) (> s0b 0) ch maj)
             (cond
               ((and (not dot4) (= s1b 2) (= s0b 2)) :sha256-rnds2)
               (dot4 (if (sha256-4r-part1-p body) :sha256-h1 :sha256-h2))
               (t nil)))
            ;; ---- SHA-256 message schedule ----
            ((and (> s0s 0) (= s1s 0) (= s1b 0) (= s0b 0) (= arity 2))
             :sha256-msg0)
            ((and (> s1s 0) (= s0s 0) (= s1b 0) (= s0b 0))
             (cond ((= arity 2) :sha256-msg2)
                   ((= arity 3) :sha256-su1)
                   (t nil)))
            ;; ---- SHA-1 compression ----
            ;; rotl 5 == rotr 27; rotl 30 == rotr 2
            ((and (member 27 rotrs) (member 2 rotrs) (= s1b 0) (= s0b 0) (= s0s 0) (= s1s 0))
             (cond
               ((and (= (length consts) 4) ch maj par) :sha1-rnds4)
               ((and dot4 (null consts) ch (not maj) (not par)) :sha1-c)
               ((and dot4 (null consts) maj (not ch) (not par)) :sha1-m)
               ((and dot4 (null consts) par (not ch) (not maj)) :sha1-p)
               (t nil)))
            ;; ---- SHA-1 E-rotation helpers (rotl 30 == rotr 2 only) ----
            ((and (equal rotrs '(2)) (null consts) (null rshifts)
                  (= s1b 0) (= s0b 0) (= s0s 0) (= s1s 0) (not ch) (not maj))
             (cond
               ((and (= (getf info :add-count) 1) (= (getf info :dpb-count) 4) (= arity 2))
                :sha1-nexte)
               ((and (= (getf info :add-count) 0) (= (getf info :xor-count) 0) (= arity 2))
                :sha1-h)
               (t nil)))
            ;; ---- SHA-1 message schedule step 2 (rotl 1 == rotr 31) ----
            ((and (member 31 rotrs) (not (member 27 rotrs)) (not (member 2 rotrs))
                  (= s1b 0) (= s0b 0) (= s0s 0) (= s1s 0) (= (getf info :add-count) 0))
             (cond
               ;; rotl 2 == rotr 30 with rshift 32: 4-word XOR + rotl 1 + lane-3 rotl 2
               ((and (member 30 rotrs) (member 32 rshifts) (= arity 2)) :sha1-su1)
               ;; 4 serial rotl 1 words written via 4 dpbs
               ((and (not (member 30 rotrs)) (= (getf info :dpb-count) 4) (= arity 2)) :sha1-msg2)
               (t nil)))
            ;; ---- SHA-1 message schedule step 1 (pure XOR of shifted 32-bit words, no rots/adds) ----
            ((and (null rotrs) (= (getf info :add-count) 0) (= s1b 0) (= s0b 0) (= s0s 0) (= s1s 0))
             (cond
               ;; 2-operand 4-lane XOR schedule (w2^w0, w3^w1, w4^w2, w5^w3)
               ((and (= arity 2) (= (getf info :xor-count) 4) (= (getf info :dpb-count) 4) (null rshifts))
                :sha1-msg1)
               ;; 3-operand 64-bit shifted 3-way XOR schedule: ((y[63:0]:x[127:64]) ^ x ^ z)
               ((and (= arity 3) (= (getf info :xor-count) 1) (equal rshifts '(64)))
                :sha1-su0)
               (t nil)))
            (t nil))))))

  (defun sha-round-tiles (target model)
    "Priced SHA-256 and SHA-1 DEFINSN tiles in declaration order for TARGET on MODEL.
     Missing evidence of feature authorization, encoded size, or cost cannot authorize a tile."
    (let* ((props (find-model model))
           (costs (getf props :sha-costs))
           (gate (getf props :requires-key))
           (features (getf props :features))
           (extra-features (getf props :sha-features))
           (out nil))
      (when (and costs (same-name-p target (getf props :family)))
        (dolist (insn (isa-insn-list target))
          (let* ((facts (insn-props insn))
                 (kind (sha-insn-kind insn))
                 (row (and kind (cdr (assoc kind costs)))))
            (when (and row (not (getf facts :absent)) (not (getf facts :unread))
                       (or (null gate) (eq features :all)
                           (and (getf facts gate)
                                (every (lambda (feature)
                                         (or (member feature features :test #'string-equal)
                                             (member feature extra-features :test #'string-equal)))
                                       (getf facts gate)))))
              (let* ((name (insn-name insn))
                     (bytes (isa-insn-bytes target name))
                     (entry (and (keywordp (car row)) (cost-class-entry model (car row))))
                     (price (if entry (list (cost-lat entry) (cost-rtp entry) (cost-uops entry)) row)))
                (when (and bytes (plusp bytes) (= (length price) 3) (every #'numberp price))
                  (push (list kind name bytes (first price) (second price) (third price)) out)))))))
      (nreverse out)))

  (defun sha-find-tile (tiles kind)
    (find kind tiles :key #'first))

  (defun sha-serial-budget (layout)
    "SHA-256 / SHA-1 blocks are serially chained (H_{i+1} depends on H_i); cap width at 1 block per loop iteration."
    (let ((vbud (max 1 (getf layout :vector-budget 12)))
          (gbud (max 1 (getf layout :gpr-budget 8))))
      (list :vectors vbud :vector-budget vbud :gprs (min 4 gbud) :gpr-budget gbud)))

  (defun sha256-hw-kernels (tiles layout)
    "Build candidate hardware SHA-256 block kernels from discovered TILES."
    (let ((kernels nil)
          (serial (sha-serial-budget layout))
          (rnds2 (sha-find-tile tiles :sha256-rnds2))
          (h1 (sha-find-tile tiles :sha256-h1))
          (h2 (sha-find-tile tiles :sha256-h2))
          (msg0 (sha-find-tile tiles :sha256-msg0))
          (msg2 (sha-find-tile tiles :sha256-msg2))
          (su1 (sha-find-tile tiles :sha256-su1)))
      ;; 2-round stateful family: 32 rnds2 + 12 msg0 + 12 msg2 + ~56 vector glue ops per 64-byte block
      (when (and rnds2 msg0 msg2)
        (let* ((strat (list :kind :sha256-2r
                            :rnds2 (second rnds2) :msg0 (second msg0) :msg2 (second msg2)))
               (bytes (+ (* 32 (third rnds2)) (* 12 (third msg0)) (* 12 (third msg2)) (* 56 5)))
               (lat (* 32 (fourth rnds2)))
               (rtp (+ (* 32 (fifth rnds2)) (* 12 (fifth msg0)) (* 12 (fifth msg2)) 28))
               (uops (+ (* 32 (sixth rnds2)) (* 12 (sixth msg0)) (* 12 (sixth msg2)) 56)))
          (push (append (list :strategy strat :data-bytes 64 :table-bytes 256
                              :bytes bytes :latency lat :rtp rtp :uops uops)
                        serial layout)
                kernels)))
      ;; 4-round split-half family: 16 h1 + 16 h2 + 12 su0 + 12 su1 + ~44 vector glue ops per 64-byte block
      (when (and h1 h2 msg0 su1)
        (let* ((strat (list :kind :sha256-4r
                            :h1 (second h1) :h2 (second h2) :su0 (second msg0) :su1 (second su1)))
               (bytes (+ (* 16 (third h1)) (* 16 (third h2)) (* 12 (third msg0)) (* 12 (third su1)) (* 44 4)))
               (lat (* 16 (max (fourth h1) (fourth h2))))
               (rtp (+ (* 16 (fifth h1)) (* 16 (fifth h2)) (* 12 (fifth msg0)) (* 12 (fifth su1)) 22))
               (uops (+ (* 16 (sixth h1)) (* 16 (sixth h2)) (* 12 (sixth msg0)) (* 12 (sixth su1)) 44)))
          (push (append (list :strategy strat :data-bytes 64 :table-bytes 256
                              :bytes bytes :latency lat :rtp rtp :uops uops)
                        serial layout)
                kernels)))
      (nreverse kernels)))

  (defun sha1-hw-kernels (tiles layout)
    "Build candidate hardware SHA-1 block kernels from discovered TILES."
    (let ((kernels nil)
          (serial (sha-serial-budget layout))
          (rnds4 (sha-find-tile tiles :sha1-rnds4))
          (nexte (sha-find-tile tiles :sha1-nexte))
          (msg1 (sha-find-tile tiles :sha1-msg1))
          (msg2 (sha-find-tile tiles :sha1-msg2))
          (c (sha-find-tile tiles :sha1-c))
          (p (sha-find-tile tiles :sha1-p))
          (m (sha-find-tile tiles :sha1-m))
          (h (sha-find-tile tiles :sha1-h))
          (su0 (sha-find-tile tiles :sha1-su0))
          (su1 (sha-find-tile tiles :sha1-su1)))
      ;; 4-round immediate-mode family: 20 rnds4 + 20 nexte + 16 msg1 + 16 msg2 + ~44 glue ops
      (when (and rnds4 nexte msg1 msg2)
        (let* ((strat (list :kind :sha1-4i
                            :rnds4 (second rnds4) :nexte (second nexte)
                            :msg1 (second msg1) :msg2 (second msg2)))
               (bytes (+ (* 20 (third rnds4)) (* 20 (third nexte)) (* 16 (third msg1)) (* 16 (third msg2)) (* 44 4)))
               (lat (* 20 (fourth rnds4)))
               (rtp (+ (* 20 (fifth rnds4)) (* 20 (fifth nexte)) (* 16 (fifth msg1)) (* 16 (fifth msg2)) 20))
               (uops (+ (* 20 (sixth rnds4)) (* 20 (sixth nexte)) (* 16 (sixth msg1)) (* 16 (sixth msg2)) 44)))
          (push (append (list :strategy strat :data-bytes 64 :table-bytes 16
                              :bytes bytes :latency lat :rtp rtp :uops uops)
                        serial layout)
                kernels)))
      ;; 4-round split-function family: 5 c + 10 p + 5 m + 20 h + 16 su0 + 16 su1 + ~32 glue ops
      (when (and c p m h su0 su1)
        (let* ((strat (list :kind :sha1-4s
                            :c (second c) :p (second p) :m (second m) :h (second h)
                            :su0 (second su0) :su1 (second su1)))
               (bytes (+ (* 5 (third c)) (* 10 (third p)) (* 5 (third m)) (* 20 (third h))
                         (* 16 (third su0)) (* 16 (third su1)) (* 32 4)))
               (lat (+ (* 5 (fourth c)) (* 10 (fourth p)) (* 5 (fourth m))))
               (rtp (+ (* 5 (fifth c)) (* 10 (fifth p)) (* 5 (fifth m))
                       (* 20 (fifth h)) (* 16 (fifth su0)) (* 16 (fifth su1)) 16))
               (uops (+ (* 5 (sixth c)) (* 10 (sixth p)) (* 5 (sixth m))
                        (* 20 (sixth h)) (* 16 (sixth su0)) (* 16 (sixth su1)) 32)))
          (push (append (list :strategy strat :data-bytes 64 :table-bytes 64
                              :bytes bytes :latency lat :rtp rtp :uops uops)
                        serial layout)
                kernels)))
      (nreverse kernels)))

  (defun sha256-block-plan (target model &key (offset 0))
    "Choose the cheapest 64-byte SHA-256 block compression plan on TARGET / MODEL."
    (let* ((tiles (sha-round-tiles target model))
           (layout (list* :offset offset (getf (find-model model) :ctr-layout)))
           (serial (sha-serial-budget layout))
           ;; Scalar software SHA-256: 64 rounds + 48 schedule words (~768 cycles critical path, ~1400 uops)
           (sw (append (list :strategy :software :data-bytes 64 :table-bytes 256
                             :bytes 2400 :latency 768 :rtp 450 :uops 1400)
                       serial layout))
           (kernels (append (sha256-hw-kernels tiles layout) (list sw))))
      (multiple-value-bind (k pad strategy cost) (choose-loop-plan model kernels)
        (when k
          (list :algorithm :sha256 :block-bytes 64 :width k :pad pad :cost cost
                :kernel (find strategy kernels :key (lambda (x) (getf x :strategy))))))))

  (defun sha1-block-plan (target model &key (offset 0))
    "Choose the cheapest 64-byte SHA-1 block compression plan on TARGET / MODEL."
    (let* ((tiles (sha-round-tiles target model))
           (layout (list* :offset offset (getf (find-model model) :ctr-layout)))
           (serial (sha-serial-budget layout))
           ;; Scalar software SHA-1: 80 rounds + 64 schedule words (~560 cycles critical path, ~1100 uops)
           (sw (append (list :strategy :software :data-bytes 64 :table-bytes 16
                             :bytes 1920 :latency 560 :rtp 340 :uops 1100)
                       serial layout))
           (kernels (append (sha1-hw-kernels tiles layout) (list sw))))
      (multiple-value-bind (k pad strategy cost) (choose-loop-plan model kernels)
        (when k
          (list :algorithm :sha1 :block-bytes 64 :width k :pad pad :cost cost
                :kernel (find strategy kernels :key (lambda (x) (getf x :strategy)))))))))
