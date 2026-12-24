;;;; proofslot.lisp - a narrow slot held in a vector register is proved as the whole register (issue 4199).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The recompiler keeps the vector register that a plan computes for a narrow slot (WRITE-EFFECTIVE in
;;;; src/rec/gen.lisp), and a later plan reads it as the slot's value in its word and 0 beside it. The prover compared
;;;; the slot's own bits alone, so a plan with one bit more beside them was proved. The slot is one of the RSP's flags.
(in-package :isel)

(defun slot-row (host what guest register)
  "GUEST's value written to the slot by the plan REGISTER computes, on HOST"
  (format t "  ~A: ~(~A~)~%" what
          (car (prove-write '(:slot rspvco 16) guest (list :op :word :i64 '(:v128) register)
                            :host (isel-host host) :isa 'isa.mips::rsp :slots '((rspvco . 16) (rspvcc . 16))))))

(loop for (host or-name) in '((:vmx isa.ppc::vor) (:spu-vec or) (:ppc isa.ppc::vor))
      do (let ((held '(:leaf (ash (:slot rspvcc) 96))))
           (flet ((both (a b) (list :op or-name :v128 '(:v128 :v128) a b)))
             (format t "~(~A~), a flag of 16 bits written with~%" host)
             (slot-row host "another flag's register" '(:slot rspvcc) held)
             (slot-row host "two flags' registers, OR" '(logior (:slot rspvcc) (:slot rspvco))
                       (both held '(:leaf (ash (:slot rspvco) 96))))
             (loop for (k where) in '((0 "bit 0 of the register") (95 "the bit below the word")
                                      (112 "the word's bit above the flag") (96 "the flag's own bit 0"))
                   do (slot-row host (format nil "another flag's register, ~A set" where) '(:slot rspvcc)
                                (both held (list :leaf (ash 1 k))))))))
