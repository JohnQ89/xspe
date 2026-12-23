;;;; workjobs.lisp - a map beside a jobserver (tests/core/workjobs.sh, ctil --workers 4). ctil --set case=NAME says which.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; count: each result is how many items its worker had taken by then: 1 to 12 in order when one worker took them all.
;;;; first: the same, but the worker that takes item 0 fails with it, and the map goes on without that one.
;;;; fail: item 3 fails while three others never end, and ctil stops their workers.
;;;; limit: item 2 never ends, and has a limit of 1 second. ever: no item ends, and each says on stderr that it began.

(in-package :core)

(defvar *taken* 0)
(defun busy (n) (let ((x 1)) (dotimes (i n x) (setf x (logand (+ (* x 5) 3) #xffff)))))
(defun taken (i) (busy 60000) (values (incf *taken*) i))
(defun refused (i message) (declare (ignore message)) (list :refused i))
(let ((case (%setting "case")))
  (flet ((is (name) (string= case name)))
    (format t "~{~S~^ ~}~%"
            (cond ((is "count") (worker-map #'taken (loop for i below 12 collect i)))
                  ((is "first") (worker-map (lambda (i) (if (= i 0) (error "no plan") (taken i))) (loop for i below 12 collect i)
                                            :failed #'refused))
                  ((is "fail") (worker-map (lambda (i) (when (= i 3) (error "no plan for ~D" i)) (loop)) '(0 1 2 3)
                                           :what "the test's search"))
                  ((is "limit") (worker-map (lambda (i) (loop while (= i 2)) i) '(0 1 2 3) :limit 1 :failed #'refused))
                  ((is "ever") (worker-map (lambda (i) (%say (format nil "began ~D" i)) (loop))
                                           '(0 1 2 3) :what "the test's search"))))))
