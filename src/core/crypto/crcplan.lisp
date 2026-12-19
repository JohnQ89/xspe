;;;; crcplan.lisp - discover carryless-multiply and CRC-32 tiles from semantics and price loops.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Architecture-neutral planner in package :core (mirrors src/core/crypto/plan.lisp):
;;;; inspects DEFINSN bodies for the core primitives CLMUL (64-bit carryless product,
;;;; directly or via a macro expanding to its 64-bit bit-XOR definition) and CRC32-LE
;;;; (reflected 32-bit CRC over 8/16/32/64 bits), gates forms by model features and
;;;; instruction costs (src/core/model.lisp, src/core/cost.lisp, src/core/portcost.lisp),
;;;; and picks the lowest-cost strategy, unroll width, and backedge alignment padding
;;;; via CORE:CHOOSE-LOOP-PLAN with steady-state execution-port pressure modeling.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(crc-tiles crc-plan ghash-plan))

  (defun crc-norm-feature (f)
    "Canonical lower-case feature string with hyphens mapped to dots for model matching."
    (let* ((s (string-downcase (if (symbolp f) (symbol-name f) (string f))))
           (out (copy-seq s)))
      (dotimes (i (length out) out)
        (when (char= (char out i) #\-)
          (setf (char out i) #\.)))))

  (defun crc-feature-allowed-p (req features aliases)
    (let* ((aliased (cdr (assoc req aliases :test #'same-name-p)))
           (cand1 (crc-norm-feature req))
           (cand2 (and aliased (crc-norm-feature aliased))))
      (some (lambda (feat)
              (let ((nf (crc-norm-feature feat)))
                (or (string= nf cand1) (and cand2 (string= nf cand2)))))
            features)))

  (defun clmul64-expansion-p (form)
    "True when FORM is the 64-bit carryless-multiply bit-XOR sum
     (let ((x a) (y b)) (logxor (if (= (bit-at y 0) 1) (ash x 0) 0) ... (k = 0..63)))."
    (and (consp form) (eq (car form) 'let)
         (consp (second form)) (= (length (second form)) 2)
         (null (cdddr form))
         (let* ((b1 (first (second form)))
                (b2 (second (second form)))
                (vx (and (consp b1) (symbolp (car b1)) (car b1)))
                (vy (and (consp b2) (symbolp (car b2)) (car b2)))
                (body (third form)))
           (and vx vy (not (eq vx vy))
                (consp body) (eq (car body) 'logxor)
                (= (length (cdr body)) 64)
                (loop for term in (cdr body)
                      for k from 0
                      always (equal term `(if (= (bit-at ,vy ,k) 1) (ash ,vx ,k) 0)))))))

  (defun clmul64-macro-form-p (form)
    "True when FORM is a non-core macro call (op 64 a b) with non-literal operands A, B
     whose macroexpansion is the 64-bit carryless-multiply bit-XOR sum."
    (let ((op (car form)))
      (and (symbolp op)
           (not (eq op 'clmul))
           (= (length form) 4)
           (eql (second form) 64)
           (not (integerp (third form))) (not (keywordp (third form)))
           (not (integerp (fourth form))) (not (keywordp (fourth form)))
           (let ((pkg (symbol-package op)))
             (and pkg
                  (not (eq pkg (find-package :core)))
                  (not (eq pkg (find-package :common-lisp)))))
           (macro-function op)
           (clmul64-expansion-p (macroexpand-1 form)))))

  (defun crc-expandable-wrapper-p (form)
    "True when FORM is a non-core ISA macro taking only literal integer arguments
     (such as a parameterized instruction-body wrapper), safe to macroexpand without ISA context."
    (let ((head (car form)))
      (and (symbolp head)
           (let ((pkg (symbol-package head)))
             (and pkg
                  (not (eq pkg (find-package :core)))
                  (not (eq pkg (find-package :common-lisp)))))
           (macro-function head)
           (consp (cdr form))
           (every #'integerp (cdr form)))))

  (defun crc-walk-semantics (form depth clmul-fn crc-fn)
    "Walk FORM (expanding safe literal-argument ISA wrapper macros up to DEPTH), invoking
     CLMUL-FN for each 64-bit carryless multiply and CRC-FN with (bits poly) for each CRC32-LE."
    (when (and (consp form) (< depth 6))
      (let ((head (car form)))
        (cond
          ((eq head 'quote) nil)
          ((and (eq head 'clmul) (eql (second form) 64))
           (funcall clmul-fn))
          ((and (eq head 'crc32-le)
                (integerp (fourth form))
                (integerp (fifth form)))
           (funcall crc-fn (fourth form) (wrap 32 (fifth form))))
          ((clmul64-macro-form-p form)
           (funcall clmul-fn))
          ((crc-expandable-wrapper-p form)
           (let ((exp (macroexpand-1 form)))
             (when (and exp (not (eq exp form)))
               (crc-walk-semantics exp (+ depth 1) clmul-fn crc-fn))))
          (t
           (dolist (sub (cdr form))
             (crc-walk-semantics sub depth clmul-fn crc-fn)))))))

  (defun crc-insn-classify (insn)
    "Inspect INSN's semantic body -> (:clmul lanes) or (:crc32 max-bits poly bits-list) or NIL."
    (let ((clmul-count 0) (crc-specs nil))
      (dolist (f (insn-body insn))
        (crc-walk-semantics f 0
                            (lambda () (incf clmul-count))
                            (lambda (bits poly) (push (cons bits poly) crc-specs))))
      (cond
        ((plusp clmul-count)
         (list :clmul clmul-count))
        (crc-specs
         ;; Require a single polynomial across all branches of one instruction form.
         (let ((polys (remove-duplicates (mapcar #'cdr crc-specs))))
           (when (= (length polys) 1)
             (let* ((poly (first polys))
                    (widths (sort (remove-duplicates (mapcar #'car crc-specs)) #'<)))
               (list :crc32 (car (last widths)) poly widths)))))
        (t nil))))

  (defun crc-width-key (lanes)
    (case lanes (4 :z) (2 :y) (t :x)))

  (defun crc-resolve-price (model kind lanes costs)
    "Resolve (values (lat rtp uops) cost-class) for KIND (:clmul or :crc32) at LANES under MODEL."
    (let* ((width (crc-width-key lanes))
           (row (cdr (assoc kind costs)))
           (class (cond ((and row (keywordp (car row))) (car row))
                        ((and (null row) (find-cost-model model nil))
                         (if (eq kind :clmul) :clmul :crc))
                        (t nil)))
           (entry (and class (find-cost-model model nil)
                       (cost-class-entry model class width))))
      (cond
        (entry
         (values (list (cost-lat entry) (cost-rtp entry) (cost-uops entry)) class))
        ((and row (= (length row) 3) (every #'numberp row))
         (values row nil))
        (t (values nil nil)))))

  (defun crc-port-op (model class width &key fusible)
    "Resolve a normalized portcost op plist for CLASS at WIDTH on MODEL, or NIL if unavailable."
    (let ((entry (and class (find-cost-model model nil) (cost-class-entry model class width))))
      (cond
        ((and entry (cost-ports entry))
         (list :class class
               :lat (float (or (cost-lat entry) 1) 1.0d0)
               :rtp (float (or (cost-rtp entry) 1) 1.0d0)
               :uops (max 1 (round (or (cost-uops entry) 1)))
               :ports (cost-ports entry)
               :fusible fusible))
        (t
         (let ((op (and (fboundp 'model-port-op) (model-port-op model class width))))
           (when (and op (getf op :ports))
             (if fusible
                 (list* :fusible fusible op)
                 op)))))))

  (defun crc-port-op-list (model specs)
    "Expand SPECS of (count class width &optional fusible) into portcost op plists,
     or return NIL when MODEL lacks port data or any required class is missing."
    (when (and (fboundp 'model-port-caps) (model-port-caps model))
      (let ((out nil))
        (dolist (sp specs (nreverse out))
          (let* ((cnt (first sp))
                 (cls (second sp))
                 (w (third sp))
                 (fus (fourth sp))
                 (op (and (plusp cnt) (crc-port-op model cls w :fusible fus))))
            (when (plusp cnt)
              (unless op (return-from crc-port-op-list nil))
              (dotimes (i cnt)
                (declare (ignore i))
                (push op out))))))))

  (defun crc-tiles (target model)
    "Priced carryless-multiply and CRC-32 instruction forms discovered from TARGET's DEFINSN
     semantics under MODEL. Missing feature evidence, encoded size, or cost disqualifies a tile."
    (let* ((props (find-model model))
           (costs (getf props :crc-costs))
           (gate (getf props :requires-key))
           (features (getf props :features))
           (aliases (getf props :feature-aliases))
           (has-cost-model (and (find-cost-model model nil) t))
           (out nil))
      (when (and (or costs has-cost-model)
                 (same-name-p target (getf props :family)))
        (dolist (insn (isa-insn-list target))
          (let* ((facts (insn-props insn))
                 (info (and (not (getf facts :absent))
                            (not (getf facts :unread))
                            (crc-insn-classify insn))))
            (when (and info
                       (or (null gate)
                           (eq features :all)
                           (and (getf facts gate)
                                (every (lambda (req) (crc-feature-allowed-p req features aliases))
                                       (getf facts gate)))))
              (let* ((kind (first info))
                     (name (insn-name insn))
                     (bytes (isa-insn-bytes target name))
                     (lanes (if (eq kind :clmul) (second info) 1)))
                (multiple-value-bind (price cost-class) (crc-resolve-price model kind lanes costs)
                  (when (and bytes (plusp bytes) price (= (length price) 3)
                             (every #'numberp price))
                    (if (eq kind :clmul)
                        (push (list :kind :clmul :form name :lanes lanes :bits (* 128 lanes)
                                    :cost-class cost-class :bytes bytes
                                    :lat (first price) :rtp (second price) :uops (third price))
                              out)
                        (push (list :kind :crc32 :form name :step-bits (second info) :poly (third info)
                                    :widths (fourth info) :cost-class cost-class :bytes bytes
                                    :lat (first price) :rtp (second price) :uops (third price))
                              out)))))))))
      (nreverse out)))

  (defun crc-clmul-kernel (model layout tile)
    "Build a CHOOSE-LOOP-PLAN kernel descriptor for reflected CRC folding using CLMUL TILE.
     Each vector accumulator holds 16*LANES bytes (:items-per-lane LANES) and advances by
     2 carryless multiplies, 1 vector load, and 1-2 vector XORs per iteration. When MODEL
     declares execution ports, attaches :port-ops and :fixed-port-ops for exact steady-state
     bottleneck pricing via CORE:LOOP-PORT-WORK-CYCLES."
    (let* ((lanes (getf tile :lanes))
           (w (crc-width-key lanes))
           (bytes (getf tile :bytes))
           (lat (getf tile :lat))
           (rtp (getf tile :rtp))
           (uops (getf tile :uops))
           (clmul-cls (getf tile :cost-class))
           ;; Cap vector-budget so at most 4 accumulators (up to 256B/iter on 512-bit) are chosen
           ;; while leaving scratch/constant registers in the vector register file.
           (vbudget (min 16 (getf layout :vector-budget 8)))
           (xor-cnt (if (>= lanes 4) 1 2))
           (port-ops (and clmul-cls
                          (crc-port-op-list model
                                            (list (list 2 clmul-cls w)
                                                  (list 1 :vload w)
                                                  (list xor-cnt :valu w)))))
           (fixed-ops (and port-ops
                           (crc-port-op-list model
                                             '((2 :alu :x)
                                               (1 :cmp :x :branch)
                                               (1 :branch :x)))))
           (strat (list :kind :clmul :form (getf tile :form) :lanes lanes :bits (getf tile :bits))))
      (append (list :strategy strat
                    :vectors 2
                    :vector-budget vbudget
                    :items-per-lane lanes
                    :data-bytes (* 16 lanes)
                    :ops 1
                    :latency (float lat)
                    :rtp (* 2.0 (float rtp))
                    :cmp-branch-backedge t
                    :bytes (+ (* 2 bytes) (getf layout :lane-overhead 6) (if (>= lanes 4) 6 8))
                    :uops (+ (* 2 uops) (+ 1 xor-cnt)))
              (when (and port-ops fixed-ops)
                (list :port-ops port-ops :fixed-port-ops fixed-ops))
              layout)))

  (defun crc-hw-step-kernel (layout tile)
    "Build a CHOOSE-LOOP-PLAN kernel descriptor for serial 64-bit hardware CRC32 instructions
     (two dependent 64-bit steps per 16-byte block)."
    (let* ((bytes (getf tile :bytes))
           (lat (getf tile :lat))
           (rtp (getf tile :rtp))
           (uops (getf tile :uops))
           (strat (list :kind :crc32-hw :form (getf tile :form)
                        :poly (getf tile :poly) :step-bits (getf tile :step-bits))))
      (append (list :strategy strat
                    :gprs 1
                    :gpr-budget 1
                    :items-per-lane 1
                    :data-bytes 16
                    :ops 2
                    :latency (float lat)
                    :rtp (float rtp)
                    :bytes (* 2 bytes)
                    :uops (* 2 uops))
              layout)))

  (defun crc-slice8-kernel (layout model)
    "Software slicing-by-8 fallback descriptor (16 table lookups per 16-byte block, 8 KiB table)."
    (let ((load-lat (max 1 (model-prop model :load-use-latency))))
      (append (list :strategy :slice8
                    :gprs 4
                    :gpr-budget (max 4 (getf layout :gpr-budget 4))
                    :items-per-lane 1
                    :data-bytes 16
                    :table-bytes 8192
                    :ops 16
                    :latency (float load-lat)
                    :rtp 1.0
                    :bytes 64
                    :uops 32)
              layout)))

  (defun crc-plan (target model &key (poly #xEDB88320) (offset 0) prefer)
    "Select a reflected CRC-32 kernel plan for reflected polynomial POLY under TARGET and MODEL.
     Returns a plist with :width, :pad, :cost, :poly, :lanes, :advance-bytes, :tail, :kernel, or NIL.
     PREFER may restrict hardware candidates (:clmul, :clmul-128, :clmul-256, :clmul-512, :crc32-hw)."
    (let* ((tiles (crc-tiles target model))
           (props (find-model model))
           (layout (list* :offset offset (or (getf props :ctr-layout)
                                             '(:gpr-budget 8 :vector-budget 12 :branch-bytes 4))))
           (kernels nil))
      (dolist (tile tiles)
        (let ((kind (getf tile :kind)))
          (cond
            ((and (eq kind :clmul)
                  (or (null prefer)
                      (eq prefer :clmul)
                      (and (eq prefer :clmul-128) (= (getf tile :lanes) 1))
                      (and (eq prefer :clmul-256) (= (getf tile :lanes) 2))
                      (and (eq prefer :clmul-512) (= (getf tile :lanes) 4))))
             (push (crc-clmul-kernel model layout tile) kernels))
            ((and (eq kind :crc32)
                  (= (getf tile :poly) (wrap 32 poly))
                  (= (getf tile :step-bits) 64)
                  (or (null prefer) (eq prefer :crc32-hw)))
             (push (crc-hw-step-kernel layout tile) kernels)))))
      (push (crc-slice8-kernel layout model) kernels)
      (setq kernels (nreverse kernels))
      (multiple-value-bind (k pad strategy cost) (choose-loop-plan model kernels)
        (when k
          (let* ((chosen (find strategy kernels :key (lambda (x) (getf x :strategy)) :test #'equal))
                 (lanes (if (and (consp strategy) (eq (getf strategy :kind) :clmul))
                            (getf strategy :lanes 1)
                            1)))
            (list :width k :pad pad :cost cost :poly (wrap 32 poly)
                  :lanes lanes :advance-bytes (* 16 lanes k) :tail :slice8
                  :port-guided (and chosen (getf chosen :port-ops) t)
                  :kernel chosen))))))

  (defun ghash-clmul-kernel (model layout tile)
    "Build a CHOOSE-LOOP-PLAN kernel descriptor for aggregated Karatsuba GHASH over GF(2^128).
     Wide 512-bit tiles aggregate up to 4 vectors (16 blocks = 256 bytes) with 3 carryless
     multiplies per vector (Karatsuba), register-resident H powers, and one deferred 2-CLMUL
     GF(2^128) reduction per iteration; narrower tiles aggregate up to 4 vectors (4-8 blocks).
     Attaches exact execution-port work (:port-ops, :fixed-port-ops) when MODEL declares :ports."
    (let* ((lanes (getf tile :lanes))
           (w (crc-width-key lanes))
           (bytes (getf tile :bytes))
           (lat (getf tile :lat))
           (rtp (getf tile :rtp))
           (uops (getf tile :uops))
           (clmul-cls (getf tile :cost-class))
           (wide-rf-p (>= (getf layout :vector-budget 8) 16))
           (karatsuba-p (or (>= lanes 4) wide-rf-p))
           (clmul-per-vec (if karatsuba-p 3 4))
           ;; Wide 512-bit derives H^9..H^32 in prologue -> up to 8 vectors = 32 blocks (512B/iter);
           ;; large vector register files (>= 16 budget) hold all 8 H powers + Karatsuba sums -> up to 8 vectors;
           ;; smaller register files aggregate up to 4 vectors (4-8 blocks).
           (max-k (cond ((>= lanes 4) 8)
                        (wide-rf-p (min 8 (max 1 (floor 8 lanes))))
                        (t (min 4 (max 1 (floor 8 lanes))))))
           (vbudget (if (or (>= lanes 4) wide-rf-p)
                        (* 2 max-k)
                        (min (* 2 max-k) (getf layout :vector-budget 8))))
           (port-ops (and clmul-cls
                          (crc-port-op-list model
                                            (if karatsuba-p
                                                (list (list 3 clmul-cls w)
                                                      (list 1 :vload w)
                                                      (list 2 :vshuf w)
                                                      (list 2 :valu w))
                                                (list (list 4 clmul-cls w)
                                                      (list 2 :vload w)
                                                      (list 1 :vshuf w)
                                                      (list 4 :valu w))))))
           ;; Deferred horizontal fold + Karatsuba combine + 2-CLMUL GF(2^128) reduction + loop branch
           (fixed-ops (and port-ops
                           (crc-port-op-list model
                                             (append
                                              (when (>= lanes 4)
                                                (list (list 3 :vperm :z)
                                                      (list 3 :valu :y)
                                                      (list 1 :valu :z)))
                                              (when (>= lanes 2)
                                                (list (list 3 :vperm :y)
                                                      (list 3 :valu :x)))
                                              (list (list 2 clmul-cls :x)
                                                    (list 2 :vshift :x)
                                                    (list 2 :vshuf :x)
                                                    (list 5 :valu :x)
                                                    (list 2 :alu :x)
                                                    (list 1 :cmp :x :branch)
                                                    (list 1 :branch :x))))))
           (strat (list :kind :clmul :form (getf tile :form) :lanes lanes
                        :bits (getf tile :bits) :karatsuba karatsuba-p)))
      (append (list :strategy strat
                    :vectors 2
                    :vector-budget vbudget
                    :items-per-lane lanes
                    :data-bytes (* 16 lanes)
                    :ops 1
                    ;; Loop-carried reduction latency across K*LANES blocks
                    :latency (* 2.0 (float lat))
                    :rtp (* (float clmul-per-vec) (float rtp))
                    :cmp-branch-backedge t
                    :bytes (+ (* clmul-per-vec bytes) (getf layout :lane-overhead 6) (if karatsuba-p 20 16))
                    :uops (+ (* clmul-per-vec uops) 5))
              (when (and port-ops fixed-ops)
                (list :port-ops port-ops :fixed-port-ops fixed-ops))
              layout)))

  (defun ghash-table-kernel (layout model)
    "Software 4-bit Shoup table GHASH fallback descriptor (32 lookups per 16-byte block)."
    (let ((load-lat (max 1 (model-prop model :load-use-latency))))
      (append (list :strategy :table
                    :gprs 4
                    :gpr-budget (max 4 (getf layout :gpr-budget 4))
                    :items-per-lane 1
                    :data-bytes 16
                    :table-bytes 256
                    :ops 32
                    :latency (float load-lat)
                    :rtp 1.0
                    :bytes 96
                    :uops 48)
              layout)))

  (defun ghash-plan (target model &key (offset 0) prefer)
    "Select a GHASH (GF(2^128) universal hash) kernel plan under TARGET and MODEL.
     Returns a plist with :width, :pad, :cost, :lanes, :blocks-per-iter, :karatsuba, :tail, :kernel, or NIL."
    (let* ((tiles (crc-tiles target model))
           (props (find-model model))
           (layout (list* :offset offset (or (getf props :ctr-layout)
                                             '(:gpr-budget 8 :vector-budget 12 :branch-bytes 4))))
           (kernels nil))
      (dolist (tile tiles)
        (when (and (eq (getf tile :kind) :clmul)
                   (or (null prefer)
                       (eq prefer :clmul)
                       (and (eq prefer :clmul-128) (= (getf tile :lanes) 1))
                       (and (eq prefer :clmul-256) (= (getf tile :lanes) 2))
                       (and (eq prefer :clmul-512) (= (getf tile :lanes) 4))))
          (push (ghash-clmul-kernel model layout tile) kernels)))
      (push (ghash-table-kernel layout model) kernels)
      (setq kernels (nreverse kernels))
      (multiple-value-bind (k pad strategy cost) (choose-loop-plan model kernels)
        (when k
          (let* ((chosen (find strategy kernels :key (lambda (x) (getf x :strategy)) :test #'equal))
                 (lanes (if (and (consp strategy) (eq (getf strategy :kind) :clmul))
                            (getf strategy :lanes 1)
                            1)))
            (list :width k :pad pad :cost cost :lanes lanes
                  :blocks-per-iter (* lanes k)
                  :karatsuba (and (consp strategy) (getf strategy :karatsuba))
                  :port-guided (and chosen (getf chosen :port-ops) t)
                  :tail :scalar
                  :kernel chosen)))))))
