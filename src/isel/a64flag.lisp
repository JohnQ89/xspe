;;;; a64flag.lisp - A64's counts and names for flagfuse.lisp.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isel)

(eval-when (:compile-toplevel :load-toplevel :execute)
  ;; what flagfuse.lisp needs and no description gives yet (HOST-FLAG-MODEL): instruction counts and op names
  (define-isel-host-entry :a64 :flag-costs
    '(:eager ((zf . 2) (z . 2) (sf . 1) (n . 1) (cf . 2) (c . 2) (of . 3) (v . 3)
              (pf . 5) (af . 3) (:default . 3))
      :fused ((:test-self-branch . 1) (:test-and-branch . 2) (:alu-z-branch . 1) (:cmp-branch . 2)
              (:cmp-setcc . 2) (:cmp-cmov . 2) (:hw-carry-extra . 0) (:sw-carry-extra . 2)
              (:const-carry-extra . 0))
      :lazy ((:save-res . 0) (:save-operand . 1) (:exit-store-state . 3) (:reuse-hw-cc . 1))
      :lower (:cmp-s ((32 . subs-w) (64 . subs-x)) :cmp-u ((32 . subs-w) (64 . subs-x)) :cmp-z ((32 . cbz-w) (64 . cbz-x))
              :branch-cc b.cond :test-and tst :setcc cset :cmov csel :sw-carry (add lsr add) :add-plain add :sub-plain sub))))
