;;;; keystop.lisp - the kyg guest's plans searched by a run that stops once its workers have them (KEEP-PLANS).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; tests/isel/keyplans.cmake runs it twice: the first run searches and is an error before KEYED-PLANS has the
;;;; plans; the second finds each instruction's in the search cache and searches none. It prints what
;;;; tests/isel/keyplans.lisp does.

(in-package :isel)

(let* ((isa 'isa.kyg::kyg)
       (r (keyed-plans (insn-part-names isa 0 1 nil)
                       (lambda (n) (format nil "~A/stop-~(~A~).lisp" (%setting "search-cache") n))
                       (lambda (todo)
                         (error "the run stops, with the plans of ~D instructions found"
                                (length (guest-plans isa (isel-host :x86) :names todo))))))
       (*print-pretty* nil))
  (format t "searched:~{ ~(~A~)~}; kept: ~D~%" (reverse *keyed-plans-searched*) *keyed-plans-kept*)
  (dolist (e (car r)) (format t "plan ~(~A~): ~(~S~)~%" (first e) (cdr e)))
  (dolist (e (cdr r)) (format t "refused ~(~A~): ~A~%" (first e) (second e))))
