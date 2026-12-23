;;;; iopplans.lisp - the plans of the PS2's two MIPS CPUs (R5900 and R3000A -> x86-64, the auto pair "mipsx86"), searched in parts ahead.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; For rec_iop_ps2 and its search fixture, in place of eeplans.lisp, whose R5900 alone the other tests take. The two
;;;; searches have the names of DEFINE-AUTO-PAIR's own, a guest ISA each.

(in-package :isel)

(defvar *iop-ee-plans* nil "the R5900's plans and refusals: (plans . refusals)")
(defvar *iop-iop-plans* nil "the R3000A's")

(eval-when (:compile-toplevel :load-toplevel :execute)
  (flet ((spec (key what isa parts var)
           (list :key key :what what :isa isa :parts parts :auto t :var var
                 :search (lambda (part parts cache-file)
                           (auto-pair-plans what isa (isel-host :x86) :part part :parts parts :cache-file cache-file)))))
    (when (run-sharded-plans (list (spec "mipsx86" "r5900 -> x86, every instruction" 'isa.mips::r5900 8 '*iop-ee-plans*)
                                   (spec "mipsx86-iop" "r3000a -> x86, every instruction" 'isa.mips::r3000a 2
                                         '*iop-iop-plans*)))
      (let ((isas '(isa.mips::r5900 isa.mips::r3000a)))
        (flet ((both (part) (sort-multi-plans-by-insn
                             isas (loop for isa in isas for r in (list *iop-ee-plans* *iop-iop-plans*)
                                        append (mapcar (lambda (e) (list* (first e) isa (cdr e))) (funcall part r))))))
          (setq *mipsx86-auto* (cons (both #'car) (both #'cdr))))))))
