;; What AArch32's barriers, and its accesses with an order of their own (ARMv8's), order for the other threads (src/isa/arm/a32/sync.lisp, core's order.lisp), in a build whose
;; guest threads run at once (tests/core/orderbuild.lisp): each stepped by the interpreter with the host function's calls
;; kept. tests/rec/a64order.lisp runs two threads against A64's, which are the same pairs. The LD options are ARMv8's: on
;; an ARMv7 model they are reserved, and order all. The words are llvm-mc's (tdefs.lisp).
(in-package :isa.a32)

(defparameter *asked* nil)
(setf (symbol-function 'host-barrier) (lambda (m) (push m *asked*) nil))
(defun say (what)
  (format t "~28A~(~{ ~A~}~)~%" what
          (or (loop for m in (reverse *asked*) for next = nil then t
                    append (append (and next '("then")) (loop for (p . b) in core::*order-pairs* when (logtest b m) collect p)))
              '("nothing")))
  (setq *asked* nil))
(dolist (x '(("dmb ishld" #xF57FF059 dmb-a1) ("dmb ishst" #xF57FF05A dmb-a1) ("dmb ish" #xF57FF05B dmb-a1)
             ("dsb ld" #xF57FF04D dsb-a1) ("dsb sy" #xF57FF04F dsb-a1) ("isb" #xF57FF06F isb-a1)
             ("mcr p15, 0, r0, c7, c10, 5" #xEE070FBA mcr-a1) ("mcr p15, 0, r0, c7, c10, 4" #xEE070F9A mcr-a1)
             ("mcr p15, 0, r0, c7, c5, 4" #xEE070F95 mcr-a1) ("clrex" #xF57FF01F clrex-a1)))
  (run (second x) (third x))
  (say (first x)))
(dolist (x '(("T32 dmb ishld" (#xF3BF #x8F59) dmb-t1) ("T32 dmb ishst" (#xF3BF #x8F5A) dmb-t1) ("T32 dmb ish" (#xF3BF #x8F5B) dmb-t1)
             ("T32 dsb sy" (#xF3BF #x8F4F) dsb-t1) ("T32 isb" (#xF3BF #x8F6F) isb-t1)))
  (run-t (second x) (third x))
  (say (first x)))
;; lda, stl, ldaex, stlex: no instruction of an ARMv7 model
(when (a32-has :armv8)
  (setr 1 #x2000)
  (dolist (x '(("lda r0, [r1]" #xE1910C9F lda-a1) ("stl r0, [r1]" #xE181FC90 stl-a1) ("ldaex r0, [r1]" #xE1910E9F ldaex-a1)
               ("stlex r2, r0, [r1]" #xE1812E90 stlex-a1) ("ldrex r0, [r1]" #xE1910F9F ldrex-a1)))
    (run (second x) (third x))
    (say (first x))))
(when (> *fails* 0) (error "~D words do not decode as named" *fails*))
