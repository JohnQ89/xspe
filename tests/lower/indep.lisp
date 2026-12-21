;;;; indep.lisp - independent loops: a tile loop on the workers, a row loop in lanes, the same sums as ECL
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;; ID-PICTURE draws a 256 x 256 picture of 16 x 16 tiles: the tile loop is independent and calls a
;; function (ctil's workers), each tile's rows have an independent leaf loop over x (the lanes), which
;; reads the outer variables SCALE and BIAS and writes a row of the worker's own scratch (PAR-WORKER),
;; then the row is copied to the picture. ID-SAXPY is a leaf loop alone (lanes). ID-SPLIT's count is
;; not a constant: on a build CPU whose pool was measured (src/core/cost/pool.lisp) the plan engine
;; splits it (n < T: the ordinary loop, else the workers), and both counts run the same sums. The sums
;; are ECL's (lower_indep); the C has the plans (lower_indep_c). tests/CMakeLists.txt.
(in-package :core)

(defconstant +id-w+ 256)
(defconstant +id-h+ 256)
(declaim (type (simple-array (unsigned-byte 32) (65536)) *id-pic*)
         (type (simple-array (signed-byte 32) (1024)) *id-row*)
         (type (simple-array single-float (256)) *id-x* *id-y*))
(defvar *id-pic* (make-array 65536 :element-type '(unsigned-byte 32) :initial-element 0))
(defvar *id-row* (make-array 1024 :element-type '(signed-byte 32) :initial-element 0)) ; 16 a worker
(defvar *id-x* (make-array 256 :element-type 'single-float :initial-element 0.0))
(defvar *id-y* (make-array 256 :element-type 'single-float :initial-element 0.0))

(defun id-tile (tile scale bias)
  "tile TILE of the picture: each pixel an edge function's value, through the worker's row. The
   types bound every value and index, so ctil checks nothing in the lanes (docs/ctil.md)"
  (declare (type (unsigned-byte 8) tile) (type (signed-byte 8) scale bias))
  (let* ((tx (* 16 (mod tile 16))) (ty (* 16 (floor tile 16))) (base (* 16 (par-worker))))
    (declare (type (unsigned-byte 8) tx ty) (type (unsigned-byte 16) base))
    (dotimes (j 16)
      (let ((y (+ ty j)))
        (declare (type (unsigned-byte 8) y))
        (dotimes (i 16)
          (declare (independent))
          (let ((e (+ (* scale (- (+ tx i) 40)) (* 3 (- y 30)) bias)))
            (declare (type (signed-byte 32) e))
            (setf (aref *id-row* (+ base i)) (if (>= e 0) e (- 0 e)))))
        (dotimes (i 16)
          (setf (aref *id-pic* (+ (* y +id-w+) tx i)) (logand (aref *id-row* (+ base i)) #xFFFF)))))
    nil))

(defun id-picture (scale bias)
  (declare (type (signed-byte 8) scale bias))
  (dotimes (tile 256)
    (declare (independent))
    (id-tile tile scale bias))
  (let ((s 0))
    (declare (type (unsigned-byte 64) s))
    (dotimes (i 65536) (setq s (logand (+ (* s 31) (aref *id-pic* i)) #xFFFFFFFFFFFF)))
    s))

(defun id-saxpy (a n)
  "y := a x + y over N elements, a leaf loop"
  (declare (type single-float a) (type (integer 0 256) n))
  (dotimes (i n)
    (declare (independent))
    (setf (aref *id-y* i) (+ (* a (aref *id-x* i)) (aref *id-y* i))))
  (let ((s 0.0))
    (declare (type single-float s))
    (dotimes (i n) (setq s (+ s (aref *id-y* i))))
    (floor s)))

(declaim (type (simple-array (unsigned-byte 32) (4096)) *id-out*)
         (type (simple-array (unsigned-byte 12) (2)) *id-n*))
(defvar *id-out* (make-array 4096 :element-type '(unsigned-byte 32) :initial-element 0))
(defvar *id-n* (make-array 2 :element-type '(unsigned-byte 12) :initial-contents '(10 4000))
  "ID-SPLIT's counts, from an array: a constant argument would specialise ID-SPLIT to a constant count")

(defun id-work (i)
  "a hash of I in 64 rounds: an iteration of some hundred cycles"
  (declare (type (unsigned-byte 16) i))
  (let ((h (+ i 1)))
    (declare (type (unsigned-byte 32) h))
    (dotimes (r 64) (setq h (logand (+ (* h 2654435761) r) #xFFFFFFFF)))
    h))

(defun id-split (n)
  "ID-WORK of 0 .. N - 1 into *ID-OUT*, an independent loop of a count that is not a constant"
  (declare (type (unsigned-byte 12) n))
  (dotimes (i n)
    (declare (independent))
    (setf (aref *id-out* i) (id-work i)))
  (let ((s 0))
    (declare (type (unsigned-byte 64) s))
    (dotimes (i n) (setq s (logand (+ (* s 31) (aref *id-out* i)) #xFFFFFFFFFFFF)))
    s))

(define-entry main "main" ()
  (dotimes (i 256) (setf (aref *id-x* i) (float i 1.0) (aref *id-y* i) 1.0))
  (host-write-string "picture ") (host-write-udec (id-picture 5 -7)) (host-newline)
  (host-write-string "again ") (host-write-udec (id-picture -2 11)) (host-newline)
  (host-write-string "saxpy ") (host-write-udec (id-saxpy 0.5 256)) (host-newline)
  (host-write-string "split ") (host-write-udec (id-split (aref *id-n* 0))) (host-newline)
  (host-write-string "split ") (host-write-udec (id-split (aref *id-n* 1))) (host-newline)
  (host-write-string "worker ") (host-write-udec (par-worker)) (host-newline))
