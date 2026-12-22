;;;; effort.lisp - GUEST-PLANS past its budget refuses one instruction; past the clock limit the run fails.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The guest is tests/isel/keyguest.lisp. The check of a searched instruction's variants (AUTO-PAIR-CHECK) is
;;;; replaced by one that counts *PROBE-STEPS* effort steps (nil: without end) and keeps every variant.
(in-package :isel)

(defparameter *probe-steps* 0)

(defun auto-pair-check (isa host entry &key slots files extra-readers fpr-compat addr-slots)
  (declare (ignore isa host slots files extra-readers fpr-compat addr-slots))
  (if *probe-steps*
      (dotimes (i *probe-steps*) (effort-check))
      (loop (effort-check)))
  (list (first entry) (cdr entry) nil nil))

(defun probe (steps budget &optional (limit 600))
  (let ((*probe-steps* steps) (*auto-pair-budget* budget))
    (multiple-value-list (guest-plans 'isa.kyg::kyg (isel-host :x86) :names '(isa.kyg::add) :limit limit))))

;; the search of ADD takes some 260000 steps, under this budget: what passes it is the check's
(let ((r (probe 1000001 1000000)))
  (unless (equal r '(nil ((isa.kyg::add "past the effort budget of 1000000 check steps"))))
    (error "past the budget: ~S" r)))
(let ((r (probe 3 1000000)))
  (unless (and (equal (mapcar #'first (first r)) '(isa.kyg::add)) (cdr (first (first r))) (null (second r)))
    (error "within the budget: ~S" r)))
(format t "effort: the budget cases pass~%")

(probe nil nil 5)
(error "the clock stop returned a result")
