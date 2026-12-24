;;;; paramconst.lisp - constant-specialized function parameter mutated inside a macro (lower_paramconst).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Regression test for tools/btil/src/lower.c: when a function is called with a constant argument
;;;; and mutates the parameter inside a macro, body_assigns must see through macro expansion and
;;;; lower_spec / lw_setq must also invalidate parameter constant propagation if assigned.

(in-package :core)

(declaim (type (simple-array u32 (16)) *pc-buf*))
(defvar *pc-buf* (make-array 16 :element-type 'u32 :initial-element 0))

(defmacro pc-put2 (buf pos a b)
  `(progn
     (setf (aref ,buf ,pos) ,a
           (aref ,buf (+ ,pos 1)) ,b)
     (incf ,pos 2)))

(defmacro pc-bump (var delta)
  `(setq ,var (wrap 32 (+ ,var ,delta))))

(defmacro pc-flip-kw (var next)
  `(setq ,var ,next))

(defun pc-emit-three (buf pos)
  "Mutates constant-specialized parameter POS through a macro three times."
  (declare (type (simple-array u32 (16)) buf) (type u32 pos))
  (pc-put2 buf pos 10 11)
  (pc-put2 buf pos 20 21)
  (pc-put2 buf pos 30 31)
  pos)

(defun pc-loop-bump (x)
  "Mutates constant-specialized parameter X inside a loop through a macro."
  (declare (type u32 x))
  (let ((acc 0))
    (declare (type u32 acc))
    (dotimes (i 4)
      (setq acc (wrap 32 (+ acc x)))
      (pc-bump x 1))
    acc))

(defun pc-kw-mutate (k)
  "Mutates constant-specialized keyword parameter K through a macro."
  (let ((a (if (eq k :first) 1 100)))
    (declare (type u32 a))
    (pc-flip-kw k :second)
    (wrap 32 (+ a (if (eq k :second) 20 200)))))

(defun pc-readonly-const (k)
  "Read-only constant parameter still lowers cleanly."
  (declare (type u32 k))
  (wrap 32 (* k 3)))

(define-entry main "main" ()
  (let ((n (pc-emit-three *pc-buf* 0))
        (s (pc-loop-bump 10))
        (kw (pc-kw-mutate :first))
        (ro (pc-readonly-const 7)))
    (declare (type u32 n s kw ro))
    (host-write-string "emit n=") (host-write-dec n)
    (host-write-string " buf=")
    (dotimes (i 6)
      (when (> i 0) (host-write-string ","))
      (host-write-dec (aref *pc-buf* i)))
    (host-newline)
    (host-write-string "loop=") (host-write-dec s)
    (host-write-string " kw=") (host-write-dec kw)
    (host-write-string " ro=") (host-write-dec ro)
    (host-newline)))

#-ctil (main)
