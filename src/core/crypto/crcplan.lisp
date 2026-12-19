;;;; crcplan.lisp - discover carryless-multiply and CRC-32 tiles from semantics and price loops.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Architecture-neutral planner in package :core (mirrors src/core/crypto/plan.lisp):
;;;; inspects DEFINSN bodies for the core primitives CLMUL (64-bit carryless product,
;;;; directly or via a macro expanding to its 64-bit bit-XOR definition) and CRC32-LE
;;;; (reflected 32-bit CRC over 8/16/32/64 bits), gates forms by model features and
;;;; instruction costs (src/core/model.lisp, src/core/cost.lisp), and picks the lowest-cost
;;;; strategy, unroll width, and backedge alignment padding via CORE:CHOOSE-LOOP-PLAN.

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

  (defun crc-resolve-price (model kind lanes costs)
    "Resolve (lat rtp uops) for KIND (:clmul or :crc32) at LANES (1, 2, 4) under MODEL."
    (let* ((width (case lanes (4 :z) (2 :y) (t :x)))
           (row (cdr (assoc kind costs)))
           (class (cond ((and row (keywordp (car row))) (car row))
                        ((and (null row) (find-cost-model model nil))
                         (if (eq kind :clmul) :clmul :crc))
                        (t nil)))
           (entry (and class (find-cost-model model nil)
                       (cost-class-entry model class width))))
      (cond
        (entry
         (list (cost-lat entry) (cost-rtp entry) (cost-uops entry)))
        ((and row (= (length row) 3) (every #'numberp row))
         row)
        (t nil))))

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
                     (lanes (if (eq kind :clmul) (second info) 1))
                     (price (crc-resolve-price model kind lanes costs)))
                (when (and bytes (plusp bytes) price (= (length price) 3)
                           (every #'numberp price))
                  (if (eq kind :clmul)
                      (push (list :kind :clmul :form name :lanes lanes :bits (* 128 lanes)
                                  :bytes bytes :lat (first price) :rtp (second price) :uops (third price))
                            out)
                      (push (list :kind :crc32 :form name :step-bits (second info) :poly (third info)
                                  :widths (fourth info) :bytes bytes
                                  :lat (first price) :rtp (second price) :uops (third price))
                            out))))))))
      (nreverse out)))

  (defun crc-clmul-kernel (layout tile)
    "Build a CHOOSE-LOOP-PLAN kernel descriptor for reflected CRC folding using CLMUL TILE.
     Each vector accumulator holds 16*LANES bytes and advances by 2 carryless multiplies,
     2 XORs, and 1 vector load per iteration. Latency and rtp are normalized per 16-byte block
     so CHOOSE-LOOP-PLAN compares 128-, 256-, and 512-bit tiles and scalar CRC32 fairly."
    (let* ((lanes (getf tile :lanes))
           (bytes (getf tile :bytes))
           (lat (getf tile :lat))
           (rtp (getf tile :rtp))
           (uops (getf tile :uops))
           ;; Cap vector-budget so at most 8 accumulators (up to 256B/iter on 256-bit) are chosen
           ;; while leaving scratch/constant registers in the vector register file.
           (vbudget (min 16 (getf layout :vector-budget 8)))
           (strat (list :kind :clmul :form (getf tile :form) :lanes lanes :bits (getf tile :bits))))
      (append (list :strategy strat
                    :vectors 2
                    :vector-budget vbudget
                    :data-bytes (* 16 lanes)
                    :ops 1
                    :latency (/ (float lat) (float lanes))
                    :rtp (/ (* 2.0 (float rtp)) (float lanes))
                    :bytes (+ (* 2 bytes) (getf layout :lane-overhead 6) 8)
                    :uops (+ (* 2 uops) 3))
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
     Returns a plist with :width, :pad, :cost, :poly, :advance-bytes, :tail, :kernel, or NIL.
     PREFER may restrict hardware candidates (:clmul, :clmul-128, :clmul-256, :crc32-hw)."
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
                      (and (eq prefer :clmul-256) (= (getf tile :lanes) 2))))
             (push (crc-clmul-kernel layout tile) kernels))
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
                  :kernel chosen))))))

  (defun ghash-clmul-kernel (layout tile)
    "Build a CHOOSE-LOOP-PLAN kernel descriptor for aggregated GHASH over GF(2^128).
     Each 16-byte block uses 4 carryless multiplies and 4 XORs, amortized with one 2-CLMUL
     reduction per K*LANES blocks (capped at 8 blocks = 128 bytes to match precomputed H^1..H^8)."
    (let* ((lanes (getf tile :lanes))
           (bytes (getf tile :bytes))
           (lat (getf tile :lat))
           (rtp (getf tile :rtp))
           (uops (getf tile :uops))
           ;; Cap K <= floor(8 / lanes) and K <= 4 (8 blocks on 256-bit, 4 blocks on 128-bit)
           (max-k (min 4 (max 1 (floor 8 lanes))))
           (vbudget (min (* 2 max-k) (getf layout :vector-budget 8)))
           (strat (list :kind :clmul :form (getf tile :form) :lanes lanes :bits (getf tile :bits))))
      (append (list :strategy strat
                    :vectors 2
                    :vector-budget vbudget
                    :data-bytes (* 16 lanes)
                    :ops 1
                    ;; Reduction carries a loop dependency of ~2*lat cycles across K*LANES blocks
                    :latency (/ (* 2.0 (float lat)) (float lanes))
                    :rtp (/ (* 4.0 (float rtp)) (float lanes))
                    :bytes (+ (* 4 bytes) (getf layout :lane-overhead 6) 16)
                    :uops (+ (* 4 uops) 5))
              layout)))

  (defun ghash-table-kernel (layout model)
    "Software 4-bit Shoup table GHASH fallback descriptor (32 lookups per 16-byte block)."
    (let ((load-lat (max 1 (model-prop model :load-use-latency))))
      (append (list :strategy :table
                    :gprs 4
                    :gpr-budget (max 4 (getf layout :gpr-budget 4))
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
     Returns a plist with :width, :pad, :cost, :lanes, :blocks-per-iter, :tail, :kernel, or NIL."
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
                       (and (eq prefer :clmul-256) (= (getf tile :lanes) 2))))
          (push (ghash-clmul-kernel layout tile) kernels)))
      (push (ghash-table-kernel layout model) kernels)
      (setq kernels (nreverse kernels))
      (multiple-value-bind (k pad strategy cost) (choose-loop-plan model kernels)
        (when k
          (let* ((chosen (find strategy kernels :key (lambda (x) (getf x :strategy)) :test #'equal))
                 (lanes (if (and (consp strategy) (eq (getf strategy :kind) :clmul))
                            (getf strategy :lanes 1)
                            1)))
            (list :width k :pad pad :cost cost :lanes lanes
                  :blocks-per-iter (* lanes k) :tail :scalar
                  :kernel chosen)))))))
