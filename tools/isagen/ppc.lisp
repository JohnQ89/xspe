;;;; ppc.lisp - the Gekko's paired singles of GNU binutils as src/isa/ppc/gen/ps.lisp (was tools/ppcgen)
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Settings: dir (a binutils source tree, GPL-3.0-or-later), version (its version). It reads
;;;; include/opcode/ppc.h and opcodes/ppc-opc.c (the macros, and the tables powerpc_opcodes and
;;;; powerpc_operands: the masks, opcodes and operand fields are the values binutils' assembler and disassembler
;;;; use) and writes one
;;;;
;;;;   (defppcenc ps_add "000100 frt:5 fra:5 frb:5 ..... 10101 rc:1" :args (frt fra frb))
;;;;
;;;; per machine instruction of PPC_OPCODE_PPCPS (extended mnemonics, marked EXT, left out), the paired singles
;;;; of the 750CL and the Gekko (ps_*, psq_l, psq_st and their forms, dcbz_l), ENCODING being the word MSB first
;;;; in the notation of definsn (src/core/isa.lisp): runs of 0/1 for the bits of the entry's mask, name:width for
;;;; an operand field, '.' for bits neither fixed nor an operand. :args are the operand fields in assembler
;;;; order. An entry named NAME. (the record form) is folded into NAME's as the field rc:1 when the two differ
;;;; only in bit 0; one with no such partner is an error.
;;;;
;;;; Operand fields are named by what binutils says they are: an FPR at bit 21, 16, 11 or 6 is frt, fra, frb or
;;;; frc; a GPR at 21, 16 or 11 is rt, ra or rb; a CR field at 23 is bf; the quantized loads' and stores' own are
;;;; d (12 bits at 0, signed), w (1 bit at 15 or 10) and i (3 bits at 12 or 7). Any other operand stops the run
;;;; with its place, so a new binutils with another operand is said, not guessed.
;;;;
;;;; The output depends only on the tables, so a rerun gives identical bytes.

(in-package :isagen)

;;; ---- the table

(defstruct (ppc-entry (:constructor make-ppc-entry (name opcode mask flags deprecated operands)))
  name opcode mask flags deprecated operands)

