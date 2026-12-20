;;;; ops.lisp - declarative DEFINSN table for Z80 single-byte 4 T-state register/ALU/flag instructions.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Covers all 130 unprefixed 1-byte, 4 T-state, side-effect-free Z80 opcodes
;;;; (NOP, EX AF/AF', EXX, EX DE/HL, RLCA/RRCA/RLA/RRA, DAA, CPL, SCF, CCF,
;;;; INC/DEC r, LD r,r', and ADD/ADC/SUB/SBC/AND/XOR/OR/CP A,r), matching
;;;; exec.lisp/sem.lisp bit-for-bit on registers, undocumented X/Y flags, and Q.
;;;; All other opcodes (memory, I/O, branches, prefixes, 6/11 T-state ops,
;;;; DI/EI, HALT) stay in the interpreter step.

(in-package :isa.z80)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *z80-opcode-insns* (make-array 256 :initial-element nil)
    "opcode byte (0..255) -> DEFINSN name symbol for Z80 native single-byte ops")

  (defun z80-byte-bits (op)
    (format nil "~8,'0B" op))

  (defun z80-reg-sym (code)
    (ecase code (0 'b) (1 'c) (2 'd) (3 'e) (4 'h) (5 'l) (7 'a)))

  (defun z80-parity-form (v)
    `(let* ((px1 (logxor ,v (ash ,v -4)))
            (px2 (logxor px1 (ash px1 -2)))
            (px3 (logxor px2 (ash px2 -1))))
       (if (= (logand px3 1) 0) #x04 0))))

(defmacro defz80 (op name doc &body body)
  `(progn
     (eval-when (:compile-toplevel :load-toplevel :execute)
       (setf (aref *z80-opcode-insns* ,op) ',name))
     (definsn z80 ,name ,(z80-byte-bits op)
       (:doc ,doc)
       ,@body)))

;;; ---- misc single-byte 4 T-state ops ----------------------------------------------------------------

(defz80 #x00 nop "NOP"
  (set-reg q 0))

(defz80 #x08 ex-af-af2 "EX AF, AF'"
  (let ((ta (reg a)) (tf (reg f)))
    (set-reg a (reg a2)) (set-reg f (reg f2))
    (set-reg a2 ta) (set-reg f2 tf)
    (set-reg q 0)))

(defz80 #xD9 exx "EXX"
  (let ((tb (reg b)) (tc (reg c)) (td (reg d)) (te (reg e)) (th (reg h)) (tl (reg l)))
    (set-reg b (reg b2)) (set-reg c (reg c2))
    (set-reg d (reg d2)) (set-reg e (reg e2))
    (set-reg h (reg h2)) (set-reg l (reg l2))
    (set-reg b2 tb) (set-reg c2 tc)
    (set-reg d2 td) (set-reg e2 te)
    (set-reg h2 th) (set-reg l2 tl)
    (set-reg q 0)))

(defz80 #xEB ex-de-hl "EX DE, HL"
  (let ((td (reg d)) (te (reg e)))
    (set-reg d (reg h)) (set-reg e (reg l))
    (set-reg h td) (set-reg l te)
    (set-reg q 0)))

;;; ---- accumulator rotates & flag ops ----------------------------------------------------------------

(defz80 #x07 rlca "RLCA"
  (let* ((av (reg a))
         (cv (ash av -7))
         (rv (logior (wrap 8 (ash av 1)) cv))
         (nf (logior (logand (reg f) #xC4) (logand rv #x28) cv)))
    (set-reg a rv) (set-reg f nf) (set-reg q nf)))

(defz80 #x0F rrca "RRCA"
  (let* ((av (reg a))
         (cv (logand av 1))
         (rv (logior (ash av -1) (ash cv 7)))
         (nf (logior (logand (reg f) #xC4) (logand rv #x28) cv)))
    (set-reg a rv) (set-reg f nf) (set-reg q nf)))

(defz80 #x17 rla "RLA"
  (let* ((av (reg a)) (fv (reg f))
         (cv (ash av -7))
         (rv (logior (wrap 8 (ash av 1)) (logand fv 1)))
         (nf (logior (logand fv #xC4) (logand rv #x28) cv)))
    (set-reg a rv) (set-reg f nf) (set-reg q nf)))

(defz80 #x1F rra "RRA"
  (let* ((av (reg a)) (fv (reg f))
         (cv (logand av 1))
         (rv (logior (ash av -1) (ash (logand fv 1) 7)))
         (nf (logior (logand fv #xC4) (logand rv #x28) cv)))
    (set-reg a rv) (set-reg f nf) (set-reg q nf)))

(defz80 #x27 daa "DAA"
  (let* ((av (reg a)) (fv (reg f))
         (cv (logand fv #x01)) (hv (logand fv #x10)) (nv (logand fv #x02))
         (c1 (if (or (/= hv 0) (> (logand av #x0F) 9)) #x06 0))
         (c2 (if (or (/= cv 0) (> av #x99)) #x60 0))
         (corr (logior c1 c2))
         (nc (if (or (/= cv 0) (> av #x99)) #x01 0))
         (rv (wrap 8 (if (/= nv 0) (- av corr) (+ av corr))))
         (nh (logand (logxor av rv) #x10))
         (px1 (logxor rv (ash rv -4)))
         (px2 (logxor px1 (ash px1 -2)))
         (px3 (logxor px2 (ash px2 -1)))
         (pf (if (= (logand px3 1) 0) #x04 0))
         (nf (logior (logand rv #xA8) (if (= rv 0) #x40 0) pf nh nv nc)))
    (set-reg a rv) (set-reg f nf) (set-reg q nf)))

(defz80 #x2F cpl "CPL"
  (let* ((rv (logxor (reg a) #xFF))
         (nf (logior (logand (reg f) #xC5) #x12 (logand rv #x28))))
    (set-reg a rv) (set-reg f nf) (set-reg q nf)))

(defz80 #x37 scf "SCF"
  (let* ((fv (reg f)) (pq (reg q))
         (xy (logand (logior (reg a) (logand fv (logxor pq #xFF))) #x28))
         (nf (logior (logand fv #xC4) #x01 xy)))
    (set-reg f nf) (set-reg q nf)))

(defz80 #x3F ccf "CCF"
  (let* ((fv (reg f)) (pq (reg q))
         (cv (logand fv #x01))
         (xy (logand (logior (reg a) (logand fv (logxor pq #xFF))) #x28))
         (nf (logior (logand fv #xC4) (if (/= cv 0) #x10 #x01) xy)))
    (set-reg f nf) (set-reg q nf)))

;;; ---- INC r / DEC r (7 + 7 ops) ---------------------------------------------------------------------

(defmacro define-z80-inc-dec ()
  (let ((forms nil))
    (dolist (code '(0 1 2 3 4 5 7))
      (let ((rs (z80-reg-sym code)))
        (push `(defz80 ,(logior #x04 (ash code 3))
                       ,(intern (format nil "INC-~A" rs) :isa.z80)
                       ,(format nil "INC ~A" rs)
                 (let* ((v (reg ,rs)) (fv (reg f))
                        (rv (wrap 8 (+ v 1)))
                        (hc (if (= (logand v #x0F) #x0F) #x10 0))
                        (ov (if (= v #x7F) #x04 0))
                        (nf (logior (logand rv #xA8) (if (= rv 0) #x40 0) hc ov (logand fv #x01))))
                   (set-reg ,rs rv) (set-reg f nf) (set-reg q nf)))
              forms)
        (push `(defz80 ,(logior #x05 (ash code 3))
                       ,(intern (format nil "DEC-~A" rs) :isa.z80)
                       ,(format nil "DEC ~A" rs)
                 (let* ((v (reg ,rs)) (fv (reg f))
                        (rv (wrap 8 (- v 1)))
                        (hc (if (= (logand v #x0F) 0) #x10 0))
                        (ov (if (= v #x80) #x04 0))
                        (nf (logior (logand rv #xA8) (if (= rv 0) #x40 0) hc ov #x02 (logand fv #x01))))
                   (set-reg ,rs rv) (set-reg f nf) (set-reg q nf)))
              forms)))
    `(progn ,@(nreverse forms))))

(define-z80-inc-dec)

;;; ---- LD r, r' (49 ops) -----------------------------------------------------------------------------

(defmacro define-z80-ld-rr ()
  (let ((forms nil))
    (dolist (y '(0 1 2 3 4 5 7))
      (dolist (z '(0 1 2 3 4 5 7))
        (let ((dst (z80-reg-sym y))
              (src (z80-reg-sym z))
              (op (logior #x40 (ash y 3) z)))
          (push `(defz80 ,op
                         ,(intern (format nil "LD-~A-~A" dst src) :isa.z80)
                         ,(format nil "LD ~A, ~A" dst src)
                   ,@(unless (= y z) `((set-reg ,dst (reg ,src))))
                   (set-reg q 0))
                forms))))
    `(progn ,@(nreverse forms))))

(define-z80-ld-rr)

;;; ---- 8-bit ALU A, r (56 ops) -----------------------------------------------------------------------

(defmacro define-z80-alu-r ()
  (let ((forms nil)
        (mnems #("ADD" "ADC" "SUB" "SBC" "AND" "XOR" "OR" "CP")))
    (dotimes (opk 8)
      (dolist (z '(0 1 2 3 4 5 7))
        (let* ((src (z80-reg-sym z))
               (mn (aref mnems opk))
               (op (logior #x80 (ash opk 3) z))
               (name (intern (format nil "~A-~A" mn src) :isa.z80))
               (doc (format nil "~A A, ~A" mn src))
               (body
                 (case opk
                   (0 `((let* ((av (reg a)) (vv (reg ,src))
                               (sum (wrap 16 (+ av vv)))
                               (rv (logand sum #xFF))
                               (hc (if (> (+ (logand av #x0F) (logand vv #x0F)) #x0F) #x10 0))
                               (ov (if (= (logand (logxor (logxor av vv) #xFF) (logxor av rv) #x80) #x80) #x04 0))
                               (cf (if (> sum #xFF) #x01 0))
                               (nf (logior (logand rv #xA8) (if (= rv 0) #x40 0) hc ov cf)))
                          (set-reg a rv) (set-reg f nf) (set-reg q nf))))
                   (1 `((let* ((av (reg a)) (vv (reg ,src)) (cy (logand (reg f) #x01))
                               (sum (wrap 16 (+ (+ av vv) cy)))
                               (rv (logand sum #xFF))
                               (hc (if (> (+ (+ (logand av #x0F) (logand vv #x0F)) cy) #x0F) #x10 0))
                               (ov (if (= (logand (logxor (logxor av vv) #xFF) (logxor av rv) #x80) #x80) #x04 0))
                               (cf (if (> sum #xFF) #x01 0))
                               (nf (logior (logand rv #xA8) (if (= rv 0) #x40 0) hc ov cf)))
                          (set-reg a rv) (set-reg f nf) (set-reg q nf))))
                   (2 `((let* ((av (reg a)) (vv (reg ,src))
                               (diff (wrap 16 (- av vv)))
                               (rv (logand diff #xFF))
                               (hc (if (/= (logand (wrap 8 (- (logand av #x0F) (logand vv #x0F))) #x10) 0) #x10 0))
                               (ov (if (= (logand (logxor av vv) (logxor av rv) #x80) #x80) #x04 0))
                               (cf (if (/= (logand diff #x100) 0) #x01 0))
                               (nf (logior (logand rv #xA8) (if (= rv 0) #x40 0) hc ov #x02 cf)))
                          (set-reg a rv) (set-reg f nf) (set-reg q nf))))
                   (3 `((let* ((av (reg a)) (vv (reg ,src)) (cy (logand (reg f) #x01))
                               (diff (wrap 16 (- (- av vv) cy)))
                               (rv (logand diff #xFF))
                               (hc (if (/= (logand (wrap 8 (- (- (logand av #x0F) (logand vv #x0F)) cy)) #x10) 0) #x10 0))
                               (ov (if (= (logand (logxor av vv) (logxor av rv) #x80) #x80) #x04 0))
                               (cf (if (/= (logand diff #x100) 0) #x01 0))
                               (nf (logior (logand rv #xA8) (if (= rv 0) #x40 0) hc ov #x02 cf)))
                          (set-reg a rv) (set-reg f nf) (set-reg q nf))))
                   (4 `((let* ((rv (logand (reg a) (reg ,src)))
                               (px1 (logxor rv (ash rv -4)))
                               (px2 (logxor px1 (ash px1 -2)))
                               (px3 (logxor px2 (ash px2 -1)))
                               (pf (if (= (logand px3 1) 0) #x04 0))
                               (nf (logior (logand rv #xA8) (if (= rv 0) #x40 0) pf #x10)))
                          (set-reg a rv) (set-reg f nf) (set-reg q nf))))
                   (5 `((let* ((rv (logxor (reg a) (reg ,src)))
                               (px1 (logxor rv (ash rv -4)))
                               (px2 (logxor px1 (ash px1 -2)))
                               (px3 (logxor px2 (ash px2 -1)))
                               (pf (if (= (logand px3 1) 0) #x04 0))
                               (nf (logior (logand rv #xA8) (if (= rv 0) #x40 0) pf)))
                          (set-reg a rv) (set-reg f nf) (set-reg q nf))))
                   (6 `((let* ((rv (logior (reg a) (reg ,src)))
                               (px1 (logxor rv (ash rv -4)))
                               (px2 (logxor px1 (ash px1 -2)))
                               (px3 (logxor px2 (ash px2 -1)))
                               (pf (if (= (logand px3 1) 0) #x04 0))
                               (nf (logior (logand rv #xA8) (if (= rv 0) #x40 0) pf)))
                          (set-reg a rv) (set-reg f nf) (set-reg q nf))))
                   (t `((let* ((av (reg a)) (vv (reg ,src))
                               (diff (wrap 16 (- av vv)))
                               (rv (logand diff #xFF))
                               (hc (if (/= (logand (wrap 8 (- (logand av #x0F) (logand vv #x0F))) #x10) 0) #x10 0))
                               (ov (if (= (logand (logxor av vv) (logxor av rv) #x80) #x80) #x04 0))
                               (cf (if (/= (logand diff #x100) 0) #x01 0))
                               (nf (logior (logand rv #x80) (if (= rv 0) #x40 0) (logand vv #x28) hc ov #x02 cf)))
                          (set-reg f nf) (set-reg q nf)))))))
          (push `(defz80 ,op ,name ,doc ,@body) forms))))
    `(progn ,@(nreverse forms))))

(define-z80-alu-r)

;;; ---- opcode decoder --------------------------------------------------------------------------------

(defmacro define-z80-decode ()
  (let ((cases nil))
    (dotimes (op 256)
      (let ((name (aref *z80-opcode-insns* op)))
        (when name
          (let ((insn (find-insn 'z80 name)))
            (when insn
              (push `(,op ,(insn-index insn)) cases))))))
    `(defun z80-decode (insn)
       "decode an unprefixed Z80 opcode byte to its DEFINSN index, or -1 if not a native 1-byte op"
       (declare (type u32 insn))
       (case (logand insn #xFF)
         ,@(nreverse cases)
         (t -1)))))

(define-z80-decode)
