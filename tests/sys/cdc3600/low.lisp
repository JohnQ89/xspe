;;;; low.lisp - CDC 3600 evaluated and lowered to C: runs multi-bank program across Banks 0, 1 and 2
;;;;            exercising OB switching, arithmetic, 18-bit Channel 2 console output and SLS halt.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cdc48)

(declaim (type (simple-array u64 (10)) *bank0-words*))

(defparameter *bank0-words*
  (make-array 10 :element-type 'u64 :initial-contents
    '(#o7400005112000010                ; 00000: EXF 0, 00051 (OB=1) ; LDA 00010 (Bank 1: 0123)
      #o7400005214000010                ; 00001: EXF 0, 00052 (OB=2) ; ADD 00010 (Bank 2: 0234 -> A=0357)
      #o7400005120000011                ; 00002: EXF 0, 00051 (OB=1) ; STA 00011 (Bank 1: store 0357)
      #o7400005074000010                ; 00003: EXF 0, 00050 (OB=0) ; EXF 0, 00010 (TTY BCD)
      #o7420001075000005                ; 00004: EXF 2, 00010 (ch 2) ; SLJ 00005
      #o7470002175000005                ; 00005: EXF 7, 00021 (ch 2 idle?) ; SLJ 00005
      #o7400001150100001                ; 00006: EXF 0, 00011 (TTY ASCII) ; ENI 1, 00001
      #o6310001176000007                ; 00007: OUT 1, 00011 ('\n') ; SLS 0, 00007
      #o0010002000100022                ; 00010: 18-bit BCW FWA=100020 (Bank 1), LWA=100022
      #o0000000000000012)))             ; 00011: '\n'

(define-entry main "main" ()
  (power-on 1 0 1 0)
  (setq *tty-host-echo* 0)
  (dotimes (i 10)
    (core-set-word i (aref *bank0-words* i)))
  ;; Bank 1 data & BCD message
  (core-set-word #o100010 #o0000000000000123)
  (core-set-word #o100011 #o0000000000000000)
  (core-set-word #o100020 #o3025434346736023) ; "HELLO, C"
  (core-set-word #o100021 #o2423600306000052) ; "DC 3600!"
  ;; Bank 2 data
  (core-set-word #o200010 #o0000000000000234)
  (let ((steps (cpu-run 1000)))
    (declare (type u32 steps))
    (say 0 "steps " (udec steps)
         " stop " (udec (cdc48-stop *cpu*))
         " IB " (udec (cdc48-ib *cpu*))
         " OB " (udec (cdc48-ob *cpu*))
         " P " (udec (ash (cdc48-pc *cpu*) -1))
         " A " (udec (aref (isa.cdc48::cdc48-r *cpu*) 0))
         " bank1sum " (udec (core-word #o100011))
         " len " (udec *tty-out-len*))
    (host-write-string "out ")
    (dotimes (i *tty-out-len*) (host-write-char (aref *tty-out* i)))))
