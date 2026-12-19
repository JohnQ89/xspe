;;;; portcost.lisp - arch-neutral execution-port pressure, macro-fusion and pipeline-interleaving cost model.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Supplements cost.lisp (aggregate latency/rtp/uops/cache/alignment) with:
;;;;   1. Declarative per-port capacities and per-class port-usage lookup from model data
;;;;      (:ports, :port-caps, :port-classes, :pipe-width, :pipe-queue, :macro-fusion).
;;;;   2. Exact Hall / steady-state bottleneck-port pressure solver over overlapping port sets:
;;;;      max_S (sum_{op in S} demand(op) / sum_{p in S} cap(p)) with exact port-equivalence
;;;;      contraction and iterative peeling for full per-port utilization vectors.
;;;;   3. Macro-fusion accounting (adjacent fusible compare/test + branch pairs fuse to 1 uop
;;;;      on models with :macro-fusion t, while :serializing operations never fuse and drain
;;;;      the pipeline), including dynamic gate sequence pricing (cached-bit vs serializing probe).
;;;;   4. Bounded-window pipeline simulator and critical-path / port-balancing list scheduler
;;;;      (PIPELINE-SCHEDULE-ORDER, PIPELINE-SIMULATE, PIPELINE-STALL-CYCLES) measuring stall
;;;;      reduction from interleaving independent lanes across disjoint execution pipes.
;;;;   5. Backward-compatible hook (LOOP-PORT-WORK-CYCLES) called by LOOP-WIDTH-COST when a
;;;;      kernel supplies :port-ops or :stages.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(model-port-caps model-port-op macro-fuse-ops gate-sequence-cost
            port-bottleneck-cycles expand-pipeline-lanes pipeline-schedule-order
            pipeline-simulate pipeline-stall-cycles loop-port-work-cycles
            port-regplace-eval co-solve-port-regplace select-optimal-loop-plan
            cacheline-overread-safe-p tail-strategy-cost hot-section-placement
            hot-section-classify-body hot-section-loop-align))

  (defconstant +portcost-exact-limit+ 14
    "Maximum distinct port equivalence classes for exact subset enumeration.")
  (defconstant +portcost-eps+ 1.0d-9)

  ;; ---- Model port & operation specification queries ----

  (defun portcost-split-ports (ports)
    "Normalize PORTS (a list of strings/symbols or space-separated string) into a list of port name strings."
    (cond
      ((null ports) nil)
      ((consp ports)
       (let ((out nil))
         (dolist (p ports (nreverse out))
           (when p
             (let ((s (if (stringp p) p (symbol-name p))))
               (when (> (length s) 0)
                 (push s out)))))))
      ((stringp ports)
       (let ((out nil) (len (length ports)) (i 0))
         (loop while (< i len) do
           (loop while (and (< i len) (char= (char ports i) #\Space)) do (incf i))
           (when (< i len)
             (let ((start i))
               (loop while (and (< i len) (not (char= (char ports i) #\Space))) do (incf i))
               (push (subseq ports start i) out))))
         (nreverse out)))
      ((symbolp ports) (list (symbol-name ports)))
      (t nil)))

  (defun model-port-caps (model)
    "Return an alist ((port-name . cap) ...) for MODEL from :ports (default cap 1) and :port-caps."
    (let ((ports (portcost-split-ports (model-prop model :ports)))
          (overrides (model-prop model :port-caps))
          (out nil))
      (dolist (p ports)
        (let ((ov (assoc p overrides :test #'string=)))
          (push (cons p (float (if ov (cdr ov) 1.0d0) 1.0d0)) out)))
      (dolist (ov overrides)
        (let ((name (if (stringp (car ov)) (car ov) (symbol-name (car ov)))))
          (unless (assoc name out :test #'string=)
            (push (cons name (float (cdr ov) 1.0d0)) out))))
      (nreverse out)))

  (defun model-pipe-width (model &optional override)
    "Dispatch/issue width in uops per cycle for MODEL (positive integer, default 2)."
    (let ((w (or override (model-prop model :pipe-width))))
      (if (and (numberp w) (> w 0)) (max 1 (round w)) 2)))

  (defun model-pipe-queue (model &optional override width)
    "Bounded scheduler/issue-queue capacity in ops for MODEL (positive integer)."
    (let ((q (or override (model-prop model :pipe-queue))))
      (if (and (numberp q) (> q 0))
          (max 1 (round q))
          (* 4 (model-pipe-width model width)))))

  (defun portcost-class-row (model class &optional (width :x))
    "Resolve CLASS on MODEL from :port-classes or cost model rows -> plist or NIL if unsupported."
    (let* ((table (model-prop model :port-classes))
           (row (and table (assoc class table :test #'eq))))
      (cond
        (row
         (let* ((lat (second row))
                (rtp (third row))
                (uops (fourth row))
                (ports (portcost-split-ports (fifth row)))
                (rest (nthcdr 5 row)))
           (when ports
             (list :class class
                   :lat (float (or lat 1) 1.0d0)
                   :rtp (float (or rtp 1) 1.0d0)
                   :uops (max 1 (round (or uops 1)))
                   :ports ports
                   :serializing (and (getf rest :serializing) t)
                   :fusible (getf rest :fusible)))))
        ((find-cost-model model nil)
         (let ((entry (cost-class-entry model class width)))
           (when entry
             (let ((ports (portcost-split-ports (cost-ports entry))))
               (when ports
                 (list :class class
                       :lat (float (or (cost-lat entry) 1) 1.0d0)
                       :rtp (float (or (cost-rtp entry) 1) 1.0d0)
                       :uops (max 1 (round (or (cost-uops entry) 1)))
                       :ports ports
                       :serializing nil
                       :fusible nil))))))
        (t nil))))

  (defun model-port-op (model spec &optional (width :x))
    "Normalize an operation SPEC (class keyword or plist) against MODEL -> op plist, or NIL if unsupported."
    (cond
      ((keywordp spec)
       (portcost-class-row model spec width))
      ((consp spec)
       (let* ((cls (getf spec :class))
              (base (and cls (portcost-class-row model cls width)))
              (explicit-ports (portcost-split-ports (getf spec :ports)))
              (ports (or explicit-ports (and base (getf base :ports)))))
         (when ports
           (list :id (getf spec :id)
                 :class (or cls :custom)
                 :lat (float (or (getf spec :lat) (and base (getf base :lat)) 1) 1.0d0)
                 :rtp (float (or (getf spec :rtp) (and base (getf base :rtp)) 1) 1.0d0)
                 :uops (let ((u (or (getf spec :uops) (and base (getf base :uops)) 1)))
                         (max 0 (round u)))
                 :ports ports
                 :deps (getf spec :deps)
                 :serializing (and (or (getf spec :serializing)
                                       (and base (getf base :serializing)))
                                   t)
                 :fusible (or (getf spec :fusible) (and base (getf base :fusible)))
                 :lane (getf spec :lane)
                 :stage (getf spec :stage)))))
      (t nil)))

  ;; ---- Macro-fusion and dynamic gate pricing ----

  (defun portcost-fusible-pair-p (a b)
    "True when ordered ops A and B may macro-fuse into one execution uop."
    (and (not (getf a :serializing))
         (not (getf b :serializing))
         (let ((target (getf a :fusible))
               (bcls (getf b :class)))
           (or (and target (eq target bcls))
               (and (member (getf a :class) '(:cmp :test))
                    (eq bcls :branch))))))

  (defun portcost-sole-consumer-p (idx next-idx ops)
    "True when no op after NEXT-IDX depends directly on IDX."
    (let ((n (length ops)))
      (loop for k from (1+ next-idx) below n
            never (member idx (getf (nth k ops) :deps)))))

  (defun macro-fuse-ops (model ops)
    "Fuse adjacent fusible non-serializing pairs in OPS when MODEL has :macro-fusion T.
     OPS is a list of normalized op plists whose :deps are 0-based indices into OPS.
     Returns (values fused-ops fused-count)."
    (let ((n (length ops)))
      (when (or (not (model-prop model :macro-fusion)) (< n 2))
        (return-from macro-fuse-ops (values ops 0)))
      (let ((vec (coerce ops 'vector))
            (remap (make-array n :initial-element 0))
            (out nil)
            (fused 0)
            (i 0)
            (out-idx 0))
        (loop while (< i n) do
          (let ((a (aref vec i)))
            (if (and (< (1+ i) n)
                     (portcost-fusible-pair-p a (aref vec (1+ i)))
                     (portcost-sole-consumer-p i (1+ i) ops))
                (let* ((b (aref vec (1+ i)))
                       (merged-deps nil))
                  (dolist (d (getf a :deps))
                    (let ((md (aref remap d)))
                      (unless (member md merged-deps) (push md merged-deps))))
                  (dolist (d (getf b :deps))
                    (unless (= d i)
                      (let ((md (aref remap d)))
                        (unless (member md merged-deps) (push md merged-deps)))))
                  (setf (aref remap i) out-idx
                        (aref remap (1+ i)) out-idx)
                  (push (list :id (or (getf b :id) (getf a :id))
                              :class (getf b :class)
                              :lat (max (float (getf a :lat 1) 1.0d0)
                                        (float (getf b :lat 1) 1.0d0))
                              :rtp (float (getf b :rtp 1) 1.0d0)
                              :uops 1
                              :ports (getf b :ports)
                              :deps (nreverse merged-deps)
                              :serializing nil
                              :fusible nil
                              :fused t
                              :lane (getf b :lane)
                              :stage (getf b :stage))
                        out)
                  (incf fused)
                  (incf out-idx)
                  (incf i 2))
                (let ((mapped-deps nil))
                  (dolist (d (getf a :deps))
                    (let ((md (aref remap d)))
                      (unless (member md mapped-deps) (push md mapped-deps))))
                  (setf (aref remap i) out-idx)
                  (push (list :id (getf a :id)
                              :class (getf a :class)
                              :lat (float (getf a :lat 1) 1.0d0)
                              :rtp (float (getf a :rtp 1) 1.0d0)
                              :uops (getf a :uops 1)
                              :ports (getf a :ports)
                              :deps (nreverse mapped-deps)
                              :serializing (getf a :serializing)
                              :fusible (getf a :fusible)
                              :lane (getf a :lane)
                              :stage (getf a :stage))
                        out)
                  (incf out-idx)
                  (incf i)))))
        (values (nreverse out) fused))))

  ;; ---- Exact Hall / steady-state bottleneck-port pressure solver ----

  (defun portcost-expand-op-list (model ops)
    "Expand OPS (class keywords, (class count) pairs, or op plists) into normalized op plists.
     Returns (values expanded-ops ok-p)."
    (let ((out nil))
      (dolist (item ops (values (nreverse out) t))
        (cond
          ((keywordp item)
           (let ((op (model-port-op model item)))
             (unless op (return-from portcost-expand-op-list (values nil nil)))
             (push op out)))
          ((and (consp item) (keywordp (car item)) (= (length item) 2) (integerp (second item)))
           (let ((op (model-port-op model (car item)))
                 (cnt (second item)))
             (unless op (return-from portcost-expand-op-list (values nil nil)))
             (dotimes (k (max 0 cnt))
               (declare (ignore k))
               (push op out))))
          ((consp item)
           (let ((op (model-port-op model item)))
             (unless op (return-from portcost-expand-op-list (values nil nil)))
             (let ((cnt (or (getf item :count) 1)))
               (dotimes (k (max 0 cnt))
                 (declare (ignore k))
                 (push op out)))))
          (t (return-from portcost-expand-op-list (values nil nil)))))))

  (defun portcost-port-index (name port-names)
    (position name port-names :test #'string=))

  (defun portcost-op-demand (op cap-vec port-names)
    "Return (values bitmask demand-cycles) for normalized OP."
    (let ((mask 0) (cap-sum 0.0d0))
      (dolist (p (getf op :ports))
        (let ((idx (portcost-port-index p port-names)))
          (when idx
            (unless (logbitp idx mask)
              (setq mask (logior mask (ash 1 idx)))
              (incf cap-sum (aref cap-vec idx))))))
      (if (zerop mask)
          (values 0 0.0d0)
          (let* ((uops (float (getf op :uops 1) 1.0d0))
                 (rtp (float (getf op :rtp 0.0d0) 1.0d0))
                 (dem (max uops (* rtp cap-sum))))
            (values mask dem)))))

  (defun portcost-collapse-classes (demands nports cap-vec)
    "Collapse ports with identical demand-mask incidence into exact equivalence classes.
     DEMANDS is a list of (mask . demand). Returns (values class-caps class-members class-demands)."
    (let ((active-mask 0))
      (dolist (d demands) (setq active-mask (logior active-mask (car d))))
      (let ((sig-table nil) ; list of (sig cap members)
            (k 0))
        (dotimes (p nports)
          (when (logbitp p active-mask)
            (let ((sig 0) (bit 0))
              (dolist (d demands)
                (when (logbitp p (car d)) (setq sig (logior sig (ash 1 bit))))
                (incf bit))
              (let ((hit (assoc sig sig-table :test #'eql)))
                (if hit
                    (progn
                      (incf (second hit) (aref cap-vec p))
                      (push p (third hit)))
                    (push (list sig (aref cap-vec p) (list p)) sig-table))))))
        (setq sig-table (nreverse sig-table))
        (setq k (length sig-table))
        (let ((ccaps (make-array k :initial-element 0.0d0))
              (cmems (make-array k :initial-element nil))
              (port-to-cls (make-array nports :initial-element -1))
              (cdemands nil))
          (let ((ci 0))
            (dolist (entry sig-table)
              (setf (aref ccaps ci) (second entry)
                    (aref cmems ci) (nreverse (third entry)))
              (dolist (p (aref cmems ci))
                (setf (aref port-to-cls p) ci))
              (incf ci)))
          (dolist (d demands)
            (let ((cmask 0))
              (dotimes (p nports)
                (when (and (logbitp p (car d)) (>= (aref port-to-cls p) 0))
                  (setq cmask (logior cmask (ash 1 (aref port-to-cls p))))))
              (when (> cmask 0)
                (let ((hit (assoc cmask cdemands :test #'eql)))
                  (if hit
                      (incf (cdr hit) (cdr d))
                      (push (cons cmask (cdr d)) cdemands))))))
          (values ccaps cmems (nreverse cdemands))))))

  (defun portcost-subset-demand (sub alive cdemands done-vec)
    (let ((sum 0.0d0) (j 0))
      (dolist (d cdemands sum)
        (when (zerop (aref done-vec j))
          (let ((m (logand (car d) alive)))
            (when (and (> m 0) (zerop (logandc2 m sub)))
              (incf sum (cdr d)))))
        (incf j))))

  (defun portcost-subset-cap (sub ccaps k)
    (let ((sum 0.0d0))
      (dotimes (i k sum)
        (when (logbitp i sub) (incf sum (aref ccaps i))))))

  (defun portcost-solve-exact (ccaps cmems cdemands nports)
    "Exact Hall/LP iterative peeling over K <= +PORTCOST-EXACT-LIMIT+ equivalence classes.
     Returns (values bottleneck-cycles port-pressures-vec busiest-port-indices)."
    (let* ((k (length ccaps))
           (nd (length cdemands))
           (done (make-array nd :initial-element 0))
           (pr (make-array nports :initial-element 0.0d0))
           (alive (1- (ash 1 k)))
           (top-rate 0.0d0)
           (top-ports nil)
           (first-round t))
      (loop while (> alive 0) do
        (let ((best-r -1.0d0) (best-cap 0.0d0) (best-s 0) (s alive))
          (loop while (> s 0) do
            (let* ((cap (portcost-subset-cap s ccaps k))
                   (dem (portcost-subset-demand s alive cdemands done))
                   (r (if (> cap 0.0d0) (/ dem cap) 0.0d0)))
              (when (or (> r (+ best-r +portcost-eps+))
                        (and (>= r (- best-r +portcost-eps+)) (> cap best-cap)))
                (setq best-r r best-cap cap best-s s)))
            (setq s (logand (1- s) alive)))
          (when (<= best-r +portcost-eps+) (return))
          (let ((round-ports nil))
            (dotimes (ci k)
              (when (logbitp ci best-s)
                (dolist (p (aref cmems ci))
                  (setf (aref pr p) best-r)
                  (push p round-ports))))
            (when first-round
              (setq top-rate best-r
                    top-ports (sort round-ports #'<)
                    first-round nil)))
          (let ((j 0))
            (dolist (d cdemands)
              (when (zerop (aref done j))
                (let ((m (logand (car d) alive)))
                  (when (zerop (logandc2 m best-s))
                    (setf (aref done j) 1))))
              (incf j)))
          (setq alive (logandc2 alive best-s))))
      (values top-rate pr top-ports)))

  (defun portcost-solve-waterfill (ccaps cmems cdemands nports)
    "Bounded fallback water-filling solver when distinct port classes exceed +PORTCOST-EXACT-LIMIT+."
    (let* ((k (length ccaps))
           (load (make-array k :initial-element 0.0d0))
           (pr (make-array nports :initial-element 0.0d0)))
      ;; Seed proportionally by capacity, then refine with 16 balancing passes.
      (let ((sorted (sort (copy-list cdemands) #'< :key (lambda (d) (logcount (car d))))))
        (dolist (d sorted)
          (let ((cap-sum (portcost-subset-cap (car d) ccaps k)))
            (when (> cap-sum 0.0d0)
              (dotimes (ci k)
                (when (logbitp ci (car d))
                  (incf (aref load ci) (/ (cdr d) cap-sum))))))))
      (dotimes (iter 16)
        (declare (ignore iter))
        (let ((next (make-array k :initial-element 0.0d0)))
          (dolist (d cdemands)
            (let ((wsum 0.0d0))
              (dotimes (ci k)
                (when (logbitp ci (car d))
                  (incf wsum (/ (aref ccaps ci) (+ 0.01d0 (aref load ci))))))
              (when (> wsum 0.0d0)
                (dotimes (ci k)
                  (when (logbitp ci (car d))
                    (let ((share (* (cdr d) (/ (/ (aref ccaps ci) (+ 0.01d0 (aref load ci))) wsum))))
                      (incf (aref next ci) (/ share (aref ccaps ci)))))))))
          (dotimes (ci k)
            (setf (aref load ci) (* 0.5d0 (+ (aref load ci) (aref next ci)))))))
      (let ((top-rate 0.0d0) (top-ports nil))
        (dotimes (ci k)
          (let ((r (aref load ci)))
            (dolist (p (aref cmems ci)) (setf (aref pr p) r))
            (when (> r top-rate) (setq top-rate r))))
        (dotimes (p nports)
          (when (>= (aref pr p) (- top-rate 1.0d-4))
            (push p top-ports)))
        (values top-rate pr (nreverse top-ports)))))

  (defun port-bottleneck-cycles (model ops &key (fuse t))
    "Compute exact steady-state bottleneck-port pressure cycles for OPS on MODEL.
     Formula: max_S (sum_{op in S} demand(op) / sum_{p in S} cap(p)) over overlapping port sets.
     Returns (values bottleneck-cycles pressure-alist busiest-ports total-uops), or NIL if an op
     in OPS is unsupported on MODEL."
    (multiple-value-bind (expanded ok) (portcost-expand-op-list model ops)
      (unless ok (return-from port-bottleneck-cycles (values nil nil nil 0)))
      (let* ((caps-alist (model-port-caps model))
             (port-names (mapcar #'car caps-alist))
             (nports (length port-names))
             (cap-vec (make-array nports :initial-element 1.0d0)))
        (let ((i 0))
          (dolist (entry caps-alist)
            (setf (aref cap-vec i) (cdr entry))
            (incf i)))
        (multiple-value-bind (work-ops fused-n)
            (if fuse (macro-fuse-ops model expanded) (values expanded 0))
          (declare (ignore fused-n))
          (let ((demands nil) (total-uops 0))
            (dolist (op work-ops)
              (incf total-uops (getf op :uops 1))
              (multiple-value-bind (mask dem) (portcost-op-demand op cap-vec port-names)
                (when (and (> mask 0) (> dem 0.0d0))
                  (let ((hit (assoc mask demands :test #'eql)))
                    (if hit
                        (incf (cdr hit) dem)
                        (push (cons mask dem) demands))))))
            (when (or (zerop nports) (null demands))
              (return-from port-bottleneck-cycles (values 0.0d0 nil nil total-uops)))
            (multiple-value-bind (ccaps cmems cdemands)
                (portcost-collapse-classes demands nports cap-vec)
              (multiple-value-bind (top-rate pr top-idxs)
                  (if (<= (length ccaps) +portcost-exact-limit+)
                      (portcost-solve-exact ccaps cmems cdemands nports)
                      (portcost-solve-waterfill ccaps cmems cdemands nports))
                (let ((p-alist nil) (busiest nil))
                  (dotimes (p nports)
                    (push (cons (nth p port-names) (aref pr p)) p-alist))
                  (dolist (idx top-idxs)
                    (push (nth idx port-names) busiest))
                  (values top-rate (nreverse p-alist) (nreverse busiest) total-uops)))))))))

  ;; ---- Pipeline lane expansion, list scheduling, and bounded-window simulation ----

  (defun portcost-expand-stage-group (model stages lane-idx base-offset)
    "Expand one lane (or fixed group) of STAGES into normalized ops with integer :deps.
     Supports :repeat N (sequential dependent chain) and symbolic :id / :deps references.
     Returns (values ops id-to-last-index ok-p)."
    (let ((ops nil)
          (id-map nil)
          (idx base-offset))
      (dolist (st stages (values (nreverse ops) id-map t))
        (let* ((base (model-port-op model st))
               (rep (max 1 (or (getf st :repeat) 1)))
               (sid (getf st :id))
               (raw-deps (getf st :deps))
               (first-deps nil))
          (unless base
            (return-from portcost-expand-stage-group (values nil nil nil)))
          (dolist (d raw-deps)
            (cond
              ((integerp d) (push d first-deps))
              (t (let ((hit (assoc d id-map :test #'eq)))
                   (when hit (push (cdr hit) first-deps))))))
          (setq first-deps (nreverse first-deps))
          (let ((prev nil))
            (dotimes (r rep)
              (let ((deps (if (zerop r) first-deps (list prev))))
                (push (list :id (if (> rep 1) (list sid r) sid)
                            :class (getf base :class)
                            :lat (getf base :lat)
                            :rtp (getf base :rtp)
                            :uops (getf base :uops)
                            :ports (getf base :ports)
                            :deps deps
                            :serializing (getf base :serializing)
                            :fusible (getf base :fusible)
                            :lane lane-idx
                            :stage sid)
                      ops)
                (setq prev idx)
                (incf idx)))
            (when sid
              (push (cons sid prev) id-map)))))))

  (defun expand-pipeline-lanes (model stages k &key fixed-stages (order :naive))
    "Expand per-lane STAGES across K independent lanes plus optional FIXED-STAGES.
     ORDER is :naive (lane-by-lane) or :interleaved (PIPELINE-SCHEDULE-ORDER).
     Returns ordered op list or NIL if any stage class is unsupported on MODEL."
    (let ((all-ops nil)
          (offset 0))
      (dotimes (lane k)
        (multiple-value-bind (lane-ops id-map ok)
            (portcost-expand-stage-group model stages lane offset)
          (declare (ignore id-map))
          (unless ok (return-from expand-pipeline-lanes nil))
          (setq all-ops (nconc all-ops lane-ops))
          (incf offset (length lane-ops))))
      (when fixed-stages
        (multiple-value-bind (fix-ops id-map ok)
            (portcost-expand-stage-group model fixed-stages :fixed offset)
          (declare (ignore id-map))
          (unless ok (return-from expand-pipeline-lanes nil))
          (setq all-ops (nconc all-ops fix-ops))))
      (if (eq order :interleaved)
          (multiple-value-bind (sched perm) (pipeline-schedule-order model all-ops)
            (declare (ignore perm))
            sched)
          all-ops)))

  (defun portcost-dag-heights (ops-vec)
    "Compute bottom-up critical-path latency height for each op in OPS-VEC."
    (let* ((n (length ops-vec))
           (h (make-array n :initial-element 0.0d0))
           (succ (make-array n :initial-element nil)))
      (dotimes (i n)
        (dolist (d (getf (aref ops-vec i) :deps))
          (when (and (integerp d) (>= d 0) (< d n))
            (push i (aref succ d)))))
      (loop for i from (1- n) downto 0 do
        (let ((best 0.0d0))
          (dolist (s (aref succ i))
            (when (> (aref h s) best) (setq best (aref h s))))
          (setf (aref h i) (+ (float (getf (aref ops-vec i) :lat 1) 1.0d0) best))))
      h))

  (defun portcost-op-port-overlap (op port-load port-names)
    "Minimum recent load across OP's candidate ports (0 means an idle port is available)."
    (let ((best 1.0d30) (found nil))
      (dolist (p (getf op :ports))
        (let ((idx (portcost-port-index p port-names)))
          (when idx
            (let ((v (aref port-load idx)))
              (when (< v best) (setq best v found t))))))
      (if found best 0.0d0)))

  (defun portcost-op-earliest-port (op port-slots port-names floor-cyc)
    "Return (values earliest-issue-cyc port-cap-sum) for OP given PORT-SLOTS and FLOOR-CYC."
    (let ((best-t 1.0d30)
          (cap-sum 0.0d0)
          (found nil))
      (dolist (p (getf op :ports))
        (let ((idx (portcost-port-index p port-names)))
          (when idx
            (let ((svec (aref port-slots idx)))
              (incf cap-sum (float (length svec) 1.0d0))
              (dotimes (s (length svec))
                (let ((t-avail (max floor-cyc (float (aref svec s) 1.0d0))))
                  (when (< t-avail best-t)
                    (setq best-t t-avail found t))))))))
      (if found
          (values best-t cap-sum)
          (values floor-cyc 0.0d0))))

  (defun pipeline-schedule-order (model ops &key width (policy :auto))
    "Compute a stall-minimizing port-interleaved topological order of OPS on MODEL.
     POLICY is :port-aware (earliest port+data ready, least contention, narrowest port, height),
     :lockstep (earliest data ready, least contention, deepest height), or :auto (pick the
     strictly lowest-cycle valid schedule between :port-aware and :lockstep).
     Respects data dependencies and :serializing barriers while keeping fusible pairs adjacent.
     Returns (values reordered-ops permutation)."
    (let ((n (length ops)))
      (when (<= n 1)
        (return-from pipeline-schedule-order (values ops (if (= n 1) '(0) nil))))
      (when (eq policy :auto)
        (multiple-value-bind (o1 p1) (pipeline-schedule-order model ops :width width :policy :port-aware)
          (multiple-value-bind (o2 p2) (pipeline-schedule-order model ops :width width :policy :lockstep)
            (let ((s1 (pipeline-simulate model o1 :width width))
                  (s2 (pipeline-simulate model o2 :width width)))
              (return-from pipeline-schedule-order
                (if (<= (getf s1 :cycles) (getf s2 :cycles))
                    (values o1 p1)
                    (values o2 p2)))))))
      (let* ((vec (coerce ops 'vector))
             (heights (portcost-dag-heights vec))
             (caps-alist (model-port-caps model))
             (port-names (mapcar #'car caps-alist))
             (nports (length port-names))
             (cap-vec (make-array nports :initial-element 1.0d0))
             (port-slots (make-array nports :initial-element nil))
             (dispatch-w (model-pipe-width model width))
             (placed (make-array n :initial-element nil))
             (indeg (make-array n :initial-element 0))
             (succ (make-array n :initial-element nil))
             (est (make-array n :initial-element 0.0d0))
             (finish (make-array n :initial-element 0.0d0))
             (group-load (make-array nports :initial-element 0.0d0))
             (order nil)
             (slot-in-group 0)
             (cur-cyc 0.0d0))
        (let ((pidx 0))
          (dolist (e caps-alist)
            (let ((ci (max 1 (round (cdr e)))))
              (setf (aref cap-vec pidx) (cdr e)
                    (aref port-slots pidx) (make-array ci :initial-element 0)))
            (incf pidx)))
        ;; Build DAG adjacency; enforce strict ordering around :serializing ops.
        (let ((last-ser -1))
          (dotimes (i n)
            (let ((op (aref vec i)))
              (if (getf op :serializing)
                  (progn
                    ;; Serializing op depends on every prior op.
                    (dotimes (j i)
                      (push i (aref succ j))
                      (incf (aref indeg i)))
                    (setq last-ser i))
                  (let ((seen nil))
                    (dolist (d (getf op :deps))
                      (when (and (integerp d) (>= d 0) (< d i) (not (member d seen)))
                        (push d seen)
                        (push i (aref succ d))
                        (incf (aref indeg i))))
                    (when (and (>= last-ser 0) (not (member last-ser seen)))
                      (push i (aref succ last-ser))
                      (incf (aref indeg i))))))))
        ;; Ready list selection
        (dotimes (step n)
          (declare (ignore step))
          (let ((best -1)
                (best-ready 1.0d30)
                (best-ov 1.0d30)
                (best-cap 1.0d30)
                (best-h -1.0d0)
                (best-fixed 1))
            ;; Keep fusible partner immediately following its producer if ready.
            (let ((forced -1))
              (when (and order (model-prop model :macro-fusion))
                (let* ((prev-idx (car order))
                       (prev-op (aref vec prev-idx)))
                  (when (and (< (1+ prev-idx) n)
                             (not (aref placed (1+ prev-idx)))
                             (zerop (aref indeg (1+ prev-idx)))
                             (portcost-fusible-pair-p prev-op (aref vec (1+ prev-idx))))
                    (setq forced (1+ prev-idx)))))
              (if (>= forced 0)
                  (setq best forced)
                  (dotimes (i n)
                    (when (and (not (aref placed i)) (zerop (aref indeg i)))
                      (let* ((op (aref vec i))
                             (floor-c (max cur-cyc (aref est i)))
                             (ov (portcost-op-port-overlap op group-load port-names))
                             (h (aref heights i))
                             (is-fixed (if (eq (getf op :lane) :fixed) 1 0)))
                        (multiple-value-bind (rdy-p pcap)
                            (portcost-op-earliest-port op port-slots port-names floor-c)
                          (let ((rdy (if (eq policy :lockstep) (aref est i) rdy-p)))
                            ;; Prefer non-fixed lane work, earliest ready cycle, least port contention,
                            ;; narrowest port mask (port-aware) or deepest height (lockstep).
                            (when (or (< best 0)
                                      (< is-fixed best-fixed)
                                      (and (= is-fixed best-fixed)
                                           (or (< rdy (- best-ready +portcost-eps+))
                                               (and (<= (abs (- rdy best-ready)) +portcost-eps+)
                                                    (or (< ov (- best-ov +portcost-eps+))
                                                        (and (<= (abs (- ov best-ov)) +portcost-eps+)
                                                             (if (eq policy :lockstep)
                                                                 (> h (+ best-h +portcost-eps+))
                                                                 (or (< pcap (- best-cap +portcost-eps+))
                                                                     (and (<= (abs (- pcap best-cap)) +portcost-eps+)
                                                                          (> h (+ best-h +portcost-eps+)))))))))))
                              (setq best i best-ready rdy best-ov ov best-cap pcap
                                    best-h h best-fixed is-fixed)))))))))
            (setf (aref placed best) t)
            (push best order)
            (let* ((op (aref vec best))
                   (floor-c (max cur-cyc (aref est best)))
                   (lat (float (getf op :lat 1) 1.0d0))
                   (uops (getf op :uops 1))
                   (rtp (float (getf op :rtp 1) 1.0d0))
                   (p-idxs nil)
                   (cap-sum 0.0d0))
              (dolist (p (getf op :ports))
                (let ((idx (portcost-port-index p port-names)))
                  (when idx
                    (push idx p-idxs)
                    (incf cap-sum (aref cap-vec idx)))))
              (setq p-idxs (nreverse p-idxs))
              (let* ((occ (max 1 (ceiling (if (> cap-sum 0.0d0)
                                              (/ (* rtp cap-sum) (float uops 1.0d0))
                                              1.0d0))))
                     (first-start floor-c)
                     (last-start floor-c))
                (when p-idxs
                  (dotimes (u uops)
                    (let ((bp -1) (bs -1) (bt 1.0d30))
                      (dolist (p p-idxs)
                        (let ((svec (aref port-slots p)))
                          (dotimes (s (length svec))
                            (let ((ta (max floor-c (float (aref svec s) 1.0d0))))
                              (when (< ta bt) (setq bp p bs s bt ta))))))
                      (when (>= bp 0)
                        (when (zerop u) (setq first-start bt))
                        (when (> bt last-start) (setq last-start bt))
                        (setf (aref (aref port-slots bp) bs) (+ (round bt) occ))
                        (incf (aref group-load bp) (/ 1.0d0 (aref cap-vec bp)))))))
                (let ((done-t (max (+ first-start lat) (+ last-start 1.0d0))))
                  (setf (aref finish best) done-t)
                  (incf slot-in-group uops)
                  (when (>= slot-in-group dispatch-w)
                    (setq slot-in-group 0)
                    (incf cur-cyc 1.0d0)
                    (dotimes (p nports)
                      (setf (aref group-load p) (* 0.25d0 (aref group-load p)))))
                  (dolist (s (aref succ best))
                    (when (> done-t (aref est s))
                      (setf (aref est s) done-t))
                    (decf (aref indeg s))))))))
        (let* ((perm (nreverse order))
               (remap (make-array n :initial-element 0))
               (reordered nil))
          (let ((new-i 0))
            (dolist (old-i perm)
              (setf (aref remap old-i) new-i)
              (incf new-i)))
          (dolist (old-i perm)
            (let* ((op (aref vec old-i))
                   (new-deps nil))
              (dolist (d (getf op :deps))
                (when (and (integerp d) (>= d 0) (< d n))
                  (push (aref remap d) new-deps)))
              (push (list :id (getf op :id)
                          :class (getf op :class)
                          :lat (getf op :lat)
                          :rtp (getf op :rtp)
                          :uops (getf op :uops)
                          :ports (getf op :ports)
                          :deps (nreverse new-deps)
                          :serializing (getf op :serializing)
                          :fusible (getf op :fusible)
                          :lane (getf op :lane)
                          :stage (getf op :stage))
                    reordered)))
          (values (nreverse reordered) perm)))))

  (defun portcost-dag-critical-path (ops-vec)
    "Exact critical-path latency in cycles of OPS-VEC (respecting :serializing barriers)."
    (let* ((n (length ops-vec))
           (done (make-array n :initial-element 0.0d0))
           (max-done 0.0d0)
           (ser-barrier 0.0d0))
      (dotimes (i n max-done)
        (let* ((op (aref ops-vec i))
               (start ser-barrier))
          (if (getf op :serializing)
              (setq start max-done)
              (dolist (d (getf op :deps))
                (when (and (integerp d) (>= d 0) (< d i))
                  (when (> (aref done d) start) (setq start (aref done d))))))
          (let ((fin (+ start (float (getf op :lat 1) 1.0d0))))
            (setf (aref done i) fin)
            (when (> fin max-done) (setq max-done fin))
            (when (getf op :serializing) (setq ser-barrier fin)))))))

  (defun pipeline-simulate (model ops &key width window (fuse t))
    "Cycle-level bounded-window dispatch + multi-port scoreboard simulator for ordered OPS on MODEL.
     Models in-order dispatch (WIDTH uops/cycle), finite issue queue (WINDOW ops), out-of-order
     oldest-first ready issue across symbolic execution ports with per-port capacities, non-pipelined
     occupancy, :macro-fusion (when enabled), and :serializing pipeline drains.
     Returns a plist with :cycles, :ideal, :stall-cycles, :crit-path, :port-cycles, :fe-cycles,
     :uops, :fused, :dep-stalls, :port-stalls, :max-queue."
    (multiple-value-bind (expanded ok) (portcost-expand-op-list model ops)
      (unless ok (return-from pipeline-simulate nil))
      (multiple-value-bind (work-ops fused-n)
          (if fuse (macro-fuse-ops model expanded) (values expanded 0))
        (let ((n (length work-ops)))
          (when (zerop n)
            (return-from pipeline-simulate
              (list :cycles 0.0d0 :ideal 0.0d0 :stall-cycles 0.0d0 :crit-path 0.0d0
                    :port-cycles 0.0d0 :fe-cycles 0.0d0 :uops 0 :fused 0
                    :dep-stalls 0 :port-stalls 0 :max-queue 0)))
          (let* ((vec (coerce work-ops 'vector))
                 (disp-w (model-pipe-width model width))
                 (q-cap (model-pipe-queue model window disp-w))
                 (caps-alist (model-port-caps model))
                 (port-names (mapcar #'car caps-alist))
                 (nports (length port-names))
                 (cap-int (make-array nports :initial-element 1))
                 (cap-flt (make-array nports :initial-element 1.0d0))
                 ;; Per-port slot free cycles: list of cap-int[p] cycle numbers per port.
                 (port-slots (make-array nports :initial-element nil))
                 (port-used (make-array nports :initial-element 0.0d0))
                 (left (make-array n :initial-element 0))
                 (issued (make-array n :initial-element nil))
                 (done (make-array n :initial-element -1.0d0))
                 (disp 0)
                 (in-queue 0)
                 (max-q 0)
                 (issued-cnt 0)
                 (cyc 0)
                 (dep-stalls 0)
                 (port-stalls 0)
                 (ser-hold-until -1)
                 (total-uops 0)
                 (max-cyc (+ (* n 64) 256)))
            (let ((pidx 0))
              (dolist (e caps-alist)
                (let ((ci (max 1 (round (cdr e)))))
                  (setf (aref cap-int pidx) ci
                        (aref cap-flt pidx) (float (cdr e) 1.0d0)
                        (aref port-slots pidx) (make-array ci :initial-element 0)))
                (incf pidx)))
            (dotimes (i n)
              (let ((uo (getf (aref vec i) :uops 1)))
                (setf (aref left i) uo)
                (incf total-uops uo)))
            (loop while (and (< issued-cnt n) (< cyc max-cyc)) do
              ;; 1. In-order dispatch into bounded issue queue.
              (when (>= cyc ser-hold-until)
                (let ((budget disp-w))
                  (loop while (and (< disp n) (< in-queue q-cap)) do
                    (let* ((op (aref vec disp))
                           (uo (getf op :uops 1)))
                      (when (getf op :serializing)
                        ;; Wait until every previously dispatched op has completed.
                        (let ((all-done t))
                          (dotimes (j disp)
                            (when (or (not (aref issued j)) (> (aref done j) (float cyc 1.0d0)))
                              (setq all-done nil)
                              (return)))
                          (unless all-done (return)))
                        (incf disp)
                        (incf in-queue)
                        (when (> in-queue max-q) (setq max-q in-queue))
                        (setq ser-hold-until max-cyc)
                        (return))
                      (when (and (> uo budget) (< budget disp-w)) (return))
                      (decf budget uo)
                      (incf disp)
                      (incf in-queue)
                      (when (> in-queue max-q) (setq max-q in-queue))
                      (when (<= budget 0) (return))))))
              ;; 2. Out-of-order oldest-first issue of ready ops in queue.
              (let ((cyc-f (float cyc 1.0d0)))
                (dotimes (i disp)
                  (unless (aref issued i)
                    (let* ((op (aref vec i))
                           (ready t))
                      (dolist (d (getf op :deps))
                        (when (and (integerp d) (>= d 0) (< d i))
                          (when (or (not (aref issued d)) (> (aref done d) cyc-f))
                            (setq ready nil)
                            (return))))
                      (if (not ready)
                          (incf dep-stalls)
                          (let* ((p-idxs nil)
                                 (cap-sum 0.0d0))
                            (dolist (p (getf op :ports))
                              (let ((idx (portcost-port-index p port-names)))
                                (when idx
                                  (push idx p-idxs)
                                  (incf cap-sum (aref cap-flt idx)))))
                            (setq p-idxs (nreverse p-idxs))
                            (let* ((uo (getf op :uops 1))
                                   (rtp (float (getf op :rtp 1) 1.0d0))
                                   (lat (float (getf op :lat 1) 1.0d0))
                                   (occ (max 1 (ceiling (if (> cap-sum 0.0d0)
                                                            (/ (* rtp cap-sum) (float uo 1.0d0))
                                                            1.0d0))))
                                   (placed-now 0))
                              (if (null p-idxs)
                                  (setf (aref left i) 0
                                        (aref done i) (+ cyc-f lat))
                                  (loop while (> (aref left i) 0) do
                                    (let ((best-p -1) (best-s -1) (best-load 1.0d30))
                                      (dolist (p p-idxs)
                                        (let ((svec (aref port-slots p))
                                              (norm-load (/ (aref port-used p) (aref cap-flt p))))
                                          (dotimes (s (length svec))
                                            (when (and (<= (aref svec s) cyc)
                                                       (< norm-load best-load))
                                              (setq best-p p best-s s best-load norm-load)))))
                                      (if (< best-p 0)
                                          (progn
                                            (when (zerop placed-now) (incf port-stalls))
                                            (return))
                                          (progn
                                            (setf (aref (aref port-slots best-p) best-s) (+ cyc occ))
                                            (incf (aref port-used best-p) (float occ 1.0d0))
                                            (when (< (aref done i) 0.0d0)
                                              (setf (aref done i) (+ cyc-f lat)))
                                            (decf (aref left i))
                                            (incf placed-now))))))
                              (when (zerop (aref left i))
                                (when (< (aref done i) (+ cyc-f 1.0d0))
                                  (setf (aref done i) (+ cyc-f 1.0d0)))
                                (setf (aref issued i) t)
                                (decf in-queue)
                                (incf issued-cnt)
                                (when (getf op :serializing)
                                  (setq ser-hold-until (ceiling (aref done i))))))))))))
              (incf cyc))
            (let* ((sim-cyc 0.0d0)
                   (crit (portcost-dag-critical-path vec))
                   (port-cyc (or (port-bottleneck-cycles model work-ops :fuse nil) 0.0d0))
                   (fe-cyc (/ (float total-uops 1.0d0) (float disp-w 1.0d0)))
                   (ideal (max crit port-cyc fe-cyc)))
              (dotimes (i n)
                (when (> (aref done i) sim-cyc) (setq sim-cyc (aref done i))))
              (list :cycles sim-cyc
                    :ideal ideal
                    :stall-cycles (max 0.0d0 (- sim-cyc ideal))
                    :crit-path crit
                    :port-cycles port-cyc
                    :fe-cycles fe-cyc
                    :uops total-uops
                    :fused fused-n
                    :dep-stalls dep-stalls
                    :port-stalls port-stalls
                    :max-queue max-q)))))))

  (defun portcost-schedule-summary (ops)
    "Compact descriptor of an op schedule: list of (lane stage class)."
    (mapcar (lambda (op) (list (getf op :lane) (getf op :stage) (getf op :class))) ops))

  (defun pipeline-stall-cycles (model stages k &key fixed-stages width window (fuse t))
    "Compare naive sequential lane ordering vs port-interleaved ordering across K lanes on MODEL.
     Returns a plist with :k, :naive-cycles, :interleaved-cycles, :ideal, :naive-stalls,
     :interleaved-stalls, :saved-cycles, :stall-reduction, :port-cycles, :crit-path, :fe-cycles,
     :fused, :schedule, :naive-detail, :interleaved-detail; or NIL if unsupported on MODEL."
    (let ((naive-ops (expand-pipeline-lanes model stages k :fixed-stages fixed-stages :order :naive)))
      (unless naive-ops (return-from pipeline-stall-cycles nil))
      (multiple-value-bind (inter-ops perm) (pipeline-schedule-order model naive-ops :width width)
        (declare (ignore perm))
        (let* ((nd (pipeline-simulate model naive-ops :width width :window window :fuse fuse))
               (id (pipeline-simulate model inter-ops :width width :window window :fuse fuse))
               ;; If naive already ties or beats the list schedule, keep the strictly lower-cycle one.
               (best-ops (if (<= (getf id :cycles) (getf nd :cycles)) inter-ops naive-ops))
               (best-d (if (<= (getf id :cycles) (getf nd :cycles)) id nd))
               (nc (getf nd :cycles))
               (ic (getf best-d :cycles))
               (ns (getf nd :stall-cycles))
               (is (getf best-d :stall-cycles)))
          (list :k k
                :naive-cycles nc
                :interleaved-cycles ic
                :ideal (getf best-d :ideal)
                :naive-stalls ns
                :interleaved-stalls is
                :saved-cycles (- nc ic)
                :stall-reduction (- ns is)
                :port-cycles (getf best-d :port-cycles)
                :crit-path (getf best-d :crit-path)
                :fe-cycles (getf best-d :fe-cycles)
                :fused (getf best-d :fused)
                :schedule (portcost-schedule-summary best-ops)
                :naive-detail nd
                :interleaved-detail best-d)))))

  (defun gate-sequence-cost (model gate-kind &key (mispredict-rate 0.0d0))
    "Price a dynamic dispatch gate sequence on MODEL (arch-neutral).
     GATE-KIND is :cached-bit (load/read cached bit + cmp + conditional branch; fusible when
     :macro-fusion is T) or :serializing-probe (non-fusible :serialize + cmp + branch).
     Returns a plist (:kind :uops :fused :port-cycles :cycles :serializing) or NIL if unsupported."
    (let* ((ops (ecase gate-kind
                  (:cached-bit
                   '((:id :rd :class :load)
                     (:id :tst :class :cmp :deps (:rd))
                     (:id :br :class :branch :deps (:tst))))
                  (:serializing-probe
                   '((:id :prb :class :serialize)
                     (:id :tst :class :cmp :deps (:prb))
                     (:id :br :class :branch :deps (:tst))))))
           (expanded (expand-pipeline-lanes model ops 1 :order :naive)))
      (unless expanded (return-from gate-sequence-cost nil))
      (let* ((sim (pipeline-simulate model expanded :fuse t))
             (misp (* (float mispredict-rate 1.0d0) (float (model-prop model :mispredict) 1.0d0))))
        (list :kind gate-kind
              :uops (getf sim :uops)
              :fused (getf sim :fused)
              :port-cycles (getf sim :port-cycles)
              :cycles (+ (getf sim :cycles) misp)
              :serializing (eq gate-kind :serializing-probe)))))

  ;; ---- Hook for LOOP-WIDTH-COST / CHOOSE-LOOP-PLAN (cost.lisp) ----

  (defun loop-port-work-cycles (model kernel k)
    "Compute execution work cycles for K independent lanes of KERNEL on MODEL when KERNEL supplies
     :stages and/or :port-ops. Returns NIL if any required operation class is unsupported on MODEL."
    (let ((stages (getf kernel :stages))
          (port-ops (getf kernel :port-ops))
          (fixed-stages (getf kernel :fixed-stages))
          (fixed-port-ops (getf kernel :fixed-port-ops))
          (mode (getf kernel :schedule-mode :interleaved))
          (fuse (getf kernel :fuse t))
          (width (getf kernel :pipe-width))
          (window (getf kernel :pipe-queue)))
      (cond
        (stages
         (let ((ops (expand-pipeline-lanes model stages k :fixed-stages fixed-stages :order mode)))
           (unless ops (return-from loop-port-work-cycles nil))
           (let ((sim (pipeline-simulate model ops :width width :window window :fuse fuse)))
             (and sim (max (getf sim :cycles) (getf sim :port-cycles))))))
        (port-ops
         (let ((all-ops nil))
           (dotimes (lane k)
             (declare (ignore lane))
             (dolist (op port-ops) (push op all-ops)))
           (dolist (op fixed-port-ops) (push op all-ops))
           (setq all-ops (nreverse all-ops))
           (multiple-value-bind (port-cyc p-alist busiest total-uops)
               (port-bottleneck-cycles model all-ops :fuse fuse)
             (declare (ignore p-alist busiest))
             (unless port-cyc (return-from loop-port-work-cycles nil))
             (let* ((disp-w (float (model-pipe-width model width) 1.0d0))
                    (fe-cyc (/ (float total-uops 1.0d0) disp-w))
                    (lat-cyc (* (float (getf kernel :ops 1) 1.0d0)
                                (float (getf kernel :latency 0) 1.0d0))))
               (max lat-cyc port-cyc fe-cyc)))))
        (t nil))))

  ;; ---- Co-solving port scheduling + register placement spill reduction ----

  (defun portcost-file-capacity (model kernel file-model kind)
    "Resolve usable register capacity for KIND (:vec or :gpr) from KERNEL, FILE-MODEL (regplace), or MODEL."
    (let* ((override (getf kernel (if (eq kind :vec) :vector-regs :gpr-regs)))
           (fm-cap (and (null override) file-model (fboundp 'host-file-capacity)
                        (let ((c (funcall 'host-file-capacity file-model kind)))
                          (and (plusp c) c))))
           (m-cap (model-prop model (if (eq kind :vec) :vector-regs :gpr-regs)))
           (raw (or override fm-cap m-cap 0))
           (res (getf kernel (if (eq kind :vec) :reserved-vectors :reserved-gprs)
                      (if (eq kind :vec) 0 2))))
      (if (and (plusp raw) (null fm-cap))
          (max 0 (- raw res))
          (max 0 raw))))

  (defun portcost-inject-spill-stages (stages spill-count)
    "Return STAGES with SPILL-COUNT dependent store+reload pairs injected onto the lane chain."
    (if (<= spill-count 0)
        stages
        (let* ((n (length stages))
               ;; Anchor spills onto the main compute chain (right before the final sink stage)
               ;; so spilled lanes pay real store-to-load reload latency and load/store port traffic.
               (split (max 1 (1- n)))
               (prefix (subseq stages 0 split))
               (suffix (subseq stages split))
               (anchor (getf (car (last prefix)) :id))
               (sp-stages nil)
               (prev anchor))
          (dotimes (s spill-count)
            (let ((st-id (intern (format nil "SPILL-ST-~D" s) :keyword))
                  (ld-id (intern (format nil "SPILL-LD-~D" s) :keyword)))
              (push (list :id st-id :class :store :deps (and prev (list prev))) sp-stages)
              (push (list :id ld-id :class :load :deps (list st-id)) sp-stages)
              (setq prev ld-id)))
          (let ((new-suffix
                  (if (and suffix prev)
                      (cons (let ((first-s (copy-list (car suffix))))
                              (setf (getf first-s :deps)
                                    (adjoin prev (copy-list (getf first-s :deps))))
                              first-s)
                            (cdr suffix))
                      suffix)))
            (append prefix (nreverse sp-stages) new-suffix)))))

  (defun portcost-uarch-enabled-p (kernel include-uarch)
    "True when microarchitectural backend penalties (uarch.lisp) should refine evaluation."
    (and (fboundp 'uarch-window-stall-cycles)
         (fboundp 'uarch-wide-effective-cycles)
         (or include-uarch
             (getf kernel :include-uarch)
             (getf kernel :wide-bits)
             (getf kernel :store-fwd)
             (getf kernel :bypass)
             (getf kernel :live-int)
             (getf kernel :live-vec)
             (getf kernel :scalar-overhead)
             (getf kernel :wide-transition-cycles)
             (getf kernel :uarch-live-iters)
             (getf kernel :prefetch))))

  (defun portcost-count-op-classes (ops)
    "Count (values int-defs vec-defs loads stores) across a list of normalized op plists."
    (let ((id 0) (vd 0) (ld 0) (st 0))
      (dolist (op ops (values id vd ld st))
        (case (getf op :class)
          ((:alu :cmp :test) (incf id))
          ((:vec-alu :vec-shuffle :crypto-round) (incf vd))
          (:load (incf ld))
          (:store (incf st))))))

  (defun portcost-apply-uarch (model kernel k base-ii total-uops ops live-vecs live-gprs spill-pairs)
    "Apply uarch.lisp wide-pipe scaling, ROB/PRF/LSQ window stalls, bypass-domain delay, and
     store-forwarding latency to BASE-II. Returns (values total-ii uarch-penalty breakdown)."
    (let* ((wb (or (getf kernel :wide-bits) 128))
           (base-w (or (getf kernel :base-width) 256))
           (wfrac (or (getf kernel :wide-fraction) 1.0d0))
           (scal-ov (or (getf kernel :scalar-overhead) 0.0d0))
           (trans-cyc (or (getf kernel :wide-transition-cycles) 0.0d0))
           (loop-iters (or (getf kernel :loop-iters) 1))
           (live-iters (or (getf kernel :uarch-live-iters) 2)))
      (multiple-value-bind (wide-total pipe-fac freq-mult wide-mode trans-amort)
          (funcall 'uarch-wide-effective-cycles model base-ii wb
                   :base-width base-w :wide-fraction wfrac
                   :scalar-cycles scal-ov :transition-cycles trans-cyc
                   :loop-iters loop-iters)
        (multiple-value-bind (op-int op-vec op-ld op-st)
            (if ops (portcost-count-op-classes ops) (values 0 0 0 0))
          ;; Split/non-wide backends decompose >128b logical vector ops into pipe-fac 128b micro-ops.
          (let* ((decomp (if (and (> wb 128) (member wide-mode '(:split :none))) pipe-fac 1.0d0))
                 (eff-uops (* (float total-uops 1.0d0) decomp))
                 (eff-int (float (or (getf kernel :int-defs) op-int) 1.0d0))
                 (eff-vec (* (float (or (getf kernel :vec-defs) op-vec) 1.0d0) decomp))
                 (eff-ld (* (float (or (getf kernel :loads) op-ld) 1.0d0) decomp))
                 (eff-st (* (float (or (getf kernel :stores) op-st) 1.0d0) decomp))
                 (uspec (list :uops eff-uops
                              :int-defs eff-int
                              :vec-defs eff-vec
                              :loads eff-ld
                              :stores eff-st
                              :int-live (+ live-gprs (getf kernel :live-int 0))
                              :vec-live (+ live-vecs (getf kernel :live-vec 0))))
                 (sf-acc (copy-list (getf kernel :store-fwd))))
            ;; Optional misaligned spill reload store-forwarding penalty.
            (when (and (plusp spill-pairs) (eq (getf kernel :spill-fwd-mode) :misaligned))
              (push (list :store-off 0 :store-size 8 :load-off 4 :load-size 8 :count spill-pairs) sf-acc))
            ;; Optional hardware/software prefetcher modeling (uarch-prefetch-cost).
            (let* ((pf-spec (getf kernel :prefetch))
                   (pf-res
                     (when (and pf-spec (fboundp 'uarch-prefetch-cost))
                       (let* ((p-streams (+ (getf pf-spec :fixed-streams 0)
                                            (or (getf pf-spec :streams)
                                                (* k (getf pf-spec :streams-per-lane 1)))))
                              (p-lines (or (getf pf-spec :lines-per-iter)
                                           (* k (getf pf-spec :lines-per-lane 1))))
                              (p-stride (or (getf pf-spec :stride-bytes) 64))
                              (p-pat (or (getf pf-spec :pattern) :unit-stream)))
                         (funcall 'uarch-prefetch-cost model
                                  :streams p-streams
                                  :stride-bytes p-stride
                                  :pattern p-pat
                                  :lines-per-iter p-lines
                                  :line-bytes (getf pf-spec :line-bytes)
                                  :page-bytes (getf pf-spec :page-bytes)
                                  :miss-latency (or (getf pf-spec :miss-latency) 14.0d0)
                                  :sw-prefetch-uops (or (getf pf-spec :sw-prefetch-uops) 1)
                                  :lookahead-lines (getf pf-spec :lookahead-lines)))))
                   (pf-cyc (if pf-res (getf pf-res :best-cycles) 0.0d0))
                   (pf-sw-uops (if pf-res (getf pf-res :sw-uops) 0))
                   (uspec-eff (if (plusp pf-sw-uops)
                                  (list* :uops (+ eff-uops (float pf-sw-uops 1.0d0))
                                         :loads (+ eff-ld (float pf-sw-uops 1.0d0))
                                         uspec)
                                  uspec)))
              (multiple-value-bind (win-stall bn max-ratio ratios)
                  (funcall 'uarch-window-stall-cycles model uspec-eff :unroll 1 :live-iters live-iters)
                (multiple-value-bind (byp-cyc byp-cnt)
                    (funcall 'uarch-bypass-penalty model (or (getf kernel :bypass) (getf kernel :crossings))
                             :kind (or (getf kernel :crossing-kind) :critical))
                  (multiple-value-bind (sf-cyc sf-ok sf-fail sf-disj)
                      (funcall 'uarch-store-forward-cycles model sf-acc)
                    (let* ((uarch-pen (+ (- wide-total base-ii) win-stall byp-cyc sf-cyc pf-cyc))
                           (total-ii (+ wide-total win-stall byp-cyc sf-cyc pf-cyc)))
                      (values total-ii uarch-pen
                              (list :width-bits wb
                                    :k k
                                    :base-ii base-ii
                                    :wide-total wide-total
                                    :wide-mode wide-mode
                                    :pipe-factor pipe-fac
                                    :freq-multiplier freq-mult
                                    :wide-factor (* pipe-fac freq-mult)
                                    :transition-amort trans-amort
                                    :window-stall win-stall
                                    :window-bottleneck bn
                                    :window-max-ratio max-ratio
                                    :window-ratios ratios
                                    :bypass-penalty byp-cyc
                                    :bypass-crossings byp-cnt
                                    :store-forward sf-cyc
                                    :sf-ok sf-ok :sf-fail sf-fail :sf-disjoint sf-disj
                                    :prefetch-penalty pf-cyc
                                    :prefetch-mode (and pf-res (getf pf-res :mode))
                                    :prefetch-distance (and pf-res (getf pf-res :sw-distance))
                                    :prefetch-detail pf-res
                                    :total-ii total-ii))))))))))))

  (defun port-regplace-eval (model kernel k &key file-model include-uarch)
    "Jointly price K independent lanes of KERNEL on MODEL against vector & GPR register capacities.
     Injects store+load spill pressure onto the model's execution ports and dependency chains whenever
     live registers exceed capacity. When INCLUDE-UARCH (or kernel uarch keys :include-uarch,
     :wide-bits, :store-fwd, :bypass, :live-int, :live-vec) is active, refines II with uarch.lisp
     ROB/PRF/LSQ window stalls, wide-pipe scaling & frequency downclocking, bypass domains, and
     store-forwarding penalties. Returns a result plist or NIL if KERNEL is unsupported on MODEL."
    (when (plusp k)
      (let* ((vec-cap (portcost-file-capacity model kernel file-model :vec))
             (gpr-cap (portcost-file-capacity model kernel file-model :gpr))
             (wb (or (getf kernel :wide-bits) 128))
             (ipl (or (getf kernel :items-per-lane) (max 1 (floor wb 128))))
             (items (max 1 (* k ipl)))
             (stages (getf kernel :stages))
             (fixed-stages (getf kernel :fixed-stages))
             (port-ops (getf kernel :port-ops))
             (fixed-port-ops (getf kernel :fixed-port-ops))
             (mode (getf kernel :schedule-mode :interleaved))
             (fuse (getf kernel :fuse t))
             (width (getf kernel :pipe-width))
             (window (getf kernel :pipe-queue))
             (use-uarch (portcost-uarch-enabled-p kernel include-uarch))
             ;; Split/non-wide register files emulate >128b logical vectors across multiple 128b registers.
             (reg-mult (if (and use-uarch (> wb 128) (fboundp 'uarch-wide-pipe-factor))
                           (multiple-value-bind (wf pf fm wm)
                               (funcall 'uarch-wide-pipe-factor model wb :base-width (or (getf kernel :base-width) 256))
                             (declare (ignore wf fm))
                             (if (member wm '(:split :none)) (max 1 (round pf)) 1))
                           1))
             (live-vecs (* reg-mult (+ (getf kernel :shared-vectors 0) (* k (getf kernel :vectors 1)))))
             (live-gprs (+ (getf kernel :shared-gprs 2) (* k (getf kernel :gprs 0))))
             (vec-spills (if (plusp vec-cap) (max 0 (- live-vecs vec-cap)) 0))
             (gpr-spills (if (plusp gpr-cap) (max 0 (- live-gprs gpr-cap)) 0))
             (spills (+ vec-spills gpr-spills))
             (reloads (max 1 (getf kernel :spill-reloads-per-reg 1)))
             (spill-pairs (* spills reloads)))
        (cond
          (stages
           ;; Distribute SPILL-PAIRS across lanes so spilling lanes pay both reload latency and port traffic.
           (let ((all-ops nil)
                 (offset 0))
             (dotimes (lane k)
               (let* ((lane-sp (+ (floor spill-pairs k)
                                  (if (< lane (mod spill-pairs k)) 1 0)))
                      (lane-st (portcost-inject-spill-stages stages lane-sp)))
                 (multiple-value-bind (lane-ops id-map ok)
                     (portcost-expand-stage-group model lane-st lane offset)
                   (declare (ignore id-map))
                   (unless ok (return-from port-regplace-eval nil))
                   (setq all-ops (nconc all-ops lane-ops))
                   (incf offset (length lane-ops)))))
             (when fixed-stages
               (multiple-value-bind (fix-ops id-map ok)
                   (portcost-expand-stage-group model fixed-stages :fixed offset)
                 (declare (ignore id-map))
                 (unless ok (return-from port-regplace-eval nil))
                 (setq all-ops (nconc all-ops fix-ops))))
             (let* ((sched (if (eq mode :interleaved)
                               (pipeline-schedule-order model all-ops :width width)
                               all-ops))
                    (sim (pipeline-simulate model sched :width width :window window :fuse fuse)))
               (when sim
                 (let ((base-ii (max (getf sim :cycles) (getf sim :port-cycles)))
                       (total-uops (getf sim :uops)))
                   (if use-uarch
                       (multiple-value-bind (tot-ii upen ubreak)
                           (portcost-apply-uarch model kernel k base-ii total-uops sched
                                                 live-vecs live-gprs spill-pairs)
                         (list :k k :width-bits wb :items-per-lane ipl
                               :live-vecs live-vecs :vec-cap vec-cap
                               :live-gprs live-gprs :gpr-cap gpr-cap
                               :vec-spills vec-spills :gpr-spills gpr-spills :spills spills
                               :base-ii-cycles base-ii
                               :ii-cycles tot-ii
                               :port-cycles (getf sim :port-cycles)
                               :fe-cycles (getf sim :fe-cycles)
                               :cycles-per-item (/ tot-ii (float items 1.0d0))
                               :uops total-uops
                               :stall-cycles (getf sim :stall-cycles)
                               :uarch-penalty upen
                               :uarch-breakdown ubreak))
                       (list :k k
                             :live-vecs live-vecs :vec-cap vec-cap
                             :live-gprs live-gprs :gpr-cap gpr-cap
                             :vec-spills vec-spills :gpr-spills gpr-spills :spills spills
                             :ii-cycles base-ii
                             :port-cycles (getf sim :port-cycles)
                             :fe-cycles (getf sim :fe-cycles)
                             :cycles-per-item (/ base-ii (float items 1.0d0))
                             :uops total-uops
                             :stall-cycles (getf sim :stall-cycles))))))))
          (port-ops
           (let ((all-ops nil))
             (dotimes (lane k)
               (declare (ignore lane))
               (dolist (op port-ops) (push op all-ops)))
             (dolist (op fixed-port-ops) (push op all-ops))
             (dotimes (s spill-pairs)
               (declare (ignore s))
               (push :store all-ops)
               (push :load all-ops))
             (setq all-ops (nreverse all-ops))
             (multiple-value-bind (expanded ok) (portcost-expand-op-list model all-ops)
               (unless ok (return-from port-regplace-eval nil))
               (multiple-value-bind (port-cyc p-alist busiest total-uops)
                   (port-bottleneck-cycles model expanded :fuse fuse)
                 (declare (ignore p-alist busiest))
                 (when port-cyc
                   (let* ((disp-w (float (model-pipe-width model width) 1.0d0))
                          (fe-cyc (/ (float total-uops 1.0d0) disp-w))
                          (lu-lat (float (max 1 (model-prop model :load-use-latency)) 1.0d0))
                          (spill-lat (if (plusp spill-pairs)
                                         (* (float (ceiling spill-pairs k) 1.0d0) (+ 1.0d0 lu-lat))
                                         0.0d0))
                          (lat-cyc (+ (* (float (getf kernel :ops 1) 1.0d0)
                                         (float (getf kernel :latency 0) 1.0d0))
                                      spill-lat))
                          (base-ii (max lat-cyc port-cyc fe-cyc)))
                     (if use-uarch
                         (multiple-value-bind (tot-ii upen ubreak)
                             (portcost-apply-uarch model kernel k base-ii total-uops expanded
                                                   live-vecs live-gprs spill-pairs)
                           (list :k k :width-bits wb :items-per-lane ipl
                                 :live-vecs live-vecs :vec-cap vec-cap
                                 :live-gprs live-gprs :gpr-cap gpr-cap
                                 :vec-spills vec-spills :gpr-spills gpr-spills :spills spills
                                 :base-ii-cycles base-ii
                                 :ii-cycles tot-ii
                                 :port-cycles port-cyc
                                 :fe-cycles fe-cyc
                                 :cycles-per-item (/ tot-ii (float items 1.0d0))
                                 :uops total-uops
                                 :stall-cycles 0.0d0
                                 :uarch-penalty upen
                                 :uarch-breakdown ubreak))
                         (list :k k
                               :live-vecs live-vecs :vec-cap vec-cap
                               :live-gprs live-gprs :gpr-cap gpr-cap
                               :vec-spills vec-spills :gpr-spills gpr-spills :spills spills
                               :ii-cycles base-ii
                               :port-cycles port-cyc
                               :fe-cycles fe-cyc
                               :cycles-per-item (/ base-ii (float items 1.0d0))
                               :uops total-uops
                               :stall-cycles 0.0d0))))))))
          (t nil)))))

  (defun co-solve-port-regplace (model kernel &key (widths '(1 2 3 4 6 8 10 12 16)) file-model max-spills include-uarch)
    "Jointly search unroll/lane count K over WIDTHS against MODEL's execution ports, register-file
     capacities (or FILE-MODEL from regplace.lisp), and optional uarch.lisp backend penalties.
     Maximizes steady-state throughput (minimizes cycles/item) while accounting for spill store/reload
     port pressure and latency. When MAX-SPILLS is a non-negative integer, restricts best selection to
     candidates with spills <= MAX-SPILLS.
     Returns a plist with :width, :spills, :live-vecs, :vec-cap, :live-gprs, :gpr-cap,
     :ii-cycles, :port-cycles, :cycles-per-item, :uarch-breakdown, :best-zero-spill, :candidates; or NIL."
    (let ((cands nil)
          (best nil)
          (best-zero nil))
      (dolist (k widths)
        (let ((ev (port-regplace-eval model kernel k :file-model file-model :include-uarch include-uarch)))
          (when ev
            (push ev cands)
            (when (and (or (null max-spills) (<= (getf ev :spills) max-spills))
                       (or (null best)
                           (< (getf ev :cycles-per-item) (- (getf best :cycles-per-item) +portcost-eps+))
                           (and (<= (abs (- (getf ev :cycles-per-item) (getf best :cycles-per-item))) +portcost-eps+)
                                (or (< (getf ev :spills) (getf best :spills))
                                    (and (= (getf ev :spills) (getf best :spills))
                                         (< (getf ev :k) (getf best :k)))))))
              (setq best ev))
            (when (and (zerop (getf ev :spills))
                       (or (null best-zero)
                           (< (getf ev :cycles-per-item) (- (getf best-zero :cycles-per-item) +portcost-eps+))
                           (and (<= (abs (- (getf ev :cycles-per-item) (getf best-zero :cycles-per-item))) +portcost-eps+)
                                (< (getf ev :k) (getf best-zero :k)))))
              (setq best-zero ev)))))
      (when best
        (list :width (getf best :k)
              :width-bits (getf best :width-bits)
              :items-per-lane (getf best :items-per-lane)
              :spills (getf best :spills)
              :live-vecs (getf best :live-vecs)
              :vec-cap (getf best :vec-cap)
              :live-gprs (getf best :live-gprs)
              :gpr-cap (getf best :gpr-cap)
              :base-ii-cycles (getf best :base-ii-cycles)
              :ii-cycles (getf best :ii-cycles)
              :port-cycles (getf best :port-cycles)
              :cycles-per-item (getf best :cycles-per-item)
              :uarch-penalty (getf best :uarch-penalty)
              :uarch-breakdown (getf best :uarch-breakdown)
              :best-zero-spill best-zero
              :candidates (nreverse cands)))))

  (defun select-optimal-loop-plan (model kernel
                                   &key (vector-widths '(128 256 512))
                                        (widths '(1 2 4 6 8 12 16))
                                        file-model max-spills
                                        (base-width 256))
    "Jointly optimize logical vector width (VECTOR-WIDTHS) and lane unroll factor K (WIDTHS) on MODEL
     combining port-bottleneck/pipeline interleaving, register-file spill co-solving (regplace),
     uarch backend penalties (ROB/PRF/LSQ window stalls, wide-pipe scaling & frequency downclocking,
     bypass domains, store-forwarding), and hot-section placement.
     Ties prefer fewer spills, narrower vector width, then smaller unroll K.
     Returns a plist with :width-bits, :k, :spills, :total-cpi, :ii-cycles, :items-per-lane,
     :wide-mode, :wide-factor, :freq-multiplier, :window-bottleneck, :uarch-breakdown,
     :hot-section, :candidates; or NIL if no candidate is legal."
    (let ((best nil)
          (best-wb nil)
          (best-kernel nil)
          (all-cands nil))
      (dolist (wb vector-widths)
        (let* ((ipl (max 1 (floor wb 128)))
               (wk (list* :include-uarch t :wide-bits wb :base-width base-width
                          :items-per-lane ipl kernel))
               (sol (co-solve-port-regplace model wk :widths widths
                                                     :file-model file-model
                                                     :max-spills max-spills
                                                     :include-uarch t)))
          (when sol
            (let* ((cpi (getf sol :cycles-per-item))
                   (sp (getf sol :spills))
                   (k (getf sol :width))
                   (ub (getf sol :uarch-breakdown))
                   (cand (list :width-bits wb :k k :spills sp
                               :total-cpi cpi
                               :ii-cycles (getf sol :ii-cycles)
                               :base-ii-cycles (getf sol :base-ii-cycles)
                               :items-per-lane ipl
                               :wide-mode (getf ub :wide-mode)
                               :wide-factor (getf ub :wide-factor)
                               :freq-multiplier (getf ub :freq-multiplier)
                               :window-stall (getf ub :window-stall)
                               :window-bottleneck (getf ub :window-bottleneck)
                               :prefetch-mode (getf ub :prefetch-mode)
                               :prefetch-distance (getf ub :prefetch-distance)
                               :prefetch-penalty (getf ub :prefetch-penalty)
                               :uarch-breakdown ub)))
              (push cand all-cands)
              (when (or (null best)
                        (< cpi (- (getf best :total-cpi) +portcost-eps+))
                        (and (<= (abs (- cpi (getf best :total-cpi))) +portcost-eps+)
                             (or (< sp (getf best :spills))
                                 (and (= sp (getf best :spills))
                                      (or (< wb best-wb)
                                          (and (= wb best-wb) (< k (getf best :k))))))))
                (setq best cand best-wb wb best-kernel wk))))))
      (when best
        (append best
                (list :hot-section (hot-section-placement model best-kernel :k (getf best :k))
                      :candidates (nreverse all-cands))))))

  ;; ---- Cache-line-aware page-safe tail overread proof and pricing ----

  (defun portcost-pow2-p (n)
    (and (integerp n) (> n 0) (zerop (logand n (1- n)))))

  (defun cacheline-overread-safe-p (model &key addr (tail-bytes 1) line page (mode :aligned-line) read-width)
    "Prove whether a cache-line tail overread stays strictly inside the same virtual page on MODEL.
     Uses MODEL's :dcache-line-bytes (or LINE) and :page-bytes (or PAGE).
     MODE :aligned-line reads [align-down(addr, line), align-down(addr, line) + line - 1]:
       since line | page (both powers of 2, line <= page), any aligned line containing a valid byte
       cannot cross a page boundary and cannot fault on stray/tail bytes.
     MODE :unaligned-overread reads [addr, addr + read-width - 1] directly and is safe ONLY when
       ADDR is known and (mod addr page) + read-width <= page.
     Returns (values safe-p proof-plist)."
    (let* ((l (or line (model-prop model :dcache-line-bytes)))
           (p (or page (model-prop model :page-bytes)))
           (rw (or read-width l)))
      (cond
        ((or (not (integerp tail-bytes)) (<= tail-bytes 0))
         (values nil (list :safe nil :reason :empty-tail :mode mode :line l :page p)))
        ((or (not (portcost-pow2-p l)) (not (portcost-pow2-p p)) (> l p))
         (values nil (list :safe nil :reason :bad-geometry :mode mode :line l :page p)))
        ((eq mode :aligned-line)
         (if (null addr)
             ;; Universal proof: for all aligned base a0 = align-down(addr, L), (a0 mod P) <= P - L,
             ;; so (a0 mod P) + L - 1 <= P - 1 < P.
             (values t (list :safe t :reason :same-page-aligned-universal :mode mode
                             :line l :page p :spans-lines (if (<= tail-bytes l) 1 (ceiling tail-bytes l))))
             (let* ((a0 (logand addr (lognot (1- l))))
                    (loff (mod addr l))
                    (poff (mod a0 p))
                    (end-poff (+ poff (1- l)))
                    (same-page (and (= (floor a0 p) (floor addr p))
                                    (= (floor (+ a0 (1- l)) p) (floor addr p))
                                    (< end-poff p)))
                    (spans (ceiling (+ loff tail-bytes) l)))
               (values same-page
                       (list :safe same-page
                             :reason (if same-page :same-page-aligned :crosses-page)
                             :mode mode :line l :page p
                             :aligned-base a0 :line-offset loff
                             :page-offset poff :end-page-offset end-poff
                             :spans-lines spans)))))
        ((eq mode :unaligned-overread)
         (cond
           ((null addr)
            (values nil (list :safe nil :reason :unknown-alignment :mode mode :line l :page p :read-width rw)))
           ((or (not (integerp rw)) (< rw tail-bytes) (> rw p))
            (values nil (list :safe nil :reason :bad-geometry :mode mode :line l :page p :read-width rw)))
           (t
            (let* ((poff (mod addr p))
                   (end-poff (+ poff (1- rw)))
                   (same-page (< end-poff p)))
              (values same-page
                      (list :safe same-page
                            :reason (if same-page :same-page-unaligned :crosses-page)
                            :mode mode :line l :page p :read-width rw
                            :page-offset poff :end-page-offset end-poff
                            :spans-lines (ceiling (+ (mod addr l) rw) l)))))))
        (t
         (values nil (list :safe nil :reason :bad-mode :mode mode :line l :page p))))))

  (defun portcost-build-overread-ops (model spans-lines aligned-p)
    "Build arch-neutral op DAG for a masked cache-line overread (0 branches)."
    (let ((stages
            (cond
              ((and aligned-p (<= spans-lines 1))
               '((:id :mask-addr :class :alu)
                 (:id :shift-amt :class :alu)
                 (:id :ld        :class :load :deps (:mask-addr))
                 (:id :align     :class :vec-shuffle :deps (:ld :shift-amt))
                 (:id :mask      :class :vec-alu :deps (:align))))
              (aligned-p
               '((:id :mask-addr :class :alu)
                 (:id :next-addr :class :alu :deps (:mask-addr))
                 (:id :shift-amt :class :alu)
                 (:id :ld0       :class :load :deps (:mask-addr))
                 (:id :ld1       :class :load :deps (:next-addr))
                 (:id :align     :class :vec-shuffle :deps (:ld0 :ld1 :shift-amt))
                 (:id :mask      :class :vec-alu :deps (:align))))
              (t
               '((:id :ld   :class :load)
                 (:id :mask :class :vec-alu :deps (:ld)))))))
      (expand-pipeline-lanes model stages 1 :order :naive)))

  (defun portcost-build-scalar-tail-ops (model tail-bytes)
    "Build arch-neutral op DAG for a branchy binary-chunk scalar tail and return (values ops n-branches)."
    (let* ((n-chunks (max 1 (logcount tail-bytes)))
           (n-branches (max 1 (integer-length tail-bytes)))
           (stages nil)
           (prev nil))
      ;; Length-dispatch branches + chunk loads and merges (respecting :macro-fusion on cmp+branch).
      (dotimes (b n-branches)
        (let ((c-id (intern (format nil "TAIL-CMP-~D" b) :keyword))
              (b-id (intern (format nil "TAIL-BR-~D" b) :keyword)))
          (push (list :id c-id :class :cmp :deps (and prev (list prev))) stages)
          (push (list :id b-id :class :branch :deps (list c-id)) stages)
          (setq prev b-id)
          (when (< b n-chunks)
            (let ((l-id (intern (format nil "TAIL-LD-~D" b) :keyword))
                  (m-id (intern (format nil "TAIL-MRG-~D" b) :keyword)))
              (push (list :id l-id :class :load :deps (list b-id)) stages)
              (push (list :id m-id :class :alu :deps (list l-id)) stages)
              (setq prev m-id)))))
      (values (expand-pipeline-lanes model (nreverse stages) 1 :order :naive) n-branches)))

  (defun tail-strategy-cost (model tail-bytes &key addr line page (mode :aligned-line) read-width
                                                   (mispredict-rate 0.25d0))
    "Prove page safety and compare masked cache-line overread vs branchy scalar tail on MODEL.
     Chooses :overread ONLY when CACHELINE-OVERREAD-SAFE-P proves page safety AND the port/pipeline
     solver prices :overread strictly cheaper than :scalar-tail.
     Returns a plist with :strategy (:overread or :scalar-tail), :safe-p, :proof,
     :overread-cycles, :scalar-cycles, :saved-cycles, :overread-uops, :scalar-uops, :scalar-branches."
    (multiple-value-bind (safe-p proof)
        (cacheline-overread-safe-p model :addr addr :tail-bytes tail-bytes
                                         :line line :page page :mode mode :read-width read-width)
      (multiple-value-bind (sc-ops n-br) (portcost-build-scalar-tail-ops model (max 1 tail-bytes))
        (unless sc-ops (return-from tail-strategy-cost nil))
        (let* ((sc-sim (pipeline-simulate model sc-ops :fuse t))
               (taken-pen (float (model-prop model :taken-branch-penalty) 1.0d0))
               (misp-pen (* (float mispredict-rate 1.0d0) (float (model-prop model :mispredict) 1.0d0)))
               (sc-cyc (+ (getf sc-sim :cycles) (* (float n-br 1.0d0) taken-pen) misp-pen))
               (ov-ops (and safe-p
                            (portcost-build-overread-ops model
                                                         (or (getf proof :spans-lines) 1)
                                                         (eq mode :aligned-line))))
               (ov-sim (and ov-ops (pipeline-simulate model ov-ops :fuse t)))
               (ov-cyc (and ov-sim (getf ov-sim :cycles)))
               (choose-ov (and safe-p ov-cyc (< ov-cyc (- sc-cyc +portcost-eps+)))))
          (list :strategy (if choose-ov :overread :scalar-tail)
                :safe-p safe-p
                :proof proof
                :overread-cycles ov-cyc
                :scalar-cycles sc-cyc
                :saved-cycles (if choose-ov (- sc-cyc ov-cyc) 0.0d0)
                :overread-uops (and ov-sim (getf ov-sim :uops))
                :scalar-uops (getf sc-sim :uops)
                :scalar-branches n-br)))))

  ;; ---- I-Cache / Uop-Cache hot-section (.stext) placement descriptor ----

  (defun hot-section-placement (model kernel &key (k 1) (pad 0)
                                                  (icache-budget-frac 0.25d0)
                                                  (uop-budget-frac 0.50d0)
                                                  (hot-p t))
    "Decide whether KERNEL at width K fits tightly inside MODEL's decoded uop-cache/loop-buffer
     and L1 instruction cache budgets, returning a hot-section placement descriptor.
     Uses MODEL's :icache-bytes, :l1i-line, :uop-cache-uops, :loop-buffer-size, and :hot-section-name
     (default \".stext\", overridable per model or kernel for ABI-specific section names)."
    (let* ((branch (getf kernel :branch-bytes 0))
           (loop-bytes (+ pad (* k (getf kernel :bytes 0)) (getf kernel :fixed-bytes 0) branch))
           (br-uops (if (getf kernel :cmp-branch-backedge)
                        (if (model-prop model :macro-fusion) 1 2)
                        (getf kernel :branch-uops 1)))
           (stages (getf kernel :stages))
           (loop-uops
             (if stages
                 (let ((ops (expand-pipeline-lanes model stages k
                                                   :fixed-stages (getf kernel :fixed-stages)
                                                   :order :naive)))
                   (if ops
                       (multiple-value-bind (fops fcnt) (macro-fuse-ops model ops)
                         (declare (ignore fcnt))
                         (let ((sum 0))
                           (dolist (op fops sum) (incf sum (getf op :uops 1)))))
                       (+ (* k (getf kernel :uops 0)) (getf kernel :fixed-uops 0)
                          (if (plusp branch) br-uops 0))))
                 (+ (* k (getf kernel :uops 0)) (getf kernel :fixed-uops 0)
                    (if (plusp branch) br-uops 0))))
           (icache-bytes (model-prop model :icache-bytes))
           (icache-line (model-prop model :l1i-line))
           (icache-lines (if (and (plusp icache-line) (plusp loop-bytes))
                             (ceiling loop-bytes icache-line)
                             0))
           (icache-budget (if (plusp icache-bytes)
                              (max 1 (floor (* (float icache-bytes 1.0d0) (float icache-budget-frac 1.0d0))))
                              0))
           (fits-icache (or (zerop icache-bytes) (<= loop-bytes icache-budget)))
           (uop-cache (model-prop model :uop-cache-uops))
           (loop-buf (model-prop model :loop-buffer-size))
           (uop-tier (cond ((plusp uop-cache) :uop-cache)
                           ((plusp loop-buf) :loop-buffer)
                           (t :icache-only)))
           (uop-budget (cond ((plusp uop-cache)
                              (max 1 (floor (* (float uop-cache 1.0d0) (float uop-budget-frac 1.0d0)))))
                             ((plusp loop-buf) loop-buf)
                             (t 0)))
           (fits-uop (or (eq uop-tier :icache-only) (<= loop-uops uop-budget)))
           (hot-sec (or (getf kernel :hot-section-name) (model-prop model :hot-section-name)))
           (cold-sec (or (getf kernel :cold-section-name) ".text"))
           (align-win (model-prop model :branch-align-window))
           (align-bytes (max 16 align-win (if (plusp icache-line) (min 32 icache-line) 16)))
           (entry-align-bytes (max align-bytes (if (plusp icache-line) icache-line 64)))
           (place-hot (and hot-p (plusp loop-bytes) fits-icache fits-uop))
           (reason (cond
                     ((not hot-p) :not-hot)
                     ((not (plusp loop-bytes)) :empty)
                     (place-hot :fits-hot)
                     ((and (not fits-icache) (not fits-uop)) :exceeds-both)
                     ((not fits-icache) :exceeds-icache)
                     ((eq uop-tier :loop-buffer) :exceeds-loop-buffer)
                     (t :exceeds-uop-cache))))
      (list :placement (if place-hot :hot :cold)
            :section (if place-hot hot-sec cold-sec)
            :reason reason
            :loop-bytes loop-bytes
            :icache-bytes icache-bytes
            :icache-budget icache-budget
            :icache-lines icache-lines
            :fits-icache fits-icache
            :loop-uops loop-uops
            :uop-tier uop-tier
            :uop-budget uop-budget
            :fits-uop fits-uop
            :align-bytes align-bytes
            :uop-cache-align-bytes align-bytes
            :entry-align-bytes entry-align-bytes)))

  (defun hot-section-classify-body (model &key (loops 0) (ops 0) (host-calls 0) (text-host-calls 0)
                                               (bytes 0) (uops 0) hot-hint cold-hint
                                               (icache-budget-frac 0.25d0)
                                               (uop-budget-frac 0.50d0))
    "Classify a lowered function body into :hot (.stext + L1i cache-line entry alignment),
     :cold (out-of-line cold/noinline), or :default (.text) using MODEL's HOT-SECTION-PLACEMENT
     budgets. Cold text-I/O helpers (TEXT-HOST-CALLS > 0, LOOPS = 0) and explicit COLD-HINT go
     :cold; compute loops without text-I/O (or explicit HOT-HINT) that fit the L1i and uop-cache
     budgets go :hot; oversized bodies or mixed loop+print harnesses stay :default so they never
     thrash the hot instruction cache section."
    (let* ((est-bytes (if (plusp bytes) bytes (max 0 (* (max ops uops) 4))))
           (est-uops (if (plusp uops) uops (max 0 ops)))
           (pl (hot-section-placement model (list :bytes (max 1 est-bytes) :uops (max 1 est-uops))
                                      :k 1
                                      :icache-budget-frac icache-budget-frac
                                      :uop-budget-frac uop-budget-frac
                                      :hot-p (or hot-hint (and (plusp loops) (zerop text-host-calls))))))
      (cond
        (cold-hint
         (list :tier :cold :section ".text.unlikely" :entry-align-bytes 0
               :loop-align-bytes 0 :reason :explicit-cold :placement pl))
        ((and (plusp text-host-calls) (zerop loops))
         (list :tier :cold :section ".text.unlikely" :entry-align-bytes 0
               :loop-align-bytes 0 :reason :cold-text-io :placement pl))
        ((and (zerop loops) (zerop ops) (plusp host-calls) (not hot-hint))
         (list :tier :cold :section ".text.unlikely" :entry-align-bytes 0
               :loop-align-bytes 0 :reason :cold-host-stub :placement pl))
        ((and (eq (getf pl :placement) :hot) (or hot-hint (plusp est-bytes)))
         (list :tier :hot
               :section (getf pl :section)
               :entry-align-bytes (getf pl :entry-align-bytes)
               :loop-align-bytes (getf pl :align-bytes)
               :uop-cache-align-bytes (getf pl :uop-cache-align-bytes)
               :reason (if hot-hint :explicit-hot :fits-hot)
               :placement pl))
        (t
         (list :tier :default
               :section ".text"
               :entry-align-bytes 0
               :loop-align-bytes 0
               :reason (if (and (plusp text-host-calls) (plusp loops))
                           :mixed-text-io
                           (getf pl :reason))
               :placement pl)))))

  (defun hot-section-loop-align (model loop-bytes loop-uops &key (icache-budget-frac 0.25d0)
                                                                 (uop-budget-frac 0.50d0))
    "Return (values loop-align-bytes place-p placement) for an emitted machine-code loop of
     LOOP-BYTES bytes and LOOP-UOPS uops on MODEL. Returns non-zero alignment (e.g. 32 bytes)
     only when HOT-SECTION-PLACEMENT confirms the loop fits the uop-cache and L1i budgets."
    (let* ((pl (hot-section-placement model (list :bytes (max 0 loop-bytes)
                                                  :uops (max 0 loop-uops))
                                      :k 1
                                      :icache-budget-frac icache-budget-frac
                                      :uop-budget-frac uop-budget-frac
                                      :hot-p t))
           (ok (eq (getf pl :placement) :hot)))
      (values (if ok (getf pl :align-bytes) 0) ok pl))))
