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
            pipeline-simulate pipeline-stall-cycles loop-port-work-cycles))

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
        (t nil)))))
