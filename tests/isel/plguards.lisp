;;;; plguards.lisp - a plan's conditions (PLAN-STATIC-GUARDS) stand once each, and a shared subplan does not multiply them.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isel)

(let* ((*print-pretty* nil)
       (one (list :static '(= a 0) '(:leaf x) nil))
       (twice (list :op 'add nil nil one one))
       (deep one)
       (under (list :static '(= b 0) twice
                    (list :static '(= a 0) nil one)))
       (show (lambda (name plan)
               (format t "~(~A~): ~(~S~)~%" name (plan-static-guards plan)))))
  ;; 2^40 ways down to ONE, 41 nodes
  (dotimes (i 40) (setq deep (list :op 'add nil nil deep deep)))
  (funcall show 'one one)
  (funcall show 'twice twice)
  (funcall show 'deep deep)
  (funcall show 'under under))
