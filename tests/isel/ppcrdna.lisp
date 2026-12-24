;;;; ppcrdna.lisp - PowerPC onto RDNA's scalar lanes, searched: no pair-specific code
;; SPDX-License-Identifier: GPL-3.0-or-later
;;
;; A 64-bit or 128-bit guest onto a host of 32-bit words. Each instruction is here for one thing the generic
;; front, splitter or host view must do; a plan in this list is proved by SAT and checked on samples.

(in-package :isel)

(let ((isa (find-symbol "PPU" :isa.ppc)))
  (multiple-value-bind (plans refusals)
      (guest-plans isa (isel-host :rdna-scalar)
                   :names (mapcar (lambda (n) (find-symbol n :isa.ppc))
                                  '(;; a register of another file as its limbs, read and written
                                    "VXOR" "VADDUWM" "FMR" "FABS"
                                    ;; a comparison of values wider than the destination
                                    "VCMPEQUW" "VCMPGTUB"
                                    ;; signed orderings of narrow and of whole words
                                    "VCMPGTSH" "VMAXSH" "VCMPGTSW"
                                    ;; a constant right shift of a limb
                                    "VADDUBM"
                                    ;; a sum of an inverted word; a sign extension
                                    "SUBF" "NEG" "EXTSB")))
    (dolist (n '("VXOR" "VADDUWM" "FMR" "FABS" "VCMPEQUW" "VCMPGTUB" "VCMPGTSH" "VMAXSH" "VCMPGTSW" "VADDUBM"
                 "SUBF" "NEG" "EXTSB"))
      (let* ((s (find-symbol n :isa.ppc))
             (planned (assoc s plans))
             (refused (assoc s refusals)))
        (format t "~A ~A~%" n (cond ((and planned refused) "partial") (planned "whole") (t "none")))))))
