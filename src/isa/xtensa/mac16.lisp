;;;; mac16.lisp - the Xtensa MAC16 Option: 16-bit multiplies into the 40-bit accumulator, with parallel loads of m0-m3.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; [XTISA] 4.3.7, the pages UMUL.AA.*, MUL.*, MULA.*, MULS.*, LDINC and
;;;; LDDEC of chapter 6.
;;;;
;;;; An instruction multiplies half of its first operand m1 by half of its
;;;; second m2: bit 0 of "half" takes m1's bits 31..16 (else 15..0), bit 1
;;;; m2's ("MUL.AA.HL - for (half=1)": H names m1, L m2). The operands are
;;;; an AR (A) or a MAC16 register (D): as the first operand mx, MR[0 || x]
;;;; (m0 or m1); as the second my, MR[1 || y] (m2 or m3). The 40-bit
;;;; accumulator ACC is ACCHI[7:0] || ACCLO (state.lisp):
;;;;
;;;;   UMUL   ACC <- (0^24 || m1) * (0^24 || m2)
;;;;   MUL    ACC <- m1 * m2, signed, sign-extended to 40 bits
;;;;   MULA   ACC <- ACC + m1 * m2
;;;;   MULS   ACC <- ACC - m1 * m2
;;;;
;;;; ACCHI keeps bits 39..32 sign-extended to 32 bits, as RSR.ACCHI reads
;;;; them ([QEMUXT] translate.c, translate_mac16).
;;;;
;;;; The .LDINC and .LDDEC forms also load MR[w] from AR[s] + 4 (- 4) and
;;;; write that address back to AR[s]; mx is read before the load writes
;;;; mw ("the instruction uses the contents of mx as the source operand
;;;; prior to loading mx" [XTISA] 6, MULA.DA.*.LDINC). The load is done
;;;; first in the body, so that an exception it raises writes nothing.

(in-package :isa.xtensa)

;; the 40-bit accumulator, and its write
(defmacro acc40 () `(logior (ash (wrap 8 (reg acchi)) 32) (reg acclo)))
(defmacro set-acc40 (v)
  (let ((a (gensym "A")))
    `(let ((,a (wrap 40 ,v)))
       (set-reg acclo (wrap 32 ,a))
       (set-reg acchi (wrap 32 (sext 8 (ash ,a -32)))))))

;; the half of V that bit HI (0 or 1) names
(defmacro half16 (v hi) (if (= hi 1) `(bit-field ,v 16 16) `(wrap 16 ,v)))

;; ACC <- OP applied to M1's and M2's halves
(defmacro mac16-op (op half m1 m2)
  (let ((a `(half16 ,m1 ,(logand half 1))) (b `(half16 ,m2 ,(ash half -1))))
    (ecase op
      (:umul `(set-acc40 (* ,a ,b)))
      (:mul `(set-acc40 (* (sext 16 ,a) (sext 16 ,b))))
      (:mula `(set-acc40 (+ (acc40) (* (sext 16 ,a) (sext 16 ,b)))))
      (:muls `(set-acc40 (- (acc40) (* (sext 16 ,a) (sext 16 ,b))))))))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *mac16-ops* '(:umul :mul :mula :muls))
  (defparameter *mac16-halves* '("LL" "HL" "LH" "HH"))

  ;; each kind: the forms of m1 and m2, the assembler's operands
  (defparameter *mac16-kinds*
    '((:aa (reg ar ss) (reg ar tt) (ss tt))
      (:ad (reg ar ss) (reg m (+ 2 y)) (ss (:my y)))
      (:da (reg m x) (reg ar tt) ((:mx x) tt))
      (:dd (reg m x) (reg m (+ 2 y)) ((:mx x) (:my y)))))

  ;; the load forms: kind, m2, the assembler's last operand
  (defparameter *mac16-loads*
    '((:da (reg ar tt) tt)
      (:dd (reg m (+ 2 y)) (:my y))))

  (defun mac16-name (&rest parts)
    (intern (format nil "~{~A~^.~}" (mapcar #'string-upcase parts)) :isa.xtensa)))

(defmacro def-mac16 ()
  `(progn
     ,@(loop for (kind m1 m2 asm) in *mac16-kinds*
             append (loop for op in *mac16-ops*
                          unless (and (eq op :umul) (not (eq kind :aa)))
                            append (loop for half below 4
                                         for name = (mac16-name op kind (nth half *mac16-halves*))
                                         collect `(defxt ,name
                                                    (:asm ,(string-downcase (symbol-name name)) ,@asm)
                                                    (:doc ,(format nil "~A ~(~A~) (MAC16)" name op))
                                                    (mac16-op ,op ,half ,m1 ,m2)))))
     ,@(loop for (kind m2 asm2) in *mac16-loads*
             append (loop for (suffix delta) in '(("LDINC" 4) ("LDDEC" -4))
                          append (loop for half below 4
                                       for name = (mac16-name :mula kind (nth half *mac16-halves*) suffix)
                                       collect `(defxt ,name
                                                  (:asm ,(string-downcase (symbol-name name)) (:mw w) ss (:mx x) ,asm2)
                                                  (:doc ,(format nil "~A: MULA and a load of mw (MAC16)" name))
                                                  (let ((v (wrap 32 (+ (reg ar ss) ,delta))))
                                                    (with-ea (a 32 v)
                                                      (let ((d (mem 32 a)))
                                                        (mac16-op :mula ,half (reg m x) ,m2)
                                                        (set-reg m w d)
                                                        (set-reg ar ss v))))))))))

(def-mac16)

;; LDINC and LDDEC mw, as
(defxt ldinc (:asm "ldinc" (:mw w) ss) (:doc "LDINC mw, as")
  (let ((v (wrap 32 (+ (reg ar ss) 4))))
    (with-ea (a 32 v)
      (set-reg m w (mem 32 a))
      (set-reg ar ss v))))
(defxt lddec (:asm "lddec" (:mw w) ss) (:doc "LDDEC mw, as")
  (let ((v (wrap 32 (- (reg ar ss) 4))))
    (with-ea (a 32 v)
      (set-reg m w (mem 32 a))
      (set-reg ar ss v))))
