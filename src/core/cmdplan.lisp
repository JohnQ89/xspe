;;;; cmdplan.lisp - declarative command-effect solver: ordering, cache invalidation, initial state, and verification.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A command-list device or GPU ISA describes each command by its effects in four domains:
;;;;
;;;;   1. state   (:reads, :writes, :clobbers, :initial, :initial-items)
;;;;              hardware registers or state groups read, written, or clobbered (e.g. a flip clobbering 3D state);
;;;;              neutral initial values for a fresh or clobbered context.
;;;;   2. memory  (:mem-reads, :mem-writes)
;;;;              memory domains read or written (colour target, depth target, vertex/index buffers, textures,
;;;;              shader memory, DMA buffers, labels, reports).
;;;;   3. caches  (:cache-reads, :cache-dirties, :cache-flushes, :cache-invalidates)
;;;;              hardware read caches (marked stale when their backing memory is written) and write-back caches
;;;;              (marked dirty until flushed), each with a declarative cost for minimum-cost barrier cover.
;;;;   4. queue   (:queue, :opens, :closes, :inside, :forbids)
;;;;              which engine queue executes the command, scoped command pairs (begin/end batches), commands that
;;;;              must lie inside a scope, and commands (waits, fences, invalidations) forbidden inside an open scope.
;;;;
;;;; From those declared effects alone, without hardcoding any command order:
;;;;
;;;;   - CMDPLAN-INITIAL-STATE  computes the transitive closure of unknown state required by a goal and synthesizes
;;;;                            the cheapest default initializers (refusing by name any required state with none);
;;;;   - CMDPLAN-CACHE-COVER    solves the minimum-cost set of flush/invalidation commands covering dirty write
;;;;                            caches, stale read caches, and cross-queue WAR hazards;
;;;;   - CMDPLAN-SOLVE          builds the effect dependency DAG, schedules a valid topological order, inserts
;;;;                            minimum-cost cache flushes/invalidations (hoisting scope-forbidden barriers before
;;;;                            the enclosing scope opener), and advances the context state;
;;;;   - CMDPLAN-SOLVE-STAGES   solves a multi-stage command sequence (e.g. clear -> draw -> upload -> draw -> copy
;;;;                            -> flip -> draw) preserving inter-stage causal order and post-clobber re-init;
;;;;   - CMDPLAN-VERIFY         independently simulates any command list against the declared effect model and
;;;;                            reports every ordering, scope, unknown-state, dirty-cache, stale-cache, or
;;;;                            cross-queue hazard violation.

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(define-cmd-isa define-cmd-cache define-cmd-effect define-cmd-effects
            cmd-isa cmd-caches-of cmd-effects-of cmd-effect-of cmd-writers-of
            cmd-tagged cmd-tagged-p cmd-strip-item cmd-item-head cmd-item-index cmd-item-args
            cmd-context make-cmd-context copy-cmd-context
            cmd-ctx-known cmd-ctx-dirty cmd-ctx-stale cmd-ctx-in-flight cmd-ctx-scopes
            cmd-ctx-mark-mem-written cmd-ctx-clobber
            cmdplan-initial-state cmdplan-cache-cover cmdplan-solve cmdplan-solve-stages cmdplan-verify)
          :core))

