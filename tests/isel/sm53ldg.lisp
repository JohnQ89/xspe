;;;; sm53ldg.lisp - SM53 LDG/LDG.E global-memory load tiling, SAT proof, and SPIR-V translation (isel_sm53ldg).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Verifies that SM53 LDG (32-bit and 64-bit .E, subword and 32/64/128-bit) proves against :grv-gpu-spv
;;;; via SAT, translates via DEFINE-SPV-TRANSLATOR setting WIN-USED=1, leaves WIN-USED=0 when unused, and
;;;; keeps STG/STG.E refused with reason 5.

(in-package :isel)

;; 1. SAT proof of all SM53 LDG variants onto :grv-gpu-spv
(let* ((isa 'isa.nvsass::sm53)
       (host (isel-host :grv-gpu-spv))
       (tilings (guest-search isa host :names '(isa.nvsass::ldg) :combine isa.nvsass::*sm53-modifier-sets*))
       (rows (prove-guest-tilings isa host tilings)))
  (dolist (row rows)
    (format t "prove ~A: ~A~%" (first row) (car (second row)))))

(define-spv-translator sm53ldg :isa isa.nvsass::sm53 :hosts (:spv-float)
  :decode isa.nvsass::sm53-decode :guard isa.nvsass::sm53-guard :skip isa.nvsass::sm53-sched-p
  :combine isa.nvsass::*sm53-modifier-sets*
  :arrays ((isa.nvsass::*sm53-cb* :bank-words 16384 :set 1 :storage 2 :banks 18))
  :names (isa.nvsass::exit
          isa.nvsass::mov32i isa.nvsass::mov-r
          isa.nvsass::ldg isa.nvsass::stg))

(let ((x (make-sm53ldg-xl)))
  (flet ((run-case (name items)
           (multiple-value-bind (words labels) (isa.nvsass:sm53-program items)
             (declare (ignore labels))
             (let ((n (length words)))
               (dotimes (i n) (setf (aref (sm53ldg-code x) i) (aref words i)))
               (let ((m (sm53ldg-translate x n 0 1)))
                 (format t "~A: ok=~D why=~D win=~D words>0=~D~%"
                         name (if (and (= (sm53ldg-why x) 0) (> m 0)) 1 0)
                         (sm53ldg-why x) (sm53ldg-win-used x) (if (> m 0) 1 0)))))))
    (run-case "ldg-e-32"
              '((ldg :rd 13 :ra 12 :offset 12 :size 4 :e 1)
                (exit)))
    (run-case "ldg-e-64"
              '((ldg :rd 14 :ra 12 :offset 16 :size 5 :e 1)
                (exit)))
    (run-case "ldg-e-128"
              '((ldg :rd 4 :ra 12 :offset -16 :size 6 :e 1)
                (exit)))
    (run-case "ldg-e-u8"
              '((ldg :rd 5 :ra 12 :offset 3 :size 0 :e 1)
                (exit)))
    (run-case "ldg-e-s8"
              '((ldg :rd 5 :ra 12 :offset 3 :size 1 :e 1)
                (exit)))
    (run-case "ldg-e-u16"
              '((ldg :rd 5 :ra 12 :offset 2 :size 2 :e 1)
                (exit)))
    (run-case "ldg-e-s16"
              '((ldg :rd 5 :ra 12 :offset 2 :size 3 :e 1)
                (exit)))
    (run-case "ldg-32"
              '((ldg :rd 6 :ra 12 :offset 8 :size 4 :e 0)
                (exit)))
    (run-case "ldg-ra-rz"
              '((ldg :rd 7 :ra 255 :offset 16 :size 4 :e 0)
                (exit)))
    (run-case "ldg-rd-rz"
              '((ldg :rd 255 :ra 12 :offset 0 :size 4 :e 1)
                (exit)))
    (run-case "no-ldg"
              '((mov32i :rd 1 :imm32 42)
                (exit)))
    (run-case "stg-e-refused"
              '((stg :rd 4 :ra 12 :offset 0 :size 4 :e 1)
                (exit)))))
