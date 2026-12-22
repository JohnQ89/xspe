;;;; c60.lisp - CDC 60-bit -> CDC 60-bit: the 6600 and the 865 on themselves, the 6600's code on the 865; every covering checked on random state.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :isel)
(flet ((run-pair (guest host)
         (let ((*sx-state-view* t))
           (let* ((h (c60-host host))
                  (ts (insn-pair-tilings guest h :uwidth t))
                  (proofs (prove-insn-pair guest h ts)))
             (print-pair-tilings guest ts
                                 :header (format nil "~(~A -> ~A~): ~D ~(~A~) tiles (prices: the 6600's unit times)"
                                                 guest host (length (c60-tiles host)) host)
                                 :verify-fn (lambda (name plan dest traps samples)
                                              (verify-insn-pair guest h name plan dest traps samples
                                                               :files (operand-files guest)
                                                               :slots (guest-slots guest)))
                                 :prove-fn (lambda (name) (second (find name proofs :key #'first)))
                                 :traps-p nil
                                 :samples 50
                                 :summary-label "instructions with results (X, A or B registers, or a store)"
                                 :others-fn (lambda (others)
                                              (format t "~D others: no results to cover~{ ~(~A~)~}~%"
                                                      (length others) (mapcar #'insn-name others))))
             (print-no-trap-report (format nil "~(~A -> ~A~)" guest host) proofs)))))
  (run-pair 'isa.cdc60::cdc6600 'isa.cdc60::cdc6600)
  (run-pair 'isa.cdc60::cyber865 'isa.cdc60::cyber865)
  (run-pair 'isa.cdc60::cdc6600 'isa.cdc60::cyber865))

;; the gate on a plan of two results (PROVE-GATE-TILINGS): SA-AK given SA-BK's plan is refuted, and the instruction is
;; covered again on a host with neither tile of that plan, where SA-BK itself has another plan or none
(let* ((*sx-state-view* t) (*print-pretty* nil) (guest 'isa.cdc60::cdc6600) (host (c60-host guest)) (asked nil))
  (flet ((tiling (name h) (first (insn-pair-tilings guest h :uwidth t :names (list name)))))
    (let* ((ak (tiling 'isa.cdc60::sa-ak host)) (bk (tiling 'isa.cdc60::sa-bk host)) (ops (plan-tile-ops (third bk))))
      (multiple-value-bind (gated rows)
          (prove-gate-tilings guest host (list (list* (first ak) (second bk) (third bk) (cdddr ak)))
                              :recover (lambda (names h) (setq asked h) (list (tiling (first names) h))))
        (format t "gate: sa-ak with sa-bk's plan of two results, tiles~{ ~(~S~)~}:~{ ~(~A~)~}; its plan now, tiles~{ ~(~S~)~}~%"
                ops (mapcar #'caadr rows) (plan-tile-ops (third (first gated))))
        (let ((again (plan-tile-ops (third (tiling 'isa.cdc60::sa-bk asked)))))
          (format t "  sa-bk on the host the gate asked: ~:[no plan~;tiles~:*~{ ~(~S~)~}~]~%" again)
          (when (or (null ops) (intersection ops again :test #'equal))
            (error "isel_c60 FAILED: the gate left out ~S, and the cover took ~S again" ops again)))))))
