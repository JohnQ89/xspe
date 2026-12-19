;;;; Independent counter blocks, ten rounds. These are modeled costs, not timings.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :core)

;; A fixed-size encoding fixture for the two-operation round sequence.
(defisa round-form :width 32 :insn-bytes 4)
(defisa unsized-form :width 32)
(defvar *round-bytes* (loop-lane-bytes 'round-form '((round) (mix))))
(unless (and (= 8 *round-bytes*) (null (loop-lane-bytes 'unsized-form '((round)))))
  (error "lane encoding size"))

(defun table-kernel (model)
  ;; Four 256-word tables. Four state words per lane, eight scratch-free registers.
  (list :strategy :table :ops 160 :latency (model-prop model :load-use-latency)
        :rtp 1 :gprs 4 :gpr-budget 8 :table-bytes 4096 :data-bytes 32
        :bytes 640 :uops 320 :branch-bytes 2))

(defun round-kernel (entry)
  ;; A 128-bit state per lane. Reserve four registers for counters, keys and scratch.
  (list :strategy :rounds :ops 10 :latency (cost-lat entry) :rtp (cost-rtp entry)
        :vectors 1 :vector-budget 12 :bytes 56 :uops 12 :data-bytes 32
        :fixed-bytes 30 :branch-bytes 2))

(defun paired-kernel ()
  ;; Candidate assumes two dependent operations per round, one issued per cycle.
  ;; Reserve twelve registers for the key schedule and counter generation.
  (list :strategy :paired :ops 20 :latency 2 :rtp 1 :vectors 1 :vector-budget 20
        :bytes (* 10 *round-bytes*) :uops 20 :data-bytes 32 :branch-bytes 4 :pad-step 4))

(defun check-counter (model hardware references)
  (let* ((table (table-kernel model))
         (kernels (if hardware (list table hardware) (list table))))
    (multiple-value-bind (k pad strategy cost) (choose-loop-plan model kernels)
      (let ((winner (if (eq strategy :table) table hardware)))
        (unless (and k (eq winner (or hardware table))
                     (= cost (loop-width-cost model winner k pad)))
          (error "illegal plan ~S" model))
        ;; Reprice each reference width with its own best alignment.
        (dolist (width references)
          (dotimes (p (max 1 (model-prop model :branch-align-window)))
            (let ((other (loop-width-cost model winner width p)))
              (unless (and other (<= cost other)) (error "reference ~S ~S" model width)))))
        (format t "~S ~S k=~D pad=~D cycles-per-1024=~D~%" model strategy k pad (round (* cost 1024)))))))

(dolist (model '(:znver4 :znver5 :skl :core2))
  (let ((entry (cost-class-entry model :aes)))
    (check-counter model (and entry (round-kernel entry)) (if entry '(3 4 6 8) '(1)))))
(dolist (model '(:a57 :a78c :g4))
  (check-counter model (paired-kernel) '(3 5 6 12)))

(let ((kernel (round-kernel (cost-class-entry :skl :aes))))
  ;; End exactly on the window, straddle it, then start at the boundary.
  (unless (and (= (loop-width-cost :skl kernel 8 0) (loop-width-cost :skl kernel 8 1))
               (= 2 (* 8 (- (loop-width-cost :skl kernel 8) (loop-width-cost :skl kernel 8 2))))
               (null (loop-width-cost :skl kernel 16)))
    (error "backedge or vector register accounting")))

(let ((table (table-kernel :core2)))
  (unless (and (null (loop-width-cost :core2 table 4))
               (< (loop-width-cost :core2 table 2)
                  (loop-width-cost :core2 (list* :table-bytes 32768 table) 2)))
    (error "table footprint or register budget")))

;; The same table on a constrained model makes two private lanes overflow.
(defmodel tight :family example :cache-line 32 :l1d-size 4128 :refill-cycles 32
  :taken-branch-penalty 1 :loop-buffer-size 4 :dispatch 1)
(let ((kernel '(:strategy :lookup :table-bytes 4096 :data-bytes 32 :latency 1 :rtp 1
                :branch-bytes 2 :bytes 16)))
  (unless (and (= 1 (choose-loop-plan :tight (list kernel)))
               (= 16 (choose-loop-plan :tight (list (list* :table-bytes 0 kernel))))
               (= 2 (loop-width-cost :tight (list* :uops 3 kernel) 1))
               (= 7 (loop-width-cost :tight (list* :uops 4 kernel) 1)))
    (error "table pressure or loop replay")))

(defmodel narrow :family example :cache-line 64 :l1i-size 128 :load-use-latency 4
  :uop-cache-size 8 :dispatch 2 :mispredict 12)
(let ((kernel '(:strategy :plain :latency 4 :rtp 1 :bytes 32 :uops 2)))
  (unless (and (= 1 (loop-width-cost :narrow kernel 4))
               (= 2 (loop-width-cost :narrow (list* :bytes 33 kernel) 4))
               (= 1.5 (loop-width-cost :narrow (list* :uops 3 kernel) 4))
               (= 7 (loop-width-cost :narrow (list* :branch-bytes 2 :mispredict-rate 0.25 kernel) 1))
               (= 4 (choose-loop-plan :narrow (list kernel)))
               (null (choose-loop-plan :narrow (list (list* :vectors 1 kernel)))))
    (error "capacity, recovery or infeasible plan")))
