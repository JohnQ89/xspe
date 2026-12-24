;;;; program.lisp - the Cyber 180's program: its options, files, ends and report.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :run)

(note-options 'sys.cy180.main::*opt-ring* 'sys.cy180.main::*opt-seg* 'sys.cy180.main::*opt-start* 'sys.cy180.main::*opt-mon*
              'sys.cy180.main::*opt-input* 'sys.cy180.main::*opt-dump*)

(put "halt" "0100 0000 1122334455667788")       ; the halt, then data
(put "tape" "ab")
(put "tape1025" (make-string 1025 :initial-element #\a))

(program "--dump" "0" "halt")
(program "--start" "2" "halt")                  ; the image starts there too
(program "--seg" "1" "--ring" "3" "--mon" "0" "halt")
(program "--dump" "262112" "halt")              ; the last words of memory
(program "--insns" "1" "halt")
(dolist (tape '("tape" "tape1025" "no-such")) (program "--input" tape "halt"))
(program "no-such")
(put "fault" "0000")
(program "fault")
(format t "peek ~X ~X~%" (machine-peek 0) (machine-peek 262144))
