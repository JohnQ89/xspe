;;;; keyplans.lisp - the kyg guest's plans on x86-64, each instruction kept apart (KEYED-PLANS).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Prints which instructions this run searched and how many it took from the search cache, then each
;;;; instruction's plans: tests/isel/keyplans.cmake runs it after each edit of tests/isel/keyguest.lisp.

(in-package :isel)

(let* ((r (auto-pair-plans "kyg -> x86, every instruction" 'isa.kyg::kyg (isel-host :x86)))
       (*print-pretty* nil))
  (format t "searched:~{ ~(~A~)~}; kept: ~D~%" (reverse *keyed-plans-searched*) *keyed-plans-kept*)
  (dolist (e (car r)) (format t "plan ~(~A~): ~(~S~)~%" (first e) (cdr e)))
  (dolist (e (cdr r)) (format t "refused ~(~A~): ~A~%" (first e) (second e))))
