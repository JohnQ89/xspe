;;;; plan.lisp - discover forward and inverse AES round tiles and price block-parallel loops.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(aes-round-tiles aes-counter-plan aes-counter-plan-tiers))

  ;; Match the entire write, including the direction, lane index, and repeated
  ;; operands. A reference to a primitive in dead code is not a round.
  (defun aes-step-p (op primitive)
    (and (symbolp op)
         (or (eq op primitive)
             (and (macro-function op)
                  (equal (macroexpand-1 (list op 'state)) (list primitive 'state))))))

  (defun aes-lane-stmt-match (stmts mix decrypt s-var k-var input source out offset single-p)
    (let ((init (append `((s . ,s-var) (key . ,k-var))
                        (when input `((input . ,input) (source . ,source) (out . ,out)))))
          (shift-prim (if decrypt 'aes-inv-shift-rows 'aes-shift-rows))
          (sub-prim (if decrypt 'aes-inv-sub-bytes 'aes-sub-bytes))
          (mix-prim (if decrypt 'aes-inv-mix-columns 'aes-mix-columns))
          (in-pats (cond (single-p '(input))
                         ((zerop offset) '((wrap 128 input) (bit-field input 0 128)))
                         (t `((bit-field input ,offset 128)))))
          (src-pats (cond (single-p '(source))
                          ((zerop offset) '((wrap 128 source) (bit-field source 0 128)))
                          (t `((bit-field source ,offset 128))))))
      (loop for in-pat in in-pats
            for src-pat in src-pats
            for pat = `((setq s ,in-pat)
                        (setq key ,src-pat)
                        (setq s (shift s))
                        (setq s (sub s))
                        ,@(when mix '((setq s (mix s))))
                        (setq out (dpb (logxor s key) (byte 128 ,offset) out)))
            for b = (identity-match pat stmts '(s key input source shift sub mix out) init)
            when (and (not (eq b :fail))
                      (symbolp (cdr (assoc 'input b)))
                      (symbolp (cdr (assoc 'source b)))
                      (not (eq (cdr (assoc 'input b)) (cdr (assoc 'source b))))
                      (aes-step-p (cdr (assoc 'shift b)) shift-prim)
                      (aes-step-p (cdr (assoc 'sub b)) sub-prim)
                      (or (not mix) (aes-step-p (cdr (assoc 'mix b)) mix-prim)))
              return b)))

  (defun aes-key-last-blocks (body mix &optional decrypt)
    "Match a key-last forward or inverse round / final-round body across N >= 1
     independent 128-bit lanes (128, 256, 512 bits, ...). Returns N or NIL."
    (when (and (consp body) (eq (car body) 'let) (>= (length body) 4)
               (consp (second body)) (= (length (second body)) 2)
               (consp (first (second body))) (eql (second (first (second body))) 0)
               (consp (second (second body))) (eql (second (second (second body))) 0))
      (let* ((s-var (first (first (second body))))
             (k-var (first (second (second body))))
             (decl (third body))
             (stmts (cdddr body))
             (step (if mix 6 5)))
        (when (and (symbolp s-var) (symbolp k-var) (not (eq s-var k-var))
                   (equal decl `(declare (type (unsigned-byte 128) ,s-var)
                                         (type (unsigned-byte 128) ,k-var)))
                   (plusp (length stmts))
                   (zerop (mod (length stmts) step)))
          (let* ((lanes (floor (length stmts) step))
                 (single-p (= lanes 1))
                 (input nil) (source nil) (out nil))
            (loop for lane below lanes
                  for slice = (subseq stmts (* lane step) (* (1+ lane) step))
                  for b = (aes-lane-stmt-match slice mix decrypt s-var k-var input source out (* 128 lane) single-p)
                  unless b do (return nil)
                  do (setq input (cdr (assoc 'input b))
                           source (cdr (assoc 'source b))
                           out (cdr (assoc 'out b)))
                  finally (return lanes)))))))

  ;; Both whole-state operators and byte-lane definitions occur in descriptions.
  (defvar *aes-round-patterns*
    '((:round (set-reg file dst (logxor (aes-mix-columns (aes-sub-bytes (aes-shift-rows (file dst))))
                                        (file src))))
      (:last (set-reg file dst (logxor (aes-sub-bytes (aes-shift-rows (file dst))) (file src))))
      (:key-first (set-reg file dst (aes-sub-bytes (aes-shift-rows (logxor (file dst) (file src))))))
      (:mix (set-reg file dst (aes-mix-columns (file src))))
      (:key-first (let ((s (logxor (file dst) (file src))))
                    (set-reg file dst (vlanes-le 8 16 (i) (aref *aes-sbox* (aes-shift-byte s i 1))))))
      (:mix (let ((s (file src)))
              (set-reg file dst (vlanes-le 8 16 (i) (aes-mix-byte s i nil)))))
      (:inv-round (set-reg file dst (logxor (aes-inv-mix-columns (aes-inv-sub-bytes (aes-inv-shift-rows (file dst))))
                                            (file src))))
      (:inv-last (set-reg file dst (logxor (aes-inv-sub-bytes (aes-inv-shift-rows (file dst))) (file src))))
      (:inv-key-first (set-reg file dst (aes-inv-sub-bytes (aes-inv-shift-rows (logxor (file dst) (file src))))))
      (:inv-mix (set-reg file dst (aes-inv-mix-columns (file src))))
      (:inv-key-first (let ((s (logxor (file dst) (file src))))
                        (set-reg file dst (vlanes-le 8 16 (i) (aref *aes-inv-sbox* (aes-shift-byte s i -1))))))
      (:inv-mix (let ((s (file src)))
                  (set-reg file dst (vlanes-le 8 16 (i) (aes-mix-byte s i t)))))))

  (defun aes-insn-vec-bits (insn)
    "Destination vector width in bits when declared on INSN, else NIL."
    (let* ((ops (insn-operands insn))
           (dest (and ops (find-if (lambda (o)
                                     (and (consp o) (>= (length o) 5)
                                          (member (fifth o) '(:w :rw))
                                          (integerp (fourth o))
                                          (>= (fourth o) 128)
                                          (zerop (mod (fourth o) 128))))
                                   ops)))
           (vlen (getf (insn-props insn) :vlen)))
      (cond (dest (fourth dest))
            ((and (integerp vlen) (>= vlen 128) (zerop (mod vlen 128))) vlen)
            (t nil))))

  (defun aes-round-kind (insn &optional (direction :encrypt))
    "Return (values kind blocks-per-vec) for a forward (:encrypt) or inverse (:decrypt)
     round tile, or (values nil nil)."
    (let* ((decrypt (eq direction :decrypt))
           (want (if decrypt '(:inv-round :inv-last :inv-key-first :inv-mix)
                     '(:round :last :key-first :mix)))
           (forms (insn-body insn))
           (body (and (null (cdr forms)) (car forms))))
      ;; A leading exception scope can add a trailing status constant.
      (when (and (consp body) (eq (car body) 'block) (= (length body) 4) (eql (fourth body) 0))
        (setq body (third body)))
      (when (and (consp body) (member (car body) '(let set-reg)))
        (let ((single (loop for (kind pattern) in *aes-round-patterns*
                            for b = (and (member kind want)
                                         (identity-match pattern body '(s file dst src i) nil))
                            when (and b (not (eq b :fail))
                                      (symbolp (cdr (assoc 'file b)))
                                      (not (equal (cdr (assoc 'dst b)) (cdr (assoc 'src b)))))
                              return kind))
              (vbits (aes-insn-vec-bits insn)))
          (cond (single
                 (when (or (null vbits) (= vbits 128))
                   (values single 1)))
                (t
                 (let ((r (aes-key-last-blocks body t decrypt)))
                   (if (and r (or (null vbits) (= vbits (* 128 r))))
                       (values (if decrypt :inv-round :round) r)
                       (let ((l (aes-key-last-blocks body nil decrypt)))
                         (when (and l (or (null vbits) (= vbits (* 128 l))))
                           (values (if decrypt :inv-last :last) l)))))))))))

  (defun aes-cost-width-key (model bits)
    "Map a vector operand width in BITS to MODEL's cost-class width keyword."
    (let* ((m (find-cost-model model nil))
           (widths (and m (getf (cdr (assoc (costm-isa m) *cost-kinds*)) :widths)))
           (hit (find bits widths :key #'second)))
      (cond (hit (first hit))
            ((= bits 128) :x)
            (t nil))))

  (defun aes-cost-row (kind costs)
    (or (cdr (assoc kind costs))
        (case kind
          (:inv-round (cdr (assoc :round costs)))
          (:inv-last (cdr (assoc :last costs)))
          (:inv-key-first (cdr (assoc :key-first costs)))
          (:inv-mix (cdr (assoc :mix costs)))
          (t nil))))

  (defun aes-round-tiles (target model &key (direction :encrypt))
    "Priced encryption (:encrypt) or decryption (:decrypt) round forms in declaration order:
     (kind name bytes lat rtp uops blocks-per-vec). Missing evidence of availability,
     encoded size or cost cannot authorize a tile."
    (unless (member direction '(:encrypt :decrypt)) (error "invalid direction ~S" direction))
    (let* ((props (find-model model)) (costs (getf props :aes-costs))
           (gate (getf props :requires-key)) (features (getf props :features))
           (out nil))
      (when (and costs (same-name-p target (getf props :family)))
        (dolist (insn (isa-insn-list target))
          (let ((facts (insn-props insn)))
            (multiple-value-bind (kind bpv) (aes-round-kind insn direction)
              (let ((row (and kind (aes-cost-row kind costs))))
                (when (and row (not (getf facts :absent)) (not (getf facts :unread))
                           (or (null gate) (eq features :all)
                               (and (getf facts gate)
                                    (every (lambda (feature) (member feature features :test #'string-equal))
                                           (getf facts gate)))))
                  (let* ((name (insn-name insn)) (bytes (isa-insn-bytes target name))
                         (wkey (and (keywordp (car row)) (aes-cost-width-key model (* 128 bpv))))
                         (entry (and wkey (cost-class-entry model (car row) wkey)))
                         (price (if entry (list (cost-lat entry) (cost-rtp entry) (cost-uops entry)) row)))
                    (when (and bytes (plusp bytes) (= (length price) 3) (every #'numberp price))
                      (push (list kind name bytes (first price) (second price) (third price) bpv) out)))))))))
      (nreverse out)))

  (defun aes-kernel-port-ops (model bpv round-count last-count)
    "Collect execution-port pressure entries (ports-string rtp-per-lane) from MODEL
     at width 128 * BPV for round ops plus vector load/store/ALU plumbing."
    (let* ((cm (find-cost-model model nil))
           (wkey (and cm (aes-cost-width-key cm (* 128 bpv))))
           (aes-e (and wkey (cost-class-entry cm :aes wkey)))
           (ld-e (and wkey (cost-class-entry cm :vload wkey)))
           (st-e (and wkey (cost-class-entry cm :vstore wkey)))
           (alu-e (and wkey (cost-class-entry cm :valu wkey)))
           (shuf-e (and wkey (cost-class-entry cm :vshuf wkey)))
           (out nil))
      (flet ((add-op (e mult)
               (when (and e (cost-ports e) (cost-rtp e) (plusp mult))
                 (push (list (cost-ports e) (* mult (cost-rtp e))) out))))
        (add-op aes-e (+ round-count last-count))
        (add-op ld-e 1)
        (add-op st-e 1)
        (add-op alu-e (if (> bpv 1) 3 1))
        (when (> bpv 1) (add-op shuf-e 1)))
      (nreverse out)))

  (defun aes-counter-kernel (model layout round last rounds)
    ;; Build the actual issue sequence. Key-first tiles consume keys 0..Nr-1
    ;; and need a trailing XOR. Key-last tiles consume 1..Nr after whitening.
    (let* ((bpv (or (seventh (car round)) 1))
           (sequence (append (loop repeat (1- rounds) append round) last))
           (round-lat (loop for x in round sum (fourth x)))
           (round-rtp (loop for x in round sum (fifth x)))
           (lag (max 1 (ceiling round-lat (max 0.25 round-rtp))))
           (port-ops (aes-kernel-port-ops model bpv (* (1- rounds) (length round)) (length last)))
           (key-first-p (member (caar round) '(:key-first :inv-key-first)))
           (plan (list :round (mapcar #'second round) :last (mapcar #'second last)
                       :blocks-per-vec bpv
                       :key-xor (if key-first-p :after :before))))
      (append (list :strategy plan :vectors 1 :items-per-lane bpv :data-bytes (* 32 bpv)
                    :pipeline-lag lag :port-ops port-ops
                    :bytes (+ (getf layout :lane-overhead 0) (loop for x in sequence sum (third x)))
                    :latency (loop for x in sequence sum (fourth x))
                    :rtp (loop for x in sequence sum (fifth x))
                    :uops (+ 2 (loop for x in sequence sum (sixth x))))
              layout)))

  (defun aes-counter-plan (target model &key (rounds 10) (offset 0) max-blocks-per-vec (direction :encrypt))
    "A block-parallel plan for one or more independent blocks per vector lane in
     DIRECTION (:encrypt or :decrypt), with the loop descriptor, selected forms,
     key order, width, blocks-per-vec, pipeline-lag, entry padding and cycles per block."
    (unless (member rounds '(10 12 14)) (error "invalid round count ~S" rounds))
    (unless (member direction '(:encrypt :decrypt)) (error "invalid direction ~S" direction))
    (let* ((tiles (remove-if (lambda (tile)
                               (and max-blocks-per-vec (> (or (seventh tile) 1) max-blocks-per-vec)))
                             (aes-round-tiles target model :direction direction)))
           (layout (list* :offset offset (getf (find-model model) :ctr-layout)))
           (rk (if (eq direction :decrypt) :inv-round :round))
           (lk (if (eq direction :decrypt) :inv-last :last))
           (kf (if (eq direction :decrypt) :inv-key-first :key-first))
           (mk (if (eq direction :decrypt) :inv-mix :mix))
           (kernels nil))
      (dolist (a tiles)
        (dolist (b tiles)
          (when (= (or (seventh a) 1) (or (seventh b) 1))
            (cond ((and (eq (car a) rk) (eq (car b) lk))
                   (push (aes-counter-kernel model layout (list a) (list b) rounds) kernels))
                  ((and (eq (car a) kf) (eq (car b) mk))
                   (push (aes-counter-kernel model layout (list a b) (list a) rounds) kernels))))))
      ;; Four state words per block. Each full round uses four 256-word
      ;; tables, the final round a byte substitution. Estimate two operations
      ;; per lookup for the load and combination.
      (let ((loads (* 16 rounds)))
        (push (append (list :strategy :table :gprs 4 :gpr-budget (getf layout :gpr-budget 4)
                            :items-per-lane 1 :data-bytes 32 :table-bytes (+ 4096 256) :ops loads
                            :latency (model-prop model :load-use-latency) :rtp 1
                            :bytes (* 4 loads) :uops (* 2 loads)) layout) kernels))
      (setq kernels (nreverse kernels))
      (multiple-value-bind (k pad strategy cost) (choose-loop-plan model kernels)
        (when k
          (let* ((kernel (find strategy kernels :key (lambda (x) (getf x :strategy))))
                 (bpv (if (consp strategy) (getf strategy :blocks-per-vec 1) 1)))
            (list :width k :blocks-per-vec bpv :pipeline-lag (getf kernel :pipeline-lag 1)
                  :direction direction :pad pad :cost cost :rounds rounds
                  :counter-bits 128 :counter-order :big :advance (* k bpv) :tail :scalar
                  :kernel kernel))))))

  (defun aes-counter-plan-tiers (target model &key (rounds 10) (offset 0) (direction :encrypt))
    "Ordered hardware block-parallel plans for TARGET on MODEL from widest to narrowest
     blocks-per-vec (excluding :table), enabling tiered runtime feature fallback."
    (let ((out nil) (cap nil))
      (loop
        (let* ((plan (aes-counter-plan target model :rounds rounds :offset offset
                                       :max-blocks-per-vec cap :direction direction))
               (strat (and plan (getf (getf plan :kernel) :strategy))))
          (when (or (null plan) (eq strat :table))
            (return (nreverse out)))
          (push plan out)
          (let ((bpv (getf plan :blocks-per-vec 1)))
            (if (<= bpv 1)
                (return (nreverse out))
                (setq cap (1- bpv)))))))))
