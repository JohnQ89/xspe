;;;; adlerplan.lisp - discover SIMD Adler-32 tiles from DEFINSN semantics and price loops.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Architecture-neutral planner in package :core (mirrors src/core/crypto/crcplan.lisp):
;;;; inspects DEFINSN bodies for byte-sum / weighted byte-dot-product vector primitives
;;;; (:sad-u8, :dot-u8, :madd-u8s8, :madd-s16, :pad-u8, :mlal-u8), gates forms by model
;;;; features and cost tables (src/core/model.lisp, src/core/cost.lisp), and picks the
;;;; lowest-cost strategy, unroll width, and backedge padding via CORE:CHOOSE-LOOP-PLAN.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(adler-tiles adler-plan))

  (defun adler-norm-feature (f)
    (let* ((s (string-downcase (if (symbolp f) (symbol-name f) (string f))))
           (out (copy-seq s)))
      (dotimes (i (length out) out)
        (when (char= (char out i) #\-)
          (setf (char out i) #\.)))))

  (defun adler-feature-allowed-p (req features aliases)
    (let* ((aliased (cdr (assoc req aliases :test #'same-name-p)))
           (cand1 (adler-norm-feature req))
           (cand2 (and aliased (adler-norm-feature aliased))))
      (some (lambda (feat)
              (let ((nf (adler-norm-feature feat)))
                (or (string= nf cand1) (and cand2 (string= nf cand2)))))
            features)))

  (defun adler-has-imm-operand-p (insn)
    (some (lambda (op)
            (and (consp op)
                 (or (eq (second op) :imm)
                     (eq (third op) 'imm))))
          (insn-operands insn)))

  (defun adler-vec-lanes (insn)
    "Return vector lane count in 128-bit units (1, 2, 4), or NIL if narrower than 128 bits."
    (let* ((facts (insn-props insn))
           (vlen (getf facts :vlen))
           (ops (insn-operands insn)))
      (cond
        ((and (integerp vlen) (>= vlen 128) (= (mod vlen 128) 0))
         (floor vlen 128))
        ((and (integerp vlen) (< vlen 128))
         nil)
        ((consp ops)
         ;; Operand-described ISA without :vlen: require >= 128-bit vector operand.
         (let ((w 0))
           (dolist (op ops)
             (when (and (consp op) (eq (third op) 'vec) (integerp (fourth op)))
               (setq w (max w (fourth op)))))
           (when (and (>= w 128) (= (mod w 128) 0))
             (floor w 128))))
        ;; Field-described fixed-width SIMD ISA (128-bit vectors).
        (t 1))))

  (defun adler-sym-eq (x name)
    (and (symbolp x) (string-equal (symbol-name x) name)))

  (defun adler-u8-slice-p (form)
    "True when FORM extracts an unsigned 8-bit lane via (wrap 8 ...) or (bit-field ... off 8)."
    (and (consp form)
         (or (and (eq (car form) 'wrap) (eql (second form) 8))
             (and (eq (car form) 'bit-field) (eql (fourth form) 8))
             (and (adler-sym-eq (car form) "INT-OF")
                  (eql (second form) 8)
                  (eql (fourth form) 1)
                  (consp (third form))
                  (eq (car (third form)) 'bit-field)
                  (eql (fourth (third form)) 8)))))

  (defun adler-s8-slice-p (form)
    "True when FORM sign-extends an 8-bit lane via (sext 8 <u8-slice>)."
    (and (consp form)
         (eq (car form) 'sext)
         (eql (second form) 8)
         (adler-u8-slice-p (third form))))

  (defun adler-s16-slice-p (form)
    "True when FORM sign-extends a 16-bit lane via (sext 16 (wrap 16 ... | bit-field ... 16))."
    (and (consp form)
         (eq (car form) 'sext)
         (eql (second form) 16)
         (consp (third form))
         (or (and (eq (car (third form)) 'wrap) (eql (second (third form)) 16))
             (and (eq (car (third form)) 'bit-field) (eql (fourth (third form)) 16)))))

  (defun adler-u8-s8-prod-p (form)
    "True when FORM is (* <u8-slice> <s8-slice>) in either operand order."
    (and (consp form) (eq (car form) '*) (= (length form) 3)
         (or (and (adler-u8-slice-p (second form)) (adler-s8-slice-p (third form)))
             (and (adler-s8-slice-p (second form)) (adler-u8-slice-p (third form))))))

  (defun adler-u8-u8-prod-p (form)
    "True when FORM is (* <u8-slice> <u8-slice>)."
    (and (consp form) (eq (car form) '*) (= (length form) 3)
         (adler-u8-slice-p (second form))
         (adler-u8-slice-p (third form))))

  (defun adler-s16-s16-prod-p (form)
    "True when FORM is (* <s16-slice> <s16-slice>)."
    (and (consp form) (eq (car form) '*) (= (length form) 3)
         (adler-s16-slice-p (second form))
         (adler-s16-slice-p (third form))))

  (defun adler-safe-wrapper-macro-p (form)
    "True when FORM calls a non-core, non-CL parameterized ISA wrapper macro safe to macroexpand-1."
    (and (consp form)
         (symbolp (car form))
         (>= (length form) 3)
         (let* ((op (car form))
                (pkg (symbol-package op))
                (a1 (second form)))
           (and pkg
                (not (eq pkg (find-package :core)))
                (not (eq pkg (find-package :common-lisp)))
                (macro-function op)
                ;; Only expand parameterized lane/width wrappers whose first argument is
                ;; a literal integer or literal integer list (e.g. width/signedness selector).
                (or (integerp a1)
                    (and (consp a1) (every #'integerp a1)))
                ;; Stop before lane-loop expansion macros (which take binding lists).
                (not (and (consp (cddr form))
                          (consp (third form)) (consp (car (third form)))))))))

  (defun adler-walk-form (form depth fn)
    (when (and (consp form) (< depth 8))
      (unless (eq (car form) 'quote)
        (funcall fn form)
        (when (adler-safe-wrapper-macro-p form)
          (let ((exp (macroexpand-1 form)))
            (when (and exp (not (eq exp form)))
              (adler-walk-form exp (+ depth 1) fn))))
        (dolist (sub (cdr form))
          (adler-walk-form sub depth fn)))))

  (defun adler-insn-classify (insn)
    "Classify INSN's DEFINSN semantic body into one of:
       :sad-u8, :dot-u8, :madd-u8s8, :madd-s16, :pad-u8, :mlal-u8, or NIL."
    (when (adler-has-imm-operand-p insn)
      (return-from adler-insn-classify nil))
    (let ((has-saturate nil)
          (has-sad-diff nil)
          (has-dpb-u16 nil)
          (has-dpb-u32 nil)
          (has-madd-u8s8 nil)
          (has-madd-s16 nil)
          (u8s8-prods 0)
          (has-dot4-u8 nil)
          (has-pad-u8 nil)
          (has-mlal-u8 nil))
      (dolist (f (insn-body insn))
        (adler-walk-form f 0
          (lambda (node)
            (let ((head (car node)))
              (when (eq head 'saturate)
                (setq has-saturate t)
                ;; VPMADDUBSW / PMADDUBSW: (saturate -32768 32767 (+ <u8*s8> <u8*s8>))
                (when (and (eql (second node) -32768)
                           (eql (third node) 32767)
                           (consp (fourth node))
                           (eq (car (fourth node)) '+)
                           (= (length (fourth node)) 3)
                           (or (and (adler-u8-s8-prod-p (second (fourth node)))
                                    (adler-u8-s8-prod-p (third (fourth node))))
                               ;; Let-bound p0, p1 variant (512-bit form)
                               (and (symbolp (second (fourth node)))
                                    (symbolp (third (fourth node)))
                                    (>= u8s8-prods 2))))
                  (setq has-madd-u8s8 t)))
              ;; Byte SAD term: (abs (- <u8-slice> <u8-slice>))
              (when (and (eq head 'abs)
                         (consp (second node))
                         (eq (car (second node)) '-)
                         (adler-u8-slice-p (second (second node)))
                         (adler-u8-slice-p (third (second node))))
                (setq has-sad-diff t))
              ;; Track byte*signed-byte products for dot4 / maddubsw
              (when (adler-u8-s8-prod-p node)
                (incf u8s8-prods))
              ;; (dpb ... (byte 16 ...)) / (dpb ... (byte 32 ...))
              (when (and (eq head 'dpb) (consp (third node)) (eq (car (third node)) 'byte))
                (when (eql (second (third node)) 16) (setq has-dpb-u16 t))
                (when (eql (second (third node)) 32) (setq has-dpb-u32 t)))
              ;; PMADDWD / VPMADDWD: (+ <s16*s16> <s16*s16>)
              (when (and (eq head '+) (= (length node) 3)
                         (adler-s16-s16-prod-p (second node))
                         (adler-s16-s16-prod-p (third node)))
                (setq has-madd-s16 t))
              ;; 4-way unsigned byte dot-product accumulate: (+ z p0 p1 p2 p3)
              (when (and (eq head '+) (= (length node) 6)
                         (symbolp (second node))
                         (every #'adler-u8-u8-prod-p (cddr node)))
                (setq has-dot4-u8 t))
              ;; Widening unsigned pairwise add-accumulate:
              ;; (+ z (int-of esize (el esize a (* 2 e)) 1) (int-of esize (el esize a (+ (* 2 e) 1)) 1))
              (when (and (eq head '+) (= (length node) 4)
                         (symbolp (second node))
                         (consp (third node)) (adler-sym-eq (car (third node)) "INT-OF")
                         (eql (fourth (third node)) 1)
                         (consp (third (third node))) (adler-sym-eq (car (third (third node))) "EL")
                         (consp (fourth node)) (adler-sym-eq (car (fourth node)) "INT-OF")
                         (eql (fourth (fourth node)) 1)
                         (consp (third (fourth node))) (adler-sym-eq (car (third (fourth node))) "EL"))
                (setq has-pad-u8 t))
              ;; Widening unsigned vector multiply-accumulate:
              ;; (vlong esize ((x rn :part) (y rm :part) (z rd :wide)) (+ z (* (int-of esize x 1) (int-of esize y 1))))
              (when (and (adler-sym-eq head "VLONG")
                         (= (length node) 4)
                         (consp (third node))
                         (= (length (third node)) 3)
                         (every (lambda (b) (and (consp b) (= (length b) 3))) (third node))
                         (eq (third (first (third node))) :part)
                         (eq (third (second (third node))) :part)
                         (eq (third (third (third node))) :wide)
                         (consp (fourth node)) (eq (car (fourth node)) '+)
                         (= (length (fourth node)) 3)
                         (symbolp (second (fourth node)))
                         (consp (third (fourth node))) (eq (car (third (fourth node))) '*)
                         (consp (second (third (fourth node))))
                         (adler-sym-eq (car (second (third (fourth node)))) "INT-OF")
                         (eql (fourth (second (third (fourth node)))) 1)
                         (consp (third (third (fourth node))))
                         (adler-sym-eq (car (third (third (fourth node)))) "INT-OF")
                         (eql (fourth (third (third (fourth node)))) 1))
                (setq has-mlal-u8 t))))))
      ;; Also check 512-bit VPMADDWD with let-bound p0, p1:
      ;; (+ p0 p1) inside (dpb (wrap 32 (+ p0 p1)) (byte 32 off) out) when body has >= 2 s16*s16 prods.
      (unless has-madd-s16
        (let ((s16-prods 0))
          (dolist (f (insn-body insn))
            (adler-walk-form f 0 (lambda (node) (when (adler-s16-s16-prod-p node) (incf s16-prods)))))
          (when (and (not has-saturate) (>= s16-prods 2) has-dpb-u32)
            (setq has-madd-s16 t))))
      (cond
        ((and has-sad-diff has-dpb-u16 (not has-saturate)) :sad-u8)
        ((and (not has-saturate)
              (or has-dot4-u8 (and (>= u8s8-prods 4) has-dpb-u32)))
         :dot-u8)
        (has-madd-u8s8 :madd-u8s8)
        (has-madd-s16 :madd-s16)
        (has-pad-u8 :pad-u8)
        (has-mlal-u8 :mlal-u8)
        (t nil))))

  (defun adler-resolve-price (model kind lanes props)
    "Resolve (lat rtp uops) for Adler-32 tile KIND at LANES (1, 2, 4) under MODEL."
    (let* ((width (case lanes (4 :z) (2 :y) (t :x)))
           (class (case kind
                    (:sad-u8 :vsad)
                    ((:dot-u8 :madd-u8s8 :madd-s16 :mlal-u8) :vmul)
                    (t :valu)))
           (cm (find-cost-model model nil))
           (entry (and cm (or (cost-class-entry model class width)
                              (cost-class-entry model :valu width)))))
      (cond
        (entry
         (list (cost-lat entry) (cost-rtp entry) (cost-uops entry)))
        (t
         ;; Fall back to model :port-classes (:vec-alu) when no separate cost-model table exists.
         (let* ((pclasses (getf props :port-classes))
                (row (or (assoc :vec-alu pclasses)
                         (assoc :alu pclasses))))
           (when (and row (>= (length row) 4)
                      (numberp (second row)) (numberp (third row)) (numberp (fourth row)))
             (list (second row) (third row) (fourth row))))))))

  (defun adler-tile-better-p (cand cur)
    "Prefer fewer required features (broader host compatibility), then shorter encoding."
    (let ((cf (getf cand :nfeats 0))
          (ef (getf cur :nfeats 0)))
      (or (< cf ef)
          (and (= cf ef) (< (getf cand :bytes 99) (getf cur :bytes 99))))))

  (defun adler-tiles (target model)
    "Priced SIMD Adler-32 instruction forms discovered from TARGET's DEFINSN semantics under MODEL."
    (let* ((props (find-model model))
           (gate (getf props :requires-key))
           (features (getf props :features))
           (aliases (getf props :feature-aliases))
           (best (make-hash-table :test 'equal))
           (out nil))
      (when (same-name-p target (getf props :family))
        (dolist (insn (isa-insn-list target))
          (let* ((facts (insn-props insn))
                 (lanes (and (not (getf facts :absent))
                             (not (getf facts :unread))
                             (adler-vec-lanes insn)))
                 (kind (and lanes (adler-insn-classify insn)))
                 (req-list (and kind
                                (or (and gate (getf facts gate))
                                    (let ((feat (getf facts :feature)))
                                      (and feat (if (consp feat) feat (list feat))))))))
            (when (and kind
                       (or (null req-list)
                           (eq features :all)
                           (every (lambda (req) (adler-feature-allowed-p req features aliases))
                                  req-list)))
              (let* ((name (insn-name insn))
                     (bytes (isa-insn-bytes target name))
                     (price (adler-resolve-price model kind lanes props)))
                (when (and bytes (plusp bytes) price (= (length price) 3)
                           (every #'numberp price))
                  (let* ((key (cons kind lanes))
                         (tile (list :kind kind :form name :lanes lanes :bits (* 128 lanes)
                                     :nfeats (length req-list)
                                     :bytes bytes :lat (first price) :rtp (second price) :uops (third price)))
                         (prev (gethash key best)))
                    (when (or (null prev) (adler-tile-better-p tile prev))
                      (setf (gethash key best) tile)))))))))
      (maphash (lambda (k v) (declare (ignore k)) (push v out)) best)
      (sort out (lambda (a b)
                  (if (/= (getf a :lanes) (getf b :lanes))
                      (> (getf a :lanes) (getf b :lanes))
                      (string< (symbol-name (getf a :kind)) (symbol-name (getf b :kind))))))))

  (defun adler-find-tile (tiles kind lanes)
    (find-if (lambda (tile)
               (and (eq (getf tile :kind) kind)
                    (= (getf tile :lanes) lanes)))
             tiles))

  (defun adler-dot-kernel (layout dot-tile sad-tile)
    "Build a CHOOSE-LOOP-PLAN descriptor for a dot-product Adler-32 loop (16*LANES bytes/iter)."
    (let* ((lanes (getf dot-tile :lanes))
           (dot-lat (float (getf dot-tile :lat)))
           (dot-rtp (float (getf dot-tile :rtp)))
           (dot-uops (getf dot-tile :uops))
           (s1-rtp (float (if sad-tile (getf sad-tile :rtp) dot-rtp)))
           (s1-uops (if sad-tile (+ (getf sad-tile :uops) 1) dot-uops))
           (vbudget (if (and (= lanes 4) sad-tile)
                        8
                        (min 4 (max 2 (floor (getf layout :vector-budget 8) 3)))))
           (strat (list :kind :dot-u8 :form (getf dot-tile :form)
                        :sad-form (and sad-tile (getf sad-tile :form))
                        :lanes lanes :bits (* 128 lanes))))
      (append (list :strategy strat
                    :vectors 2
                    :vector-budget (* 2 vbudget)
                    :data-bytes (* 16 lanes)
                    :ops 1
                    ;; Dot-product accumulator carries dot-lat latency per stream; 4 streams hide it.
                    :latency (/ dot-lat (float lanes))
                    :rtp (/ (+ dot-rtp s1-rtp 0.5) (float lanes))
                    :bytes (+ (getf dot-tile :bytes) (if sad-tile (getf sad-tile :bytes) (getf dot-tile :bytes)) 16)
                    :uops (+ dot-uops s1-uops 3))
              layout)))

  (defun adler-madd-kernel (layout sad-tile madd-tile maddwd-tile)
    "Build a CHOOSE-LOOP-PLAN descriptor for a SAD + MADDUBSW + MADDWD Adler-32 loop."
    (let* ((lanes (getf madd-tile :lanes))
           (sad-rtp (float (getf sad-tile :rtp)))
           (m1-rtp (float (getf madd-tile :rtp)))
           (m2-rtp (float (getf maddwd-tile :rtp)))
           (tot-uops (+ (getf sad-tile :uops) (getf madd-tile :uops) (getf maddwd-tile :uops) 4))
           (vbudget (min 4 (max 2 (floor (getf layout :vector-budget 8) 3))))
           (strat (list :kind :madd-u8 :form (getf madd-tile :form)
                        :sad-form (getf sad-tile :form)
                        :maddwd-form (getf maddwd-tile :form)
                        :lanes lanes :bits (* 128 lanes))))
      (append (list :strategy strat
                    :vectors 2
                    :vector-budget (* 2 vbudget)
                    :data-bytes (* 16 lanes)
                    :ops 1
                    :latency (/ 1.0 (float lanes))
                    :rtp (/ (+ sad-rtp m1-rtp m2-rtp 1.0) (float lanes))
                    :bytes (+ (getf sad-tile :bytes) (getf madd-tile :bytes) (getf maddwd-tile :bytes) 20)
                    :uops tot-uops)
              layout)))

  (defun adler-widening-kernel (layout pad-tile mlal-tile)
    "Build a CHOOSE-LOOP-PLAN descriptor for a column-sum widening Adler-32 loop
     (zero multiplies in inner loop; widening multiply-accumulate amortized once per chunk)."
    (let* ((pad-rtp (float (getf pad-tile :rtp)))
           (vbudget (min 4 (max 2 (floor (getf layout :vector-budget 8) 3))))
           (strat (list :kind :widening-u8 :form (getf mlal-tile :form)
                        :pad-form (getf pad-tile :form)
                        :lanes 1 :bits 128)))
      (append (list :strategy strat
                    :vectors 2
                    :vector-budget (* 2 vbudget)
                    :data-bytes 16
                    :ops 1
                    :latency 2.0
                    :rtp (+ (* 3.0 pad-rtp) 1.0)
                    :bytes (+ (* 4 (getf pad-tile :bytes)) 12)
                    :uops 6)
              layout)))

  (defun adler-sw-kernel (layout model)
    "Software 8-byte parallel Adler-32 fallback descriptor (16 bytes per iteration)."
    (let ((load-lat (max 1 (model-prop model :load-use-latency))))
      (append (list :strategy :sw-par8
                    :gprs 4
                    :gpr-budget (max 4 (getf layout :gpr-budget 4))
                    :data-bytes 16
                    :ops 16
                    :latency (float load-lat)
                    :rtp 1.0
                    :bytes 72
                    :uops 36)
              layout)))

  (defun adler-prefer-matches-p (prefer kind lanes)
    (or (null prefer)
        (and (eq prefer :dot-512) (eq kind :dot-u8) (= lanes 4))
        (and (eq prefer :dot-256) (eq kind :dot-u8) (= lanes 2))
        (and (eq prefer :dot-128) (eq kind :dot-u8) (= lanes 1))
        (and (eq prefer :madd-512) (eq kind :madd-u8) (= lanes 4))
        (and (eq prefer :madd-256) (eq kind :madd-u8) (= lanes 2))
        (and (eq prefer :madd-128) (eq kind :madd-u8) (= lanes 1))
        (and (eq prefer :widening-128) (eq kind :widening-u8) (= lanes 1))))

  (defun adler-plan (target model &key (offset 0) prefer)
    "Select an Adler-32 SIMD kernel plan under TARGET and MODEL.
     Returns a plist with :width, :pad, :cost, :lanes, :advance-bytes, :tail, :kernel, or NIL."
    (let* ((tiles (adler-tiles target model))
           (props (find-model model))
           (layout (list* :offset offset (or (getf props :ctr-layout)
                                             '(:gpr-budget 8 :vector-budget 12 :branch-bytes 4))))
           (kernels nil))
      (dolist (lanes '(4 2 1))
        (let ((dot (adler-find-tile tiles :dot-u8 lanes))
              (sad (adler-find-tile tiles :sad-u8 lanes))
              (m1  (adler-find-tile tiles :madd-u8s8 lanes))
              (m2  (adler-find-tile tiles :madd-s16 lanes)))
          (when (and dot (adler-prefer-matches-p prefer :dot-u8 lanes))
            (push (adler-dot-kernel layout dot sad) kernels))
          (when (and sad m1 m2 (adler-prefer-matches-p prefer :madd-u8 lanes))
            (push (adler-madd-kernel layout sad m1 m2) kernels))))
      (let ((pad (adler-find-tile tiles :pad-u8 1))
            (mlal (adler-find-tile tiles :mlal-u8 1)))
        (when (and pad mlal (adler-prefer-matches-p prefer :widening-u8 1))
          (push (adler-widening-kernel layout pad mlal) kernels)))
      (push (adler-sw-kernel layout model) kernels)
      (setq kernels (nreverse kernels))
      (multiple-value-bind (k pad strategy cost) (choose-loop-plan model kernels)
        (when k
          (let* ((chosen (find strategy kernels :key (lambda (x) (getf x :strategy)) :test #'equal))
                 (lanes (if (consp strategy) (getf strategy :lanes 1) 1))
                 (max-u (if (and (consp strategy) (eq (getf strategy :kind) :dot-u8) (= lanes 4)) 4 2))
                 (unroll (if (consp strategy) (min max-u (max 1 k)) 1)))
            (list :width unroll :pad pad :cost cost :lanes lanes
                  :advance-bytes (* 16 lanes unroll) :tail :sw-par8
                  :kernel chosen)))))))
