;;;; winhdr_run.lisp - execute tests/xcc/winhdr.c's check_winhdr() in the cbc evaluator
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :isa.cbc)

(defconstant +stack+ #x80000)
(defconstant +stop+ #x8000)

(defvar *cpu* (make-cbc))
(declaim (type cbc *cpu*))

(define-entry main "main" ()
  (let ((cpu *cpu*))
    (dotimes (i (length *cc-image*))
      (cbc-store 64 (+ +cc-base+ (* 8 i)) (aref *cc-image* i)))
    (cbc-store 64 +stop+ #x3F00000000000000)
    (setf (aref (cbc-r cpu) 254) +stop+
          (aref (cbc-r cpu) 255) +stack+
          (cbc-exc cpu) 0
          (cbc-pc cpu) +cc-check-winhdr+)
    (cbc-run cpu 200000)
    (if (and (= (cbc-pc cpu) +stop+) (= (aref (cbc-r cpu) 255) +stack+) (= (aref (cbc-r cpu) 0) 0))
        (progn (host-write-string "winhdr-ok") (host-newline))
        (progn (host-write-string "FAIL r0=")
               (host-write-dec (aref (cbc-r cpu) 0))
               (host-write-string " exc=")
               (host-write-dec (cbc-exc cpu))
               (host-newline)))))

(main)
