;;;; run.lisp - helpers of the Xtensa tests: a program in memory, steps, the checks.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.xtensa)

(defvar *fails* 0)
(defvar *checks* 0)

(defun big-p () (xt-big-p))

(defun poke-bytes (at bytes)
  (loop for b in bytes for a from at do (mem-write 8 a b :le))
  at)
(defun poke32 (a v) (if (big-p) (mem-write 32 a v :be) (mem-write 32 a v :le)))
(defun peek32 (a) (if (big-p) (mem-read 32 a :be) (mem-read 32 a :le)))
(defun peek8 (a) (mem-read 8 a :le))

(defun setup (forms &key (pc #x1000) (sp #x8000))
  "a fresh CPU at PC (a1 = SP), FORMS assembled at PC; -> the CPU"
  (poke-bytes pc (xtensa-assemble forms pc))
  (let ((cpu (make-xtensa)))
    (xtensa-start cpu pc sp)
    cpu))

(defun steps (cpu &optional (n 1))
  (dotimes (i n) (xtensa-step cpu))
  cpu)

(defun ar (cpu n) (aref (xtensa-ar cpu) n))
(defun set-ar (cpu n v) (setf (aref (xtensa-ar cpu) n) (ldb (byte 32 0) v)))

(defun want (what got expected)
  (incf *checks*)
  (format t "~48A ~8,'0X~:[  WRONG, want ~8,'0X~;~]~%" what got (= got expected) expected)
  (unless (= got expected) (incf *fails*)))

(defun summary ()
  (format t "~D checks, ~D wrong~%" *checks* *fails*))

;; BODY in a configuration with option FEATURE
(defmacro on (feature &body body) `(when (xt-model-has ,feature) ,@body))

;; run FORMS from #x1000 with the AR values INIT ((n v) ...) for N steps; -> the CPU
(defun run-forms (forms init &optional (n 1))
  (let ((cpu (setup forms)))
    (loop for (r v) in init do (set-ar cpu r v))
    (steps cpu n)))

;; one instruction, one AR checked
(defun check1 (what form init r expected)
  (want what (ar (run-forms (list form) init) r) expected))
