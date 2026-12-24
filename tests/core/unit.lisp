;;;; unit.lisp - DEFUNIT (src/core/unit.lisp): what a declaration says, what is derived of it, and who runs the unit.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(defunit toy
  :isa toy :cpu *toy* :step toy-step
  :code (+toy-code+ #x100 :read :new *toy-code-new*)
  :memory (((+ +toy-code+ #x1000) #x200 :read :write))
  :registers ((toy-read toy-write) (0 box) (16 bank))
  :ran *toy-ran*
  :pages (#x10000 #x80000)
  :lost (setq *toy-lost* 1))

(let ((*print-pretty* nil))
  (dolist (k '(:isa :cpu :step :code :memory :registers :ran :pages :lost)) (format t "~S ~S~%" k (unit-get 'toy k)))
  ;; what a copy of the registers may stand for: not where a read acts (TAKEN) or time moves it (TICKS), nor a write that
  ;; does more or that no read gives back (SECRET)
  (dolist (w (unit-words 'toy)) (format t "words: ~S~%" w))
  (let ((reads (rest (first (unit-words 'toy)))))
    (loop for n below 18
          for at = (if (< n 16) (* 4 n) (* 4 (- n 16)))
          for name = (getf (find-if (lambda (r) (member at (reg-offsets r))) (device-registers (if (< n 16) 'box 'bank))) :name)
          unless (find n reads :key #'first) do (format t "~D, ~S, is no word~%" n name))))

(defun toy-run (max)
  "MAX instructions of the unit, as a machine runs them -> who ran each"
  (let ((left max) (who nil))
    (loop while (> left 0) do
      (let ((n (unit-steps toy left 0)))
        (if (= n 0) (progn (toy-step *toy*) (push :own who) (setq n 1)) (push (list :other n) who))
        (setq left (- left n) *toy-ran* (+ *toy-ran* n))
        (unit-again toy)))
    (unit-home toy)
    (reverse who)))

(format t "no other processor: open ~D, runs ~S, runner ~D~%" (toy-unit-open 0) (toy-run 3) *toy-runner*)
;; one that takes two at a time and none of the fourth, and for which a while begins after its third job
(let ((jobs 0) (homes 0))
  (defun toy-unit-open (check) (declare (ignore check)) (setq *toy-runner* 1) 1)
  (defun toy-unit-steps (max)
    (cond ((= (mod *toy-ran* 5) 4) 0)
          (t (when (= (incf jobs) 3) (setq *toy-runner* 2 *toy-host-until* (+ *toy-ran* 6))) (min max 2))))
  (defun toy-unit-home () (incf homes))
  (setq *toy-ran* 0)
  (format t "another: open ~D, runs ~S, " (toy-unit-open 0) (toy-run 20))
  (format t "runner ~D, home ~D~%" *toy-runner* homes))

;; a register that gives another's bits: a write of the other one in a run would leave its copy old
(defdevice twin :size #x20)
(defdevreg twin a #x00)
(defdevreg twin shown #x04 :access :ro :read (devreg twin a))
(defdevreg twin part #x08 :fields ((low 0 4 :is (logand (devreg twin a) 15))))
(defdevreg twin b (#x0C :count 2) :keep 3)
(defdevreg twin any #x14 :access :ro :read (devreg twin b (logand (devreg twin c) 1)))
(defdevreg twin c #x18 :access :ro)
(defdevreg twin of-c #x1C :access :ro :read (devreg twin c))
(define-device-access twin)
(defunit twins
  :isa toy :cpu *toy* :step toy-step :code (+toy-code+ #x100 :read) :memory (((+ +toy-code+ #x1000) #x200 :read))
  :registers ((twins-read twins-write) (0 twin)) :ran *toy-ran* :pages (#x10000 #x80000) :lost (setq *toy-lost* 1))
(dolist (w (unit-words 'twins)) (format t "words: ~S~%" w))