(eval-when (:compile-toplevel :load-toplevel :execute)

  ;;; ---- Registry & data structures -------------------------------------------------------------------

  (defstruct (cmd-cache-spec (:conc-name ccs-))
    name          ; keyword naming the cache (e.g. :tex-l2, :rop-color)
    memory        ; list of memory domain keywords backed by this cache
    (kind :read)) ; :read (stale on mem write -> needs invalidate) or :write (dirty on write -> needs flush)

  (defstruct (cmd-effect-spec (:conc-name ces-))
    name               ; symbol naming the command
    (queue :default)   ; queue keyword
    reads              ; list of state resource keywords read
    writes             ; list of state resource keywords written
    mem-reads          ; list of memory domain keywords read
    mem-writes         ; list of memory domain keywords written
    cache-reads        ; list of cache keywords read
    cache-dirties      ; list of :write cache keywords dirtied
    cache-flushes      ; list of :write cache keywords flushed (also drains in-flight reads on queues in drains)
    cache-invalidates  ; list of :read cache keywords invalidated
    drains             ; list of queue keywords whose in-flight reads this command drains
    opens              ; scope keyword opened, or nil
    closes             ; scope keyword closed, or nil
    inside             ; scope keyword required to be open, or nil
    forbids            ; list of scope keywords that must NOT be open
    clobbers           ; list of state resource keywords reset to unknown after this command
    (cost 1)           ; declarative cost (integer >= 0) for minimum-cost selection
    (has-initial nil)  ; t when :initial or :initial-items was supplied
    initial            ; default argument list when synthesizing (NAME . initial)
    initial-items      ; explicit list of items to synthesize (overrides initial; for arrayed commands)
    barrier-args       ; argument list when synthesizing this command as a cache barrier/invalidator
    (barrier-p nil)    ; t when this command may be synthesized automatically as a cache flush/invalidation
    (post-op nil)      ; t when this :forbids command is a post-scope fence/release (ordered after scope close)
    (role-rank 50))    ; tie-break rank ONLY between DAG-independent commands

  (defstruct (cmd-isa-spec (:conc-name cis-))
    name               ; keyword naming the command ISA
    caches             ; list of cmd-cache-spec
    effects            ; list of cmd-effect-spec
    (effect-map (make-hash-table :test #'equal)) ; uppercased string -> cmd-effect-spec
    resolve-op         ; optional (lambda (isa item base-effect) -> plist) for argument-dependent effects
    doc)

  (defstruct (cmd-context (:conc-name cmd-ctx-)
                          (:copier %copy-cmd-context))
    (known nil)        ; list of state resource keywords currently known on hardware
    (dirty nil)        ; list of :write cache keywords holding unflushed writes
    (stale nil)        ; list of :read cache keywords whose backing memory changed
    (in-flight nil)    ; alist ((mem-domain . queue) ...) of active reads not yet drained
    (scopes nil)       ; stack (list) of currently open scope keywords
    (props nil))       ; optional ISA-specific persistent mode plist threaded across stages

  (defun copy-cmd-context (ctx)
    (make-cmd-context :known (copy-list (cmd-ctx-known ctx))
                      :dirty (copy-list (cmd-ctx-dirty ctx))
                      :stale (copy-list (cmd-ctx-stale ctx))
                      :in-flight (mapcar (lambda (p) (cons (car p) (cdr p))) (cmd-ctx-in-flight ctx))
                      :scopes (copy-list (cmd-ctx-scopes ctx))
                      :props (copy-list (cmd-ctx-props ctx))))

  (defvar *cmdplan-isas* nil "((name . cmd-isa-spec) ...)")

  (defun cmd-key-name (x)
    (cond ((stringp x) (string-upcase x))
          ((symbolp x) (symbol-name x))
          (t (error "cmdplan: invalid command name ~S" x))))

  (defun cmd-isa (name &optional (errorp t))
    (or (cdr (assoc name *cmdplan-isas*))
        (and errorp (error "cmdplan: unknown command ISA ~S (DEFINE-CMD-ISA)" name))))

  (defun register-cmd-isa (name &key resolve-op doc)
    (let ((old (cmd-isa name nil)))
      (if old
          (progn
            (when resolve-op (setf (cis-resolve-op old) resolve-op))
            (when doc (setf (cis-doc old) doc))
            old)
          (let ((spec (make-cmd-isa-spec :name name :resolve-op resolve-op :doc doc)))
            (push (cons name spec) *cmdplan-isas*)
            spec))))

  (defun register-cmd-cache (isa-name cache-name &key memory (kind :read))
    (unless (member kind '(:read :write))
      (error "cmdplan: cache ~S kind ~S must be :read or :write" cache-name kind))
    (let* ((isa (cmd-isa isa-name))
           (spec (make-cmd-cache-spec :name cache-name :memory memory :kind kind)))
      (setf (cis-caches isa)
            (append (remove cache-name (cis-caches isa) :key #'ccs-name) (list spec)))
      spec))

  (defun register-cmd-effect (isa-name cmd-name &key (queue :default) reads writes mem-reads mem-writes
                                                 cache-reads cache-dirties cache-flushes cache-invalidates
                                                 drains opens closes inside forbids clobbers (cost 1)
                                                 (initial nil initial-p) (initial-items nil initial-items-p)
                                                 (barrier-args nil barrier-args-p) (barrier-p nil barrier-p-set)
                                                 (post-op nil) (role-rank 50))
    (let* ((isa (cmd-isa isa-name))
           (key (cmd-key-name cmd-name))
           (forb (if (listp forbids) forbids (list forbids)))
           (bp (if barrier-p-set barrier-p (or barrier-args-p (not (null (or cache-flushes cache-invalidates drains))))))
           (spec (make-cmd-effect-spec
                  :name cmd-name :queue queue
                  :reads reads :writes writes
                  :mem-reads mem-reads :mem-writes mem-writes
                  :cache-reads cache-reads :cache-dirties cache-dirties
                  :cache-flushes cache-flushes :cache-invalidates cache-invalidates
                  :drains drains
                  :opens opens :closes closes :inside inside :forbids forb
                  :clobbers clobbers :cost cost
                  :has-initial (or initial-p initial-items-p)
                  :initial initial :initial-items initial-items
                  :barrier-args (if barrier-args-p barrier-args '(0))
                  :barrier-p bp
                  :post-op post-op
                  :role-rank role-rank)))
      (setf (gethash key (cis-effect-map isa)) spec
            (cis-effects isa)
            (append (remove key (cis-effects isa) :key (lambda (e) (cmd-key-name (ces-name e))) :test #'string=)
                    (list spec)))
      spec))

  (defun cmd-caches-of (isa-name)
    (cis-caches (cmd-isa isa-name)))

  (defun cmd-effects-of (isa-name)
    (cis-effects (cmd-isa isa-name)))

  (defun cmd-effect-of (isa-name cmd-name)
    (gethash (cmd-key-name cmd-name) (cis-effect-map (cmd-isa isa-name))))

  (defun cmd-writers-of (isa-name state-res)
    "All cmd-effect-specs in ISA-NAME that write STATE-RES."
    (remove-if-not (lambda (e) (member state-res (ces-writes e) :test #'equal))
                   (cis-effects (cmd-isa isa-name))))

  ;;; ---- Item helpers & tagging -----------------------------------------------------------------------

  (defun cmd-tagged (item &rest overrides)
    "Attach effect overrides (:mem-reads, :mem-writes, :reads, :writes, :cache-reads, ...) to ITEM.
     CMD-STRIP-ITEM recovers plain ITEM for emission."
    (list* :cmd-op item overrides))

  (defun cmd-tagged-p (x)
    (and (consp x) (eq (car x) :cmd-op)))

  (defun cmd-strip-item (x)
    (if (cmd-tagged-p x) (second x) x))

  (defun cmd-item-overrides (x)
    (if (cmd-tagged-p x) (cddr x) nil))

  (defun cmd-item-head (x)
    (let ((it (cmd-strip-item x)))
      (when (consp it)
        (let ((h (car it)))
          (cond ((eq h :ni)
                 (let ((t2 (second it)))
                   (if (consp t2) (car t2) t2)))
                ((consp h) (car h))
                (t h))))))

  (defun cmd-item-index (x)
    (let ((it (cmd-strip-item x)))
      (when (consp it)
        (let ((h (car it)))
          (cond ((eq h :ni)
                 (let ((t2 (second it)))
                   (if (consp t2) (second t2) nil)))
                ((consp h) (second h))
                (t nil))))))

  (defun cmd-item-args (x)
    (let ((it (cmd-strip-item x)))
      (when (consp it)
        (if (eq (car it) :ni) (cddr it) (cdr it)))))

  (defun cmd-effect-to-plist (e)
    (if e
        (list :name (ces-name e) :queue (ces-queue e)
              :reads (ces-reads e) :writes (ces-writes e)
              :mem-reads (ces-mem-reads e) :mem-writes (ces-mem-writes e)
              :cache-reads (ces-cache-reads e) :cache-dirties (ces-cache-dirties e)
              :cache-flushes (ces-cache-flushes e) :cache-invalidates (ces-cache-invalidates e)
              :drains (ces-drains e)
              :opens (ces-opens e) :closes (ces-closes e) :inside (ces-inside e) :forbids (ces-forbids e)
              :clobbers (ces-clobbers e) :cost (ces-cost e) :post-op (ces-post-op e) :role-rank (ces-role-rank e))
        (list :name nil :queue :default :reads nil :writes nil :mem-reads nil :mem-writes nil
              :cache-reads nil :cache-dirties nil :cache-flushes nil :cache-invalidates nil :drains nil
              :opens nil :closes nil :inside nil :forbids nil :clobbers nil :cost 1 :post-op nil :role-rank 50)))

  (defun cmd-merge-plist (base over)
    (let ((out (copy-list base)))
      (loop for (k v) on over by #'cddr do
        (setf (getf out k) v))
      out))

  (defun cmd-resolve-item (isa item)
    "Resolve ITEM in ISA to its effective plist, applying ISA's :resolve-op and any CMD-TAGGED overrides."
    (let* ((head (cmd-item-head item))
           (spec (and head (not (keywordp head)) (gethash (cmd-key-name head) (cis-effect-map isa))))
           (eff (cmd-effect-to-plist spec)))
      (when (cis-resolve-op isa)
        (let ((refined (funcall (cis-resolve-op isa) isa (cmd-strip-item item) eff)))
          (when refined (setq eff refined))))
      (let ((ov (cmd-item-overrides item)))
        (when ov (setq eff (cmd-merge-plist eff ov))))
      eff))

  ;;; ---- Context helpers ------------------------------------------------------------------------------

  (defun cmd-caches-for-mem (isa mem kind)
    "All caches of KIND (:read or :write) in ISA that cover memory domain MEM."
    (loop for c in (cis-caches isa)
          when (and (eq (ccs-kind c) kind) (member mem (ccs-memory c) :test #'equal))
            collect (ccs-name c)))

  (defun cmd-ctx-mark-mem-written (isa-name ctx &rest mems)
    "Record an external (e.g. CPU) write to MEMS in CTX: marks every :read cache covering MEMS stale."
    (let ((isa (cmd-isa isa-name)))
      (dolist (m mems ctx)
        (dolist (c (cmd-caches-for-mem isa m :read))
          (pushnew c (cmd-ctx-stale ctx) :test #'equal)))))

  (defun cmd-ctx-clobber (ctx &rest states)
    "Drop STATES from CTX's known set (e.g. after a context switch or flip)."
    (setf (cmd-ctx-known ctx) (set-difference (cmd-ctx-known ctx) states :test #'equal))
    ctx)

  ;;; ---- 1. Context initial-state solver --------------------------------------------------------------

  (defun cmd-spec-initial-items (spec)
    (cond ((ces-initial-items spec) (copy-list (ces-initial-items spec)))
          ((ces-has-initial spec) (list (cons (ces-name spec) (ces-initial spec))))
          (t nil)))

  (defun cmdplan-initial-state (isa-name wanted-items &key context)
    "Derive the missing initial-state commands required before WANTED-ITEMS on CONTEXT (default: empty).
     Computes the transitive closure of every state resource read by WANTED-ITEMS and by any synthesized
     initializers, choosing the cheapest initializer for each unknown state.
     -> (values synthesized-items missing-states)"
    (let* ((isa (cmd-isa isa-name))
           (known (if context (copy-list (cmd-ctx-known context)) nil))
           (provided (copy-list known))
           (synth nil)
           (missing nil)
           (work nil))
      (flet ((note-item (it)
               (let ((eff (cmd-resolve-item isa it)))
                 (dolist (w (getf eff :writes)) (pushnew w provided :test #'equal))
                 (dolist (r (getf eff :reads)) (pushnew r work :test #'equal)))))
        (dolist (it wanted-items) (note-item it))
        (loop while work do
          (let ((req (pop work)))
            (unless (or (member req provided :test #'equal) (member req missing :test #'equal))
              (let ((cands (remove-if-not #'ces-has-initial (cmd-writers-of isa-name req))))
                (if (null cands)
                    (push req missing)
                    (let* ((best (car (stable-sort (copy-list cands) #'< :key #'ces-cost)))
                           (items (cmd-spec-initial-items best)))
                      (dolist (it items)
                        (push it synth)
                        (note-item it)))))))))
      (values (nreverse synth) (nreverse missing))))

  ;;; ---- 2. Minimum-cost cache flush/invalidation/drain cover solver ----------------------------------

  (defun cmdplan-cache-cover (isa-name &key need-flushes need-invalidates need-drains forbidden-scopes allow-filter)
    "Find the minimum-cost set of barrier commands in ISA-NAME that covers:
       - NEED-FLUSHES      (:write caches that must be flushed)
       - NEED-INVALIDATES  (:read caches that must be invalidated)
       - NEED-DRAINS       (queues whose in-flight reads must drain)
     Excludes barriers whose :forbids intersects FORBIDDEN-SCOPES (pass nil when hoisting out of scopes).
     ALLOW-FILTER, when non-nil, is (lambda (cmd-effect-spec) -> bool).
     -> (values items total-cost) or (values nil nil) if uncovered."
    (let* ((isa (cmd-isa isa-name))
           (nf (remove-duplicates need-flushes :test #'equal))
           (ni (remove-duplicates need-invalidates :test #'equal))
           (nd (remove-duplicates need-drains :test #'equal)))
      (when (and (null nf) (null ni) (null nd))
        (return-from cmdplan-cache-cover (values nil 0)))
      (let* ((cands (loop for e in (cis-effects isa)
                          when (and (ces-barrier-p e)
                                    (or (intersection nf (ces-cache-flushes e) :test #'equal)
                                        (intersection ni (ces-cache-invalidates e) :test #'equal)
                                        (intersection nd (ces-drains e) :test #'equal))
                                    (null (intersection forbidden-scopes (ces-forbids e) :test #'equal))
                                    (or (null allow-filter) (funcall allow-filter e)))
                            collect e))
             (m (length cands))
             (best-set nil)
             (best-cost nil))
        (when (> m 16)
          ;; Greedy fallback only if an ISA declares > 16 relevant barriers at once
          (let ((rem-f (copy-list nf)) (rem-i (copy-list ni)) (rem-d (copy-list nd))
                (picked nil) (tot 0))
            (loop while (or rem-f rem-i rem-d) do
              (let ((pick nil) (best-score nil))
                (dolist (e cands)
                  (let ((cov (+ (length (intersection rem-f (ces-cache-flushes e) :test #'equal))
                                (length (intersection rem-i (ces-cache-invalidates e) :test #'equal))
                                (length (intersection rem-d (ces-drains e) :test #'equal)))))
                    (when (> cov 0)
                      (let ((score (/ (float (max 1 (ces-cost e))) cov)))
                        (when (or (null best-score) (< score best-score))
                          (setq pick e best-score score))))))
                (unless pick (return-from cmdplan-cache-cover (values nil nil)))
                (push pick picked)
                (incf tot (ces-cost pick))
                (setq rem-f (set-difference rem-f (ces-cache-flushes pick) :test #'equal)
                      rem-i (set-difference rem-i (ces-cache-invalidates pick) :test #'equal)
                      rem-d (set-difference rem-d (ces-drains pick) :test #'equal))))
            (return-from cmdplan-cache-cover
              (values (mapcar (lambda (e) (cons (ces-name e) (ces-barrier-args e))) (nreverse picked)) tot))))
        ;; Exact subset search (like core:order-cover)
        (dotimes (mask (ash 1 m))
          (let ((got-f nil) (got-i nil) (got-d nil) (cost 0) (chosen nil))
            (loop for e in cands for bit from 0
                  when (logbitp bit mask) do
                    (incf cost (ces-cost e))
                    (push e chosen)
                    (dolist (x (ces-cache-flushes e)) (pushnew x got-f :test #'equal))
                    (dolist (x (ces-cache-invalidates e)) (pushnew x got-i :test #'equal))
                    (dolist (x (ces-drains e)) (pushnew x got-d :test #'equal)))
            (when (and (subsetp nf got-f :test #'equal)
                       (subsetp ni got-i :test #'equal)
                       (subsetp nd got-d :test #'equal)
                       (or (null best-cost)
                           (< cost best-cost)
                           (and (= cost best-cost) (< (length chosen) (length best-set)))))
              (setq best-cost cost best-set (nreverse chosen)))))
        (if best-set
            (values (mapcar (lambda (e) (cons (ces-name e) (ces-barrier-args e))) best-set) best-cost)
            (values nil nil)))))

  ;;; ---- 3. Effect-driven DAG construction & topological schedule -------------------------------------

  (defun cmd-apply-effect (isa ctx eff)
    "Advance CTX by applying resolved effect EFF (assumes hazards already satisfied)."
    (let ((q (getf eff :queue)))
      ;; Memory reads recorded before drains so a self-draining wait/acquire leaves no stale read in flight
      (dolist (mr (getf eff :mem-reads))
        (pushnew (cons mr q) (cmd-ctx-in-flight ctx) :test #'equal))
      ;; Drains & flushes & invalidations (effect takes place before subsequent ops)
      (dolist (dq (getf eff :drains))
        (setf (cmd-ctx-in-flight ctx) (remove dq (cmd-ctx-in-flight ctx) :key #'cdr :test #'equal)))
      (dolist (fc (getf eff :cache-flushes))
        (setf (cmd-ctx-dirty ctx) (remove fc (cmd-ctx-dirty ctx) :test #'equal)))
      (dolist (ic (getf eff :cache-invalidates))
        (setf (cmd-ctx-stale ctx) (remove ic (cmd-ctx-stale ctx) :test #'equal)))
      ;; Scopes
      (when (getf eff :opens)
        (push (getf eff :opens) (cmd-ctx-scopes ctx)))
      (when (getf eff :closes)
        (setf (cmd-ctx-scopes ctx) (remove (getf eff :closes) (cmd-ctx-scopes ctx) :count 1 :test #'equal)))
      ;; State writes & clobbers
      (dolist (w (getf eff :writes))
        (pushnew w (cmd-ctx-known ctx) :test #'equal))
      (when (getf eff :clobbers)
        (setf (cmd-ctx-known ctx) (set-difference (cmd-ctx-known ctx) (getf eff :clobbers) :test #'equal)))
      ;; Memory writes -> mark every :read cache covering that memory domain stale
      (dolist (mw (getf eff :mem-writes))
        (dolist (rc (cmd-caches-for-mem isa mw :read))
          (pushnew rc (cmd-ctx-stale ctx) :test #'equal)))
      ;; Dirty write caches
      (dolist (dc (getf eff :cache-dirties))
        (pushnew dc (cmd-ctx-dirty ctx) :test #'equal)))
    ctx)

  (defun cmd-hazards-for (isa ctx eff)
    "Check what cache flushes, cache invalidations, and queue drains EFF needs on CTX.
     -> (values need-flushes need-invalidates need-drains)"
    (let ((nf nil) (ni nil) (nd nil) (q (getf eff :queue)))
      ;; 1. Reading a stale :read cache requires invalidation
      (dolist (cr (getf eff :cache-reads))
        (when (member cr (cmd-ctx-stale ctx) :test #'equal)
          (pushnew cr ni :test #'equal)))
      ;; 2. Reading memory backed by a dirty :write cache requires flushing that write cache
      (dolist (mr (getf eff :mem-reads))
        (dolist (wc (cmd-caches-for-mem isa mr :write))
          (when (member wc (cmd-ctx-dirty ctx) :test #'equal)
            (pushnew wc nf :test #'equal))))
      ;; 3. Writing memory that has an active in-flight read on ANOTHER queue requires draining that queue
      (dolist (mw (getf eff :mem-writes))
        (dolist (pair (cmd-ctx-in-flight ctx))
          (when (and (equal (car pair) mw) (not (equal (cdr pair) q)))
            (pushnew (cdr pair) nd :test #'equal)))
        ;; Also flush dirty write cache on a cross-queue WAW
        (dolist (wc (cmd-caches-for-mem isa mw :write))
          (when (and (member wc (cmd-ctx-dirty ctx) :test #'equal)
                     (not (member wc (getf eff :cache-dirties) :test #'equal)))
            (pushnew wc nf :test #'equal))))
      ;; 4. Reading memory whose write cache is dirty AND whose read cache is stale: if flushing makes
      ;;    new data visible to the read cache, ensure read cache is invalidated too
      (dolist (mr (getf eff :mem-reads))
        (when (some (lambda (wc) (member wc nf :test #'equal)) (cmd-caches-for-mem isa mr :write))
          (dolist (rc (cmd-caches-for-mem isa mr :read))
            (when (member rc (getf eff :cache-reads) :test #'equal)
              (pushnew rc ni :test #'equal)))))
      (values (nreverse nf) (nreverse ni) (nreverse nd))))

  (defun cmd-build-dag (items effs &optional ctx)
    "Build adjacency list ADJ (vector of index lists) and INDEG (vector of ints) over ITEMS/EFFS."
    (let* ((n (length items))
           (adj (make-array n :initial-element nil))
           (indeg (make-array n :initial-element 0))
           (edge-set (make-hash-table :test #'equal)))
      (flet ((add-edge (u v)
               (when (and (/= u v) (not (gethash (cons u v) edge-set)))
                 (setf (gethash (cons u v) edge-set) t)
                 (push v (aref adj u))
                 (incf (aref indeg v)))))
        ;; 1. State dependencies (RAW, cursor init -> cursor step, WAW, and multi-write/read interleaving)
        (let ((states (make-hash-table :test #'equal)))
          (dotimes (i n)
            (let ((e (aref effs i)))
              (dolist (w (getf e :writes)) (setf (gethash w states) t))
              (dolist (r (getf e :reads)) (setf (gethash r states) t))))
          (maphash
           (lambda (st _)
             (declare (ignore _))
             (let ((pure-w nil) (rw nil) (pure-r nil) (all-w nil))
               (dotimes (i n)
                 (let* ((e (aref effs i))
                        (w (member st (getf e :writes) :test #'equal))
                        (r (member st (getf e :reads) :test #'equal)))
                   (cond ((and w r) (push i rw) (push i all-w))
                         (w (push i pure-w) (push i all-w))
                         (r (push i pure-r)))))
               (setq pure-w (nreverse pure-w) rw (nreverse rw) pure-r (nreverse pure-r) all-w (nreverse all-w))
               ;; Pure writers precede read-modify-writers (e.g. LOAD before PROGRAM chunks)
               (dolist (w pure-w)
                 (dolist (m rw) (add-edge w m)))
               ;; Preserve relative order among read-modify-writers (e.g. sequential program upload chunks)
               (loop for (a b) on rw while b do (add-edge a b))
               ;; Writers vs pure readers
               (cond
                 ((null all-w) nil)
                 ((= (length all-w) 1)
                  ;; Single writer of ST: if ST is already known in CTX and readers appear BOTH before and
                  ;; after W (e.g. draw1 -> SET_CULL_FACE -> draw2), keep W strictly between them; otherwise
                  ;; W is the stage's setup for ST and precedes every reader (reordering scrambled setup).
                  (let* ((w (first all-w))
                         (has-before (some (lambda (r) (< r w)) pure-r))
                         (has-after (some (lambda (r) (> r w)) pure-r)))
                    (if (and ctx has-before has-after (member st (cmd-ctx-known ctx) :test #'equal))
                        (dolist (r pure-r)
                          (if (< r w) (add-edge r w) (add-edge w r)))
                        (dolist (r pure-r) (add-edge w r)))))
                 ((and (null rw) (> (length pure-w) 1) (null pure-r))
                  ;; Multiple pure writers, no readers: preserve WAW order
                  (loop for (a b) on pure-w while b do (add-edge a b)))
                 (t
                  ;; Multiple writers AND readers: distinguish interleaved writers/readers (e.g. vertex attrs)
                  ;; from a setup group (all pure writers precede rw writers, and all writers precede readers)
                  (let ((interleaved (and (null rw) pure-r
                                          (some (lambda (r) (some (lambda (w) (> w r)) pure-w)) pure-r)
                                          (some (lambda (w) (some (lambda (r) (> r w)) pure-r)) pure-w))))
                    (if (not interleaved)
                        (progn
                          (loop for (a b) on pure-w while b do (add-edge a b))
                          (dolist (w all-w)
                            (dolist (r pure-r) (add-edge w r))))
                        ;; Interleaved streaming writes/reads (e.g. attr3 -> attr0 -> attr3 -> attr0):
                        ;; each reader depends on its nearest preceding writer (or first writer), and
                        ;; subsequent writers get WAR edges from that reader.
                        (progn
                          (loop for (a b) on pure-w while b do (add-edge a b))
                          (dolist (r pure-r)
                            (let ((prev (car (last (remove-if (lambda (w) (> w r)) pure-w))))
                                  (next (find-if (lambda (w) (> w r)) pure-w)))
                              (when (null prev) (setq prev (first pure-w)))
                              (when prev (add-edge prev r))
                              (when next (add-edge r next)))))))))))
           states))

        ;; 2. Memory dependencies within a single unordered stage
        ;;    A memory writer precedes a memory reader on the same domain unless already ordered by state/input
        (let ((mems (make-hash-table :test #'equal)))
          (dotimes (i n)
            (let ((e (aref effs i)))
              (dolist (w (getf e :mem-writes)) (setf (gethash w mems) t))
              (dolist (r (getf e :mem-reads)) (setf (gethash r mems) t))))
          (maphash
           (lambda (m _)
             (declare (ignore _))
             (let ((ws nil) (rs nil))
               (dotimes (i n)
                 (let ((e (aref effs i)))
                   (when (member m (getf e :mem-writes) :test #'equal) (push i ws))
                   (when (member m (getf e :mem-reads) :test #'equal) (push i rs))))
               (setq ws (nreverse ws) rs (nreverse rs))
               (loop for (a b) on ws while b do (add-edge a b))
               (dolist (w ws)
                 (dolist (r rs)
                   (when (/= w r)
                     ;; Preserve explicit input order for memory hazards (both RAW w < r and WAR r < w,
                     ;; e.g. copy surface then clear it in one stage never flips clear before copy).
                     (if (< w r) (add-edge w r) (add-edge r w)))))))
           mems))

        ;; 3. Scope constraints (:opens, :closes, :inside, :forbids)
        (let ((scopes (make-hash-table :test #'equal)))
          (dotimes (i n)
            (let ((e (aref effs i)))
              (when (getf e :opens) (setf (gethash (getf e :opens) scopes) t))
              (when (getf e :closes) (setf (gethash (getf e :closes) scopes) t))))
          (maphash
           (lambda (sc _)
             (declare (ignore _))
             (let ((opens nil) (closes nil) (insides nil) (forbids nil))
               (dotimes (i n)
                 (let ((e (aref effs i)))
                   (when (equal (getf e :opens) sc) (push i opens))
                   (when (equal (getf e :closes) sc) (push i closes))
                   (when (equal (getf e :inside) sc) (push i insides))
                   (when (member sc (getf e :forbids) :test #'equal) (push i forbids))))
               (setq opens (nreverse opens) closes (nreverse closes)
                     insides (nreverse insides) forbids (nreverse forbids))
               (unless (= (length opens) (length closes))
                 (error "cmdplan: unmatched scope ~S (~D opens, ~D closes)" sc (length opens) (length closes)))
               (let ((pairs (mapcar #'cons opens closes)))
                 ;; Sequential scope pairs: close_k -> open_{k+1}
                 (loop for (p1 p2) on pairs while p2 do (add-edge (cdr p1) (car p2)))
                 (dolist (p pairs) (add-edge (car p) (cdr p)))
                 ;; Assign each :inside op to its enclosing pair (last opener <= i, else first pair)
                 (labels ((reaches-p (src targets)
                            (let ((seen (make-hash-table :test #'eql))
                                  (stack (list src)))
                              (loop while stack do
                                (let ((u (pop stack)))
                                  (unless (gethash u seen)
                                    (setf (gethash u seen) t)
                                    (dolist (v (aref adj u))
                                      (when (member v targets) (return-from reaches-p t))
                                      (push v stack)))))
                              nil)))
                   (dolist (x insides)
                     (let* ((pair (or (car (last (remove-if (lambda (p) (> (car p) x)) pairs))) (first pairs)))
                            (op (car pair))
                            (cl (cdr pair)))
                       (add-edge op x)
                       (add-edge x cl)
                       ;; Hoist every non-inside predecessor (direct or transitive!) of X to precede OP
                       (dotimes (u n)
                         (when (and (/= u op) (/= u cl)
                                    (not (equal (getf (aref effs u) :inside) sc))
                                    (reaches-p u (list x)))
                           (add-edge u op)))))
                   ;; Keep :forbids ops strictly outside every (OP, CL) pair without creating cycles
                   (dolist (f forbids)
                     (dolist (p pairs)
                       (let* ((op (car p)) (cl (cdr p))
                              (in-p (remove-if-not (lambda (x) (member cl (aref adj x))) insides))
                              (scope-nodes (cons op in-p)))
                         (cond
                           ;; F directly or transitively feeds OP or an :inside op -> must precede OP
                           ((reaches-p f scope-nodes)
                            (add-edge f op))
                           ;; OP or an :inside op or CL feeds F -> must follow CL
                           ((reaches-p op (list f))
                            (add-edge cl f))
                           ;; Pure cache invalidator (no drain/flush) -> before OP
                           ((and (getf (aref effs f) :cache-invalidates) (not (getf (aref effs f) :drains)))
                            (add-edge f op))
                           ;; Drain, flush, or declared :post-op fence/release -> after CL
                           ((or (getf (aref effs f) :drains)
                                (getf (aref effs f) :cache-flushes)
                                (getf (aref effs f) :post-op))
                            (add-edge cl f))
                           ;; Otherwise any independent setup op precedes OP
                           (t (add-edge f op))))))))))
           scopes)))
      (values adj indeg)))

  (defun cmd-topo-sort (n adj indeg effs)
    "Deterministic topological sort of 0..N-1. Breaks ties between DAG-independent nodes by role-rank, then index.
     Signals an error naming the cycle if the dependency graph has a cycle."
    (let ((deg (copy-seq indeg))
          (ready nil)
          (order nil))
      (dotimes (i n)
        (when (= (aref deg i) 0) (push i ready)))
      (loop while ready do
        (setq ready (sort ready (lambda (a b)
                                  (let ((ra (getf (aref effs a) :role-rank 50))
                                        (rb (getf (aref effs b) :role-rank 50)))
                                    (if (/= ra rb) (< ra rb) (< a b))))))
        (let ((u (pop ready)))
          (push u order)
          (dolist (v (aref adj u))
            (decf (aref deg v))
            (when (= (aref deg v) 0) (push v ready)))))
      (unless (= (length order) n)
        (let ((stuck (loop for i below n when (> (aref deg i) 0) collect (getf (aref effs i) :name))))
          (error "cmdplan: cyclic command dependencies among ~S" stuck)))
      (nreverse order)))

  (defun cmd-insert-at (lst pos new-items)
    "Return LST with NEW-ITEMS spliced at index POS."
    (append (subseq lst 0 pos) new-items (subseq lst pos)))

  (defun cmdplan-solve (isa-name items &key context (complete-context nil) (insert-barriers t) allow-barrier)
    "Solve a valid command order, missing initial context state (when COMPLETE-CONTEXT is true), and
     minimum-cost cache flushes/invalidations (when INSERT-BARRIERS is true) for ITEMS in ISA-NAME.
     -> (values ordered-plain-items final-context report)"
    (let* ((isa (cmd-isa isa-name))
           (ctx (if context (copy-cmd-context context) (make-cmd-context)))
           (synth nil)
           (missing nil))
      (when complete-context
        (multiple-value-setq (synth missing)
          (cmdplan-initial-state isa-name items :context ctx)))
      (let* ((all-items (append synth items))
             (n (length all-items))
             (ivec (coerce all-items 'vector))
             (evec (make-array n)))
        (dotimes (i n) (setf (aref evec i) (cmd-resolve-item isa (aref ivec i))))
        (multiple-value-bind (adj indeg) (cmd-build-dag all-items evec ctx)
          (let* ((order (cmd-topo-sort n adj indeg evec))
                 (out nil)             ; emitted plain items in reverse? Keep forward list via vector/list
                 (open-pos nil)        ; alist ((scope . index-in-out) ...)
                 (barriers-log nil)
                 (barrier-cost 0))
            (dolist (idx order)
              (let* ((it (aref ivec idx))
                     (eff (aref evec idx)))
                ;; Check cache / cross-queue hazards before executing IT
                (when insert-barriers
                  (multiple-value-bind (nf ni nd) (cmd-hazards-for isa ctx eff)
                    (when (or nf ni nd)
                      (multiple-value-bind (bitems bcost)
                          (cmdplan-cache-cover isa-name :need-flushes nf :need-invalidates ni :need-drains nd
                                               :allow-filter allow-barrier)
                        (unless bitems
                          (error "cmdplan: no barrier covers flushes=~S invalidates=~S drains=~S before ~S"
                                 nf ni nd (cmd-strip-item it)))
                        (incf barrier-cost bcost)
                        ;; Determine insertion position: if any barrier forbids an open scope, hoist right before that opener
                        (let ((splice-at (length out)))
                          (dolist (bi bitems)
                            (let ((beff (cmd-resolve-item isa bi)))
                              (dolist (sc (cmd-ctx-scopes ctx))
                                (when (member sc (getf beff :forbids) :test #'equal)
                                  (let ((pos (cdr (assoc sc open-pos :test #'equal))))
                                    (when (and pos (< pos splice-at)) (setq splice-at pos)))))))
                          (setq out (cmd-insert-at out splice-at bitems))
                          ;; Adjust recorded open-pos entries shifted right by splice
                          (let ((delta (length bitems)))
                            (dolist (p open-pos)
                              (when (>= (cdr p) splice-at) (incf (cdr p) delta))))
                          ;; Apply barrier effects to CTX
                          (dolist (bi bitems)
                            (cmd-apply-effect isa ctx (cmd-resolve-item isa bi))
                            (push (list :item bi :before (cmd-strip-item it)
                                        :flushes nf :invalidates ni :drains nd :cost bcost)
                                  barriers-log)))))))
                ;; Record opener position before appending IT
                (when (getf eff :opens)
                  (push (cons (getf eff :opens) (length out)) open-pos))
                (when (getf eff :closes)
                  (setq open-pos (remove (getf eff :closes) open-pos :key #'car :count 1 :test #'equal)))
                (setq out (append out (list (cmd-strip-item it))))
                (cmd-apply-effect isa ctx eff)))
            (values out ctx
                    (list :synthesized (mapcar #'cmd-strip-item synth)
                          :missing missing
                          :inserted-barriers (nreverse barriers-log)
                          :barrier-cost barrier-cost)))))))

  (defun cmdplan-solve-stages (isa-name stages &key context (complete-context nil) (insert-barriers t) allow-barrier)
    "Solve an ordered list of STAGES (each a list of items, or (:external-write mem ...) to model CPU memory
     writes between GPU stages), threading context state, post-clobber re-init, and cache invalidations across them.
     -> (values all-items final-context stage-reports)"
    (let ((ctx (if context (copy-cmd-context context) (make-cmd-context)))
          (all-items nil)
          (reports nil))
      (dolist (st stages)
        (if (and (consp st) (eq (car st) :external-write))
            (progn
              (apply #'cmd-ctx-mark-mem-written isa-name ctx (cdr st))
              (push (list :external-write (cdr st)) reports))
            (multiple-value-bind (items next-ctx rep)
                (cmdplan-solve isa-name st :context ctx :complete-context complete-context
                               :insert-barriers insert-barriers :allow-barrier allow-barrier)
              (setq all-items (append all-items items)
                    ctx next-ctx)
              (push rep reports))))
      (values all-items ctx (nreverse reports))))

  ;;; ---- 4. Independent verifier ----------------------------------------------------------------------

  (defun cmdplan-verify (isa-name items &key context (check-known t))
    "Independently simulate ITEMS in ISA-NAME starting from CONTEXT and verify every effect rule:
       - no unknown state read (when CHECK-KNOWN is true);
       - scope rules (:opens not already open, :closes matches open scope, :inside requires open scope,
         :forbids rejects open scope, no unclosed scopes at end);
       - no read of a stale :read cache;
       - no read of memory backed by a dirty :write cache;
       - no cross-queue write to memory with an undrained in-flight read on another queue.
     -> (:ok :context final-ctx) or (:error violations)."
    (let* ((isa (cmd-isa isa-name))
           (ctx (if context (copy-cmd-context context) (make-cmd-context)))
           (violations nil)
           (idx 0))
      (dolist (it items)
        (if (and (consp it) (eq (car it) :external-write))
            (apply #'cmd-ctx-mark-mem-written isa-name ctx (cdr it))
            (let ((eff (cmd-resolve-item isa it))
                  (plain (cmd-strip-item it)))
              ;; 1. Scope checks
              (let ((op (getf eff :opens)) (cl (getf eff :closes)) (in (getf eff :inside)))
                (when (and op (member op (cmd-ctx-scopes ctx) :test #'equal))
                  (push (list idx plain :scope-already-open op) violations))
                (when (and cl (not (member cl (cmd-ctx-scopes ctx) :test #'equal)))
                  (push (list idx plain :scope-not-open cl) violations))
                (when (and in (not (member in (cmd-ctx-scopes ctx) :test #'equal)))
                  (push (list idx plain :outside-scope in) violations))
                (dolist (fb (getf eff :forbids))
                  (when (member fb (cmd-ctx-scopes ctx) :test #'equal)
                    (push (list idx plain :forbidden-in-scope fb) violations))))
              ;; 2. Known-state checks
              (when check-known
                (dolist (r (getf eff :reads))
                  (unless (member r (cmd-ctx-known ctx) :test #'equal)
                    (push (list idx plain :unknown-state r) violations))))
              ;; 3. Cache & cross-queue memory hazard checks
              (multiple-value-bind (nf ni nd) (cmd-hazards-for isa ctx eff)
                (when nf (push (list idx plain :dirty-cache-read nf) violations))
                (when ni (push (list idx plain :stale-cache-read ni) violations))
                (when nd (push (list idx plain :cross-queue-war nd) violations)))
              (cmd-apply-effect isa ctx eff)))
        (incf idx))
      (when (cmd-ctx-scopes ctx)
        (push (list idx nil :unclosed-scopes (copy-list (cmd-ctx-scopes ctx))) violations))
      (if violations
          (list :error (nreverse violations))
          (list :ok :context ctx))))

  ;;; ---- Declarative macros ---------------------------------------------------------------------------

  (defmacro define-cmd-isa (name &key resolve-op doc)
    `(eval-when (:compile-toplevel :load-toplevel :execute)
       (register-cmd-isa ',name :resolve-op ,resolve-op :doc ,doc)
       ',name))

  (defmacro define-cmd-cache (isa name &key memory (kind :read))
    `(eval-when (:compile-toplevel :load-toplevel :execute)
       (register-cmd-cache ',isa ',name :memory ',memory :kind ,kind)
       ',name))

  (defun cmd-quote-effect-props (props)
    "Quote list-valued properties in DEFINE-CMD-EFFECT / DEFINE-CMD-EFFECTS so callers write (:obj) cleanly."
    (loop for (k v) on props by #'cddr
          append (list k (if (member k '(:reads :writes :mem-reads :mem-writes :cache-reads :cache-dirties
                                         :cache-flushes :cache-invalidates :drains :forbids :clobbers
                                         :initial :initial-items :barrier-args))
                             `',v
                             v))))

  (defmacro define-cmd-effect (isa name &rest props)
    `(eval-when (:compile-toplevel :load-toplevel :execute)
       (register-cmd-effect ',isa ',name ,@(cmd-quote-effect-props props))
       ',name))

  (defmacro define-cmd-effects (isa &rest entries)
    `(eval-when (:compile-toplevel :load-toplevel :execute)
       ,@(mapcar (lambda (e) `(register-cmd-effect ',isa ',(first e) ,@(cmd-quote-effect-props (rest e)))) entries)
       ',isa)))
