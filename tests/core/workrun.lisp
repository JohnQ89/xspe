;;;; workrun.lisp - an error in WITH-RUN-ERRORS ends the run, though the map gives a failed item a result of its own.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(defun run-items (fn)
  (worker-map fn '(1 2 3) :what "the map" :failed (lambda (i message) (declare (ignorable message)) (list :failed i))))

;; out of WITH-RUN-ERRORS, before it and after it in the same item, and in the item after: the item's error
(format t "~S~%" (run-items (lambda (i)
                              (let ((r (with-run-errors (* i i))))
                                (when (= i 2) (error "no plan"))
                                r))))
;; in it: the map's
(format t "~S~%" (run-items (lambda (i)
                              (when (= i 1) (error "no plan"))
                              (with-run-errors (when (= i 2) (error "the disk is full")))
                              i)))
