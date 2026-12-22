;; SPDX-License-Identifier: GPL-3.0-or-later
;; a body that reads its word whole, in an executor whose word comes in parts and is never put together
(in-package :core)
(defstruct (vc (:conc-name vc-)) (r 0 :type (unsigned-byte 64)))
(defisa vc :width 8 :word 72 :state vc)
(defregs vc (r :width 64))
(definsn vc low "00000001 ----------------------------------------------------------------"
  (set-reg r (logand insn 1)))
(define-executor vc-write vc :parts ((addr 8) (value 64)))
(define-entry main "main" () nil)
