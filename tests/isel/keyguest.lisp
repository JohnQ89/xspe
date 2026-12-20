;;;; keyguest.lisp - a guest of three instructions for isel_keyplans: two share a helper.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; tests/isel/keyplans.cmake loads this file as it is, then with one instruction's body changed, then
;;;; with the helper changed: the lines it edits end in ";; edit".

(defpackage :isa.kyg (:use :cl :core))
(in-package :isa.kyg)

(defstruct (kyg (:conc-name kyg-))
  (gpr (make-array 8 :element-type '(unsigned-byte 32) :initial-element 0)
   :type (simple-array (unsigned-byte 32) (8)))
  (pc 0 :type (unsigned-byte 32))
  (npc 4 :type (unsigned-byte 32)))
(defisa kyg :width 32 :endian :little :state kyg)
(defregs kyg (gpr :count 8 :width 32 :role :gpr))
(defcontrol kyg :pc (kyg-pc cpu) :npc (kyg-npc cpu) :addr-width 32 :insn-bytes 4 :rel-base :npc)

(defmacro kyg-sum (a b) `(wrap 32 (+ ,a ,b))) ;; edit

(definsn kyg add "000001 rd:3 ra:3 rb:3 ................." (set-reg gpr rd (kyg-sum (reg gpr ra) (reg gpr rb)))) ;; edit
(definsn kyg addi "000010 rd:3 ra:3 imm:8 ............" (set-reg gpr rd (kyg-sum (reg gpr ra) imm)))
(definsn kyg xor "000011 rd:3 ra:3 rb:3 ................." (set-reg gpr rd (logxor (reg gpr ra) (reg gpr rb))))
