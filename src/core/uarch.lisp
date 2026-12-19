;;;; uarch.lisp - arch-neutral microarchitectural resource pressure, bypass-domain,
;;;; store-forwarding and wide-vector pipe cost estimators.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Complements cost.lisp (instruction/class latency, reciprocal throughput, cache
;;;; geometry) and portcost.lisp (execution-port bottleneck and pipeline schedule)
;;;; with declarative backend buffer and datapath parameters read from any CPU
;;;; model's property list:
;;;;   :rob-entries            reorder-buffer capacity (uops in flight)
;;;;   :int-prf                integer physical register file entries
;;;;   :vec-prf                vector physical register file entries
;;;;   :load-queue             load-buffer / load-queue entries
;;;;   :store-queue            store-buffer / store-queue entries
;;;;   :bypass-domain-penalty  cycles lost crossing register/execution domains
;;;;   :store-forward-ok-lat   store-to-load forwarding latency on aligned hit
;;;;   :store-forward-fail-lat store-to-load forwarding latency on partial/split miss
;;;;   :wide-pipe-mode         :native, :double-pumped, :split, or :none
;;;;   :wide-freq-penalty      fractional clock reduction [0, 1) under wide vectors
;;;;
;;;; Nothing in this file names an ISA, vendor, or microarchitecture; models supply
;;;; their own facts declaratively and unknown models fall back to safe defaults.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(uarch-prop uarch-model-params
            uarch-window-stall-cycles uarch-bypass-penalty
            uarch-store-forward-cycles uarch-wide-pipe-factor
            uarch-wide-effective-cycles uarch-prefetch-recognized-p
            uarch-prefetch-cost uarch-loop-penalty-cycles))

  (defconstant +uarch-eps+ 1.0d-9)

  ;; ---- Declarative microarchitectural parameter queries ----

  (defun uarch-prop (model key &optional default)
    "Read microarchitectural property KEY from MODEL's plist, or DEFAULT if absent."
    (let* ((props (if (and (consp model) (keywordp (car model)))
                      model
                      (find-model model nil)))
           (v (and props (getf props key :none))))
      (if (or (null props) (eq v :none)) default v)))

  (defun uarch-positive-int (val fallback)
    "Normalize VAL to a positive integer, falling back to FALLBACK."
    (if (and (numberp val) (> val 0)) (max 1 (round val)) fallback))

  (defun uarch-nonneg-float (val fallback)
    "Normalize VAL to a non-negative double-float, falling back to FALLBACK."
    (if (and (numberp val) (>= val 0))
        (float val 1.0d0)
        (float fallback 1.0d0)))

  (defun uarch-model-params (model)
    "Return a normalized plist of microarchitectural capacities and penalties for MODEL."
    (let* ((rob-raw (uarch-prop model :rob-entries nil))
           (rob-alt (uarch-prop model :rob nil))
           (rob (uarch-positive-int (or rob-raw rob-alt) 128))
           (int-prf (uarch-positive-int (uarch-prop model :int-prf nil) rob))
           (vec-prf (uarch-positive-int (uarch-prop model :vec-prf nil) rob))
           (lq (uarch-positive-int (uarch-prop model :load-queue nil) 32))
           (sq (uarch-positive-int (uarch-prop model :store-queue nil) 24))
           (bypass (uarch-nonneg-float (uarch-prop model :bypass-domain-penalty nil) 1.0d0))
           (sf-ok (uarch-nonneg-float (uarch-prop model :store-forward-ok-lat nil) 4.0d0))
           (sf-fail (uarch-nonneg-float (uarch-prop model :store-forward-fail-lat nil) 14.0d0))
           (mode-raw (uarch-prop model :wide-pipe-mode :none))
           (mode (if (member mode-raw '(:native :double-pumped :split :none))
                     mode-raw
                     :none))
           (freq-raw (uarch-nonneg-float (uarch-prop model :wide-freq-penalty nil) 0.0d0))
           (freq (min freq-raw 0.9d0))
           (pf-streams (uarch-positive-int (uarch-prop model :prefetch-streams nil) 8))
           (pf-peak (uarch-positive-int (uarch-prop model :prefetch-peak-lines nil) 12))
           (pf-stride (uarch-positive-int (uarch-prop model :prefetch-max-stride nil) 1024))
           (pf-pats-raw (uarch-prop model :prefetch-patterns nil))
           (pf-pats (if (consp pf-pats-raw) pf-pats-raw '(:unit-stream :const-stride)))
           (pf-pstop-raw (uarch-prop model :prefetch-page-stop-p :none))
           (pf-pstop (if (eq pf-pstop-raw :none) t (and pf-pstop-raw t))))
      (list :rob-entries rob
            :int-prf int-prf
            :vec-prf vec-prf
            :load-queue lq
            :store-queue sq
            :bypass-domain-penalty bypass
            :store-forward-ok-lat sf-ok
            :store-forward-fail-lat sf-fail
            :wide-pipe-mode mode
            :wide-freq-penalty freq
            :prefetch-streams pf-streams
            :prefetch-peak-lines pf-peak
            :prefetch-max-stride pf-stride
            :prefetch-patterns pf-pats
            :prefetch-page-stop-p pf-pstop)))

  ;; ---- 1. ROB / PRF / LQ / SQ window-occupancy stall estimator ----

  (defun uarch-window-stall-cycles (model spec &key (unroll 1) (live-iters 2))
    "Estimate backend window stall cycles for SPEC on MODEL across UNROLL x LIVE-ITERS in flight.
     SPEC is a plist with optional counts per single iteration:
       :uops, :int-defs, :vec-defs, :loads, :stores,
       :int-live, :vec-live (loop-carried live registers held across iterations),
       :drain-penalty (cycles lost per full-window overflow; defaults to load-use latency or 4).
     Returns (values stall-cycles bottleneck-key max-ratio ratios-alist)."
    (let* ((p (uarch-model-params model))
           (k (max 1 (round (or unroll 1))))
           (iters (max 1 (round (or live-iters 1))))
           (scale (* k iters))
           (uops (uarch-nonneg-float (getf spec :uops 0) 0.0d0))
           (int-defs (uarch-nonneg-float (getf spec :int-defs 0) 0.0d0))
           (vec-defs (uarch-nonneg-float (getf spec :vec-defs 0) 0.0d0))
           (loads (uarch-nonneg-float (getf spec :loads 0) 0.0d0))
           (stores (uarch-nonneg-float (getf spec :stores 0) 0.0d0))
           (int-live (uarch-nonneg-float (getf spec :int-live 0) 0.0d0))
           (vec-live (uarch-nonneg-float (getf spec :vec-live 0) 0.0d0))
           (default-drain (max 1.0d0 (uarch-nonneg-float (uarch-prop model :load-use-latency 4) 4.0d0)))
           (drain (uarch-nonneg-float (getf spec :drain-penalty nil) default-drain))
           (ratios (list (cons :rob (/ (* uops scale) (float (getf p :rob-entries) 1.0d0)))
                         (cons :int-prf (/ (+ int-live (* int-defs scale))
                                           (float (getf p :int-prf) 1.0d0)))
                         (cons :vec-prf (/ (+ vec-live (* vec-defs scale))
                                           (float (getf p :vec-prf) 1.0d0)))
                         (cons :load-queue (/ (* loads scale) (float (getf p :load-queue) 1.0d0)))
                         (cons :store-queue (/ (* stores scale) (float (getf p :store-queue) 1.0d0)))))
           (best-key :rob)
           (best-ratio 0.0d0))
      (dolist (entry ratios)
        (when (> (cdr entry) (+ best-ratio +uarch-eps+))
          (setq best-key (car entry)
                best-ratio (cdr entry))))
      (let ((overflow (max 0.0d0 (- best-ratio 1.0d0))))
        (values (* overflow drain)
                (if (> overflow +uarch-eps+) best-key :none)
                best-ratio
                ratios))))

  ;; ---- 2. Bypass-domain crossing delay estimator ----

  (defun uarch-count-crossings (crossings)
    "Count domain crossings from either a number or a list of (from . to) / (from to) pairs."
    (cond
      ((null crossings) 0)
      ((numberp crossings) (max 0.0d0 (float crossings 1.0d0)))
      ((consp crossings)
       (let ((n 0))
         (dolist (pair crossings (float n 1.0d0))
           (when (consp pair)
             (let ((a (car pair))
                   (b (if (consp (cdr pair)) (cadr pair) (cdr pair))))
               (when (and a b (not (eq a b)))
                 (incf n)))))))
      (t 0.0d0)))

  (defun uarch-bypass-penalty (model crossings &key (kind :critical))
    "Estimate cycles spent crossing execution/register bypass domains on MODEL.
     CROSSINGS is a count or list of (from-domain to-domain) pairs; identical domains cost 0.
     KIND :critical charges full domain-crossing latency; :throughput charges half (OoO overlap).
     Returns (values penalty-cycles crossing-count)."
    (let* ((p (uarch-model-params model))
           (per (getf p :bypass-domain-penalty))
           (cnt (uarch-count-crossings crossings))
           (weight (if (eq kind :throughput) 0.5d0 1.0d0)))
      (values (* cnt per weight) cnt)))

  ;; ---- 3. Store-to-load forwarding latency & penalty estimator ----

  (defun uarch-classify-forward (store-off store-size load-off load-size line-bytes)
    "Classify a store->load byte-range pair as :disjoint, :ok, or :fail."
    (let* ((s0 (round store-off))
           (ss (max 1 (round store-size)))
           (s1 (+ s0 ss))
           (l0 (round load-off))
           (ls (max 1 (round load-size)))
           (l1 (+ l0 ls))
           (line (max 16 (round line-bytes))))
      (cond
        ((or (<= l1 s0) (<= s1 l0)) :disjoint)
        ((and (= s0 l0)
              (<= ls ss)
              (= (floor s0 line) (floor (1- s1) line))
              (= (floor l0 line) (floor (1- l1) line)))
         :ok)
        (t :fail))))

  (defun uarch-store-forward-cycles (model accesses)
    "Estimate total store-to-load forwarding cycles for ACCESSES on MODEL.
     Each entry in ACCESSES is a plist (:store-off :store-size :load-off :load-size [:count] [:cache-line]).
     Aligned same-offset contained loads pay :store-forward-ok-lat; wider, shifted, partial,
     or cache-line-split overlaps pay :store-forward-fail-lat; disjoint ranges pay 0.
     Returns (values total-cycles ok-count fail-count disjoint-count)."
    (let* ((p (uarch-model-params model))
           (ok-lat (getf p :store-forward-ok-lat))
           (fail-lat (getf p :store-forward-fail-lat))
           (default-line (uarch-positive-int (uarch-prop model :cache-line 64) 64))
           (total 0.0d0)
           (n-ok 0)
           (n-fail 0)
           (n-disj 0))
      (dolist (acc accesses)
        (let* ((s0 (or (getf acc :store-off) 0))
               (ss (or (getf acc :store-size) 8))
               (l0 (or (getf acc :load-off) 0))
               (ls (or (getf acc :load-size) 8))
               (cnt (max 0 (round (or (getf acc :count) 1))))
               (line (or (getf acc :cache-line) default-line))
               (status (uarch-classify-forward s0 ss l0 ls line)))
          (when (> cnt 0)
            (case status
              (:ok
               (incf n-ok cnt)
               (incf total (* cnt ok-lat)))
              (:fail
               (incf n-fail cnt)
               (incf total (* cnt fail-lat)))
              (t
               (incf n-disj cnt))))))
      (values total n-ok n-fail n-disj)))

  ;; ---- 4. Wide-vector pipe execution & frequency-license factor ----

  (defun uarch-wide-pipe-factor (model width-bits &key (base-width 256) (wide-fraction 1.0d0))
    "Estimate effective cycle multiplier for a logical vector op of WIDTH-BITS on MODEL.
     Modes (:wide-pipe-mode):
       :native        1.0x datapath cycles at WIDTH-BITS; applies :wide-freq-penalty when > BASE-WIDTH
       :double-pumped (WIDTH-BITS / BASE-WIDTH) datapath cycles when > BASE-WIDTH, plus any freq penalty
       :split         splits wider vectors into 128-bit operations (WIDTH-BITS / 128)
       :none          no wide vector pipe beyond 128 bits (WIDTH-BITS / 128 decomposition cost)
     Returns (values effective-factor pipe-factor freq-multiplier mode)."
    (let* ((p (uarch-model-params model))
           (mode (getf p :wide-pipe-mode))
           (fpen (getf p :wide-freq-penalty))
           (w (max 1 (round width-bits)))
           (base (max 128 (round base-width)))
           (frac (max 0.0d0 (min 1.0d0 (float wide-fraction 1.0d0)))))
      (if (<= w 128)
          (values 1.0d0 1.0d0 1.0d0 mode)
          (let* ((wide-p (> w base))
                 (pipe-factor
                  (case mode
                    (:native 1.0d0)
                    (:double-pumped (if wide-p (float (/ w base) 1.0d0) 1.0d0))
                    (:split (float (/ w 128) 1.0d0))
                    (t (float (/ w 128) 1.0d0))))
                 (freq-mult
                  (if (and wide-p (member mode '(:native :double-pumped)) (> fpen +uarch-eps+))
                      (/ 1.0d0 (- 1.0d0 (* frac fpen)))
                      1.0d0)))
            (values (* pipe-factor freq-mult) pipe-factor freq-mult mode)))))

  (defun uarch-wide-effective-cycles (model base-cycles width-bits
                                      &key (base-width 256) (wide-fraction 1.0d0)
                                           (scalar-cycles 0.0d0) (transition-cycles 0.0d0)
                                           (loop-iters 1))
    "Scale vector BASE-CYCLES by pipe-factor * freq-mult, concurrent SCALAR-CYCLES by freq-mult,
     and amortize TRANSITION-CYCLES across LOOP-ITERS when frequency downclocking is active.
     Returns (values total-cycles pipe-factor freq-mult mode transition-amort)."
    (multiple-value-bind (wide-eff pipe-fac freq-mult mode)
        (uarch-wide-pipe-factor model width-bits :base-width base-width :wide-fraction wide-fraction)
      (let* ((base (uarch-nonneg-float base-cycles 0.0d0))
             (scal (uarch-nonneg-float scalar-cycles 0.0d0))
             (trans (uarch-nonneg-float transition-cycles 0.0d0))
             (iters (max 1 (round (or loop-iters 1))))
             (trans-amort (if (> freq-mult (+ 1.0d0 +uarch-eps+))
                              (/ trans (float iters 1.0d0))
                              0.0d0))
             (total (+ (* base wide-eff) (* scal freq-mult) trans-amort)))
        (values total pipe-fac freq-mult mode trans-amort))))

  ;; ---- 5. Hardware prefetcher stride, pattern-recognition & peak-depth model ----

  (defun uarch-prefetch-recognized-p (model pattern &optional (stride-bytes 64))
    "Return (values recognized-p reason) for access PATTERN and STRIDE-BYTES on MODEL.
     Arch-neutral patterns: :unit-stream, :const-stride, :spatial-region, :indirect-table.
     REASON is :recognized, :unsupported-pattern, or :stride-exceeds-max."
    (let* ((p (uarch-model-params model))
           (pats (getf p :prefetch-patterns))
           (max-stride (getf p :prefetch-max-stride))
           (line (uarch-positive-int (uarch-prop model :cache-line 64) 64))
           (pat (or pattern :unit-stream))
           (stride (abs (round (or stride-bytes line))))
           (pat-ok (and (member pat pats :test #'eq) t)))
      (if (not pat-ok)
          (values nil :unsupported-pattern)
          (let ((stride-ok
                  (case pat
                    (:unit-stream (<= stride line))
                    (:const-stride (<= stride max-stride))
                    (:spatial-region (<= stride (* 2 max-stride)))
                    (:indirect-table t)
                    (t nil))))
            (if stride-ok
                (values t :recognized)
                (values nil :stride-exceeds-max))))))

  (defun uarch-prefetch-cost (model &key (streams 1) (stride-bytes 64) (pattern :unit-stream)
                                         (lines-per-iter 1) line-bytes page-bytes
                                         (miss-latency 14.0d0) (sw-prefetch-uops 1)
                                         lookahead-lines (lfb-stall-cycles 3.0d0)
                                         (sw-uop-cost 0.5d0))
    "Price hardware prefetching (:hw-only) vs software prefetching (:sw-prefetch) on MODEL.
     Accounts for:
       - pattern & constant-stride recognition (:prefetch-patterns, :prefetch-max-stride),
       - concurrent stream-tracker capacity (:prefetch-streams) and eviction overflow,
       - peak outstanding prefetch/fill-buffer depth (:prefetch-peak-lines, ~24 cache lines on
         wide cores) with LFB saturation stall beyond peak depth,
       - virtual page-boundary stream restarts (:prefetch-page-stop-p),
       - software prefetch uop cost and clamped optimal lookahead distance.
     Chooses :sw-prefetch ONLY when strictly cheaper than :hw-only (avoids redundant SW prefetch
     uops on recognized unit-stride streams within stream-tracker capacity).
     Returns a breakdown plist."
    (let* ((p (uarch-model-params model))
           (max-streams (getf p :prefetch-streams))
           (peak-lines (getf p :prefetch-peak-lines))
           (page-stop-p (getf p :prefetch-page-stop-p))
           (line (uarch-positive-int (or line-bytes (uarch-prop model :cache-line 64)) 64))
           (page (uarch-positive-int (or page-bytes (uarch-prop model :page-bytes 4096)) 4096))
           (n-streams (max 1 (round (or streams 1))))
           (lines (max 0.0d0 (float (or lines-per-iter 1) 1.0d0)))
           (stride (max line (abs (round (or stride-bytes line)))))
           (miss-lat (uarch-nonneg-float miss-latency 14.0d0))
           (lfb-pen (uarch-nonneg-float lfb-stall-cycles 3.0d0))
           (uop-cost (uarch-nonneg-float sw-uop-cost 0.5d0))
           (sw-uops-per-line (max 1 (round (or sw-prefetch-uops 1)))))
      (multiple-value-bind (hw-rec hw-reason) (uarch-prefetch-recognized-p model pattern stride)
        (let* ((tracked-frac (min 1.0d0 (/ (float max-streams 1.0d0) (float n-streams 1.0d0))))
               (stream-overflow (- 1.0d0 tracked-frac))
               ;; Peak-depth fill-buffer efficiency: full coverage up to :prefetch-peak-lines.
               (depth-frac (min 1.0d0 (/ (float peak-lines 1.0d0) (float n-streams 1.0d0))))
               (hw-covered-frac (if hw-rec (* tracked-frac depth-frac) 0.0d0))
               (hw-miss-cyc (* lines (- 1.0d0 hw-covered-frac) miss-lat))
               (page-cross-prob (min 1.0d0 (/ (float stride 1.0d0) (float page 1.0d0))))
               ;; L1 hardware streamer stops at page boundaries and retrains (L2-backed ~0.08x miss-lat).
               (page-restart-cyc (if (and page-stop-p hw-rec)
                                     (* lines tracked-frac page-cross-prob (* 0.08d0 miss-lat))
                                     0.0d0))
               (hw-outstanding (+ lines (if hw-rec (* (float n-streams 1.0d0) tracked-frac) 0.0d0)))
               (hw-lfb-stall (if (> hw-outstanding (float peak-lines 1.0d0))
                                 (* (/ (- hw-outstanding (float peak-lines 1.0d0))
                                       (float peak-lines 1.0d0))
                                    lfb-pen)
                                 0.0d0))
               (hw-cyc (+ hw-miss-cyc page-restart-cyc hw-lfb-stall))
               ;; Software prefetch: clamped optimal distance in cache lines (<= peak-lines).
               (raw-dist (or lookahead-lines
                             (max 1 (ceiling (* (max 1.0d0 lines) (/ miss-lat 4.0d0))))))
               (sw-dist (max 1 (min peak-lines (round raw-dist))))
               (sw-uops (* lines (float sw-uops-per-line 1.0d0)))
               (sw-issue-cyc (* sw-uops uop-cost))
               ;; Explicit lookahead beyond peak-lines triggers LFB saturation stall.
               (sw-outstanding (max (+ lines (float (if lookahead-lines (round lookahead-lines) sw-dist) 1.0d0))
                                    (float n-streams 1.0d0)))
               (sw-lfb-stall (if (> sw-outstanding (float peak-lines 1.0d0))
                                 (* (/ (- sw-outstanding (float peak-lines 1.0d0))
                                       (float peak-lines 1.0d0))
                                    lfb-pen)
                                 0.0d0))
               ;; SW prefetch covers untracked/unrecognized misses up to fill-buffer depth.
               (sw-covered-frac (min 1.0d0 (/ (float peak-lines 1.0d0)
                                              (max (float n-streams 1.0d0) (float lines 1.0d0) 1.0d0))))
               (sw-residual-miss (* lines (- 1.0d0 sw-covered-frac) (* 0.5d0 miss-lat)))
               (sw-cyc (+ sw-issue-cyc sw-residual-miss sw-lfb-stall))
               (use-sw (< sw-cyc (- hw-cyc +uarch-eps+)))
               (best-cyc (if use-sw sw-cyc hw-cyc)))
          (list :mode (if use-sw :sw-prefetch :hw-only)
                :hw-recognized hw-rec
                :hw-reason hw-reason
                :hw-cycles hw-cyc
                :sw-cycles sw-cyc
                :best-cycles best-cyc
                :saved-cycles (if use-sw (- hw-cyc sw-cyc) 0.0d0)
                :sw-distance sw-dist
                :sw-uops (if use-sw (round sw-uops) 0)
                :streams n-streams
                :max-streams max-streams
                :stream-overflow stream-overflow
                :peak-lines peak-lines
                :lfb-stall (if use-sw sw-lfb-stall hw-lfb-stall)
                :hw-lfb-stall hw-lfb-stall
                :sw-lfb-stall sw-lfb-stall
                :page-restart page-restart-cyc
                :hw-covered-frac hw-covered-frac)))))

  ;; ---- 5. Combined loop microarch refinement estimator ----

  (defun uarch-loop-penalty-cycles (model spec &key (unroll 1) (live-iters 2)
                                                  (width-bits 128) (base-width 256))
    "Combine window pressure, bypass-domain delay, store-forwarding stalls, and wide-pipe scaling
     for loop SPEC on MODEL.
     SPEC keys: all keys of UARCH-WINDOW-STALL-CYCLES, plus optional:
       :base-cycles    baseline loop-body cycles before wide-pipe scaling (default 0)
       :crossings      domain-crossing count or (from to) list
       :crossing-kind  :critical (default) or :throughput
       :forwarding     list of store->load forwarding plists
       :wide-fraction  fraction of loop spent in wide vectors (default 1.0).
     Returns (values adjusted-cycles breakdown-plist)."
    (multiple-value-bind (win-stall bottleneck max-ratio ratios)
        (uarch-window-stall-cycles model spec :unroll unroll :live-iters live-iters)
      (multiple-value-bind (byp-cyc byp-cnt)
          (uarch-bypass-penalty model (getf spec :crossings nil)
                                :kind (or (getf spec :crossing-kind) :critical))
        (multiple-value-bind (sf-cyc sf-ok sf-fail sf-disj)
            (uarch-store-forward-cycles model (getf spec :forwarding nil))
          (multiple-value-bind (wide-eff pipe-fac freq-mult mode)
              (uarch-wide-pipe-factor model width-bits
                                      :base-width base-width
                                      :wide-fraction (or (getf spec :wide-fraction) 1.0d0))
            (let* ((base (uarch-nonneg-float (getf spec :base-cycles 0) 0.0d0))
                   (scaled-base (* base wide-eff))
                   (penalty (+ win-stall byp-cyc sf-cyc))
                   (total (+ scaled-base penalty)))
              (values total
                      (list :base-cycles base
                            :scaled-base scaled-base
                            :window-stall win-stall
                            :bottleneck bottleneck
                            :max-ratio max-ratio
                            :ratios ratios
                            :bypass-penalty byp-cyc
                            :bypass-crossings byp-cnt
                            :store-forward sf-cyc
                            :sf-ok sf-ok
                            :sf-fail sf-fail
                            :sf-disjoint sf-disj
                            :wide-factor wide-eff
                            :pipe-factor pipe-fac
                            :freq-multiplier freq-mult
                            :wide-mode mode
                            :total-penalty penalty
                            :adjusted-cycles total)))))))))
