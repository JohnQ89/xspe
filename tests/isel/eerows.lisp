;;;; eerows.lisp - a partial row of an auto pair never takes a whole hand row's place in MIPS-REC-ROWS.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The auto pair of the R5900 is replaced by one of a single row for ADDU: the hand pair's own variant
;;;; with one more guard (rs = 0), at the hand row's cost. Its plans do not say that the other cases are
;;;; dropped; its refusals do ("partial: "). With that refusal the hand row stays, as the general case
;;;; would else go to the interpreter; with none the auto row (as cheap) is taken.

(in-package :isel)

(let* ((isa 'isa.mips::r5900)
       (hand (find 'isa.mips::addu (mips-rec-variants :x86 isa) :key #'first))
       (v (find-if (lambda (v) (third v)) (second hand)))
       (partial (list (first v) (cons '(= isa.mips::rs 0) (second v)) (third v) nil)))
  (flet ((taken-p (refusals)
           (let ((*auto-pairs* (list (list isa :x86 (lambda () (list (list 'isa.mips::addu partial)))
                                           "eerows" (lambda () refusals)))))
             (eq (fourth (find 'isa.mips::addu (mips-rec-rows :x86 isa) :key #'first)) :auto))))
    (format t "addu, the auto row partial: ~:[the hand row kept~;the auto row taken~]~%"
            (taken-p '((isa.mips::addu "partial: no covering of one of its cases"))))
    (format t "addu, the auto row whole: ~:[the hand row kept~;the auto row taken~]~%" (taken-p nil))))
