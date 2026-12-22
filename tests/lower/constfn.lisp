;;;; constfn.lisp - a call of a function whose body is one constant, lowered
;; A function that gives one constant whatever it is asked (a machine's hook that does nothing, what a build with no
;; GPU answers for one) is that constant where it is called: a test on it lowers its live branch alone. Its
;; arguments' effects stay, and so does the call of a function whose answer is not constant, or whose body is for the
;; evaluator only (PAR-WORKER). tests/CMakeLists.txt: lower_constfn (the values) and lower_constfn_c (the C it emits).

(in-package :core)

(declaim (type (unsigned-byte 32) *cf-n*))
(defparameter *cf-n* 0)

(defun cf-next () "an effect" (setq *cf-n* (wrap 32 (+ *cf-n* 1))) *cf-n*)

(defun cf-closed (w h)
  "an integer, whatever it is asked"
  (declare (type (unsigned-byte 32) w h) (ignore w h))
  -1)
(defun cf-size () (+ 640 (* 65536 480)))
(defun cf-no () nil)
(defun cf-yes () t)
(defun cf-nothing (x) (declare (type (unsigned-byte 32) x) (ignore x)))
(defun cf-typed () (the (unsigned-byte 32) 7))
(defun cf-open-p () "through another" (>= (cf-closed 1 2) 0))
(defun cf-n () "a global: no constant" *cf-n*)
(defun cf-same (w) (declare (type (unsigned-byte 32) w)) w)
(defun cf-down (n) "one that calls itself" (declare (type (unsigned-byte 32) n)) (if (= n 0) 0 (cf-down (- n 1))))

(declaim (notinline cf-hook))
(defun cf-hook () "a hook's default, defined again below" 0)
(defun cf-hook () 1)

(defun show (what) (host-write-string what) (host-newline))

(defun constants (w)
  (declare (type (unsigned-byte 32) w))
  (if (< (cf-closed w 2) 0) (show "closed") (show "dead: open"))
  (when (= (cf-size) 0) (show "dead: no size"))
  (when (cf-no) (show "dead: no"))
  (unless (cf-yes) (show "dead: yes"))
  (when (cf-nothing w) (show "dead: nothing"))
  (when (/= (cf-typed) 7) (show "dead: typed"))
  (when (cf-open-p) (show "dead: open-p"))
  (when (= (cf-hook) 0) (show "dead: the hook's default"))
  (when (< (cf-closed (cf-typed) (cf-size)) -1) (show "dead: constants of constants"))
  (let ((r (cf-closed w w))) (when (= r 0) (show "dead: by a variable")))
  nil)

(defun kept (w)
  (declare (type (unsigned-byte 32) w))
  (if (< (cf-closed (cf-next) 2) 0) (show "closed, after an effect") (show "open, after an effect"))
  (when (= (cf-n) 1) (show "the effect was kept"))
  (let ((w 5)) (declare (type (unsigned-byte 32) w)) (when (= (cf-same w) 5) (show "the caller's w is not the function's")))
  (when (= (cf-down w) 0) (show "down"))
  (when (= (par-worker) 0) (show "worker 0"))
  nil)

(define-entry main "main" ()
  (constants 3)
  (kept 4))

#-ctil (main)
