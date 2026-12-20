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
;;;;   :dram-channels          independent memory channels on the controller
;;;;   :dram-subchannels       independent sub-channels per channel (refresh domains = channels * subchannels)
;;;;   :dram-bank-groups       bank groups per channel/sub-channel
;;;;   :dram-channel-stride    channel-interleave granularity in bytes (power of two)
;;;;   :dram-row-bytes         row-buffer page size in bytes
;;;;   :dram-trefi-ns          periodic refresh interval (tREFI) in nanoseconds
;;;;   :dram-trfc-ns           refresh cycle stall duration (tRFC) in nanoseconds
;;;;   :dram-trcd-rp-ns        row-buffer precharge + activate penalty (tRP + tRCD) in nanoseconds
;;;;   :dram-tccd-s-cyc        short column-to-column delay (different bank group) in cycles
;;;;   :dram-tccd-l-cyc        long column-to-column delay (same bank group) in cycles
;;;;   :dram-base-lat-cyc      unloaded LLC-miss read latency in cycles
;;;;   :cpu-ghz-tenths         nominal clock frequency in 0.1 GHz integer ticks (e.g. 52 = 5.2 GHz)
;;;;   :tlb-l1-entries         L1 data TLB entries
;;;;   :tlb-l2-entries         L2 unified TLB entries
;;;;   :tlb-miss-walk-cyc      hardware page-table walk latency in cycles (base page)
;;;;
;;;; Nothing in this file names an ISA, vendor, or microarchitecture; models supply
;;;; their own facts declaratively and unknown models fall back to safe defaults.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(uarch-prop uarch-model-params uarch-dram-params uarch-ns-to-cycles
            uarch-window-stall-cycles uarch-bypass-penalty
            uarch-store-forward-cycles uarch-wide-pipe-factor
            uarch-wide-effective-cycles uarch-prefetch-recognized-p
            uarch-prefetch-cost uarch-dram-refresh-prob uarch-dram-tail-cycles
            uarch-dram-channel-aliasing uarch-select-replica-plan
            uarch-hedged-read-worth-p dram-decorrelated-length dram-padded-stride
            dram-hedged-table-layout dram-rt-pad-stride define-dram-hedged-table
            uarch-loop-penalty-cycles))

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

  (defun uarch-dram-params (model)
    "Return a normalized exact-integer plist of memory-controller, refresh, and TLB parameters for MODEL."
    (let ((ch       (uarch-positive-int (uarch-prop model :dram-channels nil) 2))
          (subch    (uarch-positive-int (uarch-prop model :dram-subchannels nil) 1))
          (bg       (uarch-positive-int (uarch-prop model :dram-bank-groups nil) 4))
          (cstride  (uarch-positive-int (uarch-prop model :dram-channel-stride nil) 256))
          (rowb     (uarch-positive-int (uarch-prop model :dram-row-bytes nil) 8192))
          (trefi    (uarch-positive-int (uarch-prop model :dram-trefi-ns nil) 7800))
          (trfc     (uarch-positive-int (uarch-prop model :dram-trfc-ns nil) 350))
          (trcd-rp  (uarch-positive-int (uarch-prop model :dram-trcd-rp-ns nil) 30))
          (tccd-s   (uarch-positive-int (uarch-prop model :dram-tccd-s-cyc nil) 4))
          (tccd-l   (uarch-positive-int (uarch-prop model :dram-tccd-l-cyc nil) 8))
          (base-lat (uarch-positive-int (uarch-prop model :dram-base-lat-cyc nil) 240))
          (ghz10    (uarch-positive-int (uarch-prop model :cpu-ghz-tenths nil) 35))
          (tlb-l1   (uarch-positive-int (uarch-prop model :tlb-l1-entries nil) 64))
          (tlb-l2   (uarch-positive-int (uarch-prop model :tlb-l2-entries nil) 1024))
          (tlb-walk (uarch-positive-int (uarch-prop model :tlb-miss-walk-cyc nil) 30)))
      (list :dram-channels ch
            :dram-subchannels subch
            :dram-refresh-domains (* ch subch)
            :dram-bank-groups bg
            :dram-channel-stride cstride
            :dram-row-bytes rowb
            :dram-trefi-ns trefi
            :dram-trfc-ns (min trfc trefi)
            :dram-trcd-rp-ns trcd-rp
            :dram-tccd-s-cyc tccd-s
            :dram-tccd-l-cyc (max tccd-s tccd-l)
            :dram-base-lat-cyc base-lat
            :cpu-ghz-tenths ghz10
            :tlb-l1-entries tlb-l1
            :tlb-l2-entries tlb-l2
            :tlb-miss-walk-cyc tlb-walk)))

  (defun uarch-ns-to-cycles (model ns)
    "Convert NS nanoseconds to exact integer CPU cycles on MODEL using :cpu-ghz-tenths."
    (let ((ghz10 (getf (uarch-dram-params model) :cpu-ghz-tenths))
          (n (max 0 (round (or ns 0)))))
      (if (zerop n) 0 (ceiling (* n ghz10) 10))))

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
      (append (list :rob-entries rob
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
                    :prefetch-page-stop-p pf-pstop)
              (uarch-dram-params model))))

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

  ;; ---- 6. DRAM refresh tail-latency (tREFI/tRFC), channel aliasing & hedged-read model ----
  ;; All arithmetic in this section uses exact integers and reduced (NUM . DEN) rational pairs
  ;; (no floats, no CL ratio objects) so results are bit-exact and portable across hosts.

  (defun uarch-rat-ppm (num den)
    "Exact rounded parts-per-million for non-negative integer fraction NUM / DEN."
    (if (<= den 0) 0 (floor (+ (* num 1000000) (floor den 2)) den)))

  (defun uarch-dram-refresh-prob (model &key (replicas 1))
    "Compute exact probability that all K = min(REPLICAS, independent refresh domains)
     channel-spread replicas stall in periodic DRAM refresh simultaneously: p^K where
     p = :dram-trfc-ns / :dram-trefi-ns.
     Returns (values prob-pair ppm eff-replicas max-domains single-ppm) where PROB-PAIR is a
     reduced exact integer pair (NUM . DEN) representing NUM/DEN."
    (let* ((dp (uarch-dram-params model))
           (trfc (getf dp :dram-trfc-ns))
           (trefi (getf dp :dram-trefi-ns))
           (max-doms (getf dp :dram-refresh-domains))
           (req (max 1 (round (or replicas 1))))
           (eff-n (min req max-doms))
           (g (gcd trfc trefi))
           (n1 (floor trfc g))
           (d1 (floor trefi g))
           (num (expt n1 eff-n))
           (den (expt d1 eff-n))
           (ppm (uarch-rat-ppm num den))
           (single-ppm (uarch-rat-ppm n1 d1)))
      (values (cons num den) ppm eff-n max-doms single-ppm)))

  (defun uarch-refresh-quantile-cyc (trfc-cyc num den q-num q-den &optional queue-burst-p)
    "Exact integer (1 - Q-NUM/Q-DEN) quantile of refresh stall cycles when refresh hits with
     exact probability NUM/DEN and uniform remaining wait on (0, TRFC-CYC].
     Returns 0 whenever NUM/DEN <= Q-NUM/Q-DEN (tail cliff collapsed below target quantile);
     otherwise ceiling(TRFC-CYC * (1 - q / p)), plus queued back-to-back refresh burst when
     QUEUE-BURST-P holds and p >= 10*q."
    (let ((lhs (* num q-den))
          (rhs (* q-num den)))
      (if (<= lhs rhs)
          0
          (let* ((rem-cyc (ceiling (* trfc-cyc (- lhs rhs)) lhs))
                 (burst (if (and queue-burst-p (>= lhs (* 10 rhs)))
                            (ceiling trfc-cyc 2)
                            0)))
            (+ rem-cyc burst)))))

  (defun uarch-dram-tail-cycles (model &key (replicas 1) (row-hit-p t) (tlb-miss-p nil)
                                            (hugepage-p nil) (hedge-overhead-cyc 12))
    "Return exact integer cycle latency breakdown (:p50, :p95, :p99, :p999, :mean) for an
     LLC-missing DRAM read on MODEL with REPLICAS channel-spread copies.
     Models base DRAM latency, row-buffer conflict (tRP+tRCD when ROW-HIT-P is nil),
     TLB page-walk latency (halved on HUGEPAGE-P), hedged probe coordination overhead, and
     the exact tRFC/tREFI refresh tail cliff under p^K simultaneous-refresh probability."
    (let* ((dp (uarch-dram-params model))
           (base (getf dp :dram-base-lat-cyc))
           (trfc-cyc (uarch-ns-to-cycles model (getf dp :dram-trfc-ns)))
           (row-miss-cyc (if row-hit-p 0 (uarch-ns-to-cycles model (getf dp :dram-trcd-rp-ns))))
           (tlb-walk (getf dp :tlb-miss-walk-cyc))
           (tlb-cyc (cond ((not tlb-miss-p) 0)
                          (hugepage-p (ceiling tlb-walk 2))
                          (t tlb-walk))))
      (multiple-value-bind (prob-pair ppm eff-n max-doms single-ppm)
          (uarch-dram-refresh-prob model :replicas replicas)
        (let* ((num (car prob-pair))
               (den (cdr prob-pair))
               (hedge-oh (if (> eff-n 1) (* (1- eff-n) (max 0 (round (or hedge-overhead-cyc 12)))) 0))
               (lat0 (+ base row-miss-cyc tlb-cyc hedge-oh))
               (q50  (uarch-refresh-quantile-cyc trfc-cyc num den 1 2 nil))
               (q95  (uarch-refresh-quantile-cyc trfc-cyc num den 1 20 nil))
               (q99  (uarch-refresh-quantile-cyc trfc-cyc num den 1 100 nil))
               (q999 (uarch-refresh-quantile-cyc trfc-cyc num den 1 1000 t))
               ;; Mean stall of Bernoulli(p) * Uniform(0, tRFC) is (p * tRFC) / 2.
               (mean-ref (floor (+ (* num trfc-cyc) den) (* 2 den))))
          (list :p50 (+ lat0 q50)
                :p95 (+ lat0 q95)
                :p99 (+ lat0 q99)
                :p999 (+ lat0 q999)
                :mean (+ lat0 mean-ref)
                :base base
                :trfc-cyc trfc-cyc
                :row-miss-cyc row-miss-cyc
                :tlb-cyc tlb-cyc
                :hedge-overhead hedge-oh
                :refresh-prob prob-pair
                :refresh-ppm ppm
                :single-refresh-ppm single-ppm
                :eff-replicas eff-n
                :max-domains max-doms)))))

  (defun uarch-dram-distinct-buckets (stride bucket-bytes nbuckets count)
    "Count distinct memory buckets mod NBUCKETS visited by offsets i * STRIDE (i = 0 .. COUNT-1)."
    (let ((seen nil)
          (n (min (max 1 count) (* (max 1 nbuckets) 4))))
      (dotimes (i n (length seen))
        (let ((b (mod (floor (* i stride) bucket-bytes) nbuckets)))
          (unless (member b seen) (push b seen))))))

  (defun uarch-dram-channel-aliasing (model stride-bytes &key (count 8) line-bytes)
    "Detect power-of-two DRAM channel and bank-group stride collapse for STRIDE-BYTES on MODEL.
     Computes active channels/sub-channels, active bank groups, row-buffer conflict status,
     exact integer cycle penalty (tCCD_L + tRP/tRCD row conflict), bandwidth collapse permille
     (1000 = 1.0x full parallelism), and the minimal cache-line-aligned decorrelating padding
     offset (:pad-bytes) that restores full channel and bank-group spread."
    (let* ((dp (uarch-dram-params model))
           (max-ch (getf dp :dram-refresh-domains))
           (max-bg (getf dp :dram-bank-groups))
           (cstride (getf dp :dram-channel-stride))
           (rowb (getf dp :dram-row-bytes))
           (tccd-s (getf dp :dram-tccd-s-cyc))
           (tccd-l (getf dp :dram-tccd-l-cyc))
           (row-cyc (uarch-ns-to-cycles model (getf dp :dram-trcd-rp-ns)))
           (line (uarch-positive-int (or line-bytes (uarch-prop model :cache-line 64)) 64))
           (n (max 1 (round (or count 8))))
           (stride (max line (abs (round (or stride-bytes line)))))
           (want-ch (min n max-ch))
           (want-bg (min n max-bg))
           (act-ch (uarch-dram-distinct-buckets stride cstride max-ch n))
           (act-bg (uarch-dram-distinct-buckets stride (* cstride max-ch) max-bg n))
           (row-conflict (and (= act-ch 1) (= act-bg 1) (>= stride rowb) (> n 1)))
           (ch-aliased (< act-ch want-ch))
           (bg-aliased (< act-bg want-bg))
           (aliased (or ch-aliased bg-aliased row-conflict))
           (bg-pen (if bg-aliased
                       (ceiling (* (- tccd-l tccd-s) (- want-bg act-bg)) want-bg)
                       0))
           (ch-pen (if ch-aliased
                       (ceiling (* tccd-s (- want-ch act-ch)) (max 1 act-ch))
                       0))
           (rc-pen (if row-conflict row-cyc 0))
           (total-pen (+ bg-pen ch-pen rc-pen))
           (bw-scale-pm (ceiling (* 1000 want-ch) (max 1 act-ch)))
           (pad-bytes 0))
      (when aliased
        (let ((limit (max 1 (ceiling (* max-ch max-bg cstride) line))))
          ;; First pass: find minimal cache-line pad restoring BOTH full channel & bank-group spread.
          (loop for k from 1 to limit
                for cand-pad = (* k line)
                for s2 = (+ stride cand-pad)
                for c2 = (uarch-dram-distinct-buckets s2 cstride max-ch n)
                for b2 = (uarch-dram-distinct-buckets s2 (* cstride max-ch) max-bg n)
                when (and (>= c2 want-ch) (>= b2 want-bg))
                  do (setq pad-bytes cand-pad) (return))
          ;; Fallback: minimal pad restoring full channel spread.
          (when (zerop pad-bytes)
            (loop for k from 1 to limit
                  for cand-pad = (* k line)
                  for s2 = (+ stride cand-pad)
                  for c2 = (uarch-dram-distinct-buckets s2 cstride max-ch n)
                  when (>= c2 want-ch)
                    do (setq pad-bytes cand-pad) (return)))))
      (list :aliased-p aliased
            :stride stride
            :active-channels act-ch
            :max-channels max-ch
            :want-channels want-ch
            :active-bank-groups act-bg
            :max-bank-groups max-bg
            :want-bank-groups want-bg
            :row-conflict-p row-conflict
            :bg-penalty-cyc bg-pen
            :ch-penalty-cyc ch-pen
            :row-conflict-cyc rc-pen
            :penalty-cyc total-pen
            :bw-scale-pm bw-scale-pm
            :pad-bytes pad-bytes
            :padded-stride (+ stride pad-bytes))))

  (defun uarch-target-tail-cyc (tail-plist target)
    "Extract exact cycle latency for TARGET (:p50, :p95, :p99, :p999, or :mean) from TAIL-PLIST."
    (case target
      (:p50  (getf tail-plist :p50))
      (:p95  (getf tail-plist :p95))
      (:p99  (getf tail-plist :p99))
      (:p999 (getf tail-plist :p999))
      (:mean (getf tail-plist :mean))
      (t     (getf tail-plist :p99))))

  (defun uarch-select-replica-plan (model &key (footprint-bytes 65536) (read-ratio-pm 950)
                                               (llc-resident-p nil) (target :p99)
                                               (stride-bytes 0) (access-count 8)
                                               (max-replicas nil) (memory-budget-bytes nil)
                                               (write-penalty-mult 2) (tlb-miss-p nil)
                                               (hugepage-p nil) (row-hit-p t))
    "Declaratively choose between :single, :channel-padded, and :hedged-nway on MODEL using
     exact integer arithmetic. Balances tail latency at TARGET (:p50/:p95/:p99/:p999) against
     channel-aliasing penalties, replica memory budget, and write amplification across replicas.
     LLC-resident workloads never pay DRAM refresh stalls so hedging is always rejected there."
    (let* ((dp (uarch-dram-params model))
           (max-doms (getf dp :dram-refresh-domains))
           (fp (max 0 (round (or footprint-bytes 0))))
           (rr (max 0 (min 1000 (round (or read-ratio-pm 950)))))
           (wr (- 1000 rr))
           (base-lat (getf dp :dram-base-lat-cyc))
           (wmult (max 1 (round (or write-penalty-mult 4))))
           (alias (and (numberp stride-bytes) (> stride-bytes 0)
                       (uarch-dram-channel-aliasing model stride-bytes :count access-count)))
           (alias-pen (if alias (getf alias :penalty-cyc) 0))
           (pad-bytes (if alias (getf alias :pad-bytes) 0))
           (tail1 (uarch-dram-tail-cycles model :replicas 1 :row-hit-p row-hit-p
                                                :tlb-miss-p tlb-miss-p :hugepage-p hugepage-p))
           (lat1 (if llc-resident-p
                     (+ (uarch-positive-int (uarch-prop model :load-use-latency 4) 4)
                        (getf tail1 :tlb-cyc))
                     (uarch-target-tail-cyc tail1 target)))
           (cost-single (+ lat1 (if llc-resident-p 0 alias-pen)))
           (best-strategy :single)
           (best-replicas 1)
           (best-cost cost-single)
           (best-tail tail1)
           (best-pad 0)
           (best-write-amp 0)
           (candidates (list (list :strategy :single :replicas 1 :cost cost-single
                                   :tail-cyc lat1 :alias-cyc (if llc-resident-p 0 alias-pen)
                                   :write-amp-cyc 0 :pad-bytes 0 :footprint-bytes fp))))
      ;; Candidate 2: :channel-padded (eliminates stride aliasing without duplicating data)
      (when (and (not llc-resident-p) alias (getf alias :aliased-p) (> pad-bytes 0))
        (let ((pad-fp (+ fp (* pad-bytes (max 1 access-count)))))
          (when (or (null memory-budget-bytes) (<= pad-fp memory-budget-bytes))
            (push (list :strategy :channel-padded :replicas 1 :cost lat1
                        :tail-cyc lat1 :alias-cyc 0 :write-amp-cyc 0
                        :pad-bytes pad-bytes :footprint-bytes pad-fp)
                  candidates)
            (when (< lat1 best-cost)
              (setq best-strategy :channel-padded
                    best-replicas 1
                    best-cost lat1
                    best-tail tail1
                    best-pad pad-bytes
                    best-write-amp 0)))))
      ;; Candidate 3: :hedged-nway (N = 2 .. cap channel-spread replicas for LLC-missing reads)
      (unless llc-resident-p
        (let ((cap-n (if max-replicas (min max-doms (max 1 (round max-replicas))) max-doms)))
          (loop for n from 2 to cap-n do
            (let ((rep-fp (* n (+ fp (* pad-bytes (max 1 access-count))))))
              (when (or (null memory-budget-bytes) (<= rep-fp memory-budget-bytes))
                (let* ((tn (uarch-dram-tail-cycles model :replicas n :row-hit-p row-hit-p
                                                         :tlb-miss-p tlb-miss-p :hugepage-p hugepage-p))
                       (latn (uarch-target-tail-cyc tn target))
                       (trfc-cyc (getf tn :trfc-cyc))
                       ;; Replicated writes must update all N channels (max-of-N barrier: exposes writes
                       ;; to base-lat + tRFC refresh tail on each extra replica, scaled by write fraction).
                       (write-unit (+ (* base-lat wmult) (if (eq target :p50) 0 trfc-cyc)))
                       (wamp (ceiling (* wr (1- n) write-unit) 1000))
                       ;; Memory-footprint pressure (1 cycle per 64 KiB of extra replica footprint).
                       (mem-pen (floor (* (1- n) fp) 65536))
                       (tot (+ latn wamp mem-pen)))
                  (push (list :strategy :hedged-nway :replicas n :cost tot
                              :tail-cyc latn :alias-cyc 0 :write-amp-cyc wamp
                              :mem-pen-cyc mem-pen :pad-bytes pad-bytes
                              :footprint-bytes rep-fp :refresh-ppm (getf tn :refresh-ppm))
                        candidates)
                  (when (< tot best-cost)
                    (setq best-strategy :hedged-nway
                          best-replicas n
                          best-cost tot
                          best-tail tn
                          best-pad pad-bytes
                          best-write-amp wamp))))))))
      (list :strategy best-strategy
            :replicas best-replicas
            :target target
            :cost best-cost
            :single-cost cost-single
            :saved-cycles (max 0 (- cost-single best-cost))
            :tail-cyc (if llc-resident-p lat1 (uarch-target-tail-cyc best-tail target))
            :single-tail-cyc lat1
            :write-amp-cyc best-write-amp
            :pad-bytes best-pad
            :aliasing alias
            :refresh-ppm (if llc-resident-p 0 (getf best-tail :refresh-ppm))
            :llc-resident-p (and llc-resident-p t)
            :candidates (nreverse candidates))))

  (defun uarch-hedged-read-worth-p (model &rest args)
    "Return (values worth-p plan) where WORTH-P is T iff UARCH-SELECT-REPLICA-PLAN picks :hedged-nway."
    (let ((plan (apply #'uarch-select-replica-plan model args)))
      (values (eq (getf plan :strategy) :hedged-nway) plan)))

  ;; ---- 7. Live runtime DRAM channel-decorrelation & hedged-table layout helpers ----

  (defun dram-elem-type-bytes (elem-type)
    "Byte size of a static-subset array element type specifier."
    (cond
      ((consp elem-type)
       (let ((bits (second elem-type)))
         (if (and (integerp bits) (> bits 0)) (max 1 (ceiling bits 8)) 4)))
      ((symbolp elem-type)
       (let ((s (symbol-name elem-type)))
         (cond ((or (string= s "U8") (string= s "S8")) 1)
               ((or (string= s "U16") (string= s "S16")) 2)
               ((or (string= s "U32") (string= s "S32") (string= s "F32")) 4)
               ((or (string= s "U64") (string= s "S64") (string= s "F64")) 8)
               (t 4))))
      (t 4)))

  (defun dram-decorrelated-length (n elem-bytes &key (model *cost-cpu*) (count 8))
    "Compute minimal padded storage length (>= N) for an array of N elements of ELEM-BYTES
     that sits adjacent to sibling SoA arrays or repeated slabs in memory.
     When N * ELEM-BYTES aliases onto a single DRAM channel or bank group under MODEL, adds
     the minimal cache-line-aligned decorrelating pad from UARCH-DRAM-CHANNEL-ALIASING so
     sibling arrays land on independent DRAM channels, bank groups, and cache sets.
     Returns (values padded-n pad-elems pad-bytes aliasing)."
    (let* ((len (max 1 (round n)))
           (eb (max 1 (round elem-bytes)))
           (raw-bytes (* len eb))
           (line (uarch-positive-int (uarch-prop model :cache-line 64) 64)))
      (if (<= raw-bytes (* 4 line))
          (values len 0 0 nil)
          (let* ((al (uarch-dram-channel-aliasing model raw-bytes :count count :line-bytes line))
                 (pad-b (if (and al (getf al :aliased-p)) (getf al :pad-bytes 0) 0))
                 (pad-e (if (plusp pad-b) (ceiling pad-b eb) 0))
                 (eff-b (* pad-e eb)))
            (values (+ len pad-e) pad-e eff-b al)))))

  (defun dram-padded-stride (row-bytes &key (model *cost-cpu*) (rows 8))
    "Compute a DRAM channel-decorrelated 2D row stride (>= ROW-BYTES) on MODEL.
     Returns (values padded-stride pad-bytes aliasing)."
    (let* ((rb (max 1 (round row-bytes)))
           (line (uarch-positive-int (uarch-prop model :cache-line 64) 64)))
      (if (< rb (* 2 line))
          (values rb 0 nil)
          (let* ((al (uarch-dram-channel-aliasing model rb :count rows :line-bytes line))
                 (pad-b (if (and al (getf al :aliased-p)) (getf al :pad-bytes 0) 0)))
            (values (+ rb pad-b) pad-b al)))))

  (defun dram-hedged-table-layout (n elem-bytes &key (model *cost-cpu*) (target :p99)
                                                     (read-ratio-pm 980) (llc-resident-p nil)
                                                     (memory-budget-bytes nil) (max-replicas nil)
                                                     (count 8))
    "Solve the compile-time storage layout for an N-element table of ELEM-BYTES on MODEL using
     UARCH-SELECT-REPLICA-PLAN and DRAM-DECORRELATED-LENGTH.
     Returns a layout plist (:strategy :replicas :logical-len :stride-elems :total-elems
     :pad-elems :pad-bytes :channel-stride-bytes :refresh-ppm :saved-cycles)."
    (let* ((len (max 1 (round n)))
           (eb (max 1 (round elem-bytes)))
           (raw-bytes (* len eb))
           (dp (uarch-dram-params model))
           (cstride (getf dp :dram-channel-stride))
           (plan (uarch-select-replica-plan model
                                            :footprint-bytes raw-bytes
                                            :read-ratio-pm read-ratio-pm
                                            :llc-resident-p llc-resident-p
                                            :target target
                                            :stride-bytes raw-bytes
                                            :access-count count
                                            :max-replicas max-replicas
                                            :memory-budget-bytes memory-budget-bytes))
           (strat (getf plan :strategy))
           (reps (getf plan :replicas 1)))
      (multiple-value-bind (stride-e pad-e pad-b)
          (if (or (> reps 1) (eq strat :channel-padded))
              (dram-decorrelated-length len eb :model model :count (if (> reps 1) reps count))
              (values len 0 0))
        ;; Ensure channel-spread replica stride is at least one channel-interleave step off a power-of-two.
        (when (and (> reps 1) (zerop pad-e))
          (let ((step-e (max 1 (ceiling cstride eb))))
            (setq pad-e step-e pad-b (* step-e eb) stride-e (+ len step-e))))
        (list :strategy strat
              :replicas reps
              :logical-len len
              :stride-elems stride-e
              :total-elems (* reps stride-e)
              :pad-elems pad-e
              :pad-bytes pad-b
              :channel-stride-bytes cstride
              :refresh-ppm (getf plan :refresh-ppm 0)
              :saved-cycles (getf plan :saved-cycles 0)))))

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

;; Static-subset C99-lowerable runtime DRAM channel-decorrelating stride helper,
;; baked at compile time from *cost-cpu*'s declarative UARCH-DRAM-PARAMS.
(defmacro define-dram-rt-stride-helper ()
  (let* ((dp (uarch-dram-params *cost-cpu*))
         (cstride (getf dp :dram-channel-stride))
         (doms (getf dp :dram-refresh-domains))
         (span (* cstride doms))
         (mask (if (and (> span 0) (zerop (logand span (1- span)))) (1- span) 0)))
    `(progn
       (defconstant +dram-rt-channel-stride+ ,cstride)
       (defconstant +dram-rt-channel-domains+ ,doms)
       (defconstant +dram-rt-channel-span+ ,span)
       (defconstant +dram-rt-alias-mask+ ,mask)
       (defun dram-rt-pad-stride (row-bytes)
         "Return ROW-BYTES padded by one channel-interleave step when ROW-BYTES collides on
          a single DRAM channel/sub-channel domain (O(1) branch-minimal static-subset C99)."
         (declare (type u32 row-bytes))
         (if (and (>= row-bytes +dram-rt-channel-span+)
                  (> +dram-rt-alias-mask+ 0)
                  (= (logand row-bytes +dram-rt-alias-mask+) 0))
             (wrap 32 (+ row-bytes +dram-rt-channel-stride+))
             row-bytes)))))

(define-dram-rt-stride-helper)

(defmacro define-dram-hedged-table (name n elem-type &key (model nil) (target :p99)
                                                          (read-ratio-pm 980) (llc-resident-p nil)
                                                          (initial-element 0) (memory-budget-bytes nil)
                                                          (max-replicas nil))
  "Declaratively allocate a flat, 64-byte-aligned, DRAM channel-spread / hedged lookup table
   NAME of N logical elements of ELEM-TYPE, sized by CORE:DRAM-HEDGED-TABLE-LAYOUT.
   Emits C99-lowerable O(1) accessors:
     (NAME-READ idx lane)  read IDX from channel-spread replica (mod lane R)
     (NAME-WRITE idx val)  coherently write VAL to all R channel-spread replicas
     (NAME-FILL val)       initialize all logical slots across all R replicas."
  (let* ((m (or model *cost-cpu*))
         (eb (dram-elem-type-bytes elem-type))
         (lay (dram-hedged-table-layout n eb :model m :target target
                                             :read-ratio-pm read-ratio-pm
                                             :llc-resident-p llc-resident-p
                                             :memory-budget-bytes memory-budget-bytes
                                             :max-replicas max-replicas))
         (reps (getf lay :replicas))
         (stride (getf lay :stride-elems))
         (total (getf lay :total-elems))
         (pkg (symbol-package name))
         (base-name (string-trim "*" (symbol-name name)))
         (c-reps   (intern (format nil "+~A-REPLICAS+" base-name) pkg))
         (c-stride (intern (format nil "+~A-STRIDE+" base-name) pkg))
         (c-len    (intern (format nil "+~A-LEN+" base-name) pkg))
         (fn-read  (intern (format nil "~A-READ" base-name) pkg))
         (fn-write (intern (format nil "~A-WRITE" base-name) pkg))
         (fn-fill  (intern (format nil "~A-FILL" base-name) pkg)))
    `(progn
       (defconstant ,c-reps ,reps)
       (defconstant ,c-stride ,stride)
       (defconstant ,c-len ,n)
       (declaim (type (simple-array ,elem-type (,total)) ,name))
       (define-aligned ,name 64)
       (defparameter ,name (make-array ,total :element-type ',elem-type :initial-element ,initial-element))
       (defun ,fn-read (idx lane)
         (declare (type u32 idx lane))
         ,(if (= reps 1)
              `(progn lane (aref ,name idx))
              (if (zerop (logand reps (1- reps)))
                  `(aref ,name (wrap 32 (+ idx (* (logand lane ,(1- reps)) ,c-stride))))
                  `(aref ,name (wrap 32 (+ idx (* (rem lane ,c-reps) ,c-stride)))))))
       (defun ,fn-write (idx val)
         (declare (type u32 idx) (type ,elem-type val))
         ,@(loop for r below reps
                 collect `(setf (aref ,name (wrap 32 (+ idx ,(* r stride)))) val))
         nil)
       (defun ,fn-fill (val)
         (declare (type ,elem-type val))
         (dotimes (i ,n)
           (,fn-write i val))
         nil))))
