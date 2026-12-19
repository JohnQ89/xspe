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

(format t "portcost ok~%")
