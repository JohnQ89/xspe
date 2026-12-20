;;;; eeplans.lisp - the R5900 tests' plans (R5900 -> x86-64, the auto pair "mipsx86"), searched in parts ahead.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Loaded right after the pair (XSPE_ISEL_MIPSX86) by isel_r5900x86, rec_r5900_ps2 and rec_bytes_r5900, and by
;;;; their search fixtures (tests/rec/tests.cmake), one part of the auto pair's search each, as vuplans.lisp is for
;;;; the VU: a test finds the parts' plans in the search cache under the same %input-digest keys.

(in-package :isel)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (when (run-sharded-plans
         (list (list :key "mipsx86" :what "r5900 -> x86, every instruction" :isa 'isa.mips::r5900 :parts 8 :auto t
                     :var '*mipsx86-auto*
                     :search (lambda (part parts cache-file)
                               (auto-pair-plans "r5900 -> x86, every instruction" 'isa.mips::r5900 (isel-host :x86)
                                                :part part :parts parts :cache-file cache-file)))))
    ;; multi-guest *MIPSX86-AUTO* tags each entry with its ISA (autopair.lisp, DEFINE-AUTO-PAIR :guests)
    (setq *mipsx86-auto*
          (cons (mapcar (lambda (e) (list* (first e) 'isa.mips::r5900 (cdr e))) (car *mipsx86-auto*))
                (mapcar (lambda (e) (list (first e) 'isa.mips::r5900 (second e))) (cdr *mipsx86-auto*))))))
