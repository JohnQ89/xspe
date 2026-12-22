;; What A64's barriers, and its accesses with an order of their own, order for the other threads (src/isa/arm/a64/sys.lisp,
;; ldst.lisp, core's order.lisp), in a build whose guest threads run at once (tests/core/orderbuild.lisp): each stepped by
;; the interpreter with the host function's calls kept, one line's barriers in the order they came.
;; tests/rec/a64order.lisp runs two threads against them. The words are llvm-mc's.
(in-package :isa.a64)

(defparameter *asked* nil)
(setf (symbol-function 'host-barrier) (lambda (m) (push m *asked*) nil))
(let ((c (make-a64)))
  (dolist (x '(("dmb ishld" #xD50339BF) ("dmb ishst" #xD5033ABF) ("dmb ish" #xD5033BBF) ("dmb sy" #xD5033FBF)
               ("dsb ld" #xD5033D9F) ("dsb ishst" #xD5033A9F) ("dsb sy" #xD5033F9F) ("ssbb" #xD503309F) ("isb" #xD5033FDF)
               ("ldar w0, [x1]" #x88DFFC20) ("ldarb w0, [x1]" #x08DFFC20) ("ldaxr x0, [x1]" #xC85FFC20)
               ("stlr w0, [x1]" #x889FFC20) ("stlrh w0, [x1]" #x489FFC20) ("stlxr w2, w0, [x1]" #x8802FC20)
               ("ldr w0, [x1]" #xB9400020) ("str w0, [x1]" #xB9000020) ("ldxr w0, [x1]" #x885F7C20)
               ("nop" #xD503201F)))
    (setq *asked* nil)
    (host-wmem-write32 #x1000 (second x))
    (setf (a64-pc c) #x1000 (a64-exc c) 0 (aref (a64-x c) 1) #x2000)
    (a64-step c)
    (format t "~20A~(~{~{ ~A~}~^,~}~)~:[  exception ~D~;~]~%" (first x)
            (or (loop for m in (reverse *asked*) collect (loop for (p . b) in core::*order-pairs* when (logtest b m) collect p))
                '(("nothing")))
            (= (a64-exc c) 0) (a64-exc c))))
