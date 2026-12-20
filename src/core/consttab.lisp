;;;; consttab.lisp - arch-neutral constant-table-to-bit-hack synthesizer, coalesced wide-word
;;;;                 table planner, vector-LUT selector, and injective perfect-hash solver.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Given a finite integer constant table T = #(v0 v1 ... v_{n-1}), an index expression X over
;;;; [0, n-1], and any target CPU/GPU cost model, this solver generates every applicable
;;;; lowering strategy, exhaustively verifies exact agreement on all 0 <= i < n (zero formal
;;;; holes), and selects the lowest-cost implementation priced via core:portcost, core:uarch,
;;;; and core:cost:
;;;;
;;;;   1. :const / :identity / :affine / :shift-scale / :shift-div
;;;;      Constant fold, identity, affine a*x + b (power-of-2 scales as shifts), and floor-shift
;;;;      step functions ((x + bias) >> k) + base.
;;;;   2. :bitmask-bool / :bitmask-2val (n <= 64, 2 distinct values {a, b})
;;;;      Single-word bitmask extract (mask >> x) & 1 for {0, 1}, plus branchless affine,
;;;;      branchless xor-select, and conditional-select lowerings for arbitrary {a, b}.
;;;;   3. :packed-const-32 / :packed-const-64 (single-constant packed bit-tables)
;;;;      Automatic affine normalization (min_v, gcd_step), raw unsigned packing, and signed
;;;;      sign-extending packing; searches both exact bit-width b and next power-of-2 stride b2
;;;;      (eliminating multiply when n * b2 <= 64).
;;;;   4. :bitwise-closed / :piecewise-clamp / :mul-shift-magic / :mod-poly
;;;;      Bitwise closed forms (logand/logior/logxor with const, popcount, parity, Gray code,
;;;;      ctz, clz, bit-reverse), 2-segment piecewise clamp/step, exact affine/multiply-shift
;;;;      magic ((x * M + A) >> S) & mask (leveraging core:dioph), and degree-2/3 modular
;;;;      polynomials over Z/2^w Z.
;;;;   5. :coalesced-word-load
;;;;      Coalesces narrow u1/u2/u4/u8/u16 tables into packed 32-bit or 64-bit words so indexed
;;;;      reads perform one wide word load + shift + mask (including single fixed-word loads when
;;;;      n * elem_bits <= word_bits, eliminating indexed address scaling and shrinking cache
;;;;      footprint by 2x..8x).
;;;;   6. :vec-lut
;;;;      Register-resident 16/32/64-entry byte-permute (and 16-bit word-permute) vector LUT
;;;;      priced with model vector-permute latency and domain-crossing penalty (uarch-bypass-penalty).
;;;;   7. :table-load (baseline)
;;;;      Standard element memory load priced with real load latency and L1d pressure so a
;;;;      bit-hack is chosen only when it truly beats memory lookup on the target model.
;;;;
;;;; Also provides:
;;;;   - CONSTTAB-FIND-PHASH: injective multiply-shift / xor-shift / bit-extract perfect hash
;;;;     synthesis for sparse integer key switches, priced against compare chains.
;;;;   - DEFINE-CONST-LUT: declarative macro compiling constant tables directly to the target
;;;;     model's cheapest proved lowering.
;;;;   - Live core:rules identity-rewrite hook on head CONST-LUT.
;;;;
;;;; Nothing in this file names any CPU/GPU architecture, vendor, or opcode.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(consttab-model-profile consttab-eval-ir consttab-verify-ir
            consttab-cost-ir consttab-synthesize consttab-find-phash
            consttab-try-rewrite const-lut define-const-lut
            *consttab-strategies*))

  (defconstant +consttab-eps+ 1.0d-9)

  (defparameter *consttab-strategies*
    '(:const :identity :shift-scale :affine :shift-div
      :bitmask-bool :bitmask-2val
      :packed-const-32 :packed-const-64
      :bitwise-closed :piecewise-clamp :mul-shift-magic :mod-poly
      :coalesced-word-load :vec-lut :table-load)
    "ordered catalog of constant-table lowering strategies considered by CONSTTAB-SYNTHESIZE")

  ;;; ============================================================================
  ;;; 1. Exact integer helpers & normalized table vector conversion
  ;;; ============================================================================

  (defun consttab-to-vec (values)
    "Normalize VALUES (vector or list of exact integers) into a simple-vector."
    (cond
      ((vectorp values)
       (let* ((n (length values))
              (v (make-array n)))
         (dotimes (i n v)
           (let ((e (aref values i)))
             (unless (integerp e)
               (error "consttab: non-integer table element ~S at index ~D" e i))
             (setf (svref v i) e)))))
      ((listp values)
       (let* ((n (length values))
              (v (make-array n))
              (i 0))
         (dolist (e values v)
           (unless (integerp e)
             (error "consttab: non-integer table element ~S at index ~D" e i))
           (setf (svref v i) e)
           (incf i))))
      (t (error "consttab: expected vector or list of integers, got ~S" values))))

  (defun consttab-next-pow2 (k)
    "Smallest power of two >= K (for K >= 1)."
    (let ((p 1))
      (loop while (< p k) do (setq p (ash p 1)))
      p))

  (defun consttab-ilog2 (k)
    "Floor(log2(K)) for K >= 1."
    (1- (integer-length k)))

  (defun consttab-popcount (u)
    "Exact popcount of non-negative integer U."
    (logcount (max 0 u)))

  (defun consttab-ctz (u width)
    "Trailing zero count of WIDTH-bit unsigned integer U (WIDTH when U = 0)."
    (let ((x (dioph-mod-2w u width)))
      (if (= x 0)
          width
          (loop for k from 0 below width
                when (logbitp k x) return k
                finally (return width)))))

  (defun consttab-clz (u width)
    "Leading zero count of WIDTH-bit unsigned integer U (WIDTH when U = 0)."
    (let ((x (dioph-mod-2w u width)))
      (if (= x 0)
          width
          (- width (integer-length x)))))

  (defun consttab-bitrev (u bits)
    "Reverse the low BITS bits of non-negative integer U."
    (let ((out 0))
      (dotimes (i bits out)
        (when (logbitp i u)
          (setq out (logior out (ash 1 (- bits 1 i))))))))

  (defun consttab-table-stats (vec)
    "Compute summary statistics plist of table vector VEC."
    (let* ((n (length vec))
           (v0 (svref vec 0))
           (min-v v0)
           (max-v v0)
           (distinct nil))
      (dotimes (i n)
        (let ((v (svref vec i)))
          (when (< v min-v) (setq min-v v))
          (when (> v max-v) (setq max-v v))
          (when (<= (length distinct) 3)
            (unless (member v distinct)
              (push v distinct)))))
      (let ((gcd-step 0))
        (dotimes (i n)
          (setq gcd-step (dioph-gcd gcd-step (- (svref vec i) min-v))))
        (when (= gcd-step 0) (setq gcd-step 1))
        (let* ((span (- max-v min-v))
               (norm-max (floor span gcd-step))
               (norm-bits (max 1 (integer-length norm-max)))
               (raw-bits (if (>= min-v 0) (max 1 (integer-length max-v)) nil))
               (signed-bits (max 1 (1+ (max (integer-length (max 0 max-v))
                                            (integer-length (max 0 (1- (- min-v)))))))))
          (list :n n :min min-v :max max-v :span span :gcd gcd-step
                :norm-max norm-max :norm-bits norm-bits
                :raw-bits raw-bits :signed-bits signed-bits
                :signed-p (< min-v 0)
                :distinct (nreverse distinct))))))

  (defun consttab-elem-bits-for-range (min-v max-v)
    "Smallest standard integer storage width (8, 16, 32, 64) holding [MIN-V, MAX-V]."
    (cond
      ((and (>= min-v 0) (<= max-v #xFF)) 8)
      ((and (>= min-v -128) (<= max-v 127)) 8)
      ((and (>= min-v 0) (<= max-v #xFFFF)) 16)
      ((and (>= min-v -32768) (<= max-v 32767)) 16)
      ((and (>= min-v 0) (<= max-v #xFFFFFFFF)) 32)
      ((and (>= min-v (- (ash 1 31))) (<= max-v (1- (ash 1 31)))) 32)
      (t 64)))

  ;;; ============================================================================
  ;;; 2. Arch-neutral per-model capability & cost profile (portcost + uarch + cost)
  ;;; ============================================================================

  (defun consttab-op-lat-tp-uops (model classes width def-lat def-tp def-uops)
    "Query first available row among CLASSES at WIDTH on MODEL -> (values lat tp uops found-p)."
    (dolist (cls classes (values (float def-lat 1.0d0) (float def-tp 1.0d0) (float def-uops 1.0d0) nil))
      (let ((row (and model (portcost-class-row model cls width))))
        (when row
          (let ((op (model-port-op model cls width)))
            (return-from consttab-op-lat-tp-uops
              (values (float (or (getf op :lat) def-lat) 1.0d0)
                      (float (or (getf op :tp) def-tp) 1.0d0)
                      (float (or (getf op :uops) def-uops) 1.0d0)
                      t)))))))

  (defun consttab-model-profile (model &key (target-bits 64))
    "Derive an arch-neutral cost & capability plist from MODEL (CPU or GPU cost model,
     or nil/:generic for a conservative baseline portable profile)."
    (let* ((eff-model (cond ((or (null model) (eq model :generic)) nil)
                            (t model)))
           (gpu-sym-p (eq eff-model :gpu))
           (cm (and eff-model (not gpu-sym-p) (find-cost-model eff-model nil)))
           (dm (and eff-model (not gpu-sym-p) (find-model eff-model nil)))
           (qmodel (if gpu-sym-p nil eff-model))
           (role (or (and cm (costm-role cm)) (and gpu-sym-p :gpu) :cpu))
           (gpu-p (eq role :gpu))
           ;; Fixed-width RISC models declare :branch-bytes 4 or :gpr-regs 31 with no :shiftcl row
           (has-shiftcl (and qmodel (not (null (portcost-class-row qmodel :shiftcl :x)))))
           (has-shiftx (and qmodel (not (null (portcost-class-row qmodel :shiftx :x)))))
           (fixed-width-p (and qmodel (not gpu-p) (not has-shiftcl)
                               (or (eql (uarch-prop qmodel :branch-bytes nil) 4)
                                   (eql (uarch-prop qmodel :gpr-regs nil) 31)
                                   (and dm (not cm))))))
      (multiple-value-bind (alu-lat alu-tp alu-uops)
          (consttab-op-lat-tp-uops qmodel '(:alu) :x 1.0d0 0.5d0 1.0d0)
        (multiple-value-bind (sh-lat sh-tp sh-uops sh-found)
            (consttab-op-lat-tp-uops qmodel '(:shift :alu) :x 1.0d0 0.5d0 1.0d0)
          (declare (ignore sh-found))
          (multiple-value-bind (vsh-lat vsh-tp vsh-uops vsh-found)
              (consttab-op-lat-tp-uops qmodel
                                       (if has-shiftx '(:shiftx :shiftcl :shift :alu) '(:shiftcl :shift :alu))
                                       :x (if has-shiftx 1.0d0 1.5d0) 0.5d0 (if has-shiftx 1.0d0 2.0d0))
            (declare (ignore vsh-found))
            (multiple-value-bind (mul-lat mul-tp mul-uops)
                (consttab-op-lat-tp-uops qmodel '(:imul :mul) :x 3.0d0 1.0d0 1.0d0)
              (multiple-value-bind (ld-lat ld-tp ld-uops)
                  (consttab-op-lat-tp-uops qmodel '(:load) :x
                                           (if gpu-p 24.0d0 (float (uarch-positive-int (uarch-prop qmodel :load-use-latency nil) 4) 1.0d0))
                                           (if gpu-p 4.0d0 0.5d0) 1.0d0)
                (multiple-value-bind (sel-lat sel-tp sel-uops)
                    (consttab-op-lat-tp-uops qmodel '(:cmov :select :alu) :x 1.0d0 0.5d0 1.0d0)
                  (multiple-value-bind (bitcnt-lat bitcnt-tp bitcnt-uops has-bitcnt)
                      (consttab-op-lat-tp-uops qmodel '(:bitcnt) :x 3.0d0 1.0d0 1.0d0)
                    (multiple-value-bind (bmi-lat bmi-tp bmi-uops has-bmi)
                        (consttab-op-lat-tp-uops qmodel '(:bmi) :x 1.0d0 0.5d0 1.0d0)
                      (declare (ignore bmi-lat bmi-tp bmi-uops))
                      (multiple-value-bind (vshuf-lat vshuf-tp vshuf-uops has-vshuf)
                          (consttab-op-lat-tp-uops qmodel '(:vshuf :vec-shuffle :vperm) :x 1.0d0 0.5d0 1.0d0)
                        (declare (ignore vshuf-uops))
                        (let* ((has-z (and cm (not (null (cost-class-entry qmodel :vperm :z)))))
                               (has-y (and cm (not (null (cost-class-entry qmodel :vperm :y)))))
                               (has-x (or has-vshuf
                                          (and cm (not (null (cost-class-entry qmodel :vshuf :x))))
                                          (> (uarch-positive-int (uarch-prop qmodel :vector-regs 0) 0) 0)))
                               (max-vec (cond (gpu-p 0) (has-z 512) (has-y 256) (has-x 128) (t 0)))
                               ;; Cross-domain latency: scalar -> vector -> scalar
                               (cross-lat
                                 (let ((g2x (and qmodel (portcost-class-row qmodel :movg2x :x)))
                                       (x2g (and qmodel (portcost-class-row qmodel :movx2g :x))))
                                   (if (and g2x x2g)
                                       (+ (float (or (getf (model-port-op qmodel :movg2x :x) :lat) 2.0d0) 1.0d0)
                                          (float (or (getf (model-port-op qmodel :movx2g :x) :lat) 2.0d0) 1.0d0))
                                       (float (uarch-bypass-penalty qmodel '((:int :vec) (:vec :int)) :kind :critical) 1.0d0))))
                               ;; Immediate materialization cost (cycles/ops):
                               ;; Variable-length 64-bit ISA: 1 op for 32-bit or 64-bit constant.
                               ;; Fixed-width 32-bit ISA: 1 op for <=16-bit, ~2 ops for 32-bit, ~3.5 ops for dense 64-bit.
                               (imm16-cost (if gpu-p 0.5d0 0.25d0))
                               (imm32-cost (cond (gpu-p 0.5d0) (fixed-width-p 1.6d0) (t 0.45d0)))
                               (imm64-cost (cond (gpu-p 1.5d0) (fixed-width-p 3.4d0) (t 0.85d0)))
                               ;; Cache/load pressure overhead (index scaling + L1d footprint / potential miss)
                               (load-pressure (cond (gpu-p 8.0d0)
                                                    (fixed-width-p 1.1d0)
                                                    (t 1.0d0)))
                               (has-bfx (or has-bmi fixed-width-p))
                               ;; Hardware popcount/ctz/clz availability: dynamic from model features/rows
                               (has-hw-bitcnt (or has-bitcnt fixed-width-p)))
                          (list :model (or eff-model :generic)
                                :role role
                                :target-bits target-bits
                                :fixed-width-p fixed-width-p
                                :alu-lat alu-lat :alu-tp alu-tp :alu-uops alu-uops
                                :shift-lat sh-lat :shift-tp sh-tp :shift-uops sh-uops
                                :var-shift-lat vsh-lat :var-shift-tp vsh-tp :var-shift-uops vsh-uops
                                :fast-var-shift-p (or has-shiftx fixed-width-p (<= vsh-uops 1.0d0))
                                :mul-lat mul-lat :mul-tp mul-tp :mul-uops mul-uops
                                :load-lat ld-lat :load-tp ld-tp :load-uops ld-uops
                                :load-pressure load-pressure
                                :sel-lat sel-lat :sel-tp sel-tp :sel-uops sel-uops
                                :bitcnt-lat bitcnt-lat :bitcnt-tp bitcnt-tp :bitcnt-uops bitcnt-uops
                                :has-hw-bitcnt has-hw-bitcnt
                                :has-bitfield-extract has-bfx
                                :max-vec-bits max-vec
                                :vec-perm-lat vshuf-lat :vec-perm-tp vshuf-tp
                                :vec-cross-lat cross-lat
                                :has-vec-lut-16 (>= max-vec 128)
                                :has-vec-lut-32 (or (>= max-vec 512)
                                                    (and (>= max-vec 256)
                                                         (not (null (and cm (cost-class-entry eff-model :vperm :y))))))
                                :has-vec-lut-64 (>= max-vec 512)
                                :imm16-cost imm16-cost
                                :imm32-cost imm32-cost
                                :imm64-cost imm64-cost)))))))))))))

  ;;; ============================================================================
  ;;; 3. Exact IR evaluator & exhaustive soundness verifier (ZERO formal holes!)
  ;;; ============================================================================

  (defun consttab-eval-ir (ir idx-sym idx-val &key (target-bits 64))
    "Evaluate synthesized constant-table IR with IDX-SYM bound to exact integer IDX-VAL."
    (cond
      ((integerp ir) ir)
      ((equal ir idx-sym) idx-val)
      ((atom ir) (error "consttab-eval-ir: unbound atom ~S" ir))
      (t
       (let ((op (car ir))
             (args (cdr ir)))
         (flet ((ev (e) (consttab-eval-ir e idx-sym idx-val :target-bits target-bits)))
           (case op
             (+ (reduce #'+ (mapcar #'ev args) :initial-value 0))
             (- (if (= (length args) 1) (- (ev (first args))) (- (ev (first args)) (ev (second args)))))
             (* (reduce #'* (mapcar #'ev args) :initial-value 1))
             (ash (ash (ev (first args)) (ev (second args))))
             (logand (logand (ev (first args)) (ev (second args))))
             (logior (logior (ev (first args)) (ev (second args))))
             (logxor (logxor (ev (first args)) (ev (second args))))
             (lognot (lognot (ev (first args))))
             (logbitp (if (logbitp (ev (first args)) (ev (second args))) 1 0))
             (wrap (dioph-mod-2w (ev (second args)) (first args)))
             (sext (dioph-sext (first args) (ev (second args))))
             (min (min (ev (first args)) (ev (second args))))
             (max (max (ev (first args)) (ev (second args))))
             (popcount (consttab-popcount (ev (first args))))
             (ctz (consttab-ctz (ev (first args)) (or (second args) target-bits)))
             (clz (consttab-clz (ev (first args)) (or (second args) target-bits)))
             (bitrev (consttab-bitrev (ev (first args)) (second args)))
             (if (let ((c (first args)) (then-e (second args)) (else-e (third args)))
                   (let ((cv (if (and (consp c) (member (car c) '(= /= < <= > >=)))
                                 (let ((a (ev (second c))) (b (ev (third c))))
                                   (ecase (car c)
                                     (= (= a b)) (/= (/= a b))
                                     (< (< a b)) (<= (<= a b))
                                     (> (> a b)) (>= (>= a b))))
                                 (/= (ev c) 0))))
                     (if cv (ev then-e) (ev else-e)))))
             (:coalesced-load
              (let* ((wbits (getf args :word-bits))
                     (ebits (getf args :elem-bits))
                     (words (getf args :words))
                     (ix (ev (getf args :index)))
                     (per-word (floor wbits ebits))
                     (widx (floor ix per-word))
                     (lane (mod ix per-word))
                     (raw (logand (ash (svref words widx) (- (* lane ebits))) (dioph-mask ebits)))
                     (val (if (getf args :signed-p) (dioph-sext ebits raw) raw))
                     (gcd (or (getf args :gcd) 1))
                     (min-v (or (getf args :min-v) 0)))
                (+ min-v (* gcd val))))
             (:vec-lut
              (let* ((tbl (getf args :table))
                     (ix (ev (getf args :index)))
                     (raw (svref tbl ix))
                     (val (if (getf args :signed-p)
                              (dioph-sext (getf args :lane-bits) raw)
                              raw))
                     (gcd (or (getf args :gcd) 1))
                     (min-v (or (getf args :min-v) 0)))
                (+ min-v (* gcd val))))
             (:table-load
              (let* ((tbl (getf args :values))
                     (ix (ev (getf args :index))))
                (svref tbl ix)))
             (otherwise
              (error "consttab-eval-ir: unsupported operator ~S in ~S" op ir))))))))

  (defun consttab-verify-ir (vec ir idx-sym &key (target-bits 64))
    "Exhaustively verify that IR evaluates to VEC[i] for EVERY 0 <= i < (length VEC).
     Returns (values t nil) on proof, or (values nil (list i want got)) on first mismatch."
    (dotimes (i (length vec) (values t nil))
      (let ((want (svref vec i))
            (got (consttab-eval-ir ir idx-sym i :target-bits target-bits)))
        (unless (= got want)
          (return-from consttab-verify-ir (values nil (list i want got)))))))

  ;;; ============================================================================
  ;;; 4. Cost estimator over synthesized IR expressions (model-sensitive!)
  ;;; ============================================================================

  (defun consttab-imm-cost (n prof)
    "Cost to materialize integer constant N on PROF (counts non-zero 16-bit chunks on fixed-width ISAs)."
    (let ((an (abs n)))
      (cond
        ((<= an 65535)
         (if (<= an 255) (* 0.4d0 (getf prof :imm16-cost)) (getf prof :imm16-cost)))
        ((<= an #xFFFFFFFF)
         (if (getf prof :fixed-width-p)
             (let ((u (dioph-mod-2w n 32)))
               (if (or (= (logand u #xFFFF) 0) (= (ash u -16) 0))
                   (* 0.65d0 (getf prof :imm32-cost))
                   (getf prof :imm32-cost)))
             (getf prof :imm32-cost)))
        (t
         (if (getf prof :fixed-width-p)
             (let* ((u (dioph-mod-2w n 64))
                    (chunks (+ (if (/= (ldb (byte 16 0) u) 0) 1 0)
                               (if (/= (ldb (byte 16 16) u) 0) 1 0)
                               (if (/= (ldb (byte 16 32) u) 0) 1 0)
                               (if (/= (ldb (byte 16 48) u) 0) 1 0))))
               (* (/ (float (max 1 chunks) 1.0d0) 4.0d0) (getf prof :imm64-cost)))
             (getf prof :imm64-cost))))))

  (defun consttab-cost-ir (ir idx-sym prof &key (prefer-vector-p nil))
    "Estimate latency-weighted execution cost (in model cycles) of IR on PROF.
     Returns (values total-cost op-count load-count)."
    (let ((alu-lat (getf prof :alu-lat))
          (sh-lat (getf prof :shift-lat))
          (vsh-lat (getf prof :var-shift-lat))
          (vsh-uops (getf prof :var-shift-uops))
          (mul-lat (getf prof :mul-lat))
          (ld-lat (getf prof :load-lat))
          (ld-pres (getf prof :load-pressure))
          (sel-lat (getf prof :sel-lat))
          (bitcnt-lat (getf prof :bitcnt-lat))
          (has-hw-bitcnt (getf prof :has-hw-bitcnt))
          (has-bfx (getf prof :has-bitfield-extract))
          (vperm-lat (getf prof :vec-perm-lat))
          (vcross-lat (getf prof :vec-cross-lat))
          (ops 0)
          (loads 0))
      (labels ((walk (e)
                 (cond
                   ((integerp e)
                    ;; Small inline immediate inside ALU op is nearly free; large constant pays imm cost
                    (if (<= (abs e) 2047) 0.0d0 (consttab-imm-cost e prof)))
                   ((equal e idx-sym) 0.0d0)
                   ((atom e) 0.0d0)
                   (t
                    (let ((op (car e)) (args (cdr e)))
                      (case op
                        ;; Recognize bitfield extract pattern (logand (ash CONST (- shift)) MASK)
                        (logand
                         (let ((a (first args)) (b (second args)))
                           (if (and has-bfx (consp a) (eq (car a) 'ash) (integerp b)
                                    (> b 0) (= (logand b (1+ b)) 0))
                               (let ((c-src (walk (second a)))
                                     (c-sh (walk (third a))))
                                 (incf ops)
                                 (+ c-src c-sh
                                    (if (integerp (third a))
                                        sh-lat
                                        (+ vsh-lat (* 0.35d0 (max 0.0d0 (- vsh-uops 1.0d0)))))))
                               (progn
                                 (incf ops)
                                 (+ alu-lat (walk a) (walk b))))))
                        ((+ - logior logxor lognot)
                         (incf ops)
                         (let ((acc alu-lat))
                           (dolist (a args acc) (incf acc (walk a)))))
                        (*
                         (let ((a (first args)) (b (second args)))
                           (cond
                             ((or (and (integerp b) (dioph-pow2-exp b))
                                  (and (integerp a) (dioph-pow2-exp a)))
                              (incf ops)
                              (+ sh-lat (walk a) (walk b)))
                             ((or (member b '(3 5 9)) (member a '(3 5 9)))
                              ;; Shift-add / scaled-add (1-2 cycles on every CPU)
                              (incf ops)
                              (+ (min mul-lat (* 1.5d0 alu-lat)) (walk a) (walk b)))
                             (t
                              (incf ops)
                              (+ mul-lat (walk a) (walk b))))))
                        (ash
                         (let ((val (first args)) (cnt (second args)))
                           (incf ops)
                           (cond
                             ((integerp cnt)
                              (+ sh-lat (walk val)))
                             ((and (consp cnt) (eq (car cnt) '-) (= (length cnt) 2))
                              ;; Logical/arithmetic right shift by variable register (unary minus is shift direction)
                              (+ vsh-lat (* 0.4d0 (max 0.0d0 (- vsh-uops 1.0d0)))
                                 (walk val) (walk (second cnt))))
                             (t
                              (+ vsh-lat (* 0.4d0 (max 0.0d0 (- vsh-uops 1.0d0)))
                                 (walk val) (walk cnt))))))
                        (logbitp
                         (incf ops)
                         (+ vsh-lat (walk (first args)) (walk (second args))))
                        (wrap
                         (let ((w (first args)) (x (second args)))
                           (if (member w '(8 16 32 64))
                               (+ (* 0.5d0 alu-lat) (walk x))
                               (+ alu-lat (walk x)))))
                        (sext
                         (incf ops)
                         (+ alu-lat (walk (second args))))
                        ((min max)
                         (incf ops 2)
                         (+ alu-lat sel-lat (walk (first args)) (walk (second args))))
                        ((popcount ctz clz)
                         (if has-hw-bitcnt
                             (progn (incf ops) (+ bitcnt-lat (walk (first args))))
                             (progn (incf ops 6) (+ (* 6.0d0 alu-lat) (walk (first args))))))
                        (bitrev
                         (incf ops 5)
                         (+ (* 5.0d0 alu-lat) (walk (first args))))
                        (if
                         (let* ((c (first args))
                                ;; When condition tests an ALU/bitmask result against 0, flags are already set
                                (ccost (if (and (consp c) (member (car c) '(= /=))
                                                (eql (third c) 0) (consp (second c))
                                                (member (car (second c)) '(logand logxor logior + - ash)))
                                           (walk (second c))
                                           (walk c))))
                           (incf ops)
                           (+ sel-lat ccost (walk (second args)) (walk (third args)))))
                        ((= /= < <= > >=)
                         (incf ops)
                         (+ alu-lat (walk (first args)) (walk (second args))))
                        (:coalesced-load
                         (let* ((wbits (getf args :word-bits))
                                (ebits (getf args :elem-bits))
                                (words (getf args :words))
                                (nwords (length words))
                                (single-word-p (= nwords 1))
                                (gcd (or (getf args :gcd) 1))
                                (min-v (or (getf args :min-v) 0))
                                (signed-p (getf args :signed-p))
                                (extra 0.0d0))
                           (incf loads)
                           ;; Single-word coalesced load avoids index-scaled address calc and shrinks cache line footprint
                           (incf ops (if single-word-p 2 4))
                           (when (and (> ebits 1) (not (dioph-pow2-exp ebits)))
                             (incf extra mul-lat))
                           (when (and (> ebits 1) (dioph-pow2-exp ebits))
                             (incf extra sh-lat))
                           (when signed-p (incf extra alu-lat))
                           (when (/= gcd 1)
                             (incf extra (if (dioph-pow2-exp gcd) sh-lat mul-lat)))
                           (when (/= min-v 0) (incf extra alu-lat))
                           (+ ld-lat
                              (if single-word-p (* 0.25d0 ld-pres) (* 0.65d0 ld-pres))
                              (if single-word-p 0.0d0 (* 1.5d0 alu-lat))
                              vsh-lat
                              (if has-bfx 0.0d0 alu-lat)
                              extra
                              (walk (getf args :index)))))
                        (:vec-lut
                         (let* ((vbits (getf args :vec-bits))
                                (gcd (or (getf args :gcd) 1))
                                (min-v (or (getf args :min-v) 0))
                                (signed-p (getf args :signed-p))
                                (perm-cost (cond ((> vbits 256) (+ vperm-lat 1.5d0))
                                                 ((> vbits 128) (+ vperm-lat 0.75d0))
                                                 (t vperm-lat)))
                                (cross (if prefer-vector-p 0.0d0 vcross-lat))
                                (extra (+ (if signed-p alu-lat 0.0d0)
                                          (if (/= gcd 1) (if (dioph-pow2-exp gcd) sh-lat mul-lat) 0.0d0)
                                          (if (/= min-v 0) alu-lat 0.0d0))))
                           (incf ops (if prefer-vector-p 1 3))
                           (+ perm-cost cross extra (walk (getf args :index)))))
                        (:table-load
                         (let* ((n (length (getf args :values)))
                                (ebits (getf args :elem-bits))
                                (bytes (* n (floor ebits 8)))
                                ;; Larger tables incur higher L1d footprint pressure
                                (foot (* ld-pres (if (> bytes 64) 1.35d0 1.0d0))))
                           (incf loads)
                           (incf ops 2)
                           (+ ld-lat foot (if (> ebits 8) (* 0.5d0 alu-lat) 0.0d0)
                              (walk (getf args :index)))))
                        (otherwise
                         (incf ops)
                         (+ alu-lat (reduce #'+ (mapcar #'walk args) :initial-value 0.0d0)))))))))
        (let ((c (walk ir)))
          (values (float c 1.0d0) ops loads)))))

  ;;; ============================================================================
  ;;; 5. Helper IR builders (clean, minimal, zero redundant +0 / *1 / <<0)
  ;;; ============================================================================

  (defun consttab-ir-scale (expr factor)
    "Build clean IR for EXPR * FACTOR (using shift for powers of two, eliding *1 and *0)."
    (cond
      ((= factor 0) 0)
      ((= factor 1) expr)
      ((= factor -1) (list '- expr))
      ((and (> factor 0) (dioph-pow2-exp factor))
       (list 'ash expr (dioph-pow2-exp factor)))
      ((and (< factor 0) (dioph-pow2-exp (- factor)))
       (list '- (list 'ash expr (dioph-pow2-exp (- factor)))))
      (t (list '* expr factor))))

  (defun consttab-ir-add (expr offset)
    "Build clean IR for EXPR + OFFSET (eliding +0)."
    (cond
      ((= offset 0) expr)
      ((integerp expr) (+ expr offset))
      (t (list '+ expr offset))))

  (defun consttab-ir-rshift-var (val shift-expr)
    "Build clean IR for logical/arithmetic right shift VAL >> SHIFT-EXPR."
    (if (eql shift-expr 0)
        val
        (list 'ash val (if (integerp shift-expr) (- shift-expr) (list '- shift-expr)))))

  (defun consttab-ir-reconstruct (extracted min-v gcd-step)
    "Reconstruct MIN-V + GCD-STEP * EXTRACTED cleanly."
    (consttab-ir-add (consttab-ir-scale extracted gcd-step) min-v))

  ;;; ============================================================================
  ;;; 6. Candidate generators (Strategies 1 through 6 + baseline table-load)
  ;;; ============================================================================

  (defun consttab-gen-trivial (vec idx stats)
    "Strategy 1: constant, identity, shift-scale, affine a*x+b, and floor-shift ((x+bias)>>k)+base."
    (let ((cands nil)
          (n (getf stats :n))
          (min-v (getf stats :min))
          (max-v (getf stats :max)))
      ;; 1a. All elements equal
      (when (= min-v max-v)
        (push (list :strategy :const :ir min-v :note "all elements equal") cands)
        (return-from consttab-gen-trivial cands))
      ;; 1b. Exact affine v[i] = v[0] + step * i
      (when (>= n 2)
        (let ((v0 (svref vec 0))
              (step (- (svref vec 1) (svref vec 0)))
              (ok t))
          (dotimes (i n)
            (unless (= (svref vec i) (+ v0 (* step i)))
              (setq ok nil) (return)))
          (when ok
            (cond
              ((and (= v0 0) (= step 1))
               (push (list :strategy :identity :ir idx :note "identity f(x)=x") cands))
              ((and (= v0 0) (> step 0) (dioph-pow2-exp step))
               (push (list :strategy :shift-scale :ir (list 'ash idx (dioph-pow2-exp step))
                           :note (format nil "power-of-two scale x<<~D" (dioph-pow2-exp step)))
                     cands))
              ((and (= step -1) (/= v0 0))
               (push (list :strategy :affine :ir (list '- v0 idx) :note "reverse affine v0-x") cands))
              (t
               (push (list :strategy :affine :ir (consttab-ir-add (consttab-ir-scale idx step) v0)
                           :note (format nil "affine ~D*x + ~D" step v0))
                     cands))))))
      ;; 1c. Floor-shift step function: ((idx + bias) >> k) * scale + base (for k in 1..5)
      (when (and (>= n 3) (<= n 64))
        (let ((base (svref vec 0)))
          (loop for k from 1 to 5
                for step = (ash 1 k) do
                  (loop for bias from 0 below step do
                    (let* ((q0 (ash (+ 0 bias) (- k)))
                           (ok t)
                           (sc nil))
                      (dotimes (i n)
                        (let ((dq (- (ash (+ i bias) (- k)) q0))
                              (dv (- (svref vec i) base)))
                          (cond
                            ((= dq 0) (unless (= dv 0) (setq ok nil) (return)))
                            ((null sc)
                             (if (= (mod dv dq) 0)
                                 (setq sc (floor dv dq))
                                 (progn (setq ok nil) (return))))
                            (t (unless (= dv (* sc dq)) (setq ok nil) (return))))))
                      (when (and ok sc (/= sc 0))
                        (let* ((shifted (list 'ash (consttab-ir-add idx bias) (- k)))
                               (adj (- base (* sc q0)))
                               (ir (consttab-ir-add (consttab-ir-scale shifted sc) adj)))
                          (push (list :strategy :shift-div :ir ir
                                      :note (format nil "floor-shift ((x+~D)>>~D)*~D+~D" bias k sc adj))
                                cands))))))))
      (nreverse cands)))

  (defun consttab-gen-bitmask (vec idx stats)
    "Strategy 2: 1-bit / 2-value bitmask magic for n <= 64."
    (let ((cands nil)
          (n (getf stats :n))
          (distinct (getf stats :distinct)))
      (when (and (<= n 64) (= (length distinct) 2))
        (let* ((a (min (first distinct) (second distinct)))
               (b (max (first distinct) (second distinct)))
               (mask 0))
          (dotimes (i n)
            (when (= (svref vec i) b)
              (setq mask (logior mask (ash 1 i)))))
          (let ((bit-ir (list 'logand (list 'ash mask (list '- idx)) 1)))
            (if (and (= a 0) (= b 1))
                (push (list :strategy :bitmask-bool :ir bit-ir :mask mask
                            :note (format nil "1-bit mask #x~X (~D entries)" mask n))
                      cands)
                (progn
                  ;; 2a. Branchless affine: a + (b - a) * bit
                  (push (list :strategy :bitmask-2val
                              :ir (consttab-ir-reconstruct bit-ir a (- b a))
                              :mask mask :vals (list a b)
                              :note (format nil "2-value affine bitmask {~D,~D}" a b))
                        cands)
                  ;; 2b. Branchless xor-mask: a ^ ((-bit) & (a ^ b)) (zero multiply)
                  (let ((diff (logxor a b)))
                    (push (list :strategy :bitmask-2val
                                :ir (list 'logxor a (list 'logand (list '- bit-ir) diff))
                                :mask mask :vals (list a b)
                                :note (format nil "2-value branchless xor-mask {~D,~D}" a b))
                          cands))
                  ;; 2c. Conditional select: (if (/= bit 0) b a)
                  (push (list :strategy :bitmask-2val
                              :ir (list 'if (list '/= bit-ir 0) b a)
                              :mask mask :vals (list a b)
                              :note (format nil "2-value bitmask select {~D,~D}" a b))
                        cands))))))
      (nreverse cands)))

  (defun consttab-pack-word (vec stride min-v gcd-step signed-p)
    "Pack VEC into a single integer with STRIDE bits per entry."
    (let ((word 0)
          (mask (dioph-mask stride)))
      (dotimes (i (length vec) word)
        (let* ((v (svref vec i))
               (u (if signed-p
                      (logand v mask)
                      (floor (- v min-v) gcd-step))))
          (setq word (logior word (ash (logand u mask) (* i stride))))))))

  (defun consttab-emit-packed-extract (word stride idx min-v gcd-step signed-p)
    "Build IR extracting entry IDX from packed constant WORD with STRIDE bits/entry."
    (let* ((shift-expr (consttab-ir-scale idx stride))
           (shifted (consttab-ir-rshift-var word shift-expr))
           (masked (list 'logand shifted (dioph-mask stride)))
           (ext (if signed-p (list 'sext stride masked) masked)))
      (consttab-ir-reconstruct ext min-v gcd-step)))

  (defun consttab-gen-packed-const (vec idx stats &key (target-bits 64))
    "Strategy 3: packed single-constant bit-table in 32-bit or 64-bit immediate,
     trying raw, min-shifted, affine-normalized, and signed sign-extending encodings
     at both exact bit-width and power-of-two stride."
    (let ((cands nil)
          (n (getf stats :n))
          (min-v (getf stats :min))
          (gcd-step (getf stats :gcd))
          (norm-bits (getf stats :norm-bits))
          (raw-bits (getf stats :raw-bits))
          (signed-bits (getf stats :signed-bits))
          (signed-p (getf stats :signed-p))
          (seen nil))
      (flet ((try-pack (ebits m-off g-step sgn-p tag)
               (when (and ebits (> ebits 0) (<= ebits 32))
                 (let ((strides (remove-duplicates (list ebits (consttab-next-pow2 ebits)))))
                   (dolist (stride strides)
                     (let ((total (* n stride)))
                       (when (<= total (min 64 target-bits))
                         (let* ((w (consttab-pack-word vec stride m-off g-step sgn-p))
                                (strat (if (<= total 32) :packed-const-32 :packed-const-64))
                                (ir (consttab-emit-packed-extract w stride idx m-off g-step sgn-p))
                                (key (list strat stride w m-off g-step sgn-p)))
                           (unless (member key seen :test #'equal)
                             (push key seen)
                             (push (list :strategy strat :ir ir :const w :stride stride
                                         :total-bits total :min-v m-off :gcd g-step :signed-p sgn-p
                                         :note (format nil "~A packed ~Dx~Db (~Db const)" tag n stride total))
                                   cands))))))))))
        ;; 3a. Raw unsigned (no +min or *gcd reconstruction overhead!)
        (when raw-bits
          (try-pack raw-bits 0 1 nil "raw"))
        ;; 3b. Min-shifted unsigned (when min_v /= 0 and saves bits)
        (when (/= min-v 0)
          (let ((mbits (max 1 (integer-length (getf stats :span)))))
            (try-pack mbits min-v 1 nil "shifted")))
        ;; 3c. Full affine-normalized (min_v + gcd_step * u_i)
        (when (> gcd-step 1)
          (try-pack norm-bits min-v gcd-step nil "affine-norm"))
        ;; 3d. Signed sign-extending extraction (no +min_v!)
        (when signed-p
          (try-pack signed-bits 0 1 t "signed")))
      (nreverse cands)))

  (defun consttab-gen-bitwise-and-poly (vec idx stats &key (target-bits 64))
    "Strategy 4: bitwise closed forms, 2-segment piecewise clamp/step, Diophantine
     multiply-shift magic, and exact low-degree modular polynomials over Z/2^w Z."
    (let ((cands nil)
          (n (getf stats :n))
          (min-v (getf stats :min))
          (max-v (getf stats :max))
          (ibits (max 1 (integer-length (max 1 (1- (getf stats :n)))))))
      ;; 4a. Bitwise closed forms: popcount, parity, Gray, bitrev, ctz, clz, logand/logior/logxor with const
      (flet ((check-fn (label ir)
               (when (consttab-verify-ir vec ir idx :target-bits target-bits)
                 (push (list :strategy :bitwise-closed :ir ir :note label) cands))))
        (check-fn "popcount(x)" (list 'popcount idx))
        (check-fn "parity(x)" (list 'logand (list 'popcount idx) 1))
        (check-fn "gray(x)" (list 'logxor idx (list 'ash idx -1)))
        ;; Constant-mask bitwise ops: (logxor/logand/logior idx C)
        (when (and (>= n 2) (>= min-v 0))
          (let ((c-xor (logxor 0 (svref vec 0)))
                (c-ior (svref vec 0))
                (c-and (svref vec (1- n))))
            (check-fn (format nil "xor #x~X" c-xor) (list 'logxor idx c-xor))
            (check-fn (format nil "ior #x~X" c-ior) (list 'logior idx c-ior))
            (check-fn (format nil "and #x~X" c-and) (list 'logand idx c-and))))
        ;; Power-of-two bit-reversal (n = 2^k, 2 <= k <= 6)
        (when (and (>= n 4) (<= n 64) (dioph-pow2-exp n))
          (let ((k (dioph-pow2-exp n)))
            (check-fn (format nil "bitrev-~D(x)" k) (list 'bitrev idx k))))
        ;; ctz / clz on bounded domain width (ibits, 8, 16, 32)
        (when (>= n 4)
          (dolist (w (remove-duplicates (list ibits 8 16 32)))
            (check-fn (format nil "ctz-~D(x)" w) (list 'ctz idx w))
            (check-fn (format nil "clz-~D(x)" w) (list 'clz idx w)))))

      ;; 4b. Piecewise 2-segment step (if (< idx split) a b) or clamped linear min/max
      (when (and (>= n 3) (<= n 64))
        ;; Step function: first split entries == a, rest == b
        (let* ((a (svref vec 0))
               (split (loop for i from 1 below n when (/= (svref vec i) a) return i)))
          (when (and split (< split n))
            (let ((b (svref vec split)) (ok t))
              (loop for i from split below n do
                (unless (= (svref vec i) b) (setq ok nil) (return)))
              (when ok
                (push (list :strategy :piecewise-clamp
                            :ir (list 'if (list '< idx split) a b)
                            :note (format nil "step split@~D {~D,~D}" split a b))
                      cands)))))
        ;; Clamped linear: min(hi, base + step*x) or max(lo, base + step*x)
        (let ((step-lo (- (svref vec 1) (svref vec 0)))
              (step-hi (- (svref vec (1- n)) (svref vec (- n 2)))))
          (when (/= step-lo 0)
            (let ((ir (list 'min max-v (consttab-ir-add (consttab-ir-scale idx step-lo) (svref vec 0)))))
              (when (consttab-verify-ir vec ir idx :target-bits target-bits)
                (push (list :strategy :piecewise-clamp :ir ir :note "min-clamped affine") cands)))
            (let ((ir (list 'max min-v (consttab-ir-add (consttab-ir-scale idx step-lo) (svref vec 0)))))
              (when (consttab-verify-ir vec ir idx :target-bits target-bits)
                (push (list :strategy :piecewise-clamp :ir ir :note "max-clamped affine") cands))))
          (when (/= step-hi 0)
            (let* ((base-hi (- (svref vec (1- n)) (* step-hi (1- n))))
                   (ir1 (list 'max min-v (consttab-ir-add (consttab-ir-scale idx step-hi) base-hi)))
                   (ir2 (list 'min max-v (consttab-ir-add (consttab-ir-scale idx step-hi) base-hi))))
              (when (consttab-verify-ir vec ir1 idx :target-bits target-bits)
                (push (list :strategy :piecewise-clamp :ir ir1 :note "max-clamped tail affine") cands))
              (when (consttab-verify-ir vec ir2 idx :target-bits target-bits)
                (push (list :strategy :piecewise-clamp :ir ir2 :note "min-clamped tail affine") cands))))))

      ;; 4c. Exact multiply-shift magic: ((idx * M + A) >> S) & mask  (+ min_v)
      ;;     Covers monotone rational/quasi-linear tables via exact interval intersection on M:
      ;;     For each i: (v_i - min_v) * 2^S <= i*M + A < (v_i - min_v + 1) * 2^S.
      (when (and (>= n 3) (<= n 64))
        (let ((u (make-array n))
              (max-u 0))
          (dotimes (i n)
            (let ((uv (- (svref vec i) min-v)))
              (setf (svref u i) uv)
              (when (> uv max-u) (setq max-u uv))))
          (block found-magic
            (loop for s from 1 to 16
                  for scale = (ash 1 s) do
                    ;; Try A in {0, (u0 * scale) + scale/2} and derive tight bounds on M from i >= 1
                    (dolist (a-off (list 0 (ash scale -1) (1- scale)))
                      (let* ((a (+ (* (svref u 0) scale) a-off))
                             (m-lo (- (ash 1 30)))
                             (m-hi (ash 1 30)))
                        (loop for i from 1 below n do
                          (let* ((lo-num (- (* (svref u i) scale) a))
                                 (hi-num (- (* (1+ (svref u i)) scale) 1 a))
                                 (mi-lo (dioph-ceil-div lo-num i))
                                 (mi-hi (dioph-floor-div hi-num i)))
                            (when (> mi-lo m-lo) (setq m-lo mi-lo))
                            (when (< mi-hi m-hi) (setq m-hi mi-hi))
                            (when (> m-lo m-hi) (return))))
                        (when (and (<= m-lo m-hi) (> m-lo 0))
                          (let* ((m m-lo)
                                 (ir (consttab-ir-add
                                       (list 'ash (consttab-ir-add (consttab-ir-scale idx m) a) (- s))
                                       min-v)))
                            (when (consttab-verify-ir vec ir idx :target-bits target-bits)
                              (push (list :strategy :mul-shift-magic :ir ir :mul m :add a :shift s
                                          :note (format nil "mul-shift ((x*~D+~D)>>~D)+~D" m a s min-v))
                                    cands)
                              (return-from found-magic))))))))))

      ;; 4d. Exact degree-2 and degree-3 integer / modular polynomials via Newton forward differences:
      ;;     d0 = v[0], d1 = v[1]-v[0], d2 = v[2]-2v[1]+v[0], d3 = v[3]-3v[2]+3v[1]-v[0]
      (when (>= n 4)
        (let* ((d0 (svref vec 0))
               (d1 (- (svref vec 1) d0))
               (d2 (+ (svref vec 2) (* -2 (svref vec 1)) d0))
               (d3 (+ (svref vec 3) (* -3 (svref vec 2)) (* 3 (svref vec 1)) (- d0))))
          ;; Degree 2: P(x) = d0 + d1*x + (d2/2)*x*(x-1)
          (when (and (/= d2 0) (= d3 0))
            (let* ((c2-2 d2)
                   (c1-2 (- (* 2 d1) d2))
                   (ir (if (= (mod d2 2) 0)
                           (let ((a2 (floor d2 2))
                                 (a1 (- d1 (floor d2 2))))
                             (consttab-ir-add
                               (list '* idx (consttab-ir-add (consttab-ir-scale idx a2) a1))
                               d0))
                           ;; Odd d2 (e.g. triangular numbers x*(x+1)/2): ((x*(c2_2*x + c1_2)) >> 1) + d0
                           (consttab-ir-add
                             (list 'ash (list '* idx (consttab-ir-add (consttab-ir-scale idx c2-2) c1-2)) -1)
                             d0))))
              (when (consttab-verify-ir vec ir idx :target-bits target-bits)
                (push (list :strategy :mod-poly :ir ir :degree 2 :note "exact quadratic polynomial") cands))))
          ;; Degree 3 (when 6 divides d3): Horner form c0 + x*(c1 + x*(c2 + x*c3))
          (when (and (/= d3 0) (= (mod d3 6) 0) (= (mod (- d2 d3) 2) 0))
            (let* ((a3 (floor d3 6))
                   (a2 (floor (- d2 d3) 2))
                   (a1 (- d1 a2 a3))
                   (ir (consttab-ir-add
                         (list '* idx
                               (consttab-ir-add
                                 (list '* idx (consttab-ir-add (consttab-ir-scale idx a3) a2))
                                 a1))
                         d0)))
              (when (consttab-verify-ir vec ir idx :target-bits target-bits)
                (push (list :strategy :mod-poly :ir ir :degree 3 :note "exact cubic polynomial") cands))))))
      (nreverse cands)))

  (defun consttab-gen-coalesced-loads (vec idx stats &key (target-bits 64))
    "Strategy 5: coalesced wide-word loads (e.g., 4xu8 -> u32, 8xu8 -> u64, 8xu4 -> u32,
     16xu4 -> u64, 2xu16 -> u32, 4xu16 -> u64) with shift+mask extraction."
    (let ((cands nil)
          (n (getf stats :n))
          (min-v (getf stats :min))
          (gcd-step (getf stats :gcd))
          (norm-bits (getf stats :norm-bits))
          (raw-bits (getf stats :raw-bits))
          (signed-bits (getf stats :signed-bits))
          (signed-p (getf stats :signed-p))
          (seen nil))
      (flet ((try-coalesce (wbits ebits m-off g-step sgn-p)
               (when (and (<= wbits target-bits) (<= ebits (floor wbits 2)) (dioph-pow2-exp ebits))
                 (let* ((per-word (floor wbits ebits))
                        (nwords (ceiling n per-word))
                        (words (make-array nwords :initial-element 0))
                        (mask (dioph-mask ebits))
                        (key (list wbits ebits m-off g-step sgn-p)))
                   (unless (member key seen :test #'equal)
                     (push key seen)
                     (dotimes (i n)
                       (let* ((wi (floor i per-word))
                              (lane (mod i per-word))
                              (v (svref vec i))
                              (u (if sgn-p (logand v mask) (floor (- v m-off) g-step))))
                         (setf (svref words wi)
                               (logior (svref words wi) (ash (logand u mask) (* lane ebits))))))
                     (let ((ir (list :coalesced-load :word-bits wbits :elem-bits ebits
                                     :words words :index idx
                                     :min-v m-off :gcd g-step :signed-p sgn-p)))
                       (push (list :strategy :coalesced-word-load :ir ir
                                   :word-bits wbits :elem-bits ebits :nwords nwords
                                   :note (format nil "coalesced ~Dxu~D -> ~Dxu~D"
                                                 n ebits nwords wbits))
                             cands)))))))
        (dolist (wbits (if (>= target-bits 64) '(32 64) '(32)))
          ;; Raw unsigned power-of-two element widths (u1, u2, u4, u8, u16)
          (when (and raw-bits (<= raw-bits 16))
            (let ((eb (consttab-next-pow2 raw-bits)))
              (try-coalesce wbits eb 0 1 nil)
              (when (< eb 8) (try-coalesce wbits 8 0 1 nil))))
          ;; Signed power-of-two element widths (s8, s16)
          (when (and signed-p (<= signed-bits 16))
            (let ((eb (max 8 (consttab-next-pow2 signed-bits))))
              (try-coalesce wbits eb 0 1 t)))
          ;; Normalized narrower packing (when shifting/gcd shrinks element width)
          (when (and (or (/= min-v 0) (> gcd-step 1)) (<= norm-bits 8))
            (let ((eb (consttab-next-pow2 norm-bits)))
              (try-coalesce wbits eb min-v gcd-step nil)))))
      (nreverse cands)))

  (defun consttab-gen-vec-lut (vec idx stats prof)
    "Strategy 6: register-resident vector byte-permute (or 16-bit permute) LUT."
    (let ((cands nil)
          (n (getf stats :n))
          (min-v (getf stats :min))
          (gcd-step (getf stats :gcd))
          (norm-bits (getf stats :norm-bits))
          (raw-bits (getf stats :raw-bits))
          (signed-bits (getf stats :signed-bits))
          (signed-p (getf stats :signed-p)))
      (flet ((try-vec (vbits lbits m-off g-step sgn-p)
               (let* ((cap (floor vbits lbits))
                      (tbl (make-array cap :initial-element 0))
                      (mask (dioph-mask lbits)))
                 (when (<= n cap)
                   (dotimes (i n)
                     (let* ((v (svref vec i))
                            (u (if sgn-p (logand v mask) (floor (- v m-off) g-step))))
                       (setf (svref tbl i) (logand u mask))))
                   (let ((ir (list :vec-lut :vec-bits vbits :lane-bits lbits
                                   :table tbl :index idx
                                   :min-v m-off :gcd g-step :signed-p sgn-p)))
                     (push (list :strategy :vec-lut :ir ir :vec-bits vbits :lane-bits lbits
                                 :note (format nil "~Db vector LUT (~Dxu~D)" vbits cap lbits))
                           cands))))))
        ;; Byte-permute LUT (16-entry / 32-entry / 64-entry)
        (let ((vbits (cond ((and (<= n 16) (getf prof :has-vec-lut-16)) 128)
                           ((and (<= n 32) (getf prof :has-vec-lut-32)) 256)
                           ((and (<= n 64) (getf prof :has-vec-lut-64)) 512)
                           (t nil))))
          (when vbits
            (cond
              ((and raw-bits (<= raw-bits 8))
               (try-vec vbits 8 0 1 nil))
              ((and signed-p (<= signed-bits 8))
               (try-vec vbits 8 0 1 t))
              ((<= norm-bits 8)
               (try-vec vbits 8 min-v gcd-step nil)))))
        ;; 16-bit lane permute LUT on 512-bit capable targets (up to 32 entries)
        (when (and (<= n 32) (getf prof :has-vec-lut-64))
          (cond
            ((and raw-bits (> raw-bits 8) (<= raw-bits 16))
             (try-vec 512 16 0 1 nil))
            ((and signed-p (> signed-bits 8) (<= signed-bits 16))
             (try-vec 512 16 0 1 t)))))
      (nreverse cands)))

  ;;; ============================================================================
  ;;; 7. Unified synthesizer: CONSTTAB-SYNTHESIZE
  ;;; ============================================================================

  (defun consttab-synthesize (values idx-expr &key model (target-bits 64) (prefer-vector-p nil))
    "Synthesize, exhaustively verify, and price all applicable constant-table lowerings for
     VALUES (list or vector of integers) indexed by IDX-EXPR on MODEL.
     Returns a plist:
       (:ir IR :strategy STRAT :cost COST :ops OPS :loads LOADS :verified T
        :baseline-cost BCOST :speedup RATIO :model MODEL :stats STATS
        :candidates ((:strategy ... :cost ... :ir ...) ...))."
    (let* ((vec (consttab-to-vec values))
           (n (length vec)))
      (unless (> n 0)
        (error "consttab-synthesize: empty constant table"))
      (let* ((stats (consttab-table-stats vec))
             (prof (consttab-model-profile model :target-bits target-bits))
             (ebits (consttab-elem-bits-for-range (getf stats :min) (getf stats :max)))
             (raw-cands
               (append
                 (consttab-gen-trivial vec idx-expr stats)
                 (consttab-gen-bitmask vec idx-expr stats)
                 (consttab-gen-packed-const vec idx-expr stats :target-bits target-bits)
                 (consttab-gen-bitwise-and-poly vec idx-expr stats :target-bits target-bits)
                 (consttab-gen-coalesced-loads vec idx-expr stats :target-bits target-bits)
                 (consttab-gen-vec-lut vec idx-expr stats prof)
                 (list (list :strategy :table-load
                             :ir (list :table-load :elem-bits ebits :values vec :index idx-expr)
                             :note (format nil "baseline ~Dxu~D load" n ebits)))))
             (proved nil)
             (base-cost nil))
        ;; Exhaustively verify EVERY candidate on all 0 <= i < n and price on PROF!
        (dolist (c raw-cands)
          (let ((ir (getf c :ir)))
            (multiple-value-bind (ok mismatch)
                (consttab-verify-ir vec ir idx-expr :target-bits target-bits)
              (declare (ignore mismatch))
              (when ok
                (multiple-value-bind (cost ops loads)
                    (consttab-cost-ir ir idx-expr prof :prefer-vector-p prefer-vector-p)
                  (let ((entry (append (list :strategy (getf c :strategy)
                                             :cost cost :ops ops :loads loads :verified t
                                             :ir ir :note (getf c :note))
                                       c)))
                    (when (eq (getf c :strategy) :table-load)
                      (setq base-cost cost))
                    (push entry proved)))))))
        (setq proved
              (sort proved
                    (lambda (a b)
                      (let ((ca (getf a :cost)) (cb (getf b :cost)))
                        (cond
                          ((< ca (- cb +consttab-eps+)) t)
                          ((> ca (+ cb +consttab-eps+)) nil)
                          ;; Tie-break: fewer loads, then fewer ops, then deterministic strategy order
                          ((/= (getf a :loads) (getf b :loads)) (< (getf a :loads) (getf b :loads)))
                          ((/= (getf a :ops) (getf b :ops)) (< (getf a :ops) (getf b :ops)))
                          (t (< (or (position (getf a :strategy) *consttab-strategies*) 99)
                                (or (position (getf b :strategy) *consttab-strategies*) 99))))))))
        (let* ((best (first proved))
               (bcost (or base-cost (getf best :cost)))
               (best-cost (getf best :cost)))
          (list :ir (getf best :ir)
                :strategy (getf best :strategy)
                :cost best-cost
                :ops (getf best :ops)
                :loads (getf best :loads)
                :verified t
                :note (getf best :note)
                :baseline-cost bcost
                :speedup (if (> best-cost 0.0d0) (/ bcost best-cost) 999.0d0)
                :model (getf prof :model)
                :profile prof
                :stats stats
                :candidates proved)))))

  ;;; ============================================================================
  ;;; 8. Perfect Hash Solver: CONSTTAB-FIND-PHASH (port of ucas phash)
  ;;; ============================================================================

  (defparameter *consttab-phash-multipliers*
    '(#x00000001 #x00000003 #x00000005 #x00000007 #x0000000B #x0000000D #x00000011 #x0000001D
      #x00000025 #x0000003D #x00000047 #x00000083 #x00000101 #x00000103 #x00000205 #x00000409
      #x00010001 #x00010101 #x01010101 #x01000193 #x045D9F3B #x119DE1F3 #x27D4EB2D #x45D9F3B
      #x5BD1E995 #x85EBCA6B #x9E3779B1 #x9E3779B9 #xA5A5A5A5 #xB5297A4D #xC2B2AE35 #xCC9E2D51
      #x1B873593 #x165667B1 #x27220A95 #x6C62272E #x7FEB352D #x846CA68B #x94D049BB #xBF58476D
      #xDE5FB9D2 #xE6546B64 #xF1357AEA #xF350691B)
    "deterministic odd mixing constants searched first by CONSTTAB-FIND-PHASH")

  (defun consttab-phash-eval (form k mul shift xor-shift mask bits)
    (let ((x (dioph-mod-2w k bits)))
      (ecase form
        (:bit-extract
         (logand (ash x (- shift)) mask))
        (:mul-shift
         (logand (ash (dioph-mod-2w (* x mul) bits) (- shift)) mask))
        (:xor-mul-shift
         (let ((xf (logxor x (ash x (- xor-shift)))))
           (logand (ash (dioph-mod-2w (* xf mul) bits) (- shift)) mask))))))

  (defun consttab-phash-injective-p (keys form mul shift xor-shift m bits)
    "Verify injectivity of hash across all KEYS into [0, M-1]. Returns slots vector or nil."
    (let ((slots (make-array m :initial-element nil))
          (mask (1- m)))
      (dotimes (i (length keys) slots)
        (let* ((k (svref keys i))
               (h (consttab-phash-eval form k mul shift xor-shift mask bits)))
          (when (svref slots h)
            (return-from consttab-phash-injective-p nil))
          (setf (svref slots h) k)))))

  (defun consttab-find-phash (keys &key model (bits 32) (max-table-size 256) (idx-expr 'k))
    "Find an injective perfect hash mapping distinct integer KEYS into a power-of-two table
     of size <= MAX-TABLE-SIZE, verified across every key and priced against a binary compare
     chain on MODEL.
     Tries (1) pure bit-extract (0 multiplies), (2) multiply-shift, (3) xor-fold + multiply-shift."
    (let* ((kvec (consttab-to-vec keys))
           (n (length kvec))
           (prof (consttab-model-profile model :target-bits bits)))
      (unless (> n 0)
        (error "consttab-find-phash: empty key set"))
      ;; Reject duplicate keys up front
      (dotimes (i n)
        (loop for j from (1+ i) below n do
          (when (= (svref kvec i) (svref kvec j))
            (error "consttab-find-phash: duplicate key ~D" (svref kvec i)))))
      (let* ((min-m (consttab-next-pow2 n))
             (max-m (max min-m max-table-size))
             (best nil)
             ;; Binary-search compare chain baseline cost: ~ceil(log2(n)) * (cmp + branch/cmov)
             (depth (max 1 (integer-length (max 1 (1- n)))))
             (chain-cost (* (float depth 1.0d0)
                            (+ (getf prof :alu-lat) (getf prof :sel-lat) 1.2d0))))
        (flet ((accept (form mul shift xor-shift m slots)
                 (let* ((mask (1- m))
                        (ir (ecase form
                              (:bit-extract
                               (list 'logand (consttab-ir-rshift-var idx-expr shift) mask))
                              (:mul-shift
                               (list 'logand
                                     (consttab-ir-rshift-var (list 'wrap bits (list '* idx-expr mul)) shift)
                                     mask))
                              (:xor-mul-shift
                               (list 'logand
                                     (consttab-ir-rshift-var
                                       (list 'wrap bits (list '* (list 'logxor idx-expr (list 'ash idx-expr (- xor-shift))) mul))
                                       shift)
                                     mask))))
                        (hash-cost (consttab-cost-ir ir idx-expr prof))
                        ;; Hash + indexed table lookup vs compare chain; slight penalty for larger tables
                        (total (+ hash-cost (getf prof :load-lat)
                                  (* 0.15d0 (max 0 (- (consttab-ilog2 m) (consttab-ilog2 min-m)))))))
                   (when (or (null best) (< total (- (getf best :cost) +consttab-eps+)))
                     (setq best (list :ok t :form form :mul mul :shift shift :xor-shift xor-shift
                                      :mask mask :table-size m :bits bits :nkeys n
                                      :slots slots :ir ir :hash-cost hash-cost
                                      :cost total :chain-cost chain-cost
                                      :beats-chain-p (< total chain-cost)
                                      :model (getf prof :model)))))))
          ;; Search table sizes from min-m up to max-m (powers of 2)
          (loop for m = min-m then (ash m 1)
                while (<= m max-m) do
                  (let ((mbits (consttab-ilog2 m)))
                    ;; Form 1: pure bit-extract (0 multiplies!)
                    (loop for sh from 0 to (- bits mbits) do
                      (let ((slots (consttab-phash-injective-p kvec :bit-extract 1 sh 0 m bits)))
                        (when slots
                          (accept :bit-extract 1 sh 0 m slots)
                          (return))))
                    ;; Form 2: multiply-shift ((k * mul) >> shift) & mask
                    (unless (and best (eq (getf best :form) :bit-extract) (= (getf best :table-size) min-m))
                      (block found-ms
                        (let ((shifts (remove-duplicates (list (- bits mbits)
                                                               (max 0 (- bits mbits 4))
                                                               (max 0 (- bits mbits 8))
                                                               (max 0 (- 16 mbits))
                                                               0))))
                          (dolist (mul *consttab-phash-multipliers*)
                            (dolist (sh shifts)
                              (let ((slots (consttab-phash-injective-p kvec :mul-shift mul sh 0 m bits)))
                                (when slots
                                  (accept :mul-shift mul sh 0 m slots)
                                  (return-from found-ms)))))
                          ;; Deterministic LCG multiplier exploration if preset multipliers didn't hit
                          (let ((cand #x9E3779B9))
                            (dotimes (step 256)
                              (declare (ignore step))
                              (setq cand (logior 1 (dioph-mod-2w (+ (* cand 1664525) 1013904223) bits)))
                              (let ((sh (- bits mbits)))
                                (let ((slots (consttab-phash-injective-p kvec :mul-shift cand sh 0 m bits)))
                                  (when slots
                                    (accept :mul-shift cand sh 0 m slots)
                                    (return-from found-ms)))))))))
                    ;; Form 3: xor-fold + multiply-shift (if Form 1 and Form 2 missed at this M)
                    (unless (and best (= (getf best :table-size) m))
                      (block found-xms
                        (dolist (xs '(4 8 12 16))
                          (when (< xs bits)
                            (dolist (mul (subseq *consttab-phash-multipliers* 0 16))
                              (let* ((sh (- bits mbits))
                                     (slots (consttab-phash-injective-p kvec :xor-mul-shift mul sh xs m bits)))
                                (when slots
                                  (accept :xor-mul-shift mul sh xs m slots)
                                  (return-from found-xms)))))))))
                  ;; Stop expanding table once we have a solution and m >= 2 * min-m
                  (when (and best (>= m (ash min-m 1))) (return))))
        (or best (list :ok nil :nkeys n :max-table-size max-m :chain-cost chain-cost
                       :model (getf prof :model))))))

  ;;; ============================================================================
  ;;; 9. Declarative DEFINE-CONST-LUT macro & live core:rules hook
  ;;; ============================================================================

  (defun consttab-ir-to-lisp (ir)
    "Compile a pure-scalar synthesized IR form into executable Common Lisp / ctil code.
     Returns NIL if IR uses non-scalar forms (:coalesced-load, :vec-lut, :table-load)."
    (cond
      ((or (integerp ir) (symbolp ir)) ir)
      ((not (consp ir)) nil)
      ((member (car ir) '(:coalesced-load :vec-lut :table-load)) nil)
      ((eq (car ir) 'popcount)
       `(logcount ,(consttab-ir-to-lisp (second ir))))
      ((eq (car ir) 'ctz)
       `(consttab-ctz ,(consttab-ir-to-lisp (second ir)) ,(or (third ir) 64)))
      ((eq (car ir) 'clz)
       `(consttab-clz ,(consttab-ir-to-lisp (second ir)) ,(or (third ir) 64)))
      ((eq (car ir) 'bitrev)
       `(consttab-bitrev ,(consttab-ir-to-lisp (second ir)) ,(third ir)))
      (t
       (let ((args (mapcar #'consttab-ir-to-lisp (cdr ir))))
         (when (every (lambda (a orig) (or a (null orig))) args (cdr ir))
           (cons (car ir) args))))))

  (defun consttab-try-rewrite (expr &key model (target-bits 64))
    "Rewrite hook for (CONST-LUT #(v0 v1 ...) idx-expr [:model M]): returns the cheapest
     proved scalar bit-hack IR when it beats baseline :table-load, else NIL."
    (when (and (consp expr) (eq (car expr) 'const-lut) (>= (length expr) 3))
      (let* ((raw-tbl (second expr))
             (tbl (if (and (consp raw-tbl) (eq (car raw-tbl) 'quote)) (second raw-tbl) raw-tbl))
             (idx-expr (third expr))
             (eff-model (or model (getf (cdddr expr) :model) *cost-cpu*)))
        (when (and (or (vectorp tbl) (listp tbl)) (> (length tbl) 0)
                   (every #'integerp (if (vectorp tbl) (coerce tbl 'list) tbl)))
          (let* ((res (consttab-synthesize tbl idx-expr :model eff-model :target-bits target-bits))
                 (best-strat (getf res :strategy))
                 (best-ir (getf res :ir)))
            (cond
              ((not (member best-strat '(:table-load :coalesced-word-load :vec-lut)))
               best-ir)
              (t
               ;; If best was a memory/vector form, check if a proved scalar bit-hack still beats table-load
               (let ((b-cost (getf res :baseline-cost))
                     (scalar (find-if (lambda (c)
                                        (not (member (getf c :strategy)
                                                     '(:table-load :coalesced-word-load :vec-lut))))
                                      (getf res :candidates))))
                 (when (and scalar (< (getf scalar :cost) (- b-cost +consttab-eps+)))
                   (getf scalar :ir))))))))))

  (register-identity-rewrite-hook :consttab '(const-lut) #'consttab-try-rewrite)

  (defmacro define-const-lut (name (idx &key model (target-bits 64)) values)
    "Define function NAME(IDX) compiled at macroexpansion time into the target model's
     cheapest proved bit-hack (or constant-table fallback when memory lookup wins)."
    (let* ((raw (if (and (consp values) (eq (car values) 'quote)) (second values) values))
           (vec (consttab-to-vec raw))
           (res (consttab-synthesize vec idx :model (or model *cost-cpu*) :target-bits target-bits))
           (ir (getf res :ir))
           (lisp-body (consttab-ir-to-lisp ir))
           (tbl-sym (gensym (format nil "*~A-TBL*" name))))
      (if lisp-body
          `(defun ,name (,idx)
             ,(format nil "Synthesized constant LUT (~A, ~A, cost ~,2F vs load ~,2F)"
                      (getf res :strategy) (getf res :note)
                      (getf res :cost) (getf res :baseline-cost))
             ,lisp-body)
          `(progn
             (defparameter ,tbl-sym ,vec)
             (defun ,name (,idx)
               ,(format nil "Constant LUT fallback (~A, cost ~,2F)"
                        (getf res :strategy) (getf res :cost))
               (svref ,tbl-sym ,idx)))))))
