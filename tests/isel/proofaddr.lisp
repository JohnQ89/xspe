;;;; proofaddr.lisp - a load's or a store's address is proved in all the bits the emitted code uses (issue 4199).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A host adds the whole address register to the base of the guest's memory, so an address with something above bit 31
;;;; is another place. The prover read the low 32 bits alone, and each line here that is refuted was proved. The guest's
;;;; address has the bits that the host's table says (:address-width, PROVE-WRITE): 32 on x86-64, 64 on RV64.
(in-package :isel)

(defun addr-say (what r) (format t "  ~A: ~(~A~)~%" what (car r)))

(let* ((sum '(+ (:reg a) (:reg b))) (low `(wrap 32 ,sum)) (whole `(wrap 64 ,sum)))
  (flet ((load-row (what at) (addr-say what (prove-same `(le-mem 32 ,low) `(le-mem 32 ,at))))
         (store-row (what store) (addr-say what (prove-store-same `(le-store 32 ,low (:reg c)) store)))
         (halves (at) `(progn (le-store 16 ,at (:reg c)) (le-store 16 (wrap 32 (+ ,sum 2)) (ash (:reg c) -16))))
         (word-row (what at) (addr-say what (prove-same `(word-mem 32 4 :be (ash ,low -2)) `(word-mem 32 4 :be (ash ,at -2))))))
    (format t "a load at a sum's low 32 bits, against one at~%")
    (load-row "the same" low)
    (load-row "the sum's 64 bits" whole)
    (load-row "its low 32 bits, sign-extended" `(wrap 64 (sext 32 ,sum)))
    (load-row "its low 32 bits, bit 40 set" `(logior ,low ,(ash 1 40)))
    (format t "a store there, against~%")
    (store-row "the same" `(le-store 32 ,low (:reg c)))
    (store-row "one at the sum's 64 bits" `(le-store 32 ,whole (:reg c)))
    (store-row "its two halves" (halves low))
    (store-row "its two halves, the first at the sum's 64 bits" (halves whole))
    (store-row "the same, its first byte stored twice" `(progn (le-store 32 ,low (:reg c)) (le-store 8 ,low (:reg c))))
    (store-row "the same, its first byte stored at the sum's 64 bits too"
               `(progn (le-store 32 ,low (:reg c)) (le-store 8 ,whole (:reg c))))
    (format t "a word of a word-addressed memory there, against~%")
    (word-row "the same" low)
    (word-row "one at the sum's 64 bits" whole)
    (let ((*prove-flat-bits* 64))
      (flet ((wide-row (what at next)
               (addr-say what (prove-store-same `(le-store 64 ,whole (:reg c))
                                                `(progn (le-store 32 ,at (:reg c)) (le-store 32 ,next (ash (:reg c) -32)))))))
        (format t "a store of 64 bits at a sum's 64 bits, where addresses have as many, against~%")
        (wide-row "its two halves" whole `(wrap 64 (+ ,sum 4)))
        (wide-row "its two halves, the first at the sum's low 32 bits" low `(wrap 64 (+ ,sum 4)))))))

(defun addr-plans (host title guest rows)
  "each of ROWS ((what target . plan) ...) against GUEST (a form of core's memory) on HOST, as PROVE-WRITE takes it"
  (let ((h (isel-host host)))
    (format t "~A~%" title)
    (loop for (what target . plan) in rows
          do (addr-say what (prove-write target guest plan :host h :isa 'isa.rv64::rv64
                                         :fields '((a . 5) (b . 5) (c . 5)))))))

(let ((a '(:leaf (:reg a))) (b '(:leaf (:reg b))) (c '(:leaf (:reg c))) (sum '(+ (:reg a) (:reg b))))
  (labels ((op2 (name x y) (list :op name :i64 '(:i64 :i64) x y))
           (shift (name x) (list :op name :i64 '(:i64 (:field 6)) x '(:leaf 32)))
           (x86-load (at) (list :op '(:mem isa.x86::mov.r32.r/m32) :i64 '(:i64) at))
           (x86-store (at) (list :op '(:mem isa.x86::mov.r/m32.r32) :effect '(:i64 :i64) c at))
           (rv64-load (at) (list :op 'isa.rv64::lwu :i64 '(:i64 (:field 12)) at '(:leaf 0))))
    (addr-plans :x86 "x86-64, a load at a sum: MOV r32 at" `(mem-read 32 ,sum :le)
                `(("ADD r32" (:gpr 1) ,@(x86-load (op2 'isa.x86::add.r/m32.r32 a b)))
                  ("ADD r64" (:gpr 1) ,@(x86-load (op2 'isa.x86::add.r/m64.r64 a b)))))
    (addr-plans :x86 "x86-64, a store at a sum: MOV m32 at" `(mem-write 32 ,sum (:reg c) :le)
                `(("ADD r32" (:store) ,@(x86-store (op2 'isa.x86::add.r/m32.r32 a b)))
                  ("ADD r64" (:store) ,@(x86-store (op2 'isa.x86::add.r/m64.r64 a b)))))
    (addr-plans :rv64 "RV64, a load at a sum of 64 bits: LWU at" `(mem-read 32 ,sum :le)
                `(("ADD" (:gpr 1) ,@(rv64-load (op2 'isa.rv64::add b a)))
                  ("ADDW" (:gpr 1) ,@(rv64-load (op2 'isa.rv64::addw b a)))))
    (addr-plans :rv64 "RV64, a load at a sum's low 32 bits: LWU at" `(mem-read 32 (wrap 32 ,sum) :le)
                `(("ADD, SLLI, SRLI" (:gpr 1)
                   ,@(rv64-load (shift 'isa.rv64::srli (shift 'isa.rv64::slli (op2 'isa.rv64::add b a)))))
                  ("ADD" (:gpr 1) ,@(rv64-load (op2 'isa.rv64::add b a)))))))
