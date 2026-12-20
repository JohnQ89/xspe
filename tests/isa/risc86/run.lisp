;;;; run.lisp - test harness helpers for AMD Zen RISC86 evaluation tests.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.risc86)

(defvar *pass* 0)
(defvar *fail* 0)

(defun chk (label got want)
  (if (equal got want)
      (incf *pass*)
      (progn
        (incf *fail*)
        (format t "FAIL ~A: got ~S want ~S~%" label got want))))

(defun summary (suite)
  (format t "~A: ~D passed, ~D failed~%" suite *pass* *fail*)
  (unless (= *fail* 0) (error "~A had ~D failures" suite *fail*)))

(defun mkcpu (&optional (start-pc 0))
  (let ((cpu (make-risc86-cpu)))
    (risc86-start cpu start-pc)
    cpu))

(defun run-uop (cpu uop)
  "Execute a single 64-bit uop inside quad 0 (padded with NOPs + halt seq)."
  (let ((nop (risc86-enc-nop)))
    (risc86-emit-quad cpu 0 uop nop nop nop 0)
    (setf (risc86-pc cpu) 0
          (risc86-npc cpu) 0
          (risc86-stop cpu) 0
          (risc86-exc cpu) +exc-none+)
    (risc86-run cpu 4)))
