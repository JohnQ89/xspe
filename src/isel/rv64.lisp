;;;; rv64.lisp - RV64 as an isel host: automatic DEFINSN tiles via host.lisp.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :isel)
(eval-when (:compile-toplevel :load-toplevel :execute)
  (let ((tbl (merge-host-entries :rv64
               (insn-host 'isa.rv64::rv64
                          :memory '(:order :le :read le-mem :write le-store :address-width 64)))))
    (register-host-memory-ops tbl)
    (setq *isel-hosts* (cons (cons :rv64 tbl) (remove :rv64 *isel-hosts* :key #'car))))

  ;; what flagfuse.lisp needs and no description gives yet (HOST-FLAG-MODEL): instruction counts and op names
  (define-isel-host-entry :rv64 :flag-costs
    '(:eager ((zf . 2) (z . 2) (sf . 1) (n . 1) (cf . 2) (c . 2) (of . 4) (v . 4)
              (pf . 6) (af . 3) (:default . 3))
      :fused ((:test-self-branch . 1) (:test-and-branch . 2) (:alu-z-branch . 1) (:cmp-branch . 1)
              (:cmp-setcc . 1) (:cmp-cmov . 3) (:hw-carry-extra . 2) (:sw-carry-extra . 2)
              (:const-carry-extra . 0))
      :lazy ((:save-res . 0) (:save-operand . 1) (:exit-store-state . 3) (:reuse-hw-cc . 1))
      :lower (:cmp-s ((64 . blt)) :cmp-u ((64 . bltu)) :cmp-z ((64 . beq-x0)) :branch-cc bcc :test-and and :setcc sltu
              :cmov bcc+mv :sw-carry (add sltu add) :add-plain add :sub-plain sub))))
