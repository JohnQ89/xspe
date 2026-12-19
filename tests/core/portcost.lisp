;;;; Per-execution-port pressure, macro-fusion and pipeline-interleaving cost tests.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :core)

(defun assert-near (got want label &optional (eps 1.0d-6))
  (unless (and (numberp got) (<= (abs (- (float got 1.0d0) (float want 1.0d0))) eps))
    (error "~A: got ~S, expected ~S" label got want)))

(defun assert-topo-valid (ops label)
  (let ((n (length ops))
        (i 0))
    (dolist (op ops)
      (dolist (d (getf op :deps))
        (unless (and (integerp d) (>= d 0) (< d i) (< d n))
          (error "~A: invalid dependency ~S at index ~D" label d i)))
      (incf i))))

;;; 1. Exact Hall / steady-state overlapping port-set bottleneck checks.
;; Zen 4: :crypto-round on (FP0 FP1) overlaps :vec-shuffle on (FP1 FP2) at FP1.
;; Hall subset {FP0, FP1, FP2} has demand (10 + 8) / 3 = 6.0 cycles (> max(5.0, 4.0)).
;; Disjoint :alu (ALU0..3, cap 4) and :load (AGU0..2, cap 3) execute in parallel.
(multiple-value-bind (cyc pr busiest uops)
    (port-bottleneck-cycles :znver4 '((:crypto-round 10) (:vec-shuffle 8)))
  (declare (ignore pr))
  (assert-near cyc 6.0d0 "znver4 overlapping FP0/FP1/FP2")
  (unless (and (= uops 18) (equal busiest '("FP0" "FP1" "FP2")))
    (error "znver4 busiest ports ~S uops ~D" busiest uops)))

(multiple-value-bind (cyc pr busiest uops)
    (port-bottleneck-cycles :znver4 '((:crypto-round 10) (:vec-shuffle 8) (:alu 4) (:load 3)))
  (declare (ignore pr busiest))
  (assert-near cyc 6.0d0 "znver4 disjoint ALU+AGU parallel")
  (unless (= uops 25) (error "znver4 total uops ~D" uops)))

;; Zen 5: 4 shuffle pipes (FP0..FP3) relieve FP1 overlap -> bottleneck drops to 5.0 (FP0 FP1).
(multiple-value-bind (cyc pr busiest uops)
    (port-bottleneck-cycles :znver5 '((:crypto-round 10) (:vec-shuffle 8)))
  (declare (ignore pr uops))
  (assert-near cyc 5.0d0 "znver5 relieved shuffle overlap")
  (unless (equal busiest '("FP0" "FP1"))
    (error "znver5 busiest ports ~S" busiest)))

;; Skylake: :crypto-round on p0 and :vec-shuffle on p5 run in parallel; adding :vec-alu on p0/p1/p5 balances across 3 pipes.
(assert-near (port-bottleneck-cycles :skl '((:crypto-round 4) (:vec-shuffle 4)))
             4.0d0 "skl disjoint p0/p5")
(assert-near (port-bottleneck-cycles :skl '((:crypto-round 4) (:vec-shuffle 4) (:vec-alu 4)))
             4.0d0 "skl balanced p0/p1/p5")
(assert-near (port-bottleneck-cycles :skl '((:crypto-round 6) (:vec-shuffle 4) (:vec-alu 4)))
             6.0d0 "skl p0 bottleneck")

;; Core 2: lacks hardware :crypto-round; single load port p2 and multi-uop shuffle on p0/p1/p5.
(unless (null (port-bottleneck-cycles :core2 '((:crypto-round 1))))
  (error "core2 must not price unsupported :crypto-round"))
(assert-near (port-bottleneck-cycles :core2 '((:load 4) (:alu 6)))
             4.0d0 "core2 single load port")

;; A57: crypto on F0, shuffle on F1 run in parallel; load on L is 1/cycle.
(assert-near (port-bottleneck-cycles :a57 '((:crypto-round 4) (:vec-shuffle 4) (:load 4)))
             4.0d0 "a57 disjoint F0/F1/L")

;; A78C: crypto and shuffle share V0/V1 (cap 2) -> (6 + 4) / 2 = 5.0 while L0/L1 and I0..M run in parallel.
(assert-near (port-bottleneck-cycles :a78c '((:crypto-round 6) (:vec-shuffle 4) (:load 6) (:alu 8)))
             5.0d0 "a78c shared V0/V1")

;; G4 (Cortex-X4): explicit :port-caps (I cap 6, L cap 3, V0..V3 cap 1 each; crypto/shuffle on V0/V1).
(assert-near (port-bottleneck-cycles :g4 '((:crypto-round 4) (:vec-shuffle 4) (:vec-alu 4) (:alu 6) (:load 3)))
             4.0d0 "g4 multi-cap ports")

;; Native cost-model row fallback (:vfma on znver4 and skl).
(assert-near (port-bottleneck-cycles :znver4 '((:vfma 4))) 2.0d0 "znver4 native :vfma row")
(assert-near (port-bottleneck-cycles :skl '((:vfma 4))) 2.0d0 "skl native :vfma row")

;;; 2. Macro-fusion and serializing op accounting.
(defmodel no-fuse-cpu :family example :cache-line 64 :load-use-latency 4 :mispredict 12
  :taken-branch-penalty 1 :uop-cache-size 16 :dispatch 2
  :ports ("A0" "A1" "L0" "B0") :pipe-width 2 :pipe-queue 8 :macro-fusion nil
  :port-classes ((:alu 1 0.5 1 ("A0" "A1"))
                 (:cmp 1 0.5 1 ("A0" "A1") :fusible :branch)
                 (:load 4 1 1 ("L0"))
                 (:branch 1 1 1 ("B0"))
                 (:serialize 20 20 8 ("A0" "A1" "B0") :serializing t)))

(defmodel fuse-cpu :family example :cache-line 64 :load-use-latency 4 :mispredict 12
  :taken-branch-penalty 1 :uop-cache-size 16 :dispatch 2
  :ports ("A0" "A1" "L0" "B0") :pipe-width 2 :pipe-queue 8 :macro-fusion t
  :port-classes ((:alu 1 0.5 1 ("A0" "A1"))
                 (:cmp 1 0.5 1 ("A0" "A1") :fusible :branch)
                 (:load 4 1 1 ("L0"))
                 (:branch 1 1 1 ("B0"))
                 (:serialize 20 20 8 ("A0" "A1" "B0") :serializing t)))

(let ((nf (gate-sequence-cost :no-fuse-cpu :cached-bit))
      (ff (gate-sequence-cost :fuse-cpu :cached-bit))
      (sp (gate-sequence-cost :fuse-cpu :serializing-probe)))
  (unless (and (= (getf nf :uops) 3) (= (getf nf :fused) 0)
               (= (getf ff :uops) 2) (= (getf ff :fused) 1)
               (> (getf sp :cycles) (* 3.0d0 (getf ff :cycles)))
               (getf sp :serializing))
    (error "macro-fusion gate check failed: nf=~S ff=~S sp=~S" nf ff sp)))

;; Serializing ops never fuse even when followed by :branch on a :macro-fusion t model.
(multiple-value-bind (fops fcnt)
    (macro-fuse-ops :fuse-cpu (expand-pipeline-lanes :fuse-cpu '((:id :s :class :serialize) (:id :b :class :branch :deps (:s))) 1))
  (unless (and (= fcnt 0) (= (length fops) 2))
    (error "serializing op must not fuse: ~D ~S" fcnt fops)))

;; Backedge macro-fusion in loop-width-cost (:cmp-branch-backedge t).
(let ((k-back '(:strategy :loop :latency 1 :rtp 1 :bytes 16 :uops 15 :branch-bytes 2 :cmp-branch-backedge t)))
  (unless (< (loop-width-cost :fuse-cpu k-back 1)
             (loop-width-cost :no-fuse-cpu k-back 1))
    (error "macro-fusion backedge did not lower decode cost")))

(dolist (m '(:znver4 :znver5 :skl :core2 :a57 :a78c :g4))
  (let ((cb (gate-sequence-cost m :cached-bit))
        (sp (gate-sequence-cost m :serializing-probe)))
    (unless (and (= (getf cb :fused) 1) (= (getf cb :uops) 2)
                 (< (getf cb :cycles) (getf sp :cycles))
                 (> (getf sp :uops) (getf cb :uops)))
      (error "gate pricing failed on ~S: cb=~S sp=~S" m cb sp))
    (format t "GATE ~S cached-uops=~D fused=~D cached-cyc=~D probe-cyc=~D~%"
            m (getf cb :uops) (getf cb :fused)
            (round (getf cb :cycles)) (round (getf sp :cycles)))))

;;; 3. Pipeline-interleaving stall reduction across all 7 CPU models.
;; Multi-cycle vector transform pipeline (3-cycle dependent mix/multiply chain per lane).
(defparameter *stream-vec-stages*
  '((:id :ld   :class :load)
    (:id :cnt  :class :alu)
    (:id :shuf :class :vec-shuffle :deps (:ld))
    (:id :work :class :vec-alu :lat 3 :repeat 6 :deps (:shuf :cnt))
    (:id :st   :class :store :deps (:work))))

(defparameter *stream-crypto-stages*
  '((:id :ld   :class :load)
    (:id :cnt  :class :alu)
    (:id :shuf :class :vec-shuffle :deps (:ld))
    (:id :rnd  :class :crypto-round :repeat 6 :deps (:shuf :cnt))
    (:id :st   :class :store :deps (:rnd))))

(defparameter *loop-backedge-stages*
  '((:id :dec :class :alu)
    (:id :cmp :class :cmp :deps (:dec))
    (:id :br  :class :branch :deps (:cmp))))

;; Workload A: vector transform pipeline across all 7 models (8 independent lanes).
(dolist (m '(:znver4 :znver5 :skl :core2 :a57 :a78c :g4))
  (let* ((res (pipeline-stall-cycles m *stream-vec-stages* 8 :fixed-stages *loop-backedge-stages*))
         (inter-ops (expand-pipeline-lanes m *stream-vec-stages* 8
                                           :fixed-stages *loop-backedge-stages* :order :interleaved)))
    (assert-topo-valid inter-ops (format nil "vec-interleaved-~S" m))
    (unless (and res (> (getf res :saved-cycles) 0.0d0)
                 (> (getf res :stall-reduction) 0.0d0)
                 (= (getf res :fused) 1))
      (error "expected positive vec stall reduction on ~S: ~S" m res))
    (format t "VEC-PIPE ~S k=8 naive=~D inter=~D saved=~D stall-red=~D port=~,2F fused=~D~%"
            m (round (getf res :naive-cycles)) (round (getf res :interleaved-cycles))
            (round (getf res :saved-cycles)) (round (getf res :stall-reduction))
            (getf res :port-cycles) (getf res :fused))))

;; Workload B: crypto-round pipeline across the 6 hardware-crypto models + NIL check on core2.
(unless (null (pipeline-stall-cycles :core2 *stream-crypto-stages* 8))
  (error "core2 must not schedule unsupported :crypto-round pipeline"))

(dolist (m '(:znver4 :znver5 :skl :a57 :a78c :g4))
  (let* ((res (pipeline-stall-cycles m *stream-crypto-stages* 8 :fixed-stages *loop-backedge-stages*))
         (inter-ops (expand-pipeline-lanes m *stream-crypto-stages* 8
                                           :fixed-stages *loop-backedge-stages* :order :interleaved)))
    (assert-topo-valid inter-ops (format nil "crypto-interleaved-~S" m))
    (unless (and res (> (getf res :saved-cycles) 0.0d0)
                 (> (getf res :stall-reduction) 0.0d0)
                 (= (getf res :fused) 1))
      (error "expected positive crypto stall reduction on ~S: ~S" m res))
    (format t "CRYPTO-PIPE ~S k=8 naive=~D inter=~D saved=~D stall-red=~D port=~,2F fused=~D~%"
            m (round (getf res :naive-cycles)) (round (getf res :interleaved-cycles))
            (round (getf res :saved-cycles)) (round (getf res :stall-reduction))
            (getf res :port-cycles) (getf res :fused))))

;;; 4. CHOOSE-LOOP-PLAN integration (stages + port-ops + strategy selection).
(defun make-stage-kernel (strategy stages mode)
  (list :strategy strategy :stages stages :fixed-stages *loop-backedge-stages*
        :schedule-mode mode :cmp-branch-backedge t
        :vectors 1 :vector-budget 12 :gprs 1 :gpr-budget 8
        :bytes 40 :uops 10 :fixed-bytes 16 :fixed-uops 2 :branch-bytes 4 :data-bytes 32))

(dolist (m '(:znver4 :znver5 :skl :core2 :a57 :a78c :g4))
  (let* ((vec-naive (make-stage-kernel :vec-naive *stream-vec-stages* :naive))
         (vec-inter (make-stage-kernel :vec-interleaved *stream-vec-stages* :interleaved))
         (cry-naive (make-stage-kernel :crypto-naive *stream-crypto-stages* :naive))
         (cry-inter (make-stage-kernel :crypto-interleaved *stream-crypto-stages* :interleaved)))
    ;; Planner selects interleaved over naive for vector pipeline on every model.
    (multiple-value-bind (k pad strat cost) (choose-loop-plan m (list vec-naive vec-inter))
      (let ((naive-cost (loop-width-cost m vec-naive k pad)))
        (unless (and (eq strat :vec-interleaved) (< cost naive-cost))
          (error "choose-loop-plan failed to prefer interleaved on ~S: ~S ~S vs ~S" m strat cost naive-cost))
        (format t "PLAN-VEC ~S strat=~S k=~D pad=~D cost-x100=~D naive-x100=~D~%"
                m strat k pad (round (* cost 100)) (round (* naive-cost 100)))))
    ;; Hardware crypto vs fallback: core2 skips unsupported :crypto-round and picks :vec-interleaved.
    (multiple-value-bind (k pad strat cost) (choose-loop-plan m (list cry-naive cry-inter vec-inter))
      (declare (ignore pad))
      (if (eq m :core2)
          (unless (and k (eq strat :vec-interleaved))
            (error "core2 should fall back to :vec-interleaved, got ~S" strat))
          (unless (and k (member strat '(:crypto-interleaved :vec-interleaved))
                       (<= cost (loop-width-cost m cry-naive k)))
            (error "unexpected crypto/vec plan on ~S: ~S k=~D cost=~S" m strat k cost))))))

;; :port-ops kernel mode in loop-width-cost (both class list and #2848 port-string tuples).
(let ((k-port '(:strategy :port-mix :ops 1 :latency 4 :port-ops ((:crypto-round 10) (:vec-shuffle 8))
                :vectors 1 :vector-budget 12 :bytes 48 :uops 18 :branch-bytes 2)))
  (let ((c-z4 (loop-width-cost :znver4 k-port 4))
        (c-z5 (loop-width-cost :znver5 k-port 4)))
    (unless (and c-z4 c-z5 (< c-z5 c-z4))
      (error "znver5 port-ops cost ~S should beat znver4 ~S" c-z5 c-z4))))

;; 3-way overlapping port-string tuples in loop-port-cycles (exact Hall > pairwise a|b).
;; {FP0,FP1} (2 cyc -> 4), {FP1,FP2} (2 cyc -> 4), {FP2,FP3} (2 cyc -> 4):
;; pairwise unions give 8/3 = 2.67, exact Hall over {FP0,FP1,FP2,FP3} gives 12/4 = 3.0.
(assert-near (loop-port-cycles :znver4 '(("FP0 FP1" 2.0) ("FP1 FP2" 2.0) ("FP2 FP3" 2.0)) 1)
             3.0d0 "znver4 3-way overlapping loop-port-cycles exact Hall")

;;; 5. Co-solving port scheduling + regplace spill reduction (16-reg vs 32-reg files).
(defparameter *regplace-co-kernel*
  (list :stages *stream-vec-stages*
        :fixed-stages *loop-backedge-stages*
        :vectors 2 :shared-vectors 4 :gprs 0 :shared-gprs 3
        :spill-reloads-per-reg 2
        :bytes 40 :fixed-bytes 16 :branch-bytes 4 :use-model-regfile t))

(dolist (m '(:znver4 :znver5 :skl :core2 :a57 :a78c :g4))
  (let* ((sol (co-solve-port-regplace m *regplace-co-kernel* :widths '(1 2 4 6 8 12)))
         (ev6 (port-regplace-eval m *regplace-co-kernel* 6))
         (ev8 (port-regplace-eval m *regplace-co-kernel* 8))
         (vcap (model-prop m :vector-regs)))
    (unless (and sol ev6 ev8 (= (getf sol :spills) 0))
      (error "co-solve-port-regplace failed on ~S: sol=~S" m sol))
    (if (= vcap 16)
        ;; 16-reg files clamp at k<=6 (0 spills); k=8 overflows by 4 regs and runs slower per item.
        (unless (and (<= (getf sol :width) 6)
                     (= (getf ev6 :spills) 0)
                     (= (getf ev8 :spills) 4)
                     (> (getf ev8 :cycles-per-item) (getf ev6 :cycles-per-item)))
          (error "16-reg spill cliff failed on ~S: sol=~S ev6=~S ev8=~S" m sol ev6 ev8))
        ;; 32-reg files fit k=8 and k=12 with 0 spills and pick wider k >= 8.
        (unless (and (>= (getf sol :width) 8)
                     (= (getf ev8 :spills) 0))
          (error "32-reg wide unlock failed on ~S: sol=~S ev8=~S" m sol ev8)))
    (format t "CO-SOLVE ~S vregs=~D best-k=~D spills=~D cpi-x100=~D k6-cpi-x100=~D k8-spills=~D k8-cpi-x100=~D~%"
            m vcap (getf sol :width) (getf sol :spills)
            (round (* 100.0d0 (getf sol :cycles-per-item)))
            (round (* 100.0d0 (getf ev6 :cycles-per-item)))
            (getf ev8 :spills)
            (round (* 100.0d0 (getf ev8 :cycles-per-item))))))

;; Apples-to-apples 16-reg vs 32-reg comparison via regplace.lisp host-file-model on :znver4.
(let* ((fm16 (make-host-file-model
              :name :vec16
              :files (list (make-regfile-spec :name :vec :width 128
                                              :regs (loop for i below 16 collect i))
                           (make-regfile-spec :name :gpr :width 64
                                              :regs (loop for i below 14 collect i)))))
       (fm32 (make-host-file-model
              :name :vec32
              :files (list (make-regfile-spec :name :vec :width 128
                                              :regs (loop for i below 32 collect i))
                           (make-regfile-spec :name :gpr :width 64
                                              :regs (loop for i below 14 collect i)))))
       (s16 (co-solve-port-regplace :znver4 *regplace-co-kernel* :widths '(1 2 4 6 8 12) :file-model fm16))
       (s16z (co-solve-port-regplace :znver4 *regplace-co-kernel* :widths '(1 2 4 6 8 12) :file-model fm16 :max-spills 0))
       (s32 (co-solve-port-regplace :znver4 *regplace-co-kernel* :widths '(1 2 4 6 8 12) :file-model fm32)))
  (unless (and (> (getf s16 :spills) 0)
               (= (getf s16z :spills) 0) (<= (getf s16z :width) 6)
               (= (getf s32 :spills) 0) (>= (getf s32 :width) 12)
               (< (getf s32 :cycles-per-item) (getf s16 :cycles-per-item))
               (< (getf s32 :cycles-per-item) (getf s16z :cycles-per-item)))
    (error "16-vs-32 regplace file-model comparison failed: s16=~S s16z=~S s32=~S" s16 s16z s32))
  (format t "REGFILE-CMP :ZNVER4 16reg-unclamped-k=~D(spills=~D,cpi-x100=~D) 16reg-0spill-k=~D(cpi-x100=~D) 32reg-k=~D(spills=~D,cpi-x100=~D)~%"
          (getf s16 :width) (getf s16 :spills) (round (* 100.0d0 (getf s16 :cycles-per-item)))
          (getf s16z :width) (round (* 100.0d0 (getf s16z :cycles-per-item)))
          (getf s32 :width) (getf s32 :spills) (round (* 100.0d0 (getf s32 :cycles-per-item)))))

;; :use-model-regfile integration in choose-loop-plan: 16-reg skl clamps below 32-reg znver4.
(multiple-value-bind (k-skl pad-skl st-skl c-skl)
    (choose-loop-plan :skl (list (list* :strategy :rf-loop *regplace-co-kernel*)))
  (declare (ignore pad-skl st-skl c-skl))
  (multiple-value-bind (k-z4 pad-z4 st-z4 c-z4)
      (choose-loop-plan :znver4 (list (list* :strategy :rf-loop *regplace-co-kernel*)))
    (declare (ignore pad-z4 st-z4 c-z4))
    (unless (and (<= k-skl 4) (>= k-z4 8))
      (error "use-model-regfile width mismatch: skl=~S znver4=~S" k-skl k-z4))))

;;; 6. Cache-line-aware page-safe tail overread proof & pricing across all 7 CPU models.
(defmodel page16k-cpu :family example :cache-line 64 :page-bytes 16384 :load-use-latency 4
  :mispredict 12 :taken-branch-penalty 1 :ports ("A0" "L0" "V0" "B0") :pipe-width 4 :macro-fusion t
  :port-classes ((:alu 1 1 1 ("A0")) (:cmp 1 1 1 ("A0") :fusible :branch)
                 (:load 4 1 1 ("L0")) (:vec-shuffle 2 1 1 ("V0"))
                 (:vec-alu 1 1 1 ("V0")) (:branch 1 1 1 ("B0"))))

;; 16 KiB page boundary checks: 4090+16 stays in 16 KiB page, 16378+16 crosses 16 KiB page.
(multiple-value-bind (ok1 p1)
    (cacheline-overread-safe-p :page16k-cpu :addr 4090 :tail-bytes 6 :mode :unaligned-overread :read-width 16)
  (multiple-value-bind (ok2 p2)
      (cacheline-overread-safe-p :page16k-cpu :addr 16378 :tail-bytes 6 :mode :unaligned-overread :read-width 16)
    (unless (and ok1 (not ok2) (eq (getf p2 :reason) :crosses-page))
      (error "16 KiB page boundary proof failed: ~S ~S" p1 p2))))

(dolist (m '(:znver4 :znver5 :skl :core2 :a57 :a78c :g4))
  ;; Aligned cache-line read at end of 4 KiB page (addr=4090, a0=4032..4095) is proven safe.
  (multiple-value-bind (safe-al proof-al)
      (cacheline-overread-safe-p m :addr 4090 :tail-bytes 6 :mode :aligned-line)
    (unless (and safe-al (= (getf proof-al :aligned-base) 4032)
                 (= (getf proof-al :end-page-offset) 4095))
      (error "aligned end-of-page proof failed on ~S: ~S" m proof-al)))
  ;; Unaligned page-crossing read at addr=4090, width=16 MUST be rejected and fall back to :scalar-tail.
  (let ((bad (tail-strategy-cost m 6 :addr 4090 :mode :unaligned-overread :read-width 16)))
    (unless (and (not (getf bad :safe-p))
                 (eq (getf bad :strategy) :scalar-tail)
                 (eq (getf (getf bad :proof) :reason) :crosses-page))
      (error "unaligned page-crossing read not rejected on ~S: ~S" m bad)))
  ;; Variable-length 13-byte tail: aligned page-safe overread wins strictly over branchy scalar tail.
  (let ((ov (tail-strategy-cost m 13 :addr 4070 :mode :aligned-line :mispredict-rate 0.25d0)))
    (unless (and (getf ov :safe-p) (eq (getf ov :strategy) :overread)
                 (> (getf ov :saved-cycles) 0.0d0))
      (error "expected page-safe overread win on ~S: ~S" m ov))
    (format t "TAIL ~S len=13 strat=~S overread-x10=~D scalar-x10=~D saved-x10=~D~%"
            m (getf ov :strategy)
            (round (* 10.0d0 (getf ov :overread-cycles)))
            (round (* 10.0d0 (getf ov :scalar-cycles)))
            (round (* 10.0d0 (getf ov :saved-cycles))))))

;; Predictable 1-byte tail on core2 (expensive 3-uop shuffle, 0 mispredict): solver picks :scalar-tail!
(let ((tiny (tail-strategy-cost :core2 1 :addr 64 :mode :aligned-line :mispredict-rate 0.0d0)))
  (unless (and (getf tiny :safe-p) (eq (getf tiny :strategy) :scalar-tail)
               (< (getf tiny :scalar-cycles) (getf tiny :overread-cycles)))
    (error "expected scalar-tail win for predictable 1-byte tail on core2: ~S" tiny))
  (format t "TAIL-TINY :CORE2 len=1 strat=~S overread-x10=~D scalar-x10=~D~%"
          (getf tiny :strategy)
          (round (* 10.0d0 (getf tiny :overread-cycles)))
          (round (* 10.0d0 (getf tiny :scalar-cycles)))))

;;; 7. I-Cache / Uop-Cache hot-section (.stext) placement across all 7 CPU models.
(let ((compact '(:bytes 12 :uops 2 :fixed-bytes 12 :fixed-uops 1 :branch-bytes 4 :cmp-branch-backedge t))
      (medium  '(:bytes 60 :uops 14 :fixed-bytes 28 :fixed-uops 6 :branch-bytes 4 :cmp-branch-backedge t))
      (bloated '(:bytes 1520 :uops 128 :fixed-bytes 120 :fixed-uops 16 :branch-bytes 8 :cmp-branch-backedge t)))
  (dolist (m '(:znver4 :znver5 :skl :core2 :a57 :a78c :g4))
    (let ((p-small (hot-section-placement m compact :k 6))
          (p-med   (hot-section-placement m medium  :k 8))
          (p-big   (hot-section-placement m bloated :k 8)))
      ;; Compact fits .stext on every CPU model.
      (unless (and (eq (getf p-small :placement) :hot)
                   (string= (getf p-small :section) ".stext")
                   (eq (getf p-small :reason) :fits-hot))
        (error "compact hot placement failed on ~S: ~S" m p-small))
      ;; Medium overflows tiny loop-buffer cores (core2=18, a57=16), fits uop-cache/icache-only cores.
      (if (member m '(:core2 :a57))
          (unless (and (eq (getf p-med :placement) :cold)
                       (eq (getf p-med :reason) :exceeds-loop-buffer))
            (error "medium loop-buffer overflow expected on ~S: ~S" m p-med))
          (unless (and (eq (getf p-med :placement) :hot)
                       (string= (getf p-med :section) ".stext"))
            (error "medium hot placement expected on ~S: ~S" m p-med)))
      ;; Bloated overflows L1i/uop-cache on all 32 KiB L1i and <=1536 uop-cache models; g4 (64 KiB L1i, 25%=16384) fits bytes.
      (unless (if (eq m :g4)
                  (eq (getf p-big :placement) :hot)
                  (eq (getf p-big :placement) :cold))
        (error "bloated hot-section classification unexpected on ~S: ~S" m p-big))
      (format t "HOTSEC ~S tier=~S small=~A(~A) med=~A(~A) big=~A(~A)~%"
              m (getf p-small :uop-tier)
              (getf p-small :section) (getf p-small :reason)
              (getf p-med :section) (getf p-med :reason)
              (getf p-big :section) (getf p-big :reason))))
  ;; Cold flag and ABI-parametric section override.
  (let ((cold (hot-section-placement :znver4 compact :k 6 :hot-p nil))
        (abi-sec (hot-section-placement :znver4 (list* :hot-section-name "__TEXT,__stext" compact) :k 6)))
    (unless (and (eq (getf cold :placement) :cold) (string= (getf cold :section) ".text")
                 (eq (getf abi-sec :placement) :hot) (string= (getf abi-sec :section) "__TEXT,__stext"))
      (error "hot-section cold/ABI override failed: ~S ~S" cold abi-sec))))

;;; 8. Unified uarch + portcost + regplace co-solving (SELECT-OPTIMAL-LOOP-PLAN) across all 7 CPU models.
;; Mixed/short-loop streaming kernel: vector pipeline + scalar/control overhead + 512b license transition.
;; Demonstrates automatically:
;;   - znver5: native 512b (0 downclock, 32 vec regs, ROB 448) -> selects 512b
;;   - znver4: double-pumped 512b vs native 256b (0 downclock, 32 vec regs) -> 256b or 512b with 0 spills
;;   - skl: 15% 512b frequency downclock + transition + 16 vec regs -> avoids 512b, picks 256b k<=6 (0 spills)
;;   - core2, a57, a78c, g4: split/none wide mode -> stay in 128b with ROB/PRF-optimal k and 0 spills
(let ((mixed-kernel
        (list :stages *stream-vec-stages*
              :fixed-stages *loop-backedge-stages*
              :vectors 2 :shared-vectors 4 :gprs 0 :shared-gprs 3
              :spill-reloads-per-reg 2
              :scalar-overhead 16.0d0
              :wide-transition-cycles 240.0d0
              :loop-iters 4
              :uarch-live-iters 2
              :bytes 40 :fixed-bytes 16 :branch-bytes 4)))
  (dolist (m '(:znver4 :znver5 :skl :core2 :a57 :a78c :g4))
    (let* ((opt (select-optimal-loop-plan m mixed-kernel
                                          :vector-widths '(128 256 512)
                                          :widths '(1 2 4 6 8 12)
                                          :max-spills 0))
           (wb (getf opt :width-bits))
           (k (getf opt :k))
           (cpi (getf opt :total-cpi))
           (sp (getf opt :spills))
           (mode (getf opt :wide-mode))
           (bn (getf opt :window-bottleneck))
           (hs (getf (getf opt :hot-section) :section)))
      (unless (and opt (= sp 0) (> cpi 0.0d0) hs)
        (error "select-optimal-loop-plan failed on ~S: ~S" m opt))
      (case m
        (:znver5 (unless (= wb 512) (error "znver5 should pick native 512b, got ~S" opt)))
        (:znver4 (unless (member wb '(256 512)) (error "znver4 should pick 256b/512b, got ~S" opt)))
        (:skl    (unless (and (= wb 256) (<= k 6)) (error "skl should avoid 512b downclock and pick 256b k<=6, got ~S" opt)))
        ((:core2 :a57 :a78c :g4)
         (unless (= wb 128) (error "~S should stay in 128b, got ~S" m opt))))
      (format t "OPT-PLAN ~S wb=~D k=~D spills=~D cpi-x100=~D mode=~S bn=~S sec=~A~%"
              m wb k sp (round (* 100.0d0 cpi)) mode bn hs))))

;; Store-forwarding (aligned vs misaligned spills) and bypass-domain crossings through port-regplace-eval.
(let* ((base-k (list :stages *stream-vec-stages* :fixed-stages *loop-backedge-stages*
                     :vectors 2 :shared-vectors 4 :spill-reloads-per-reg 1
                     :include-uarch t :wide-bits 256))
       (ev-clean (port-regplace-eval :skl base-k 8))
       (ev-misp  (port-regplace-eval :skl (list* :spill-fwd-mode :misaligned base-k) 8))
       (ev-byp   (port-regplace-eval :znver4 (list* :bypass '((:int :vec) (:vec :int)) base-k) 8))
       (ev-nobyp (port-regplace-eval :znver4 base-k 8)))
  (unless (and (> (getf ev-misp :ii-cycles) (getf ev-clean :ii-cycles))
               (> (getf ev-byp :ii-cycles) (getf ev-nobyp :ii-cycles)))
    (error "uarch store-fwd or bypass penalty did not increase II: ~S vs ~S; ~S vs ~S"
           ev-misp ev-clean ev-byp ev-nobyp)))

;; loop-width-cost opt-in :include-uarch / :wide-bits / :bypass integration (cost.lisp).
(let ((k-uarch '(:strategy :uarch-mix :ops 10 :latency 4 :rtp 1
                 :bytes 40 :uops 12 :vectors 1 :vector-budget 12
                 :include-uarch t :wide-bits 512 :items-per-lane 4 :bypass ((:int :vec)))))
  (let ((c-z5 (loop-width-cost :znver5 k-uarch 4))
        (c-skl (loop-width-cost :skl k-uarch 4)))
    (unless (and c-z5 c-skl (< c-z5 c-skl))
      (error "znver5 512b uarch loop-width-cost ~S should beat skl ~S" c-z5 c-skl))))

;;; 9. Prefetcher-aware SELECT-OPTIMAL-LOOP-PLAN across all 7 CPU models.
(let ((pf-base (list :stages *stream-vec-stages*
                     :fixed-stages *loop-backedge-stages*
                     :vectors 2 :shared-vectors 4 :gprs 0 :shared-gprs 3
                     :spill-reloads-per-reg 2
                     :scalar-overhead 16.0d0
                     :wide-transition-cycles 240.0d0
                     :loop-iters 4
                     :uarch-live-iters 2
                     :bytes 40 :fixed-bytes 16 :branch-bytes 4)))
  (dolist (m '(:znver4 :znver5 :skl :core2 :a57 :a78c :g4))
    (let* ((k-unit (list* :prefetch '(:streams 2 :stride-bytes 64 :pattern :unit-stream :lines-per-lane 1) pf-base))
           (k-s1k  (list* :prefetch '(:streams 4 :stride-bytes 1024 :pattern :const-stride :lines-per-lane 1) pf-base))
           (k-ind  (list* :prefetch '(:streams 4 :stride-bytes 64 :pattern :indirect-table :lines-per-lane 1) pf-base))
           (p-unit (select-optimal-loop-plan m k-unit :vector-widths '(128 256 512) :widths '(1 2 4 6 8 12) :max-spills 0))
           (p-s1k  (select-optimal-loop-plan m k-s1k  :vector-widths '(128 256 512) :widths '(1 2 4 6 8 12) :max-spills 0))
           (p-ind  (select-optimal-loop-plan m k-ind  :vector-widths '(128 256 512) :widths '(1 2 4 6 8 12) :max-spills 0)))
      ;; Unit-stride: HW prefetcher wins cleanly on all 7 models.
      (unless (eq (getf p-unit :prefetch-mode) :hw-only)
        (error "~S unit-stream plan should use :hw-only: ~S" m p-unit))
      ;; 1024B strided 2D tile: core2 & a57 switch to :sw-prefetch; wider-stride CPUs stay :hw-only.
      (if (member m '(:core2 :a57))
          (unless (eq (getf p-s1k :prefetch-mode) :sw-prefetch)
            (error "~S 1024B strided plan should switch to :sw-prefetch: ~S" m p-s1k))
          (unless (eq (getf p-s1k :prefetch-mode) :hw-only)
            (error "~S 1024B strided plan should stay :hw-only: ~S" m p-s1k)))
      ;; Indirect gather: g4 stays :hw-only (DMP), all others switch to :sw-prefetch.
      (if (eq m :g4)
          (unless (eq (getf p-ind :prefetch-mode) :hw-only)
            (error "g4 indirect plan should stay :hw-only: ~S" p-ind))
          (unless (eq (getf p-ind :prefetch-mode) :sw-prefetch)
            (error "~S indirect plan should switch to :sw-prefetch: ~S" m p-ind)))
      (format t "PF-PLAN ~S unit=~S(~Db,k=~D,cpi=~D) s1k=~S(d=~D,cpi=~D) ind=~S(d=~D,cpi=~D)~%"
              m (getf p-unit :prefetch-mode) (getf p-unit :width-bits) (getf p-unit :k)
              (round (* 100.0d0 (getf p-unit :total-cpi)))
              (getf p-s1k :prefetch-mode) (getf p-s1k :prefetch-distance)
              (round (* 100.0d0 (getf p-s1k :total-cpi)))
              (getf p-ind :prefetch-mode) (getf p-ind :prefetch-distance)
              (round (* 100.0d0 (getf p-ind :total-cpi)))))))

;;; 10. HOT-SECTION-CLASSIFY-BODY, HOT-SECTION-LOOP-ALIGN & declarative section hints across all 7 CPUs.
(dolist (m '(:znver4 :znver5 :skl :core2 :a57 :a78c :g4))
  (let ((c-tiny  (hot-section-classify-body m :loops 1 :ops 14 :bytes 96 :uops 14))
        (c-hot   (hot-section-classify-body m :loops 2 :ops 80 :bytes 640 :uops 96))
        (c-cold  (hot-section-classify-body m :loops 0 :ops 12 :text-host-calls 3 :bytes 160 :uops 20))
        (c-mix   (hot-section-classify-body m :loops 2 :ops 80 :text-host-calls 2 :bytes 640 :uops 96))
        (c-big   (hot-section-classify-body m :loops 2 :ops 4000 :bytes 20000 :uops 6000)))
    ;; 14-uop tight loop fits every model (including core2's 18-uop loop buffer) at 64B entry / 32B uop-cache align.
    (unless (and (eq (getf c-tiny :tier) :hot)
                 (string= (getf c-tiny :section) ".stext")
                 (= (getf c-tiny :entry-align-bytes) 64)
                 (= (getf c-tiny :uop-cache-align-bytes) 32))
      (error "~S tiny tight loop should classify :hot .stext entry=64 uop-align=32: ~S" m c-tiny))
    ;; 96-uop loop fits uop-cache / large-icache CPUs, while core2 (18-uop) & a57 (16-uop) loop buffers reject it.
    (if (member m '(:core2 :a57))
        (unless (and (eq (getf c-hot :tier) :default) (eq (getf c-hot :reason) :exceeds-loop-buffer))
          (error "~S 96-uop loop should exceed small loop buffer: ~S" m c-hot))
        (unless (and (eq (getf c-hot :tier) :hot)
                     (string= (getf c-hot :section) ".stext")
                     (= (getf c-hot :entry-align-bytes) 64)
                     (= (getf c-hot :uop-cache-align-bytes) 32))
          (error "~S 96-uop loop should classify :hot .stext entry=64 uop-align=32: ~S" m c-hot)))
    (unless (eq (getf c-cold :tier) :cold)
      (error "~S pure text-IO helper should classify :cold: ~S" m c-cold))
    (unless (eq (getf c-mix :tier) :default)
      (error "~S mixed loop+text-IO harness should stay :default: ~S" m c-mix))
    (unless (eq (getf c-big :tier) :default)
      (error "~S oversized loop should stay :default: ~S" m c-big))
    (multiple-value-bind (la-fit ok-fit) (hot-section-loop-align m 96 14)
      (multiple-value-bind (la-big ok-big) (hot-section-loop-align m 20000 6000)
        (unless (and ok-fit (= la-fit 32) (not ok-big) (zerop la-big))
          (error "~S hot-section-loop-align mismatch: fit=(~S ~S) big=(~S ~S)"
                 m la-fit ok-fit la-big ok-big))
        (format t "STEXT-CLS ~S tiny=~A(entry=~D,uop32=~D) med=~S cold=~S mix=~S big=~S~%"
                m (getf c-tiny :section) (getf c-tiny :entry-align-bytes) la-fit
                (getf c-hot :tier) (getf c-cold :tier) (getf c-mix :tier) (getf c-big :tier))))))

;; Declarative define-hot / define-cold / define-aligned registries in core:host.lisp
(let ((*ctil-hot-fns* nil) (*ctil-cold-fns* nil) (*ctil-aligned-globals* nil))
  (eval '(define-hot test-hot-loop :align 64))
  (eval '(define-cold test-cold-err))
  (eval '(define-aligned *test-code-pool* 64))
  (unless (and (equal (assoc 'test-hot-loop *ctil-hot-fns*) '(test-hot-loop . 64))
               (member 'test-cold-err *ctil-cold-fns*)
               (equal (assoc '*test-code-pool* *ctil-aligned-globals*) '(*test-code-pool* . 64)))
    (error "declarative hot/cold/aligned registries failed: ~S ~S ~S"
           *ctil-hot-fns* *ctil-cold-fns* *ctil-aligned-globals*)))

(format t "portcost ok~%")
