;;;; searchcache.lisp - PAIR-SEARCH through the build's search cache (tests/isel/searchcache.cmake runs it).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A toy search, counted: the first evaluation with an empty cache searches and keeps the plans, the
;;;; next one reads them back without searching; the plans read back are the same tree, a list they hold
;;;; twice still one list. searchcache-table.lisp and searchcache-symbol.lisp, loaded after it, give plans
;;;; that do not read back as they print.
(in-package :isel)
(defvar *searched* 0)
(defun toy-plans ()
  (incf *searched*)
  (let ((shared (list :op 'isel::cover 1)))
    (list (list 'core::wrap shared shared (vector 1 2) "text" 0.5 -5))))
(let ((p (pair-search "toy" #'toy-plans)))
  (format t "toy: searched ~D; the plans ~:[differ~;the same~]; a list held twice ~:[two lists~;one list~]~%"
          *searched* (let ((*searched* 0)) (same-plans-p p (toy-plans))) (eq (second (first p)) (third (first p)))))

;; SAME-PLANS-P walks a list in one call, whatever its length, and sees where one of two ends
(let* ((long (loop for i from 0 below 40000 collect i)) (rest (cdr long)))
  (unless (and (same-plans-p long (copy-list long)) (not (same-plans-p long (append long '(0))))
               (not (same-plans-p (append long '(0)) long)) (not (same-plans-p long (cons 1 rest))))
    (error "SAME-PLANS-P on lists of 40000")))

;; The mixed search compares whole cases. A lower price under a different
;; guard or for fewer writes must never displace a covered variant.
(defun check-plan-choice ()
  (let* ((old '(10 (guard) (((:gpr r) :leaf a)) ((flag . 1))))
         (tie '(10 (guard) (((:gpr r) :leaf b)) ((flag . 1))))
         (winner '(7 (guard) (((:gpr r) :leaf c)) ((flag . 1))))
         (bad '(3 (guard) (((:gpr r) :leaf d)) ((flag . 1))))
         (narrow '(1 (extra guard) (((:gpr r) :leaf e)) ((flag . 1))))
         (other '(2 (guard) (((:gpr s) :leaf f)) ((flag . 1))))
         (tried nil))
    (flet ((proof (v)
             (push (car v) tried)
             (if (eq v bad) '(:refuted) '(:proved))))
      (unless (and (eq old (best-proved-variant old (list tie narrow other) #'proof))
                   (null tried)
                   (eq winner (best-proved-variant old (list winner bad) #'proof))
                   (equal tried '(7 3))
                   (null (best-proved-variant nil (list bad) #'proof)))
        (error "bad plan selection or proof order ~S" tried)))))
(check-plan-choice)
