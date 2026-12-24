;;;; grvkfuzz.lisp - random graphs through a host back end: its machine code gives what GRVRUN gives.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; No expected value is written by hand. The graphs are grvgen.lisp's, with float and integer operations that a
;;;; device does exactly (no reciprocal, root or power). Their inputs are loads from binding 1 and their results are
;;;; stores to binding 0. The back end's harness loads first and defines GZK-RUN: build the graph by a thunk as its
;;;; compiler wants it, compile it, run eight lanes on the back end's machine and give the 48 result words, or a
;;;; string that says why the kernel did not run.

(in-package :isel)

(defvar *gzk-in* (make-array 24 :element-type 'u32 :initial-element 0))
(defvar *gzk-out* (make-array 48 :element-type 'u32 :initial-element 0))

(defun grvrun-load (binding offset) (declare (ignore binding)) (aref *gzk-in* (ash offset -2)))
(defun grvrun-store (binding offset v) (declare (ignore binding)) (setf (aref *gzk-out* (ash offset -2)) v))

(defun gzk-lane (bytes)
  "the byte offset of the running lane's BYTES"
  (grv "mul" (grv-node (grv-kind "local-id") +grv-u32+ 0 0 0 0 0) (gz-c32 bytes)))

(defun gzk-graph (seed)
  (let ((state nil))
    (gz-graph seed
              (lambda (k)
                (unless state (setq state (grv "state0" :imm 0)))
                (grv-node (grv-kind "load") +grv-u32+ 1 state (grv "add" (gzk-lane 12) (gz-c32 (* 4 k))) 0 2))
              (lambda (k s v)
                (grv-node (grv-kind "store") +grv-state+ 0 s (grv "add" (gzk-lane 24) (gz-c32 (* 4 k))) v 3)))))

;; floats: small integers as floats three times of four, so that roundings and comparisons are exercised
(defun gzk-float ()
  (if (= (gz-random 4) 0) (gz-u32) (grv "i2f" (grv "and" (gz-u32) (gz-c32 1023)))))
;; which NaN a float operation gives is the device's choice, and a later integer operation would read its bits:
;; every float result is made the one quiet NaN in the graph, which each device does exactly
;; (a NaN is not equal to itself; grv's "fne" is the ordered one, false for a NaN)
(defun gzk-canon (r) (grv "select" (grv "feq" r r) r (gz-c32 #x7FC00000)))
(defun gzk-canon16 (r)
  (grv "select" (grv "ult" (gz-c32 #x7C00) (grv "and" r (gz-c32 #x7FFF))) (gz-c32 #x7E00) r))
(defmacro gzk-op (wrap names &rest operands)
  `(push (,wrap (funcall (gz-pick (list ,@(mapcar (lambda (n) `(lambda () (grv ,n ,@operands))) names))))) *gz-32*))

(defun gzk-more ()
  (list (lambda () (gzk-op gzk-canon ("fadd" "fsub" "fmul" "fmin" "fmax") (gzk-float) (gzk-float)))
        (lambda () (gzk-op gzk-canon ("ffma") (gzk-float) (gzk-float) (gzk-float)))
        (lambda () (gzk-op gzk-canon ("ffloor" "ftrunc" "fround" "fceil" "h2f") (gzk-float)))
        (lambda () (gzk-op identity ("f2i" "f2u" "i2f" "u2f") (gzk-float)))
        (lambda () (gzk-op gzk-canon16 ("f2h") (gzk-float)))
        (lambda () (gzk-op identity ("popcnt" "clz" "brev" "not") (gz-u32)))
        (lambda () (gzk-op identity ("sdiv" "srem") (gz-u32) (grv "or" (grv "and" (gz-u32) (gz-c32 255)) (gz-c32 1))))
        (lambda () (push (grv "select" (funcall (gz-pick (list (lambda () (grv "flt" (gzk-float) (gzk-float)))
                                                                (lambda () (grv "fle" (gzk-float) (gzk-float)))
                                                                (lambda () (grv "feq" (gzk-float) (gzk-float)))
                                                                (lambda () (grv "fne" (gzk-float) (gzk-float))))))
                              (gz-u32) (gz-u32))
                         *gz-32*))))

(defun gzk-nan-p (v) (> (logand v #x7FFFFFFF) #x7F800000))
;; a NaN's bits are the device's choice
(defun gzk-same-p (a b) (or (= a b) (and (gzk-nan-p a) (gzk-nan-p b))))

(defun gzk-one (seed)
  "nil when the back end agrees with GRVRUN on graph SEED, else what differs"
  (setq *gz-seed* (+ 99 (* seed 131)))
  (dotimes (i 24) (setf (aref *gzk-in* i) (wrap 32 (if (< (gz-random 3) 2) (gz-random 1000) (gz-number)))))
  (dotimes (i 48) (setf (aref *gzk-out* i) 0))
  (gzk-graph seed)
  (if (= *grv-full* 1)
      "graph too large"
      (let ((f (make-array 8192 :element-type 'u32 :initial-element 0))
            (bk (make-array 4096 :element-type 'u32 :initial-element 0)))
        (setf (aref f +gf-ctl+) 255)
        (grvrun-prepare)
        (let ((why (grvrun-wave f bk 0 0 0 0)))
        (if (/= why 0)
            (format nil "grvrun refuses (~D)" why)
            (let ((got (gzk-run (lambda () (gzk-graph seed)) *gzk-in*)))
              (if (stringp got)
                  got
                  (loop for i below 48
                        for v in got
                        unless (gzk-same-p v (aref *gzk-out* i))
                          return (format nil "lane ~D out ~D is ~X, want ~X"
                                         (floor i 6) (mod i 6) v (aref *gzk-out* i))))))))))

(defun gzk (first count)
  (let ((*gz-more* (gzk-more)) (ran 0) (wrong 0) (not-run nil))
    (dotimes (i count)
      (let* ((seed (+ first i)) (r (gzk-one seed)))
        (cond ((null r) (incf ran))
              ((search "lane " r) (incf ran) (incf wrong) (format t "seed ~D: ~A~%" seed r))
              (t (push (list seed r) not-run)))))
    (format t "~D random graphs ran, ~D wrong, ~D not run~%" ran wrong (length not-run))
    (dolist (n (reverse not-run)) (format t "  seed ~D: ~A~%" (first n) (second n)))
    wrong))
