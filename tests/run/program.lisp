;;;; program.lisp - a machine's whole program, run-main, in the evaluator: the files and options of each run are the test's.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;; Used by tests/sys/cdc48, tests/sys/cy180 and tests/sys/cy205.

(in-package :run)

;; the run's first line names the kit's plan set (cmake/planset.cmake), and a test's lists have none
(defmodel core::plan-set :role :facts :name nil)

(defun put (name text) (lib::ref-host-file-put name (map 'vector #'char-code text)))

(defvar *defaults* nil)
(defun note-options (&rest names)
  "the machine's options NAMES and the runs' own: PROGRAM gives each its value of now back first"
  (setq *defaults* (mapcar (lambda (s) (cons s (symbol-value s)))
                           (append names '(*opt-image* *opt-insns* *opt-frames* *opt-log* *opt-no-gpu* *opt-deterministic*)))))

(defun write-but-build-lines (text)
  "TEXT without the lines that say what the build carries: its host's processor, its network, its input devices"
  (loop with start = 0
        for end = (position #\Newline text :start start)
        for line = (subseq text start end)
        do (unless (some (lambda (head) (eql 0 (search head line)))
                         '("run: machine " "run: network " "run: the host's keyboard"))
             (write-string line)
             (when end (terpri)))
        while end
        do (setq start (+ end 1))))

(defun program (&rest args)
  "the program with ARGS: what it says, then its exit status, slices, instructions and clock"
  (loop for (name . value) in *defaults* do (set name value))
  (setq lib::*ref-host-args* (list* "--no-gpu" "--deterministic" "--log" "1" args))
  (format t "~&== ~{~A~^ ~}~%" args)
  (let ((status 0))
    (write-but-build-lines (with-output-to-string (*standard-output*) (setq status (run-main))))
    (format t "~&-- ~D slices ~D insns ~D us ~D~%" status (machine-frames) (machine-insns) (machine-clock))))
