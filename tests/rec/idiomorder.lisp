;; An access with an order of its own (LDAR, STLR) is no part of a loop idiom (src/rec/idiom.lisp) in a build whose guest
;; threads run at once (tests/core/orderbuild.lisp): the host's own copy or fill of a loop would lose the order. The same
;; access without one is taken. (The reader compiled from the description has the same guard; it takes no A64 access yet.)
(in-package :rec)

(dolist (n '(isa.a64::ldrb-uimm isa.a64::ldarb isa.a64::strb-uimm isa.a64::stlrb))
  (format t "~10A ~:[taken~;left alone~]~%" n
          (getf (rjid-classify-word 'isa.a64::a64 #'isa.a64::a64-decode (isa-encode 'isa.a64::a64 n :rt 3 :rn 1) #x1000)
                :unknown)))
