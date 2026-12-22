;; SPDX-License-Identifier: GPL-3.0-or-later
;; a field across two parts of the word: no part holds it
(in-package :core)
(defstruct (vc (:conc-name vc-)) (r 0 :type (unsigned-byte 64)))
(defisa vc :width 8 :word 72 :state vc)
(defregs vc (r :width 64))
(definsn vc mid "00000001 ------------------------ mid:16 ------------------------"
  (set-reg r mid))
(define-executor vc-write vc :parts ((addr 8) (top 32) (value 32)))
(define-entry main "main" () nil)