(defun ppc ()
  (let* ((dir (need-setting "dir"))
         (version (need-setting "version"))
         (c (cpp-read (list (format nil "~A/include/opcode/ppc.h" dir) (format nil "~A/opcodes/ppc-opc.c" dir))))
         (macro (lambda (n) (cpp-eval c (list (cons :id n)))))
         (ps (funcall macro "PPC_OPCODE_PPCPS"))
         (raw (funcall macro "PPC_OPCODE_RAW"))
         (o-fpr (funcall macro "PPC_OPERAND_FPR"))
         (o-gpr (logior (funcall macro "PPC_OPERAND_GPR") (funcall macro "PPC_OPERAND_GPR_0")))
         (o-cr (funcall macro "PPC_OPERAND_CR_REG"))
         (o-signed (funcall macro "PPC_OPERAND_SIGNED"))
         (operands (coerce (cpp-array c "powerpc_operands" nil) 'simple-vector))
         (opcodes (remove-if-not
                   (lambda (e) (/= 0 (logand (ppc-entry-flags e) ps)))
                   (mapcar (lambda (elt)
                             (let ((f (rest elt)))
                               (make-ppc-entry (cpp-string (first f))
                                               ;; the flags first: only the paired singles are read further
                                               (second f) (third f) (ldb (byte 64 0) (cpp-value c (fourth f)))
                                               (fifth f) (sixth f))))
                           (cpp-array c "powerpc_opcodes" nil))))
         (n 0))
    ;; the rest of each paired-single entry
    (dolist (e opcodes)
      (setf (ppc-entry-opcode e) (ldb (byte 64 0) (cpp-value c (ppc-entry-opcode e)))
            (ppc-entry-mask e) (ldb (byte 64 0) (cpp-value c (ppc-entry-mask e)))
            (ppc-entry-deprecated e) (ldb (byte 64 0) (cpp-value c (ppc-entry-deprecated e)))
            (ppc-entry-operands e) (loop for x in (rest (ppc-entry-operands e)) for k from 0
                                         for v = (cpp-value c x)
                                         while (and (< k 8) (/= v 0)) collect v)))
    (labels ((operand (o)
               ;; (bitm shift flags) of operand O
               (let ((f (rest (aref operands o))))
                 (list (ldb (byte 64 0) (cpp-value c (first f))) (cpp-value c (second f))
                       (ldb (byte 64 0) (cpp-value c (fifth f))))))
             (field-name (name o)
               (destructuring-bind (bitm shift f) (operand o)
                 (when (< shift 0) (die "~A: an operand that is shifted right" name))
                 (or (cond ((/= 0 (logand f o-fpr))
                            (unless (= bitm #x1f) (die "~A: an FPR operand wider or narrower than 5 bits" name))
                            (case shift (21 "frt") (16 "fra") (11 "frb") (6 "frc")))
                           ((/= 0 (logand f o-gpr))
                            (unless (= bitm #x1f) (die "~A: a GPR operand wider or narrower than 5 bits" name))
                            (case shift (21 "rt") (16 "ra") (11 "rb")))
                           ((/= 0 (logand f o-cr))
                            (and (= bitm 7) (= shift 23) "bf"))
                           ((and (= bitm #xfff) (= shift 0) (/= 0 (logand f o-signed))) "d")
                           ((and (= bitm 1) (or (= shift 15) (= shift 10))) "w")
                           ((and (= bitm 7) (or (= shift 12) (= shift 7))) "i"))
                     (die "~A: an operand ppc.lisp does not name: bitm #x~(~X~) shift ~D flags #x~(~X~)" name bitm shift f))))
             (machine-p (p) (and (/= 0 (logand (ppc-entry-flags p) ps)) (zerop (logand (ppc-entry-deprecated p) raw))))
             (encode (e rc)
               ;; the encoding string of E and its operand names; rc: bit 0 is rc:1
               (let ((field (make-array 32 :initial-element nil))
                     (mask (ldb (byte 32 0) (ppc-entry-mask e))) (opc (ldb (byte 32 0) (ppc-entry-opcode e)))
                     (args nil) (name (ppc-entry-name e)))
                 (dolist (o (ppc-entry-operands e))
                   (let* ((nm (field-name name o)) (d (operand o))
                          (bits (ldb (byte 32 0) (ash (first d) (second d)))))
                     (unless (zerop (logand bits mask)) (die "~A: an operand over the opcode's fixed bits" name))
                     (dotimes (b 32)
                       (when (logbitp (- 31 b) bits)
                         (when (aref field b) (die "~A: two operands over one bit" name))
                         (setf (aref field b) nm)))
                     (push nm args)))
                 (when rc
                   (when (aref field 31) (die "~A: rc over an operand" name))
                   (setf (aref field 31) "rc" mask (logandc2 mask 1)))
                 (values
                  (let ((parts nil) (b 0))
                    (loop while (< b 32)
                          do (if (aref field b)
                                 (let ((w 1))
                                   (loop while (and (< (+ b w) 32) (equal (aref field (+ b w)) (aref field b))) do (incf w))
                                   (push (format nil "~A:~D" (aref field b) w) parts)
                                   (incf b w))
                                 (push (with-output-to-string (s)
                                         (loop while (and (< b 32) (not (aref field b)))
                                               do (let ((bit (- 31 b)))
                                                    (write-char (if (logbitp bit mask) (if (logbitp bit opc) #\1 #\0) #\.) s))
                                                  (incf b)))
                                       parts)))
                    (format nil "~{~A~^ ~}" (nreverse parts)))
                  (nreverse args)))))
      (emit-line ";;;; ps.lisp - the Gekko's paired-single encodings (generated, do not edit).")
      (emit-line ";;;; SPDX-License-Identifier: GPL-3.0-or-later")
      (emit-line ";;;;")
      (emit ";;;; GENERATED by tools/isagen (ppc.lisp) from GNU binutils ~A, opcodes/ppc-opc.c~%" version)
      (emit-line ";;;; (GPL-3.0-or-later): the entries of PPC_OPCODE_PPCPS. Do not edit: build with")
      (emit-line ";;;; -DXSPE_REGEN=ON and run the target ppc-regen (src/isa/ppc/README.md).")
      (emit-line)
      (emit-line "(in-package :isa.ppc)")
      (emit-line)
      (dolist (e opcodes)
        ;; the machine instructions alone: an extended mnemonic (EXT, PPC_OPCODE_RAW in the deprecated column:
        ;; mfgqr) is another spelling of one
        (when (machine-p e)
          (let* ((name (ppc-entry-name e)) (len (length name)))
            (if (char= (char name (1- len)) #\.)
                ;; the record form: folded into its partner, which must be there
                (unless (find-if (lambda (p)
                                   (and (machine-p p) (string= (ppc-entry-name p) name :end2 (1- len))
                                        (= (length (ppc-entry-name p)) (1- len))
                                        (= (ppc-entry-mask p) (ppc-entry-mask e)) (logbitp 0 (ppc-entry-mask p))
                                        (= (ppc-entry-opcode p) (logandc2 (ppc-entry-opcode e) 1))
                                        (logbitp 0 (ppc-entry-opcode e))))
                                 opcodes)
                  (die "~A: a record form with no plain form to fold into" name))
                ;; a plain form with a record form beside it takes rc:1
                (let ((rc (find-if (lambda (p)
                                     (and (= (length (ppc-entry-name p)) (1+ len))
                                          (char= (char (ppc-entry-name p) len) #\.)
                                          (string= (ppc-entry-name p) name :end1 len)
                                          (= (ppc-entry-mask p) (ppc-entry-mask e))
                                          (= (ppc-entry-opcode p) (logior (ppc-entry-opcode e) 1))
                                          (logbitp 0 (ppc-entry-mask e)) (not (logbitp 0 (ppc-entry-opcode e)))))
                                   opcodes)))
                  (when (or (zerop (ldb (byte 32 0) (ppc-entry-mask e))) (/= 0 (ash (ppc-entry-mask e) -32)))
                    (die "~A: not a 32-bit encoding" name))
                  (multiple-value-bind (enc args) (encode e rc)
                    (emit "(defppcenc ~A \"~A\" :args (~{~A~^ ~}))~%" name enc args)
                    (incf n))))))))))

(ppc)
