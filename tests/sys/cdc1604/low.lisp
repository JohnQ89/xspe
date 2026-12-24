;;;; low.lisp - CDC 1604 evaluated and lowered to C: runs hello octal core image with Channel 2 + OUT + SLS.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cdc48)

(declaim (type (simple-array u64 (13)) *hello-words*))

(defparameter *hello-words*
  (make-array 13 :element-type 'u64 :initial-contents
    '(#o1000004214000010                ; 00000: ENA 00042 ; ADD 00010
      #o2000001174000010                ; 00001: STA 00011 ; EXF 0, 00010 (TTY BCD)
      #o7420000675000003                ; 00002: EXF 2, 00006 (start ch 2) ; SLJ 00003
      #o7470002175000003                ; 00003: EXF 7, 00021 (ch 2 inactive?) ; SLJ 00003
      #o7400001150100001                ; 00004: EXF 0, 00011 (TTY ASCII) ; ENI 1, 00001
      #o6310001476000005                ; 00005: OUT 1, 00014 ('\n') ; SLS 0, 00005
      #o0000001200000014                ; 00006: BCW FWA=00012, LWA=00014
      #o0000000000000000                ; 00007: unused
      #o0000000000000035                ; 00010: operand (octal 35)
      #o0000000000000000                ; 00011: sum output (becomes octal 77)
      #o3025434346736023                ; 00012: "HELLO, C"
      #o2423600106000452                ; 00013: "DC 1604!"
      #o0000000000000012)))             ; 00014: '\n'

(define-entry main "main" ()
  (power-on 1 0 1)
  (setq *tty-host-echo* 0)
  (dotimes (i 13)
    (core-set-word i (aref *hello-words* i)))
  (let ((steps (cpu-run 1000)))
    (declare (type u32 steps))
    (say 0 "steps " (udec steps)
         " stop " (udec (cdc48-stop *cpu*))
         " P " (udec (ash (cdc48-pc *cpu*) -1))
         " A " (udec (aref (isa.cdc48::cdc48-r *cpu*) 0))
         " sum " (udec (core-word #o11))
         " len " (udec *tty-out-len*))
    (host-write-string "out ")
    (dotimes (i *tty-out-len*) (host-write-char (aref *tty-out* i)))))
