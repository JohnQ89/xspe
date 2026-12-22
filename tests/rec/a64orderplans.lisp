;;;; a64orderplans.lisp - rec_a64_order's plans: those of the instructions its programs have (as a64plans.lisp's).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isel)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (let ((names (mapcar (lambda (n) (intern n :isa.a64))
                       '("ADD-ADDSUB-IMM-32" "ADD-ADDSUB-IMM-64" "SUB-ADDSUB-IMM-32" "SUBS-ADDSUB-SHIFT-32" "EOR-LOG-SHIFT-32"
                         "MOVZ-32" "B-COND" "CBZ-32" "CBNZ-32" "LDR-32-UIMM" "LDR-32-REG" "LDAR-32" "STLR-32" "STR-32-UIMM" "STR-32-POST")))
        (what "a64 -> x86-64, rec_a64_order's instructions"))
    (run-sharded-plans
     (list (list :key "a64x86" :what what :isa 'isa.a64::a64 :parts 1 :auto t
                 :var '*a64x86-auto*
                 :search (lambda (part parts cache-file)
                           (auto-pair-plans what 'isa.a64::a64 (isel-host :x86)
                                            :part part :parts parts :names names
                                            :cache-file cache-file)))))))
