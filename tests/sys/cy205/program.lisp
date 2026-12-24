;;;; program.lisp - the Cyber 205's program: its options, files, ends and report.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :run)

(note-options 'sys.cy205.main::*opt-org* 'sys.cy205.main::*opt-start* 'sys.cy205.main::*opt-mon* 'sys.cy205.main::*opt-input*
              'sys.cy205.main::*opt-dump*)

(put "halt" "01000000 00000000 1122334455667788") ; the halt, then data
(put "tape" "ab")
(put "tape1025" (make-string 1025 :initial-element #\a))

(program "--dump" "0" "halt")
(program "--org" "64" "--dump" "8" "halt")      ; P is --org's
(program "--start" "4" "halt")
(program "--mon" "0" "halt")
(program "--dump" "32764" "halt")               ; the last words of memory
(program "--insns" "1" "halt")
(dolist (tape '("tape" "tape1025" "no-such")) (program "--input" tape "halt"))
(program "no-such")
(format t "peek ~X ~X~%" (machine-peek 1) (machine-peek 32768))
