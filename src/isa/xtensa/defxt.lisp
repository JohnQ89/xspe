;;;; defxt.lisp - Xtensa encodings (generated, gen/opcodes.lisp) and DEFXT, an instruction's semantics joined to its encoding by name.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The instruction word. An instruction is 24 bits, or 16 bits with the
;;;; Code Density Option [XTISA] 3.5.4, 7.1. The step reads three bytes at
;;;; the PC as one 24-bit word in the configuration's byte order: little-
;;;; endian, the first byte is bits 7..0; big-endian, the first byte is bits
;;;; 23..16 (exec.lisp, XTENSA-FETCH). A 16-bit instruction is then the
;;;; word's first two bytes, and the third byte (the next instruction's) is
;;;; not decoded. The big-endian word is not the little-endian one with its
;;;; bytes swapped: the units of its format are in the reverse order, each
;;;; with its own bits in their order [XTISA] 7.1.
;;;;
;;;; The encodings come from the configurations' own tables in QEMU
;;;; [QEMUXT] through tools/isagen/xtensa.lisp, one form per instruction:
;;;;
;;;;   (defxtenc extui :in (:de233 :kc705be :lx106)
;;;;     :le "op2:4 010 saehi:1 rr:4 saelo:4 tt:4 0000"
;;;;     :be "0000 tt:4 saelo:4 rr:4 010 saehi:1 op2:4"
;;;;     :ar (rr tt) :syntax "extui arr, art, sae, op2p1")
;;;;
;;;; DEFXTENC only records it: the word in the two byte orders, the models
;;;; that have it, and its AR registers. The fields r, s and t are RR, SS and
;;;; TT (T is Lisp's); the others keep the table's names, hi and lo for the
;;;; two pieces of one. The semantics name the instruction:
;;;;
;;;;   (defxt name options... body)
;;;;
;;;; is its DEFINSN when the build's configuration has it, and nothing when
;;;; only another one has. A name that no table has is an error. Options:
;;;;
;;;;   (:asm "mnemonic" operand...)   the assembler's operands (asm.lisp)
;;;;   (:doc "...")
;;;;   (:quad form)      the quad of the window overflow test of [XTISA]
;;;;                     4.7.1.3 (state.lisp, WINDOW-CHECK) as a form (ENTRY).
;;;;                     Without it the test is of the highest AR that the
;;;;                     table says the instruction names
;;;;   (:privileged)     a privileged instruction: in a ring other than 0
;;;;                     a privileged instruction exception [XTISA] 4.4.1.5
;;;;   (:option f)       the option of the instruction's register: the table
;;;;                     has the encoding in a configuration without it, where
;;;;                     it is an illegal instruction ([QEMUXT] translate.c,
;;;;                     test_exceptions_sr)
;;;;
;;;; The body runs in a block XT-SEM, which a raise leaves (state.lisp).
;;;;
;;;; A form of the table that no DEFXT describes is a DEFINSN all the same,
;;;; UNSOURCED (DEFINE-UNSOURCED, exec.lisp): the decoder knows it, and to run
;;;; it stops with its name.

(in-package :isa.xtensa)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defvar *xt-encodings* (make-hash-table :test 'eq)
    "name -> (encoding ar syntax bytes) in the build's configuration, or :ELSEWHERE when only others have it")
  (defvar *xt-names* nil "the names of the build's configuration, the last of the table first")

  (defun xt-note-encoding (name models le be ar syntax bytes)
    (cond ((member (symbol-name (isa-model 'xtensa)) models :key #'symbol-name :test #'string=)
           (unless (consp (gethash name *xt-encodings*)) (push name *xt-names*))
           (setf (gethash name *xt-encodings*) (list (if (xt-big-p) be le) ar syntax bytes)))
          ((null (gethash name *xt-encodings*)) (setf (gethash name *xt-encodings*) :elsewhere)))
    name)

  (defun xt-names () "the table's names in the build's configuration, in its order" (reverse *xt-names*))

  (defun xt-entry (name)
    "the table's (encoding ar syntax bytes) of NAME, NIL when the build's configuration does not have it"
    (let ((e (gethash name *xt-encodings*)))
      (cond ((null e) (error "DEFXT ~S: no such encoding in gen/opcodes.lisp" name))
            ((consp e) e))))

  (defun xt-encoding (name) "the 24-bit encoding string of NAME, or NIL" (first (xt-entry name)))

  (defun xt-ar-quad (ar)
    "the quad of the highest AR of AR (fields and register numbers), a form"
    (let ((qs (mapcar (lambda (a) (if (integerp a) (floor a 4) `(ash ,a -2))) ar)))
      (if (rest qs) `(max ,@qs) (or (first qs) 0)))))

(defmacro defxtenc (name &key in le be ar bytes syntax)
  `(eval-when (:compile-toplevel :load-toplevel :execute)
     (xt-note-encoding ',name ',in ,le ,be ',ar ,syntax ,bytes)))

(defmacro defxt (name &rest options-and-body)
  (let ((entry (xt-entry name)) (opts nil) (quad nil) (priv nil) (there t) (body options-and-body))
    (loop while (and (consp (car body)) (keywordp (caar body)))
          do (let ((o (pop body)))
               (case (car o)
                 (:quad (setq quad (second o)))
                 (:privileged (setq priv t))
                 (:option (setq there (xt-model-has (second o))))
                 (t (push o opts)))))
    (when entry
      (let* ((q (or quad (xt-ar-quad (second entry))))
             (b (if (eql q 0) `(progn ,@body) `(window-check ,q ,@body))))
        (when priv (setq b `(privileged ,b)))
        `(definsn xtensa ,name ,(first entry) ,@(nreverse opts)
           (block xt-sem ,(if there b '(raise :illegal)) 0))))))

;; one body for several instructions, whose assembler operands are OPERANDS
(defmacro defxt* (names operands &rest options-and-body)
  `(progn ,@(mapcar (lambda (n) `(defxt ,n (:asm ,(string-downcase (symbol-name n)) ,@operands) ,@options-and-body))
                    names)))

;; the table's forms that no DEFXT above describes (README.md lists them)
(defmacro define-unsourced ()
  (let ((there (make-hash-table :test 'eq)))
    (dolist (i (isa-insn-list 'xtensa)) (setf (gethash (insn-name i) there) t))
    `(progn
       ,@(loop for name in (xt-names)
               for (encoding nil syntax bytes) = (xt-entry name)
               unless (gethash name there)
                 collect `(definsn xtensa ,name ,encoding (:doc ,syntax)
                            (unsourced ,(if bytes
                                            (format nil "[QEMUXT]: a bundle of ~D bytes, names and encodings only" bytes)
                                            "[QEMUXT]: name and encoding only")))))))

;;; ---- immediates [XTISA] 7.2, 6 ----------------------------------------------------

;; B4CONST and B4CONSTU: the branch-immediate tables [XTISA] 6, BEQI, BLTUI
(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *b4const* '(-1 1 2 3 4 5 6 7 8 10 12 16 32 64 128 256))
  (defparameter *b4constu* '(32768 65536 2 3 4 5 6 7 8 10 12 16 32 64 128 256)))

(defmacro b4const (r)
  `(case ,r ,@(loop for v in *b4const* for i from 0 collect `(,i ,(wrap 32 v))) (t 0)))
(defmacro b4constu (r)
  `(case ,r ,@(loop for v in *b4constu* for i from 0 collect `(,i ,v)) (t 0)))

;; a branch's target: the instruction's address + 4 + OFFSET [XTISA] 6, BEQ
(defmacro br-target (offset) `(pc-rel (+ 4 ,offset)))

;; an AR as a signed 32-bit integer
(defmacro sar32 (n) `(sext 32 (reg ar ,n)))
