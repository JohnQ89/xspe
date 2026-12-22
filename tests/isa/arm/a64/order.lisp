;; What A64's barriers order for the other threads (src/isa/arm/a64/sys.lisp, core's order.lisp), in a build whose guest
;; threads run at once (tests/core/orderbuild.lisp): each stepped by the interpreter with the host function's calls kept.
;; tests/rec/a64order.lisp runs two threads against them. The words are llvm-mc's.
(in-package :isa.a64)

(defparameter *asked* nil)
(setf (symbol-function 'host-barrier) (lambda (m) (push m *asked*) nil))
(let ((c (make-a64)))
  (dolist (x '(("dmb ishld" #xD50339BF) ("dmb ishst" #xD5033ABF) ("dmb ish" #xD5033BBF) ("dmb sy" #xD5033FBF)
               ("dsb ld" #xD5033D9F) ("dsb ishst" #xD5033A9F) ("dsb sy" #xD5033F9F) ("ssbb" #xD503309F) ("isb" #xD5033FDF)
               ("nop" #xD503201F)))
    (setq *asked* nil)
    (host-wmem-write32 #x1000 (second x))
    (setf (a64-pc c) #x1000 (a64-exc c) 0)
    (a64-step c)
    (format t "~10A~(~{ ~A~}~)~:[  exception ~D~;~]~%" (first x)
            (or (loop for m in *asked* append (loop for (p . b) in core::*order-pairs* when (logtest b m) collect p)) '("nothing"))
            (= (a64-exc c) 0) (a64-exc c))))
