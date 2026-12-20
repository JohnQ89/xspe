;;;; decompplan.lisp - discover SIMD decompression tiles from DEFINSN semantics and price loops.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Architecture-neutral planner in package :core (mirrors src/core/crypto/adlerplan.lisp):
;;;; inspects DEFINSN bodies for unaligned 128-bit/256-bit vector copy (:vec-ld16, :vec-st16,
;;;; :vec-ld32, :vec-st32), 16-byte table byte-shuffle (:vec-shuf16), and flag-free variable
;;;; 64-bit shifts (:var-shl64, :var-shr64), gates forms by model features and cost tables
;;;; (src/core/model.lisp, src/core/cost.lisp), and chooses loop alignment/padding via
;;;; CORE:CHOOSE-LOOP-PLAN.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(decomp-tiles decomp-plan))

  (defun decomp-norm-feature (f)
    (let* ((s (string-downcase (if (symbolp f) (symbol-name f) (string f))))
           (out (copy-seq s)))
      (dotimes (i (length out) out)
        (when (char= (char out i) #\-)
          (setf (char out i) #\.)))))

  (defun decomp-feature-allowed-p (req features aliases)
    (let* ((aliased (cdr (assoc req aliases :test #'same-name-p)))
           (cand1 (decomp-norm-feature req))
           (cand2 (and aliased (decomp-norm-feature aliased))))
      (some (lambda (feat)
              (let ((nf (decomp-norm-feature feat)))
                (or (string= nf cand1) (and cand2 (string= nf cand2)))))
            features)))

  (defun decomp-form-authorized-p (insn props)
    (let* ((gate (and props (getf props :requires-key)))
           (features (and props (getf props :features)))
           (aliases (and props (getf props :feature-aliases)))
           (facts (insn-props insn))
           (req-list (or (and gate (getf facts gate))
                         (let ((feat (getf facts :feature)))
                           (and feat (if (consp feat) feat (list feat)))))))
      (and (not (getf facts :absent))
           (not (getf facts :unread))
           (or (null req-list)
               (null props)
               (eq features :all)
               (every (lambda (r) (decomp-feature-allowed-p r features aliases)) req-list)))))

  (defun decomp-sym-eq (x name)
    (and (symbolp x) (string-equal (symbol-name x) name)))

  (defun decomp-has-mask-operand-p (insn)
    (some (lambda (op)
            (and (consp op)
                 (or (eq (second op) :mask)
                     (decomp-sym-eq (third op) "MASK"))))
          (insn-operands insn)))

  (defun decomp-safe-expand (form depth)
    "Expand safe literal-parameterized ISA wrapper macros up to DEPTH levels."
    (if (or (<= depth 0) (not (consp form)))
        form
        (let* ((op (car form))
               (pkg (and (symbolp op) (symbol-package op))))
          (if (and pkg
                   (not (eq pkg (find-package :core)))
                   (not (eq pkg (find-package :common-lisp)))
                   (macro-function op)
                   (= (length form) 2)
                   (or (null (second form)) (eq (second form) t) (integerp (second form))))
              (decomp-safe-expand (macroexpand-1 form) (- depth 1))
              form))))

  (defun decomp-tree-some (pred form &optional (depth 4))
    (let ((f (decomp-safe-expand form depth)))
      (cond ((funcall pred f) t)
            ((not (consp f)) nil)
            (t (some (lambda (sub) (decomp-tree-some pred sub depth)) f)))))

  (defun decomp-match-shuf16-p (insn)
    "True when INSN performs a 16-byte (128-bit) byte-table permutation with out-of-range zeroing."
    (let* ((facts (insn-props insn))
           (vlen (getf facts :vlen))
           (ops (insn-operands insn))
           (body (insn-body insn)))
      (and (not (decomp-has-mask-operand-p insn))
           (or (null vlen) (eql vlen 128))
           (or
             ;; Pattern A: explicit 16-lane byte permute checking high-bit zeroing and (logand _ 15) index
             (and (consp ops)
                  (>= (length ops) 2)
                  (decomp-tree-some
                    (lambda (f)
                      (and (consp f) (eq (car f) 'if) (= (length f) 4)
                           (decomp-tree-some
                             (lambda (c) (and (consp c) (eq (car c) 'logand) (eql (third c) 128)))
                             (second f))
                           (decomp-tree-some
                             (lambda (th)
                               (and (consp th) (eq (car th) 'dpb) (eql (second th) 0)))
                             (third f))
                           (decomp-tree-some
                             (lambda (el)
                               (and (consp el) (eq (car el) 'logand) (eql (third el) 15)))
                             (fourth f))))
                    body 2))
             ;; Pattern B: table-lookup vector map (if (< idx (* 16 ...)) (el 8 ... (logand idx 15)) 0)
             ;; or constant 16-byte bound (if (< idx 16) (el 8 ... (logand idx 15)) 0)
             (decomp-tree-some
               (lambda (f)
                 (and (consp f) (eq (car f) 'if) (= (length f) 4)
                      (eql (fourth f) 0)
                      (decomp-tree-some
                        (lambda (c)
                          (and (consp c)
                               (or (and (eq (car c) '*) (eql (second c) 16))
                                   (and (eq (car c) '<) (eql (third c) 16)))))
                        (second f) 2)
                      (decomp-tree-some
                        (lambda (th)
                          (and (consp th) (decomp-sym-eq (car th) "EL") (eql (second th) 8)))
                        (third f) 2)))
               body 3)))))

  (defun decomp-match-unaligned-vecmov-kind (insn)
    "Classify INSN as :vec-ld16, :vec-st16, :vec-ld32, :vec-st32 if it is an unaligned vector load/store."
    (let* ((facts (insn-props insn))
           (vlen (getf facts :vlen))
           (align (getf facts :align))
           (ops (insn-operands insn))
           (body (insn-body insn)))
      (when (and (null align)
                 (not (decomp-has-mask-operand-p insn))
                 (consp ops) (= (length ops) 2)
                 (member vlen '(128 256))
                 ;; Plain whole-vector copy: (setq dest (dpb src (byte W 0) dest))
                 (consp body) (= (length body) 1)
                 (let ((stmt (car body)))
                   (and (consp stmt) (eq (car stmt) 'setq)
                        (symbolp (second stmt))
                        (consp (third stmt)) (eq (car (third stmt)) 'dpb)
                        (symbolp (second (third stmt)))
                        (consp (third (third stmt)))
                        (eq (car (third (third stmt))) 'byte)
                        (eql (second (third (third stmt))) vlen)
                        (eql (third (third (third stmt))) 0))))
        (let* ((op0 (first ops))
               (op1 (second ops))
               (mem0 (member :mem op0))
               (mem1 (member :mem op1)))
          (cond
            ((and (decomp-sym-eq (third op0) "VEC") (eql (fourth op0) vlen) (member :w op0)
                  (decomp-sym-eq (third op1) "VEC") (eql (fourth op1) vlen) mem1 (eql (cadr mem1) vlen))
             (if (= vlen 256) :vec-ld32 :vec-ld16))
            ((and (decomp-sym-eq (third op0) "VEC") (eql (fourth op0) vlen) (member :w op0) mem0 (eql (cadr mem0) vlen)
                  (decomp-sym-eq (third op1) "VEC") (eql (fourth op1) vlen) (member :r op1))
             (if (= vlen 256) :vec-st32 :vec-st16)))))))

  (defun decomp-match-var-shift64-kind (insn)
    "Classify flag-free 3-operand 64-bit variable shift forms (:var-shl64 / :var-shr64)."
    (let* ((ops (insn-operands insn))
           (body (insn-body insn)))
      (when (and (consp ops) (= (length ops) 3)
                 (every (lambda (o) (and (consp o) (decomp-sym-eq (third o) "GPR") (eql (fourth o) 64))) ops)
                 (member :w (first ops))
                 (not (member :rw (first ops)))
                 ;; Must not touch flags (flag-free shift)
                 (not (decomp-tree-some
                        (lambda (f) (and (symbolp f)
                                         (or (decomp-sym-eq f "CF")
                                             (decomp-sym-eq f "ZF")
                                             (decomp-sym-eq f "SF"))))
                        body 1)))
        (when (and (decomp-tree-some
                     (lambda (c) (and (consp c) (eq (car c) 'logand) (eql (third c) 63)))
                     body 2)
                   (not (decomp-tree-some
                          (lambda (f) (and (consp f) (eq (car f) 'sext)))
                          body 2)))
          (cond
            ((decomp-tree-some
               (lambda (f)
                 (and (consp f) (eq (car f) 'ash) (= (length f) 3)
                      (consp (third f)) (eq (car (third f)) '-)))
               body 2)
             :var-shr64)
            ((decomp-tree-some
               (lambda (f)
                 (and (consp f) (eq (car f) 'ash) (= (length f) 3)
                      (not (and (consp (third f)) (eq (car (third f)) '-)))))
               body 2)
             :var-shl64))))))

  (defun decomp-match-var-bzhi64-p (insn)
    "True when INSN is a 3-operand 64-bit variable low-bits mask: (dpb 0 (byte (- 64 n) n) dest)."
    (let* ((ops (insn-operands insn))
           (body (insn-body insn)))
      (and (consp ops) (= (length ops) 3)
           (every (lambda (o) (and (consp o) (decomp-sym-eq (third o) "GPR") (eql (fourth o) 64))) ops)
           (member :w (first ops))
           (not (member :rw (first ops)))
           (decomp-tree-some
             (lambda (f)
               (and (consp f) (eq (car f) 'dpb) (eql (second f) 0)
                    (consp (third f)) (eq (car (third f)) 'byte)
                    (consp (second (third f))) (eq (car (second (third f))) '-)
                    (eql (second (second (third f))) 64)))
             body 2))))

  (defun decomp-resolve-price (model kind props)
    (let* ((width (if (member kind '(:vec-ld32 :vec-st32)) :y :x))
           (class (case kind
                    ((:vec-shuf16) :vperm)
                    ((:vec-ld16 :vec-ld32) :vld)
                    ((:vec-st16 :vec-st32) :vst)
                    (t :alu)))
           (cm (and model (find-cost-model model nil)))
           (entry (and cm (or (cost-class-entry model class width)
                              (cost-class-entry model :valu width)))))
      (if entry
          (list (cost-lat entry) (cost-rtp entry) (cost-uops entry))
          (let* ((pclasses (and props (getf props :port-classes)))
                 (row (or (assoc :vec-alu pclasses) (assoc :alu pclasses))))
            (if (and row (>= (length row) 4)
                     (numberp (second row)) (numberp (third row)) (numberp (fourth row)))
                (list (second row) (third row) (fourth row))
                (list 1.0 1.0 1))))))

  (defun decomp-form-vex-p (insn)
    (let ((opc (getf (insn-props insn) :opcode)))
      (and (stringp opc) (>= (length opc) 3) (string-equal (subseq opc 0 3) "VEX"))))

  (defun decomp-form-evex-p (insn)
    (let ((opc (getf (insn-props insn) :opcode)))
      (and (stringp opc) (>= (length opc) 4) (string-equal (subseq opc 0 4) "EVEX"))))

  (defun decomp-tiles (isa-sym &optional model-sym)
    "Discover authorized decompression vector/shift tiles on ISA-SYM for MODEL-SYM."
    (let ((props (and model-sym (find-model model-sym)))
          (out nil))
      (when (or (null props) (same-name-p isa-sym (getf props :family)))
        (dolist (insn (isa-insn-list isa-sym))
          (when (decomp-form-authorized-p insn props)
            (let ((name (insn-name insn))
                  (vex-p (decomp-form-vex-p insn))
                  (evex-p (decomp-form-evex-p insn)))
              (unless evex-p
                (when (decomp-match-shuf16-p insn)
                  (let ((p (decomp-resolve-price model-sym :vec-shuf16 props))
                        (nb (or (isa-insn-bytes isa-sym name) 4)))
                    (push (list :kind :vec-shuf16 :form name :vex vex-p
                                :bytes nb :lat (first p) :rtp (second p) :uops (third p)
                                :cost (+ (float (second p)) (* 0.01 nb)))
                          out)))
                (let ((mk (decomp-match-unaligned-vecmov-kind insn)))
                  (when mk
                    (let ((p (decomp-resolve-price model-sym mk props))
                          (nb (or (isa-insn-bytes isa-sym name) 4)))
                      (push (list :kind mk :form name :vex vex-p
                                  :bytes nb :lat (first p) :rtp (second p) :uops (third p)
                                  :cost (+ (float (second p)) (* 0.01 nb)))
                            out))))
                (let ((sk (decomp-match-var-shift64-kind insn)))
                  (when sk
                    (let ((p (decomp-resolve-price model-sym sk props))
                          (nb (or (isa-insn-bytes isa-sym name) 4)))
                      (push (list :kind sk :form name :vex vex-p
                                  :bytes nb :lat (first p) :rtp (second p) :uops (third p)
                                  :cost (+ (float (second p)) (* 0.01 nb)))
                            out))))
                (when (decomp-match-var-bzhi64-p insn)
                  (let ((p (decomp-resolve-price model-sym :var-bzhi64 props))
                        (nb (or (isa-insn-bytes isa-sym name) 4)))
                    (push (list :kind :var-bzhi64 :form name :vex vex-p
                                :bytes nb :lat (first p) :rtp (second p) :uops (third p)
                                :cost (+ (float (second p)) (* 0.01 nb)))
                          out))))))))
      (nreverse out)))

  (defun decomp-pick-tile (tiles kind &key prefer-vex)
    (let ((cands (remove-if-not (lambda (entry) (eq (getf entry :kind) kind)) tiles)))
      (when cands
        (let ((pref (if prefer-vex
                        (or (remove-if-not (lambda (e) (getf e :vex)) cands) cands)
                        (or (remove-if (lambda (e) (getf e :vex)) cands) cands))))
          (car (sort (copy-list pref) #'< :key (lambda (e) (getf e :cost))))))))

  (defun decomp-plan (isa-sym model-sym &key prefer)
    "Build a host decompression kernel plan on ISA-SYM / MODEL-SYM from discovered DEFINSN tiles.
     PREFER may be :vex, :legacy, or NIL (auto-select best authorized tier)."
    (let* ((tiles (decomp-tiles isa-sym model-sym))
           (props (find-model model-sym))
           (layout (or (getf props :ctr-layout)
                       '(:gpr-budget 8 :vector-budget 8 :branch-bytes 4)))
           (vex-shuf (decomp-pick-tile tiles :vec-shuf16 :prefer-vex t))
           (leg-shuf (decomp-pick-tile tiles :vec-shuf16 :prefer-vex nil))
           (has-vex (and vex-shuf (getf vex-shuf :vex)
                         (let ((ld (decomp-pick-tile tiles :vec-ld16 :prefer-vex t)))
                           (and ld (getf ld :vex)))))
           (use-vex (cond ((eq prefer :legacy) nil)
                          ((eq prefer :vex) has-vex)
                          (t has-vex)))
           (shuf (if use-vex vex-shuf leg-shuf))
           (ld16 (decomp-pick-tile tiles :vec-ld16 :prefer-vex use-vex))
           (st16 (decomp-pick-tile tiles :vec-st16 :prefer-vex use-vex))
           (ld32 (and use-vex (decomp-pick-tile tiles :vec-ld32 :prefer-vex t)))
           (st32 (and use-vex (decomp-pick-tile tiles :vec-st32 :prefer-vex t)))
           (shl64 (decomp-pick-tile tiles :var-shl64 :prefer-vex t))
           (shr64 (decomp-pick-tile tiles :var-shr64 :prefer-vex t))
           (bzhi64 (decomp-pick-tile tiles :var-bzhi64 :prefer-vex t))
           (strat (when shuf
                    (list :kind (if use-vex :simd-vex :simd-128)
                          :shuf-form (getf shuf :form)
                          :ld16-form (and ld16 (getf ld16 :form))
                          :st16-form (and st16 (getf st16 :form))
                          :ld32-form (and ld32 (getf ld32 :form))
                          :st32-form (and st32 (getf st32 :form))
                          :shl64-form (and shl64 (getf shl64 :form))
                          :shr64-form (and shr64 (getf shr64 :form))
                          :bzhi64-form (and bzhi64 (getf bzhi64 :form))
                          :use-vex (not (null use-vex))
                          :use-bmi2 (and shl64 shr64 bzhi64 t))))
           (pad 0))
      (when strat
        (let ((kern (append (list :strategy strat
                                  :vectors 2
                                  :data-bytes 16
                                  :ops 1
                                  :latency (float (getf shuf :lat 1.0))
                                  :rtp (float (getf shuf :rtp 1.0))
                                  :bytes 48
                                  :uops 6)
                            layout)))
          (multiple-value-bind (k p _s _c) (choose-loop-plan model-sym (list kern))
            (declare (ignore _s _c))
            (when (and k (integerp p)) (setq pad p)))))
      (list :isa isa-sym
            :model model-sym
            :tiles tiles
            :strategy strat
            :pad pad
            :loop-align 16))))
