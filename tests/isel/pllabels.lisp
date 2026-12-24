;;;; pllabels.lisp - a tiles file and a plan file have the same bytes from 1 worker and from 2 (issue 3969).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; In ctil alone two items of a WORKER-MAP may hold one list, a constant of the code for one; what two workers send back
;;;; shares none. The files are printed with labels for what they hold twice, and a search is kept under the bytes of the
;;;; files it read. FTOI32's plan takes tiles of two such items.
(in-package :isel)

(defun printed-by (workers printer)
  "what PRINTER prints, with the x86-64 tiles made again in WORKERS workers"
  (let ((*workers* workers) (*x86-tiles* nil) (*x86-scalar-tiles* nil))
    (with-output-to-string (*standard-output*) (funcall printer))))

(defun check-labels (what printer)
  (let ((one (printed-by 1 printer)) (two (printed-by 2 printer)))
    (format t "~A: ~:[no label~;labels~], from 1 worker and from 2 ~:[other bytes~;the same bytes~]~%"
            what (search "#1=" one) (string= one two))))

(check-labels "the x86-64 tiles" #'dump-x86-tiles)
;; the part of the pair's plans that has FTOI32: few others
(let ((dumper (second (find "cbcx86" *pair-plans* :key #'first :test #'string=))) (parts 256))
  (check-labels "the plan of FTOI32" (lambda () (funcall dumper (mod (core::rtti-name-hash "ftoi32") parts) parts))))
