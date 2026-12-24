;;;; grvfuzz.lisp - random graphs through grv's optimizer (src/core/grvpass.lisp): GRVRUN gives the same before the pass and after it.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A graph has branches in branches, loops, 32 and 64 bits, and conditions that say something of a value's bits or of its range (a
;;;; mask against 0, a field below a bound), so that the pass learns facts in the arms and uses them. Nothing in it is undefined:
;;;; shifts stay below the width, a divisor is not 0, a loop ends by its counter.

(in-package :isel)

(defun gz-frame (seed set)
  "a frame whose lanes have an input each: small numbers in SET 0"
  (let ((f (make-array 8192 :element-type 'u32 :initial-element 0)))
    (setq *gz-seed* (+ 77 (* seed 31) set))
    (setf (aref f +gf-ctl+) 255 (aref f (+ +gf-ctl+ 1)) 255)
    (dotimes (k 3) (dotimes (l 8) (setf (aref f (+ +gf-in+ (* 8 k) l)) (wrap 32 (if (= set 0) (gz-random 64) (gz-number))))))
    f))

(let ((graphs 100) (sets 4) (bk (make-array 4096 :element-type 'u32 :initial-element 0)) (wrong nil) (full 0) (gammas 0) (thetas 0))
  (dotimes (seed graphs)
    (gz-graph seed)
    (if (= *grv-full* 1) (incf full)
        (let ((before (loop for s below sets collect (gz-frame seed s))) (after (loop for s below sets collect (gz-frame seed s))))
          (grv-dead)
          (dotimes (n *grv-n*) (when (grv-live-p n) (cond ((= (aref *grv-kind* n) (grv-kind "gamma")) (incf gammas)) ((= (aref *grv-kind* n) (grv-kind "theta")) (incf thetas)))))
          (dolist (f before) (grvrun f bk))
          (grv-p-optimize)
          (dolist (f after) (grvrun f bk))
          (unless (loop for a in before for b in after always (loop for i from +gf-out+ below (+ +gf-out+ 48) always (= (aref a i) (aref b i)))) (push seed wrong)))))
  (format t "~D random graphs, ~D branches and ~D loops live in them, ~D too large~%" graphs gammas thetas full)
  (format t "the same before the pass and after it: ~A~%" (if wrong (format nil "not of seeds~{ ~D~}" (reverse wrong)) "all")))
