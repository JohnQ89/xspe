;;;; plan.lisp - discover forward round tiles and price independent counter blocks.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (export '(aes-round-tiles aes-counter-plan))

  ;; Match the entire write, including the direction, lane index, and repeated
  ;; operands. A reference to a primitive in dead code is not a round.
  (defun aes-step-p (op primitive)
    (and (symbolp op)
         (or (eq op primitive)
             (and (macro-function op)
                  (equal (macroexpand-1 (list op 'state)) (list primitive 'state))))))

  (defun aes-key-last-p (body mix)
    (let ((b (identity-match
              `(let ((s 0) (key 0))
                 (declare (type (unsigned-byte 128) s) (type (unsigned-byte 128) key))
                 (setq s input) (setq key source)
                 (setq s (shift s)) (setq s (sub s))
                 ,@(when mix '((setq s (mix s))))
                 (setq out (dpb (logxor s key) (byte 128 0) out)))
              body '(s key input source shift sub mix out) nil)))
      (and (not (eq b :fail))
           (symbolp (cdr (assoc 'input b))) (symbolp (cdr (assoc 'source b)))
           (not (eq (cdr (assoc 'input b)) (cdr (assoc 'source b))))
           (aes-step-p (cdr (assoc 'shift b)) 'aes-shift-rows)
           (aes-step-p (cdr (assoc 'sub b)) 'aes-sub-bytes)
           (or (not mix) (aes-step-p (cdr (assoc 'mix b)) 'aes-mix-columns)))))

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
              (set-reg file dst (vlanes-le 8 16 (i) (aes-mix-byte s i nil)))))))

  (defun aes-round-kind (insn)
    (let* ((forms (insn-body insn))
           (body (and (null (cdr forms)) (car forms))))
      ;; A leading exception scope can add a trailing status constant.
      (when (and (consp body) (eq (car body) 'block) (= (length body) 4) (eql (fourth body) 0))
        (setq body (third body)))
      (when (and (consp body) (member (car body) '(let set-reg)))
        (or (loop for (kind pattern) in *aes-round-patterns*
                  for b = (identity-match pattern body '(s file dst src i) nil)
                  when (and (not (eq b :fail))
                            (symbolp (cdr (assoc 'file b)))
                            (not (equal (cdr (assoc 'dst b)) (cdr (assoc 'src b)))))
                    return kind)
            (and (aes-key-last-p body t) :round)
            (and (aes-key-last-p body nil) :last)))))

  (defun aes-round-tiles (target model)
    "Priced single-block encryption forms in declaration order. Missing evidence
     of availability, encoded size or cost cannot authorize a tile."
    (let* ((props (find-model model)) (costs (getf props :aes-costs))
           (gate (getf props :requires-key)) (features (getf props :features))
           (out nil))
      (when (and costs (same-name-p target (getf props :family)))
        (dolist (insn (isa-insn-list target))
          (let* ((facts (insn-props insn))
                 (kind (aes-round-kind insn))
                 (row (cdr (assoc kind costs))))
            (when (and row (not (getf facts :absent)) (not (getf facts :unread))
                       (or (null gate) (eq features :all)
                           (and (getf facts gate)
                                (every (lambda (feature) (member feature features :test #'string-equal))
                                       (getf facts gate)))))
              (let* ((name (insn-name insn)) (bytes (isa-insn-bytes target name))
                     (entry (and (keywordp (car row)) (cost-class-entry model (car row))))
                     (price (if entry (list (cost-lat entry) (cost-rtp entry) (cost-uops entry)) row)))
                (when (and bytes (plusp bytes) (= (length price) 3) (every #'numberp price))
                  (push (list kind name bytes (first price) (second price) (third price)) out)))))))
      (nreverse out)))

  (defun aes-counter-kernel (layout round last rounds)
    ;; Build the actual issue sequence. Key-first tiles consume keys 0..Nr-1
    ;; and need a trailing XOR. Key-last tiles consume 1..Nr after whitening.
    (let* ((sequence (append (loop repeat (1- rounds) append round) last))
           (plan (list :round (mapcar #'second round) :last (mapcar #'second last)
                       :key-xor (if (eq (caar round) :key-first) :after :before))))
      (append (list :strategy plan :vectors 1 :data-bytes 32
                    :bytes (+ (getf layout :lane-overhead 0) (loop for x in sequence sum (third x)))
                    :latency (loop for x in sequence sum (fourth x))
                    :rtp (loop for x in sequence sum (fifth x))
                    :uops (+ 2 (loop for x in sequence sum (sixth x))))
              layout)))

  (defun aes-counter-plan (target model &key (rounds 10) (offset 0))
    "A counter-mode plan for one block per lane, with the loop descriptor,
     selected forms, key order, width, entry padding and cycles per block."
    (unless (member rounds '(10 12 14)) (error "invalid round count ~S" rounds))
    (let* ((tiles (aes-round-tiles target model))
           (layout (list* :offset offset (getf (find-model model) :ctr-layout)))
           (kernels nil))
      (dolist (a tiles)
        (dolist (b tiles)
          (cond ((and (eq (car a) :round) (eq (car b) :last))
                 (push (aes-counter-kernel layout (list a) (list b) rounds) kernels))
                ((and (eq (car a) :key-first) (eq (car b) :mix))
                 (push (aes-counter-kernel layout (list a b) (list a) rounds) kernels)))))
      ;; Four state words per block. Each full round uses four 256-word
      ;; tables, the final round a byte substitution. Estimate two operations
      ;; per lookup for the load and combination.
      (let ((loads (* 16 rounds)))
        (push (append (list :strategy :table :gprs 4 :gpr-budget (getf layout :gpr-budget 4)
                            :data-bytes 32 :table-bytes (+ 4096 256) :ops loads
                            :latency (model-prop model :load-use-latency) :rtp 1
                            :bytes (* 4 loads) :uops (* 2 loads)) layout) kernels))
      (setq kernels (nreverse kernels))
      (multiple-value-bind (k pad strategy cost) (choose-loop-plan model kernels)
        (when k
          (list :width k :pad pad :cost cost :rounds rounds
                :counter-bits 128 :counter-order :big :advance k :tail :scalar
                :kernel (find strategy kernels :key (lambda (x) (getf x :strategy)))))))))
