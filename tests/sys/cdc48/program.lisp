;;;; program.lisp - the 1604 and 3000 series' program: its options, files, ends and report.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :run)

(note-options 'sys.cdc48.main::*opt-org* 'sys.cdc48.main::*opt-start* 'sys.cdc48.main::*opt-bank* 'sys.cdc48.main::*opt-keys*
              'sys.cdc48.main::*opt-input* 'sys.cdc48.main::*opt-cards* 'sys.cdc48.main::*opt-dump*)
(defun wide (&rest words) (format nil "~{~V,'0O ~}" (loop for w in words append (list sys.cdc48:+octal-digits+ w))))

;; a stop at once: SLS 0 to its own address; and a jump to itself
(defconstant +stop+ (if (= sys.cdc48:+word-bits+ 24) #o76000000 #o7600000076000000))
(defconstant +spin+ (if (= sys.cdc48:+word-bits+ 24) #o01000000 #o7500000075000000))
(put "stop" (format nil "* a stop~%~A 1 22 * 7 7~%333" (wide +stop+)))
(put "stop5" (wide (if (= sys.cdc48:+word-bits+ 24) #o76000005 #o7600000576000005))) ; P is 5 after it
(put "spin" (wide +spin+))
(put "long" (format nil "~V,'0D" (+ sys.cdc48:+octal-digits+ 1) 0))
(put "origins" (format nil "@20 5 6 @~O 7" (- sys.cdc48:+mwords+ 1)))
(put "past" (format nil "@~O 7" sys.cdc48:+mwords+))
(put "past-alone" (format nil "@~O" sys.cdc48:+mwords+))
(put "none" "")
(put "tape" "ab")
(put "tape1025" (make-string 1025 :initial-element #\a))

(program "--dump" "0" "stop")
(program "--insns" "3" "spin")
(program "--insns" "100001" "spin")
(program "--org" "64" "--dump" "64" "stop5")
(program "--start" "2" "--insns" "1" "--keys" "9" "stop")
(program "--dump" "16" "--insns" "1" "origins")
(program "--dump" (format nil "~D" (- sys.cdc48:+mwords+ 2)) "--insns" "1" "origins")
(dolist (image '("long" "past" "past-alone" "none" "no-such")) (program "--insns" "1" image))
(dolist (tape '("tape" "none" "tape1025" "no-such"))
  (program "--input" tape "--insns" "1" "spin")
  (format t "tape ~D~%" sys.cdc48:*pt-in-len*))
(when (sys.cdc48:machine-fact :cards)
  (dolist (deck '("tape" "tape1025" "no-such"))
    (program "--cards" deck "--insns" "1" "spin")
    (format t "cards ~D~%" sys.cdc48::*card-in-len*))
  (program "--bank" "5" "--insns" "1" "spin"))

;; an instruction refused is a fault, even beside a stop (no instruction of these machines is refused today: by hand)
(program "--insns" "2" "spin")
(let ((c sys.cdc48:*cpu*))
  (loop for (exc stop pc) in '((0 0 0) (0 1 #o54321) (1 0 #o54321) (1 1 #o54321)) do
    (setf (isa.cdc48:cdc48-exc c) exc (isa.cdc48:cdc48-refused c) 2 (isa.cdc48:cdc48-stop c) stop (isa.cdc48:cdc48-pc c) pc)
    (setq *opt-insns* (+ (machine-insns) 3))
    (let ((r (machine-run 0)))
      (format t "exc ~D stop ~D: ~A insns ~D~%" exc stop
              (cond ((= r +run-fault+) "fault") ((= r +run-exit+) "exit") ((= r +run-go+) "go")) (machine-insns))))
  ;; every digit of the registers' line
  (setf (aref (isa.cdc48::cdc48-r c) 0) #o1234567076543210 (aref (isa.cdc48::cdc48-r c) 1) #o7654321001234567
        (isa.cdc48:cdc48-ob c) 5 (isa.cdc48:cdc48-ib c) 6 (isa.cdc48:cdc48-reloc c) 1)
  (loop for i from 1 to 6 do (setf (aref (isa.cdc48:cdc48-b c) i) (+ #o12340 i)))
  (machine-status)
  (format t "peek ~X ~X~%" (machine-peek 0) (machine-peek sys.cdc48:+mwords+)))
