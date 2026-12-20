;;;; idiom.lisp - arch-neutral loop-idiom recognizer, formal soundness verifier,
;;;;              and portcost/uarch strategy selector for bulk memory copy, fill, and scan loops.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Recognizes canonical byte and word memory copy (*d++ = *s++ / d[i] = s[i]),
;;;; fill (*d++ = v / d[i] = v), zero-scan (*p != 0 / s[i] != 0), and bounded byte-search
;;;; (s[i] == c) loops over arch-neutral basic-block IR with strict formal soundness
;;;; verification:
;;;;   1. Zero side-effecting, call, barrier, atomic, volatile, or unknown operations.
;;;;   2. Exact memory-access discipline (copy: 1 load + 1 store of the exact loaded value;
;;;;      fill: 0 loads + 1 store of a loop-invariant value; scan: 1 byte load + 0 stores).
;;;;   3. Exact unit-stride affine induction variables and unambiguous exit register states.
;;;;   4. Alias-guard obligation emitted whenever copy pointers are not statically disjoint
;;;;      ((uint64_t)(dst - src) >= width_bytes guarantees forward vector bit-exactness).
;;;;   5. Page-safety alignment obligation emitted for sentinel scans before wide loads.
;;;;
;;;; Strategy selection prices candidate vector/bulk/word/scalar strategies
;;;; (:wide-512, :wide-256, :wide-128, :bulk-rep, :word-64, :scalar) using core:portcost
;;;; (port-bottleneck-cycles) and core:uarch (uarch-wide-pipe-factor, uarch-window-stall-cycles,
;;;; uarch-bypass-penalty, uarch-model-params) across any committed CPU cost model.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(idiom-recognize idiom-recognize-self-loop idiom-verify-soundness idiom-infer-caps
            idiom-cost-strategy idiom-select-strategy idiom-plan-loop
            *idiom-strategies*))

  (defconstant +idiom-eps+ 1.0d-9)

  (defparameter *idiom-strategies*
    '(:wide-512 :wide-256 :wide-128 :bulk-rep :word-64 :scalar)
    "ordered list of arch-neutral lowering strategies evaluated for a recognized loop idiom")

  ;;; ---- symbolic abstract evaluator for formal loop-idiom recognition ---------------------------
  ;;;
  ;;; Loop IR format (arch-neutral plist):
  ;;;   :header-insns  list of header instructions before the loop branch
  ;;;   :header-branch (:bnz cond target fall) | (:bz cond target fall)
  ;;;   :body-insns    list of body instructions (must fall through / branch to header)
  ;;;   :step-insns    optional second body block (for :scan-byte mismatch continuation)
  ;;;   :body-branch   optional (:bz cond step-target found-target) for :scan-byte
  ;;;   :live-out      list of register identifiers live at the loop exit(s)
  ;;;   :disjoint      optional T if caller statically proved dst and src cannot overlap
  ;;;   :external-preds optional T if any block inside the loop has an external entry besides header
  ;;;
  ;;; Instruction forms (every unknown/side-effect op is strictly rejected):
  ;;;   (:copy rd ra) | (:zext rd ra &optional bits) | (:sext rd ra &optional bits)
  ;;;   (:const rd imm)
  ;;;   (:add rd ra rb) | (:addi rd ra imm) | (:sub rd ra rb)
  ;;;   (:load rd base width &optional offset volatile)   ; width in bytes: 1, 2, 4, 8
  ;;;   (:store base val width &optional offset volatile)
  ;;;   (:cmp-ltu rd ra rb) | (:cmp-eq rd ra rb) | (:cmp-ne rd ra rb)
  ;;;   (:call ...) | (:atomic ...) | (:fence ...) | (:sys ...) | (:indirect-br ...) | (:unknown ...)

  (defun idiom-sym-get (env reg)
    (let ((entry (assoc reg env :test #'equal)))
      (if entry (cdr entry) (list :reg reg))))

  (defun idiom-sym-set (env reg val)
    (acons reg val (remove reg env :key #'car :test #'equal)))

  (defun idiom-same-reg-p (a b)
    (equal a b))

  (defun idiom-addr-sum (sa sb)
    "canonicalize an affine address sum of two symbolic values"
    (cond
      ((and (eq (car sa) :reg) (eq (car sb) :reg))
       (list :sum (second sa) (second sb)))
      ((and (eq (car sa) :reg) (eq (car sb) :imm))
       (list :inc (second sa) (second sb)))
      ((and (eq (car sa) :imm) (eq (car sb) :reg))
       (list :inc (second sb) (second sa)))
      ((and (eq (car sa) :inc) (eq (car sb) :imm))
       (list :inc (second sa) (+ (third sa) (second sb))))
      ((and (eq (car sa) :imm) (eq (car sb) :inc))
       (list :inc (second sb) (+ (third sb) (second sa))))
      ((and (eq (car sa) :imm) (eq (car sb) :imm))
       (list :imm (+ (second sa) (second sb))))
      (t (list :unknown))))

  (defun idiom-addr-sub (sa sb)
    (cond
      ((and (eq (car sa) :reg) (eq (car sb) :imm))
       (list :inc (second sa) (- (second sb))))
      ((and (eq (car sa) :inc) (eq (car sb) :imm))
       (list :inc (second sa) (- (third sa) (second sb))))
      ((and (eq (car sa) :imm) (eq (car sb) :imm))
       (list :imm (- (second sa) (second sb))))
      (t (list :unknown))))

  (defun idiom-eval-block (insns &optional init-env)
    "Symbolically execute INSN list with strict formal rejection of side effects.
     Returns (values ok env loads stores modified reason)."
    (let ((env init-env)
          (loads nil)
          (stores nil)
          (modified nil))
      (dolist (ins insns (values t env (nreverse loads) (nreverse stores) (nreverse modified) :ok))
        (unless (and (consp ins) (keywordp (car ins)))
          (return-from idiom-eval-block (values nil nil nil nil nil :malformed-insn)))
        (let ((op (car ins)))
          (case op
            ((:copy :zext :sext)
             (let* ((rd (second ins))
                    (ra (third ins))
                    (sv (idiom-sym-get env ra)))
               (pushnew rd modified :test #'equal)
               (setq env (idiom-sym-set env rd sv))))
            (:const
             (let ((rd (second ins)) (imm (third ins)))
               (unless (integerp imm)
                 (return-from idiom-eval-block (values nil nil nil nil nil :non-integer-const)))
               (pushnew rd modified :test #'equal)
               (setq env (idiom-sym-set env rd (list :imm imm)))))
            (:addi
             (let* ((rd (second ins)) (ra (third ins)) (imm (fourth ins))
                    (sv (idiom-addr-sum (idiom-sym-get env ra) (list :imm imm))))
               (pushnew rd modified :test #'equal)
               (setq env (idiom-sym-set env rd sv))))
            (:add
             (let* ((rd (second ins)) (ra (third ins)) (rb (fourth ins))
                    (sv (idiom-addr-sum (idiom-sym-get env ra) (idiom-sym-get env rb))))
               (pushnew rd modified :test #'equal)
               (setq env (idiom-sym-set env rd sv))))
            (:sub
             (let* ((rd (second ins)) (ra (third ins)) (rb (fourth ins))
                    (sv (idiom-addr-sub (idiom-sym-get env ra) (idiom-sym-get env rb))))
               (pushnew rd modified :test #'equal)
               (setq env (idiom-sym-set env rd sv))))
            (:load
             (let* ((rd (second ins)) (base (third ins)) (w (fourth ins))
                    (off (or (fifth ins) 0)) (vol (sixth ins)))
               (when vol
                 (return-from idiom-eval-block (values nil nil nil nil nil :volatile-load)))
               (unless (and (member w '(1 2 4 8)) (eql off 0))
                 (return-from idiom-eval-block (values nil nil nil nil nil :unsupported-load)))
               (let* ((addr (idiom-sym-get env base))
                      (id (length loads)))
                 (push (list :id id :width w :addr addr) loads)
                 (pushnew rd modified :test #'equal)
                 (setq env (idiom-sym-set env rd (list :loaded id w addr))))))
            (:store
             (let* ((base (second ins)) (val (third ins)) (w (fourth ins))
                    (off (or (fifth ins) 0)) (vol (sixth ins)))
               (when vol
                 (return-from idiom-eval-block (values nil nil nil nil nil :volatile-store)))
               (unless (and (member w '(1 2 4 8)) (eql off 0))
                 (return-from idiom-eval-block (values nil nil nil nil nil :unsupported-store)))
               (push (list :width w :addr (idiom-sym-get env base) :val (idiom-sym-get env val))
                     stores)))
            ((:cmp-ltu :cmp-eq :cmp-ne)
             (let* ((rd (second ins)) (ra (third ins)) (rb (fourth ins))
                    (sa (idiom-sym-get env ra)) (sb (idiom-sym-get env rb)))
               (pushnew rd modified :test #'equal)
               (setq env (idiom-sym-set env rd (list op sa sb)))))
            (otherwise
             (return-from idiom-eval-block
               (values nil nil nil nil nil (list :side-effect-or-unsupported op)))))))))

  (defun idiom-modified-live (modified allowed live-out)
    "Verify every register in MODIFIED that is in LIVE-OUT belongs to ALLOWED.
     Returns (values ok offending-reg)."
    (dolist (r modified (values t nil))
      (when (and (member r live-out :test #'equal)
                 (not (member r allowed :test #'equal)))
        (return-from idiom-modified-live (values nil r)))))

  (defun idiom-inc-of-p (env reg step)
    "True when REG in ENV equals (:inc REG STEP)."
    (let ((v (idiom-sym-get env reg)))
      (and (eq (car v) :inc)
           (idiom-same-reg-p (second v) reg)
           (eql (third v) step))))

  (defun idiom-invariant-p (modified reg)
    (not (member reg modified :test #'equal)))

  (defun idiom-sum-other (addr idx-reg)
    "If ADDR is (:sum A B) where one operand is IDX-REG, return the other base reg; else NIL."
    (when (eq (car addr) :sum)
      (cond ((idiom-same-reg-p (second addr) idx-reg) (third addr))
            ((idiom-same-reg-p (third addr) idx-reg) (second addr))
            (t nil))))

  (defun idiom-verify-soundness (idiom loop-ir)
    "Re-check all formal soundness obligations on a candidate IDIOM against LOOP-IR.
     Returns (values ok reason)."
    (let ((op (getf idiom :op))
          (form (getf idiom :form))
          (elem (getf idiom :elem-bytes)))
      (cond
        ((getf loop-ir :external-preds)
         (values nil :external-body-predecessor))
        ((not (member op '(:copy :fill :scan-zero :scan-byte)))
         (values nil :unknown-idiom-op))
        ((not (member elem '(1 2 4 8)))
         (values nil :invalid-elem-bytes))
        ((and (eq op :copy)
              (idiom-same-reg-p (getf idiom :dst) (getf idiom :src)))
         (values nil :identical-copy-base))
        ((and (eq op :copy)
              (not (getf loop-ir :disjoint))
              (not (getf idiom :alias-guard)))
         (values nil :missing-alias-guard))
        ((and (member op '(:scan-zero :scan-byte))
              (/= elem 1))
         (values nil :non-byte-scan))
        ((and (eq op :scan-zero)
              (not (getf idiom :page-align-guard)))
         (values nil :missing-page-align-guard))
        ((and (eq form :pointer-count)
              (not (getf idiom :post-dec-exit-minus1))
              (not (getf idiom :pre-dec-exit-zero)))
         (values nil :unspecified-counter-exit))
        (t (values t :verified)))))

  (defun idiom-recognize (loop-ir)
    "Recognize a canonical memory copy, fill, zero-scan, or bounded byte-search idiom
     from arch-neutral LOOP-IR. Returns a verified idiom plist or (values NIL reason)."
    (when (getf loop-ir :external-preds)
      (return-from idiom-recognize (values nil :external-body-predecessor)))
    (let* ((hdr-insns (getf loop-ir :header-insns))
           (hdr-br (getf loop-ir :header-branch))
           (body-insns (getf loop-ir :body-insns))
           (body-br (getf loop-ir :body-branch))
           (step-insns (getf loop-ir :step-insns))
           (live-out (getf loop-ir :live-out))
           (disjoint (not (null (getf loop-ir :disjoint)))))
      (unless (and (consp hdr-br) (member (car hdr-br) '(:bnz :bz)))
        (return-from idiom-recognize (values nil :no-header-branch)))
      (multiple-value-bind (hok henv hloads hstores hmod hwhy) (idiom-eval-block hdr-insns)
        (unless hok (return-from idiom-recognize (values nil hwhy)))
        (when hstores
          (return-from idiom-recognize (values nil :header-has-store)))
        (let* ((br-op (car hdr-br))
               (br-cond (idiom-sym-get henv (second hdr-br))))
          ;; ---- Case A: Sentinel zero-scan in header (while (*p) p++ / while (s[i] != 0) i++) ----
          (when (and (= (length hloads) 1) (null body-br) (null step-insns))
            (let* ((ld (first hloads))
                   (w (getf ld :width))
                   (laddr (getf ld :addr))
                   (ld-id (getf ld :id))
                   (is-nz-test
                     (and (eq br-op :bnz)
                          (or (and (eq (car br-cond) :loaded) (eql (second br-cond) ld-id))
                              (and (eq (car br-cond) :cmp-ne)
                                   (eq (car (second br-cond)) :loaded)
                                   (eql (second (second br-cond)) ld-id)
                                   (equal (third br-cond) '(:imm 0)))
                              (and (eq (car br-cond) :cmp-ne)
                                   (equal (second br-cond) '(:imm 0))
                                   (eq (car (third br-cond)) :loaded)
                                   (eql (second (third br-cond)) ld-id))))))
              (when (and (= w 1) is-nz-test)
                (multiple-value-bind (bok benv bloads bstores bmod bwhy) (idiom-eval-block body-insns)
                  (unless bok (return-from idiom-recognize (values nil bwhy)))
                  (when (or bloads bstores)
                    (return-from idiom-recognize (values nil :scan-body-has-mem)))
                  (let* ((all-mod (union hmod bmod :test #'equal))
                         (cand
                           (cond
                             ;; while (*p) p++;
                             ((and (eq (car laddr) :reg)
                                   (idiom-inc-of-p benv (second laddr) 1)
                                   (idiom-invariant-p hmod (second laddr)))
                              (multiple-value-bind (lok bad)
                                  (idiom-modified-live all-mod (list (second laddr)) live-out)
                                (unless lok (return-from idiom-recognize (values nil (list :live-out-clobber bad))))
                                (list :op :scan-zero :form :pointer-sentinel :elem-bytes 1
                                      :ptr (second laddr) :page-align-guard t
                                      :modified-regs (list (second laddr)))))
                             ;; while (s[i] != 0) i++;
                             ((eq (car laddr) :sum)
                              (let* ((ra (second laddr)) (rb (third laddr))
                                     (idx (cond ((idiom-inc-of-p benv ra 1) ra)
                                                ((idiom-inc-of-p benv rb 1) rb)
                                                (t nil)))
                                     (base (and idx (if (idiom-same-reg-p idx ra) rb ra))))
                                (when (and idx base (idiom-invariant-p all-mod base) (idiom-invariant-p hmod idx))
                                  (multiple-value-bind (lok bad)
                                      (idiom-modified-live all-mod (list idx) live-out)
                                    (unless lok
                                      (return-from idiom-recognize (values nil (list :live-out-clobber bad))))
                                    (list :op :scan-zero :form :indexed-sentinel :elem-bytes 1
                                          :src base :idx idx :page-align-guard t
                                          :modified-regs (list idx))))))
                             (t nil))))
                    (when cand
                      (multiple-value-bind (vok vwhy) (idiom-verify-soundness cand loop-ir)
                        (return-from idiom-recognize (if vok cand (values nil vwhy))))))))))

          ;; ---- Header must have 0 loads for counted loops (copy, fill, scan-byte) ----
          (when hloads
            (return-from idiom-recognize (values nil :unexpected-header-load)))

          ;; ---- Case B: Indexed counted header (i < n; bnz) ----
          (when (and (eq br-op :bnz)
                     (eq (car br-cond) :cmp-ltu)
                     (eq (car (second br-cond)) :reg)
                     (eq (car (third br-cond)) :reg))
            (let ((idx (second (second br-cond)))
                  (lim (second (third br-cond))))
              (when (or (not (idiom-invariant-p hmod idx))
                        (not (idiom-invariant-p hmod lim))
                        (idiom-same-reg-p idx lim))
                (return-from idiom-recognize (values nil :header-clobbers-bound)))
              ;; Subcase B1: bounded byte search (for (i < n) { if (s[i] == c) break; i++; })
              (when (and (consp body-br) (eq (car body-br) :bz) step-insns)
                (multiple-value-bind (bok benv bloads bstores bmod bwhy) (idiom-eval-block body-insns)
                  (unless bok (return-from idiom-recognize (values nil bwhy)))
                  (multiple-value-bind (sok senv sloads sstores smod swhy) (idiom-eval-block step-insns)
                    (unless sok (return-from idiom-recognize (values nil swhy)))
                    (when (or bstores sloads sstores (/= (length bloads) 1))
                      (return-from idiom-recognize (values nil :scan-byte-bad-mem)))
                    (let* ((ld (first bloads))
                           (w (getf ld :width))
                           (ld-id (getf ld :id))
                           (src (idiom-sum-other (getf ld :addr) idx))
                           (cmp (idiom-sym-get benv (second body-br)))
                           (all-mod (union hmod (union bmod smod :test #'equal) :test #'equal))
                           (target
                             (when (and (eq (car cmp) :cmp-eq))
                               (cond ((and (eq (car (second cmp)) :loaded) (eql (second (second cmp)) ld-id))
                                      (third cmp))
                                     ((and (eq (car (third cmp)) :loaded) (eql (second (third cmp)) ld-id))
                                      (second cmp))
                                     (t nil)))))
                      (when (and (= w 1) src target
                                 (or (eq (car target) :reg) (eq (car target) :imm))
                                 (idiom-inc-of-p senv idx 1)
                                 (idiom-invariant-p bmod idx)
                                 (idiom-invariant-p all-mod src)
                                 (idiom-invariant-p all-mod lim)
                                 (or (eq (car target) :imm) (idiom-invariant-p all-mod (second target))))
                        (multiple-value-bind (lok bad)
                            (idiom-modified-live all-mod (list idx) live-out)
                          (unless lok (return-from idiom-recognize (values nil (list :live-out-clobber bad))))
                          (let ((cand (list :op :scan-byte :form :indexed-search :elem-bytes 1
                                            :src src :idx idx :limit lim
                                            :target-kind (car target) :target (second target)
                                            :page-align-guard t
                                            :modified-regs (list idx))))
                            (multiple-value-bind (vok vwhy) (idiom-verify-soundness cand loop-ir)
                              (return-from idiom-recognize (if vok cand (values nil vwhy)))))))))))
              ;; Subcase B2: single-block indexed copy or fill
              (when (and (null body-br) (null step-insns))
                (multiple-value-bind (bok benv bloads bstores bmod bwhy) (idiom-eval-block body-insns)
                  (unless bok (return-from idiom-recognize (values nil bwhy)))
                  (let ((all-mod (union hmod bmod :test #'equal)))
                    (unless (and (= (length bstores) 1)
                                 (idiom-inc-of-p benv idx 1)
                                 (idiom-invariant-p all-mod lim))
                      (return-from idiom-recognize (values nil :indexed-body-mismatch)))
                    (let* ((st (first bstores))
                           (w (getf st :width))
                           (dst (idiom-sum-other (getf st :addr) idx))
                           (sval (getf st :val)))
                      (unless (and dst (idiom-invariant-p all-mod dst))
                        (return-from idiom-recognize (values nil :indexed-bad-dst)))
                      (multiple-value-bind (lok bad)
                          (idiom-modified-live all-mod (list idx) live-out)
                        (unless lok (return-from idiom-recognize (values nil (list :live-out-clobber bad)))))
                      (cond
                        ;; Indexed copy: d[i] = s[i]
                        ((and (= (length bloads) 1)
                              (eq (car sval) :loaded)
                              (eql (second sval) (getf (first bloads) :id))
                              (eql (getf (first bloads) :width) w))
                         (let ((src (idiom-sum-other (getf (first bloads) :addr) idx)))
                           (when (and src (idiom-invariant-p all-mod src) (not (idiom-same-reg-p dst src)))
                             (let ((cand (list :op :copy :form :indexed :elem-bytes w
                                               :dst dst :src src :idx idx :limit lim
                                               :alias-guard (not disjoint)
                                               :modified-regs (list idx))))
                               (multiple-value-bind (vok vwhy) (idiom-verify-soundness cand loop-ir)
                                 (return-from idiom-recognize (if vok cand (values nil vwhy))))))))
                        ;; Indexed fill: d[i] = v
                        ((and (null bloads)
                              (or (eq (car sval) :imm)
                                  (and (eq (car sval) :reg) (idiom-invariant-p all-mod (second sval)))))
                         (let ((cand (list :op :fill :form :indexed :elem-bytes w
                                           :dst dst :idx idx :limit lim
                                           :val-kind (car sval) :val (second sval)
                                           :modified-regs (list idx))))
                           (multiple-value-bind (vok vwhy) (idiom-verify-soundness cand loop-ir)
                             (return-from idiom-recognize (if vok cand (values nil vwhy)))))))))))))

          ;; ---- Case C: Pointer post-decrement counted header (while (n--) *d++ = ...) ----
          (when (and (eq br-op :bnz)
                     (eq (car br-cond) :reg)
                     (null body-br) (null step-insns))
            (let ((cnt (second br-cond)))
              (when (idiom-inc-of-p henv cnt -1)
                (multiple-value-bind (bok benv bloads bstores bmod bwhy) (idiom-eval-block body-insns)
                  (unless bok (return-from idiom-recognize (values nil bwhy)))
                  (let ((all-mod (union hmod bmod :test #'equal)))
                    (unless (and (= (length bstores) 1) (idiom-invariant-p bmod cnt))
                      (return-from idiom-recognize (values nil :ptr-body-mismatch)))
                    (let* ((st (first bstores))
                           (w (getf st :width))
                           (saddr (getf st :addr))
                           (sval (getf st :val))
                           (dst (and (eq (car saddr) :reg) (second saddr))))
                      (when (and dst (not (idiom-same-reg-p dst cnt))
                                 (idiom-inc-of-p benv dst w)
                                 (idiom-invariant-p hmod dst))
                        (cond
                          ;; Pointer copy: while (n--) *d++ = *s++;
                          ((and (= (length bloads) 1)
                                (eq (car sval) :loaded)
                                (eql (second sval) (getf (first bloads) :id))
                                (eql (getf (first bloads) :width) w)
                                (eq (car (getf (first bloads) :addr)) :reg))
                           (let ((src (second (getf (first bloads) :addr))))
                             (when (and (not (idiom-same-reg-p src dst))
                                        (not (idiom-same-reg-p src cnt))
                                        (idiom-inc-of-p benv src w)
                                        (idiom-invariant-p hmod src))
                               (multiple-value-bind (lok bad)
                                   (idiom-modified-live all-mod (list dst src cnt) live-out)
                                 (unless lok (return-from idiom-recognize (values nil (list :live-out-clobber bad)))))
                               (let ((cand (list :op :copy :form :pointer-count :elem-bytes w
                                                 :dst dst :src src :cnt cnt
                                                 :alias-guard (not disjoint)
                                                 :post-dec-exit-minus1 t
                                                 :modified-regs (list dst src cnt))))
                                 (multiple-value-bind (vok vwhy) (idiom-verify-soundness cand loop-ir)
                                   (return-from idiom-recognize (if vok cand (values nil vwhy))))))))
                          ;; Pointer fill: while (n--) *d++ = v;
                          ((and (null bloads)
                                (or (eq (car sval) :imm)
                                    (and (eq (car sval) :reg) (idiom-invariant-p all-mod (second sval)))))
                           (multiple-value-bind (lok bad)
                               (idiom-modified-live all-mod (list dst cnt) live-out)
                             (unless lok (return-from idiom-recognize (values nil (list :live-out-clobber bad)))))
                           (let ((cand (list :op :fill :form :pointer-count :elem-bytes w
                                             :dst dst :cnt cnt
                                             :val-kind (car sval) :val (second sval)
                                             :post-dec-exit-minus1 t
                                             :modified-regs (list dst cnt))))
                             (multiple-value-bind (vok vwhy) (idiom-verify-soundness cand loop-ir)
                               (return-from idiom-recognize (if vok cand (values nil vwhy))))))))))))))
          (values nil :no-matching-idiom)))))

  (defun idiom-ptr-base (addr step)
    "Extract (values base pre-inc-p) when ADDR is (:reg R) (post-inc) or (:inc R STEP) (pre-inc)."
    (cond ((eq (car addr) :reg) (values (second addr) nil))
          ((and (eq (car addr) :inc) (eql (third addr) step)) (values (second addr) t))
          (t (values nil nil))))

  (defun idiom-recognize-self-loop (loop-ir)
    "Recognize a single-block bottom-tested self-loop (do { ... } while (cond)) from arch-neutral
     LOOP-IR derived from guest DEFINSN semantics:
       :insns         list of arch-neutral ops before the backedge branch
       :branch        (:bnz cond) | (:bne ra rb) | (:bltu ra rb)
       :loop-insns    positive integer guest instruction count per iteration (for exact budget accounting)
       :live-out      optional list of live-out registers (if omitted, all modified regs must be canonical)
       :flags-written optional list of condition flags written by the loop test
       :disjoint      optional T if dst/src statically disjoint
       :flat-ram      optional T if guest memory requires flat-RAM runtime range guard (default T).
     Returns a verified idiom plist or (values NIL reason)."
    (when (getf loop-ir :external-preds)
      (return-from idiom-recognize-self-loop (values nil :external-body-predecessor)))
    (let* ((insns (getf loop-ir :insns))
           (br (getf loop-ir :branch))
           (loop-insns (or (getf loop-ir :loop-insns) (1+ (length insns))))
           (live-out (getf loop-ir :live-out))
           (has-live (not (null (member :live-out loop-ir))))
           (disjoint (not (null (getf loop-ir :disjoint))))
           (flags-w (getf loop-ir :flags-written)))
      (unless (and (consp br) (member (car br) '(:bnz :bne :bltu)))
        (return-from idiom-recognize-self-loop (values nil :unsupported-self-branch)))
      (unless (and (integerp loop-insns) (> loop-insns 0))
        (return-from idiom-recognize-self-loop (values nil :invalid-loop-insns)))
      (multiple-value-bind (ok env loads stores mod why) (idiom-eval-block insns)
        (unless ok (return-from idiom-recognize-self-loop (values nil why)))
        (flet ((live-ok (allowed)
                 (if has-live
                     (idiom-modified-live mod allowed live-out)
                     (values t nil)))
               (finish (cand)
                 (let ((full (append cand
                                     (list :self-loop t
                                           :loop-insns loop-insns
                                           :flags-written flags-w
                                           :ram-range-guard t
                                           :budget-guard t))))
                   (multiple-value-bind (vok vwhy) (idiom-verify-soundness full loop-ir)
                     (if vok full (values nil vwhy))))))
          ;; Resolve branch predicate into either:
          ;;   (:cnt-nz cnt)         -> pre-dec counted loop: cnt = cnt - 1; bnz cnt (exits at cnt = 0)
          ;;   (:idx-lt idx lim)     -> indexed counted loop: idx = idx + 1; bltu/bne idx, lim
          ;;   (:loaded-nz ld-id)    -> sentinel zero-scan: b = load8; ptr/idx += 1; bnz b
          (let ((bkind nil) (ba nil) (bb nil))
            (cond
              ((eq (car br) :bnz)
               (let ((cv (idiom-sym-get env (second br))))
                 (cond
                   ((and (eq (car cv) :inc) (eql (third cv) -1))
                    (setq bkind :cnt-nz ba (second cv)))
                   ((and (eq (car cv) :cmp-ne) (eq (car (second cv)) :inc) (eql (third (second cv)) -1)
                         (equal (third cv) '(:imm 0)))
                    (setq bkind :cnt-nz ba (second (second cv))))
                   ((and (eq (car cv) :cmp-ne) (equal (second cv) '(:imm 0))
                         (eq (car (third cv)) :inc) (eql (third (third cv)) -1))
                    (setq bkind :cnt-nz ba (second (third cv))))
                   ((eq (car cv) :loaded)
                    (setq bkind :loaded-nz ba (second cv)))
                   ((and (eq (car cv) :cmp-ne) (eq (car (second cv)) :loaded) (equal (third cv) '(:imm 0)))
                    (setq bkind :loaded-nz ba (second (second cv))))
                   ((and (eq (car cv) :cmp-ne) (equal (second cv) '(:imm 0)) (eq (car (third cv)) :loaded))
                    (setq bkind :loaded-nz ba (second (third cv))))
                   ((and (eq (car cv) :cmp-ltu)
                         (eq (car (second cv)) :inc) (eql (third (second cv)) 1)
                         (eq (car (third cv)) :reg))
                    (setq bkind :idx-lt ba (second (second cv)) bb (second (third cv))))
                   ((and (eq (car cv) :cmp-ne)
                         (eq (car (second cv)) :inc) (eql (third (second cv)) 1)
                         (eq (car (third cv)) :reg))
                    (setq bkind :idx-lt ba (second (second cv)) bb (second (third cv)))))))
              ((eq (car br) :bne)
               (let ((sa (idiom-sym-get env (second br)))
                     (sb (idiom-sym-get env (third br))))
                 (cond
                   ((and (eq (car sa) :inc) (eql (third sa) -1) (equal sb '(:imm 0)))
                    (setq bkind :cnt-nz ba (second sa)))
                   ((and (eq (car sb) :inc) (eql (third sb) -1) (equal sa '(:imm 0)))
                    (setq bkind :cnt-nz ba (second sb)))
                   ((and (eq (car sa) :loaded) (equal sb '(:imm 0)))
                    (setq bkind :loaded-nz ba (second sa)))
                   ((and (eq (car sb) :loaded) (equal sa '(:imm 0)))
                    (setq bkind :loaded-nz ba (second sb)))
                   ((and (eq (car sa) :inc) (eql (third sa) 1) (eq (car sb) :reg))
                    (setq bkind :idx-lt ba (second sa) bb (second sb)))
                   ((and (eq (car sb) :inc) (eql (third sb) 1) (eq (car sa) :reg))
                    (setq bkind :idx-lt ba (second sb) bb (second sa))))))
              ((eq (car br) :bltu)
               (let ((sa (idiom-sym-get env (second br)))
                     (sb (idiom-sym-get env (third br))))
                 (when (and (eq (car sa) :inc) (eql (third sa) 1) (eq (car sb) :reg))
                   (setq bkind :idx-lt ba (second sa) bb (second sb))))))
            (unless bkind
              (return-from idiom-recognize-self-loop (values nil :unrecognized-self-condition)))

            ;; ---- Self-Loop Case 1: Pre-decrement counted copy or fill (cnt -= 1; bnz cnt) ----
            (when (eq bkind :cnt-nz)
              (let ((cnt ba))
                (unless (and (= (length stores) 1) (idiom-inc-of-p env cnt -1))
                  (return-from idiom-recognize-self-loop (values nil :self-cnt-body-mismatch)))
                (let* ((st (first stores))
                       (w (getf st :width))
                       (sval (getf st :val)))
                  (multiple-value-bind (dst dst-pre) (idiom-ptr-base (getf st :addr) w)
                    (unless (and dst (not (idiom-same-reg-p dst cnt)) (idiom-inc-of-p env dst w))
                      (return-from idiom-recognize-self-loop (values nil :self-cnt-bad-dst)))
                    (cond
                      ;; Copy: *d++ = *s++ (or *++d = *++s)
                      ((and (= (length loads) 1)
                            (eq (car sval) :loaded)
                            (eql (second sval) (getf (first loads) :id))
                            (eql (getf (first loads) :width) w))
                       (multiple-value-bind (src src-pre) (idiom-ptr-base (getf (first loads) :addr) w)
                         (when (and src (eq src-pre dst-pre)
                                    (not (idiom-same-reg-p src dst))
                                    (not (idiom-same-reg-p src cnt))
                                    (idiom-inc-of-p env src w))
                           (multiple-value-bind (lok bad) (live-ok (list dst src cnt))
                             (unless lok
                               (return-from idiom-recognize-self-loop (values nil (list :live-out-clobber bad)))))
                           (return-from idiom-recognize-self-loop
                             (finish (list :op :copy :form :pointer-count :elem-bytes w
                                           :dst dst :src src :cnt cnt
                                           :pre-inc dst-pre
                                           :alias-guard (not disjoint)
                                           :pre-dec-exit-zero t
                                           :modified-regs (list dst src cnt)))))))
                      ;; Fill: *d++ = v (or *++d = v)
                      ((and (null loads)
                            (or (eq (car sval) :imm)
                                (and (eq (car sval) :reg) (idiom-invariant-p mod (second sval)))))
                       (multiple-value-bind (lok bad) (live-ok (list dst cnt))
                         (unless lok
                           (return-from idiom-recognize-self-loop (values nil (list :live-out-clobber bad)))))
                       (return-from idiom-recognize-self-loop
                         (finish (list :op :fill :form :pointer-count :elem-bytes w
                                       :dst dst :cnt cnt
                                       :pre-inc dst-pre
                                       :val-kind (car sval) :val (second sval)
                                       :pre-dec-exit-zero t
                                       :modified-regs (list dst cnt))))))))))

            ;; ---- Self-Loop Case 2: Indexed counted copy or fill (d[i] = s[i] / v; i += 1; i < n) ----
            (when (eq bkind :idx-lt)
              (let ((idx ba) (lim bb))
                (unless (and (= (length stores) 1)
                             (not (idiom-same-reg-p idx lim))
                             (idiom-inc-of-p env idx 1)
                             (idiom-invariant-p mod lim))
                  (return-from idiom-recognize-self-loop (values nil :self-idx-body-mismatch)))
                (let* ((st (first stores))
                       (w (getf st :width))
                       (dst (idiom-sum-other (getf st :addr) idx))
                       (sval (getf st :val)))
                  (when (and dst (idiom-invariant-p mod dst))
                    (multiple-value-bind (lok bad) (live-ok (list idx))
                      (unless lok
                        (return-from idiom-recognize-self-loop (values nil (list :live-out-clobber bad)))))
                    (cond
                      ((and (= (length loads) 1)
                            (eq (car sval) :loaded)
                            (eql (second sval) (getf (first loads) :id))
                            (eql (getf (first loads) :width) w))
                       (let ((src (idiom-sum-other (getf (first loads) :addr) idx)))
                         (when (and src (idiom-invariant-p mod src) (not (idiom-same-reg-p dst src)))
                           (return-from idiom-recognize-self-loop
                             (finish (list :op :copy :form :indexed :elem-bytes w
                                           :dst dst :src src :idx idx :limit lim
                                           :alias-guard (not disjoint)
                                           :modified-regs (list idx)))))))
                      ((and (null loads)
                            (or (eq (car sval) :imm)
                                (and (eq (car sval) :reg) (idiom-invariant-p mod (second sval)))))
                       (return-from idiom-recognize-self-loop
                         (finish (list :op :fill :form :indexed :elem-bytes w
                                       :dst dst :idx idx :limit lim
                                       :val-kind (car sval) :val (second sval)
                                       :modified-regs (list idx))))))))))

            ;; ---- Self-Loop Case 3: Sentinel zero-scan (b = *p++; bnz b, self) ----
            (when (and (eq bkind :loaded-nz) (null stores) (= (length loads) 1))
              (let* ((ld (first loads))
                     (w (getf ld :width))
                     (laddr (getf ld :addr)))
                (when (and (= w 1) (eql (getf ld :id) ba))
                  (multiple-value-bind (ptr ptr-pre) (idiom-ptr-base laddr 1)
                    (cond
                      ((and ptr (idiom-inc-of-p env ptr 1))
                       (multiple-value-bind (lok bad) (live-ok (list ptr))
                         (unless lok
                           (return-from idiom-recognize-self-loop (values nil (list :live-out-clobber bad)))))
                       (return-from idiom-recognize-self-loop
                         (finish (list :op :scan-zero :form :pointer-sentinel :elem-bytes 1
                                       :ptr ptr :pre-inc ptr-pre :page-align-guard t
                                       :post-inc-past-zero t
                                       :modified-regs (list ptr)))))
                      ((eq (car laddr) :sum)
                       (let* ((ra (second laddr)) (rb (third laddr))
                              (idx (cond ((idiom-inc-of-p env ra 1) ra)
                                         ((idiom-inc-of-p env rb 1) rb)
                                         (t nil)))
                              (base (and idx (if (idiom-same-reg-p idx ra) rb ra))))
                         (when (and idx base (idiom-invariant-p mod base))
                           (multiple-value-bind (lok bad) (live-ok (list idx))
                             (unless lok
                               (return-from idiom-recognize-self-loop (values nil (list :live-out-clobber bad)))))
                           (return-from idiom-recognize-self-loop
                             (finish (list :op :scan-zero :form :indexed-sentinel :elem-bytes 1
                                           :src base :idx idx :page-align-guard t
                                           :post-inc-past-zero t
                                           :modified-regs (list idx))))))))))))

            (values nil :no-matching-self-idiom))))))

  ;;; ---- portcost + uarch strategy selection across all CPU cost models --------------------------

  (defun idiom-model-has-width-p (model width-key)
    "True when MODEL has vector rows for WIDTH-KEY (:x 128-bit, :y 256-bit, :z 512-bit)."
    (not (null (or (portcost-class-row model :valu width-key)
                   (portcost-class-row model :vload width-key)))))

  (defun idiom-infer-caps (model)
    "Infer arch-neutral capability plist (:max-vec-bits :bulk-rep-p :word-bits) from MODEL."
    (let* ((cm (find-cost-model model nil))
           (has-z (and cm (not (null (cost-class-entry model :valu :z)))))
           (has-y (and cm (not (null (cost-class-entry model :valu :y)))))
           (has-x (or (and cm (not (null (cost-class-entry model :valu :x))))
                      (not (null (portcost-class-row model :vec-alu :x)))
                      (> (uarch-positive-int (uarch-prop model :vector-regs 0) 0) 0)))
           (max-bits (cond (has-z 512) (has-y 256) (has-x 128) (t 0)))
           (bulk-rep (not (null (uarch-prop model :fast-bulk-rep (or has-y has-z))))))
      (list :max-vec-bits max-bits :bulk-rep-p bulk-rep :word-bits 64)))

  (defun idiom-strategy-supported-p (strategy caps op)
    (let ((max-vec (getf caps :max-vec-bits 0))
          (bulk-rep (getf caps :bulk-rep-p nil))
          (word-bits (getf caps :word-bits 64)))
      (case strategy
        (:wide-512 (>= max-vec 512))
        (:wide-256 (>= max-vec 256))
        (:wide-128 (>= max-vec 128))
        (:bulk-rep (and bulk-rep (member op '(:copy :fill))))
        (:word-64 (>= word-bits 64))
        (:scalar t)
        (otherwise nil))))

  (defun idiom-op-row (model class width fallback-class)
    "Resolve a normalized portcost op plist for CLASS at WIDTH on MODEL, falling back cleanly."
    (or (and (portcost-class-row model class width) (model-port-op model class width))
        (and (eq class :br) (portcost-class-row model :branch :x) (model-port-op model :branch :x))
        (and (member class '(:valu :vcmp :vmovmsk))
             (portcost-class-row model :vec-alu width) (model-port-op model :vec-alu width))
        (and (portcost-class-row model fallback-class width) (model-port-op model fallback-class width))
        (and (portcost-class-row model fallback-class :x) (model-port-op model fallback-class :x))
        (list :name class :lat 1.0d0 :tp 1.0d0 :uops 1.0d0 :ports nil)))

  (defun idiom-width-info (strategy)
    "Return (values width-bytes width-bits width-key unroll-candidates startup-cycles)."
    (case strategy
      (:wide-512 (values 64 512 :z '(1 2) 6.0d0))
      (:wide-256 (values 32 256 :y '(1 2) 4.0d0))
      (:wide-128 (values 16 128 :x '(1 2) 3.0d0))
      (:bulk-rep (values 64 256 :y '(1) 36.0d0))
      (:word-64  (values 8  64  :x '(1 2) 2.0d0))
      (otherwise (values 1  8   :x '(1)   1.0d0))))

  (defun idiom-build-kernel-ops (model op strategy unroll width-key)
    "Build the per-iteration portcost op list and uarch resource spec for (OP, STRATEGY, UNROLL)."
    (let ((ops nil) (loads 0) (stores 0) (int-defs 2) (vec-defs 0) (crossings nil))
      (flet ((add-op (cls fb &optional (w width-key))
               (push (idiom-op-row model cls w fb) ops)))
        (case op
          (:copy
           (dotimes (u unroll)
             (declare (ignore u))
             (add-op :vload :load width-key)
             (add-op :vstore :store width-key)
             (incf loads) (incf stores)
             (when (member strategy '(:wide-512 :wide-256 :wide-128)) (incf vec-defs)))
           (add-op :alu :alu :x)
           (add-op :alu :alu :x)
           (add-op :alu :alu :x)
           (add-op :br :br :x))
          (:fill
           (dotimes (u unroll)
             (declare (ignore u))
             (add-op :vstore :store width-key)
             (incf stores))
           (add-op :alu :alu :x)
           (add-op :alu :alu :x)
           (add-op :br :br :x))
          ((:scan-zero :scan-byte)
           (dotimes (u unroll)
             (declare (ignore u))
             (add-op :vload :load width-key)
             (incf loads)
             (cond
               ((member strategy '(:wide-512 :wide-256 :wide-128))
                (add-op :vcmp :valu width-key)
                (incf vec-defs))
               ((eq strategy :word-64)
                (add-op :alu :alu :x) (add-op :alu :alu :x) (add-op :alu :alu :x)
                (incf int-defs 3))
               (t
                (add-op :alu :alu :x) (incf int-defs))))
           (when (member strategy '(:wide-512 :wide-256 :wide-128))
             ;; Combine unrolled vector results in vector domain, then cross once to integer mask
             (when (> unroll 1) (add-op :valu :valu width-key) (incf vec-defs))
             (add-op :vmovmsk :valu width-key)
             (incf int-defs)
             (push '(:vec :int) crossings))
           (add-op :alu :alu :x)
           (add-op :br :br :x)))
        (let* ((op-list (nreverse ops))
               (uspec (list :uops (length op-list)
                            :int-defs int-defs
                            :vec-defs vec-defs
                            :loads loads
                            :stores stores
                            :int-live 4
                            :vec-live (if (member strategy '(:wide-512 :wide-256 :wide-128)) 2 0)
                            :crossings crossings
                            :crossing-kind :throughput)))
          (values op-list uspec)))))

  (defun idiom-port-cycles (model ops)
    "Compute per-iteration throughput cycles for OPS on MODEL via port-bottleneck-cycles,
     falling back to reciprocal-throughput sum / dispatch width when MODEL has no port table."
    (let ((p (port-bottleneck-cycles model ops :fuse t)))
      (if (numberp p)
          (float p 1.0d0)
          (let* ((disp (float (uarch-positive-int (uarch-prop model :dispatch nil) 4) 1.0d0))
                 (uops 0.0d0)
                 (tp-sum 0.0d0))
            (dolist (op ops)
              (incf uops (float (or (getf op :uops) 1.0d0) 1.0d0))
              (incf tp-sum (float (or (getf op :tp) 1.0d0) 1.0d0)))
            (max (/ uops disp) (/ tp-sum 2.0d0) 1.0d0)))))

  (defun idiom-cost-strategy (model op strategy &key (trip-bytes 1024))
    "Price (OP, STRATEGY) on MODEL using port-bottleneck-cycles + uarch-loop-penalty-cycles
     + uarch-wide-pipe-factor. Picks the lowest-cost unroll factor and returns a cost plist."
    (multiple-value-bind (wb wbits wkey unrolls startup) (idiom-width-info strategy)
      (let ((trip (max 1.0d0 (float trip-bytes 1.0d0)))
            (best nil))
        (dolist (u unrolls best)
          (let* ((bytes-per-iter (* wb u))
                 (base-cyc
                   (if (eq strategy :bulk-rep)
                       ;; bulk microcoded string engine: ~2.0 cycles per 64B cache line steady-state
                       (max 2.0d0 (idiom-port-cycles
                                    model (list (idiom-op-row model :load :x :load)
                                                (idiom-op-row model :store :x :store))))
                       (multiple-value-bind (ops uspec)
                           (idiom-build-kernel-ops model op strategy u wkey)
                         (let* ((pcyc (idiom-port-cycles model ops))
                                (eff (if (> wbits 256)
                                         (uarch-wide-effective-cycles model pcyc wbits :base-width 256)
                                         pcyc))
                                (pen (uarch-loop-penalty-cycles model uspec :unroll 1 :live-iters 2
                                                                :width-bits (min wbits 256))))
                           (+ eff pen)))))
                 (cpb (/ base-cyc (float bytes-per-iter 1.0d0)))
                 (total (+ startup (* trip cpb)))
                 (entry (list :strategy strategy :unroll u :width-bytes wb :width-bits wbits
                              :bytes-per-iter bytes-per-iter :iter-cycles base-cyc
                              :cycles-per-byte cpb :startup-cycles startup :total-cycles total)))
            (when (or (null best)
                      (< total (- (getf best :total-cycles) +idiom-eps+)))
              (setq best entry)))))))

  (defun idiom-select-strategy (model op &key caps (trip-bytes 1024))
    "Select the hardware-optimal strategy for OP on MODEL given CAPS (or inferred from MODEL)."
    (let* ((eff-caps (or caps (idiom-infer-caps model)))
           (cands nil)
           (best nil))
      (dolist (s *idiom-strategies*)
        (when (idiom-strategy-supported-p s eff-caps op)
          (let ((ev (idiom-cost-strategy model op s :trip-bytes trip-bytes)))
            (push ev cands)
            (when (or (null best)
                      (< (getf ev :total-cycles) (- (getf best :total-cycles) +idiom-eps+)))
              (setq best ev)))))
      (list :model model
            :op op
            :strategy (getf best :strategy)
            :unroll (getf best :unroll)
            :width-bytes (getf best :width-bytes)
            :width-bits (getf best :width-bits)
            :cycles-per-byte (getf best :cycles-per-byte)
            :startup-cycles (getf best :startup-cycles)
            :total-cycles (getf best :total-cycles)
            :candidates (nreverse cands))))

  (defun idiom-plan-loop (loop-ir model &key caps (trip-bytes 1024))
    "End-to-end declarative loop-idiom planner: formally recognize LOOP-IR (header+body or
     single-block self-loop) and select the hardware-optimal lowering strategy for MODEL."
    (multiple-value-bind (idiom reason)
        (if (getf loop-ir :insns)
            (idiom-recognize-self-loop loop-ir)
            (idiom-recognize loop-ir))
      (if idiom
          (let ((sel (idiom-select-strategy model (getf idiom :op) :caps caps :trip-bytes trip-bytes)))
            (append idiom (list :plan sel)))
          (values nil reason)))))
