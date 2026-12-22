;;;; ia64.lisp - the IA-64 opcode tables of GNU binutils as src/isa/ia64/gen/opcodes.lisp (was tools/ia64gen)
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Settings: dir (a binutils source tree, GPL-3.0-or-later), version (its version). It reads binutils' own
;;;; tables as the preprocessor gives them: opcodes/ia64-opc-{a,i,m,b,f,x}.c, the instruction tables of the
;;;; assembler and the disassembler, and bfd/cpu-ia64-opc.c, the operand table (each operand's bit fields), with
;;;; include/opcode/ia64.h and opcodes/ia64-opc.h. It writes one
;;;;
;;;;   (defia64enc add/r1.r2.r3.c1 "00- 1000 - 00 0 0000 01 r3:7 r2:7 r1:7 qp:6"
;;;;     :type :a :ops (:r1 :r2 :r3 :c1) :syntax "add r1=r2,r3,1")
;;;;
;;;; per encoding (a key: a unit, a match and a mask). The encoding is 44 bits MSB first in the notation of
;;;; definsn (src/core/isa.lisp): 3 bits of the execution unit the slot is decoded for (src/isa/ia64/README.md,
;;;; "Slots"), then the 41-bit instruction slot. The unit bits: 000 the I-unit, 001 the M-unit, 00- either
;;;; (binutils' A type: the integer ALU instructions that both units run, [ITANIUM] Vol. 3, 3.2), 010 the F-unit,
;;;; 011 the B-unit, 100 the X slot of an MLX bundle (binutils' X type; the L slot's bits are no field of the
;;;; word, :lslot names them). In the slot: runs of 0/1 for the bits of the entry's mask, name:width for an
;;;; operand field, - for a bit that is neither (an ignored field).
;;;;
;;;; Fields. qp:6 (bits 5-0, the qualifying predicate) for every entry whose mask leaves those bits. The others
;;;; are the pieces of each operand's bit fields in elf64_ia64_operands[] (bfd/cpu-ia64-opc.c), each named as
;;;; the instruction formats of [ITANIUM] Vol. 3, 4.1 name it (*IA64-PIECE-NAMES*: r1 r2 r3, f1-f4, p1 p2, b1 b2,
;;;; ar3 cr3, imm7b imm6d imm9d imm5c s i ...). Three operands lie partly in the L slot (their table entry has no
;;;; field: binutils inserts them by hand): IMMU62 (break.x, nop.x, hint.x: imm20a and i in the X slot, imm41 the
;;;; whole L slot), IMMU64 (movl: imm7b imm9d imm5c ic i, and imm41) and TGT64 (brl: imm20b and i, and imm39 the
;;;; L slot's bits 40-2) [ITANIUM] Vol. 3, 4.7 (X1-X5).
;;;;
;;;; Names. An encoding is named by binutils' mnemonic, its completers included (ld8.s.nta), and, where two
;;;; encodings have one mnemonic, by the mnemonic, '/' and its operand kinds joined by '.' (add/r1.r2.r3,
;;;; add/r1.r2.r3.c1). An entry whose words all belong to another entry's (a PSEUDO entry of binutils, which is
;;;; another spelling: mov f1=f3 for fmerge.s f1=f3,f3; or one whose mask is a superset of the other's, which
;;;; fixes an operand: mov r1=r3 for adds r1=0,r3) is no encoding of its own: :also lists its syntax under the
;;;; general entry. The general entry of a key is the first in table order that is not a PSEUDO entry.
;;;;
;;;; Two encodings that overlap without one holding the other are an error, as is an operand the generator does
;;;; not name. The output depends only on the tables, so a rerun gives identical bytes.

(in-package :isagen)

;;; ---- the tables

;; the kind names of the operands, in enum ia64_opnd order (include/opcode/ia64.h)
(defparameter *ia64-kind-names*
  #("nil" "ar.csd" "ar.ccv" "ar.pfs" "c1" "c8" "c16" "gr0" "ip" "pr" "pr.rot" "psr" "psr.l" "psr.um"
    "ar3" "b1" "b2" "cr3" "f1" "f2" "f3" "f4" "p1" "p2" "r1" "r2" "r3" "r3_2" "dahr3" "mr3"
    "cpuid_r3" "dbr_r3" "dtr_r3" "itr_r3" "ibr_r3" "msr_r3" "pkr_r3" "pmc_r3" "pmd_r3" "dahr_r3" "rr_r3"
    "ccnt5" "cnt2a" "cnt2b" "cnt2c" "cnt5" "cnt6" "cpos6a" "cpos6b" "cpos6c" "imm1" "immu2"
    "immu5b" "immu7a" "immu7b" "sof" "sol" "sor" "imm8" "imm8u4" "imm8m1" "imm8m1u4" "imm8m1u8"
    "immu9" "imm9a" "imm9b" "imm14" "immu16" "imm17" "immu19" "immu21" "imm22" "immu24" "imm44"
    "immu62" "immu64" "inc3" "len4" "len6" "mbtype4" "mhtype8" "pos6" "tag13" "tag13b" "tgt25"
    "tgt25b" "tgt25c" "tgt64" "ldxmov" "cnt6a" "strd5b"))

;; the names of each operand's pieces (elf64_ia64_operands[k].field[0..3], in that order), as [ITANIUM] Vol. 3,
;; 4.1 names the fields; an operand absent here has no field (a constant) or is refused
(defparameter *ia64-piece-names*
  '(("AR3" "ar3") ("B1" "b1") ("B2" "b2") ("CR3" "cr3") ("F1" "f1") ("F2" "f2") ("F3" "f3") ("F4" "f4")
    ("P1" "p1") ("P2" "p2") ("R1" "r1") ("R2" "r2") ("R3" "r3") ("R3_2" "r3") ("DAHR3" "dahr3")
    ("MR3" "r3") ("CPUID_R3" "r3") ("DBR_R3" "r3") ("DTR_R3" "r3") ("ITR_R3" "r3") ("IBR_R3" "r3")
    ("MSR_R3" "r3") ("PKR_R3" "r3") ("PMC_R3" "r3") ("PMD_R3" "r3") ("DAHR_R3" "r3") ("RR_R3" "r3")
    ("CCNT5" "ccount5c") ("CNT2a" "ct2d") ("CNT2b" "ct2d") ("CNT2c" "ct2d") ("CNT5" "count5b") ("CNT6" "count6d")
    ("CPOS6a" "cpos6c") ("CPOS6b" "cpos6b") ("CPOS6c" "cpos6d") ("IMM1" "s") ("IMMU2" "i2b") ("IMMU5b" "imm5b")
    ("IMMU7a" "amask7b") ("IMMU7b" "omask7c") ("SOF" "sof") ("SOL" "sol") ("SOR" "sor") ("IMM8" "imm7b" "s")
    ("IMM8U4" "imm7b" "s") ("IMM8M1" "imm7b" "s") ("IMM8M1U4" "imm7b" "s") ("IMM8M1U8" "imm7b" "s")
    ("IMMU9" "fc2" "fclass7c") ("IMM9a" "imm7a" "i" "s") ("IMM9b" "imm7b" "i" "s") ("IMM14" "imm7b" "imm6d" "s")
    ("IMMU16" "imm4a" "imm11a" "i") ("IMM17" "mask7a" "mask8c" "s") ("IMMU19" "imm4a" "imm14a" "i")
    ("IMMU21" "imm20a" "i") ("IMM22" "imm7b" "imm9d" "imm5c" "s") ("IMMU24" "imm21a" "i2d" "i")
    ("IMM44" "imm27a" "s") ("INC3" "inc3") ("LEN4" "len4d") ("LEN6" "len6d") ("MBTYPE4" "mbt4c")
    ("MHTYPE8" "mht8c") ("POS6" "pos6b") ("TAG13" "timm7a" "t2e") ("TAG13b" "timm9c") ("TGT25" "imm20a" "s")
    ("TGT25b" "imm7a" "imm13c" "s") ("TGT25c" "imm20b" "s") ("CNT6a" "cnt6a") ("STRD5b" "strd5b")))

;; the X-slot pieces (name bits shift) of the three operands that binutils inserts by hand, and their L-slot
;; field ([ITANIUM] Vol. 3, 4.7)
(defparameter *ia64-long-opnds*
  '(("IMMU62" (("imm20a" 20 6) ("i" 1 36)) "imm41" 41 0)
    ("IMMU64" (("imm7b" 7 13) ("imm9d" 9 27) ("imm5c" 5 22) ("ic" 1 21) ("i" 1 36)) "imm41" 41 0)
    ("TGT64" (("imm20b" 20 13) ("i" 1 36)) "imm39" 39 2)))

(defparameter *ia64-flags*
  '(("IA64_OPCODE_FIRST" . ":first") ("IA64_OPCODE_LAST" . ":last") ("IA64_OPCODE_PRIV" . ":priv")
    ("IA64_OPCODE_SLOT2" . ":slot2") ("IA64_OPCODE_NO_PRED" . ":no-pred") ("IA64_OPCODE_MOD_RRBS" . ":mod-rrbs")
    ("IA64_OPCODE_POSTINC" . ":postinc") ("IA64_OPCODE_X_IN_MLX" . ":x-in-mlx")))

(defstruct (ia64-entry (:constructor make-ia64-entry (index name type nout match mask operands flags)))
  index name type nout match mask operands flags
  (units 0) (enc "") (sig "") (syntax "") (lslot nil) (canon nil) (owner -1) (key-name ""))

(defun ia64-lisp-string (s)
  (with-output-to-string (o)
    (write-char #\" o)
    (loop for c across s do (when (find c "\"\\") (write-char #\\ o)) (write-char c o))
    (write-char #\" o)))

(defun ia64 ()
  (let* ((dir (need-setting "dir"))
         (version (need-setting "version"))
         (h (format nil "~A/include/opcode/ia64.h" dir))
         (oc (cpp-read-pp (list h (format nil "~A/bfd/cpu-ia64-opc.c" dir)) '(("NULL" . 0))))
         (enum (lambda (n) (multiple-value-bind (v found) (gethash n (cpp-enums oc))
                             (unless found (die "no enumerator ~A" n))
                             v)))
         (macro (lambda (n) (cpp-eval oc (list (cons :id n)))))
         (count (funcall enum "IA64_OPND_COUNT"))
         ;; each operand: (class str ((bits shift) ...))
         (operands (coerce (mapcar (lambda (elt)
                                     (let ((f (rest elt)))
                                       (list (cpp-value oc (first f)) (cpp-string (fourth f))
                                             (loop for p in (rest (fifth f))
                                                   collect (list (cpp-value oc (second p)) (cpp-value oc (third p)))))))
                                   (cpp-array oc "elf64_ia64_operands" nil))
                           'simple-vector))
         (cst (funcall enum "IA64_OPND_CLASS_CST")) (reg (funcall enum "IA64_OPND_CLASS_REG"))
         (ind (funcall enum "IA64_OPND_CLASS_IND"))
         (pieces (let ((v (make-array count :initial-element nil)))
                   (dolist (p *ia64-piece-names* v)
                     (setf (aref v (funcall enum (format nil "IA64_OPND_~A" (first p)))) (rest p)))))
         (longs (mapcar (lambda (l) (cons (funcall enum (format nil "IA64_OPND_~A" (first l))) (rest l)))
                        *ia64-long-opnds*))
         (mr3 (funcall enum "IA64_OPND_MR3")) (ldxmov (funcall enum "IA64_OPND_LDXMOV"))
         (types (mapcar (lambda (x) (cons (funcall enum (format nil "IA64_TYPE_~A" (car x))) (cdr x)))
                        '(("A" 3 ":a") ("I" 1 ":i") ("M" 2 ":m") ("F" 4 ":f") ("B" 8 ":b") ("X" 16 ":x"))))
         (pseudo (funcall macro "IA64_OPCODE_PSEUDO"))
         (flags (mapcar (lambda (f) (cons (funcall macro (car f)) (cdr f))) *ia64-flags*))
         (entries nil) (index 0))
    (unless (= count (length *ia64-kind-names*))
      (die "~D operand kinds in ia64.h, ~D named here" count (length *ia64-kind-names*)))
    (when (/= count (length operands)) (die "~D operands for ~D kinds" (length operands) count))
    ;; the instruction tables, each file with its own macros
    (dolist (u '("a" "i" "m" "b" "f" "x"))
      (let ((c (cpp-read-pp (list h (format nil "~A/opcodes/ia64-opc.h" dir) (format nil "~A/opcodes/ia64-opc-~A.c" dir u))
                               '(("NULL" . 0)))))
        (dolist (elt (cpp-array c (format nil "ia64_opcodes_~A" u) nil))
          (let* ((f (rest elt)) (name (cpp-string (first f))))
            (unless name (return))
            (push (make-ia64-entry index name (cpp-value c (second f)) (cpp-value c (third f))
                                   (ldb (byte 64 0) (cpp-value c (fourth f))) (ldb (byte 64 0) (cpp-value c (fifth f)))
                                   (loop for x in (rest (sixth f)) for k from 0
                                         for v = (cpp-value c x) while (and (< k 5) (/= v 0)) collect v)
                                   (cpp-value c (seventh f)))
                  entries)
            (incf index)))))
    (setq entries (coerce (nreverse entries) 'simple-vector))
    (labels ((kind (k) (aref *ia64-kind-names* k))
             (build (e)
               (let ((own (make-array 41 :initial-element nil)) (width (make-array 41 :initial-element 0))
                     (name (ia64-entry-name e)) (match (ia64-entry-match e)) (mask (ia64-entry-mask e))
                     (ty (or (assoc (ia64-entry-type e) types) (die "an entry of type ~D" (ia64-entry-type e)))))
                 (setf (ia64-entry-units e) (second ty))
                 (unless (zerop (logandc2 match mask)) (die "~A: opcode bits outside its mask" name))
                 (dotimes (b 41)
                   (when (logbitp b mask) (setf (aref own b) (if (logbitp b match) "1" "0"))))
                 (flet ((fixed-p (x) (or (equal x "0") (equal x "1"))))
                   ;; the operands' fields
                   (dolist (k (ia64-entry-operands e))
                     (let ((l (assoc k longs)) (o (aref operands k)) (pn (aref pieces k)))
                       (cond (l
                              (dolist (x (second l))
                                (destructuring-bind (xn w s) x
                                  (loop for b from s below (+ s w)
                                        do (when (aref own b) (die "~A: ~A over bit ~D" name xn b))
                                           (setf (aref own b) xn))
                                  (setf (aref width (+ s w -1)) w)))
                              (setf (ia64-entry-lslot e) (cddr l)))
                             ((or (= (first o) cst) (= k ldxmov)))
                             (t
                              (unless pn (die "~A: operand ~A has no field names" name (kind k)))
                              (loop for (w s) in (third o) for p from 0 while (and (< p 4) (> w 0))
                                    do (let ((pname (or (nth p pn) (die "~A: operand ~A piece ~D has no name" name (kind k) p))))
                                         (loop for b from s below (+ s w)
                                               do (when (and (aref own b) (not (and (not (fixed-p (aref own b)))
                                                                                    (string= (aref own b) pname))))
                                                    (die "~A: ~A over bit ~D (~A)" name pname b (aref own b)))
                                                  (setf (aref own b) pname))
                                         (setf (aref width (+ s w -1)) w)))))))
                   ;; the qualifying predicate: bits 5-0 when the mask and the operands leave them all
                   (when (loop for b below 6 never (aref own b))
                     (dotimes (b 6) (setf (aref own b) "qp"))
                     (setf (aref width 5) 6))
                   ;; a name twice in one word is an error (definsn's)
                   (dotimes (b 41)
                     (when (plusp (aref width b))
                       (loop for j from (1+ b) below 41
                             do (when (and (plusp (aref width j)) (equal (aref own b) (aref own j)))
                                  (die "~A: field ~A twice" name (aref own b))))))
                   ;; the word, MSB first
                   (setf (ia64-entry-enc e)
                         (with-output-to-string (s)
                           (write-string (case (second ty) (1 "000") (2 "001") (3 "00-") (4 "010") (8 "011") (16 "100")) s)
                           (let ((b 40))
                             (loop while (>= b 0)
                                   do (write-char #\Space s)
                                      (cond ((null (aref own b))
                                             (loop while (and (>= b 0) (null (aref own b))) do (write-char #\- s) (decf b)))
                                            ((fixed-p (aref own b))
                                             (loop while (and (>= b 0) (fixed-p (aref own b)))
                                                   do (write-string (aref own b) s) (decf b)))
                                            (t
                                             (when (zerop (aref width b))
                                               (die "~A: field ~A has no top bit at ~D" name (aref own b) b))
                                             (format s "~A:~D" (aref own b) (aref width b))
                                             (decf b (aref width b)))))))))
                 ;; the operand kinds and the syntax
                 (let ((nout (ia64-entry-nout e)))
                   (setf (ia64-entry-sig e) (format nil "~{~A~^.~}" (mapcar #'kind (ia64-entry-operands e)))
                         (ia64-entry-syntax e)
                         (with-output-to-string (s)
                           (write-string name s)
                           (loop for k in (ia64-entry-operands e) for i from 0
                                 do (write-string (cond ((= i 0) " ") ((= i nout) "=") (t ",")) s)
                                    (let ((o (aref operands k)) (pn (aref pieces k)))
                                      (write-string
                                       (cond ((= k mr3) "[r3]")
                                             ((= (first o) cst) (second o))
                                             ((= (first o) reg) (if pn (first pn) (kind k)))
                                             ((= (first o) ind) (format nil "~A[r3]" (second o)))
                                             (t (kind k)))
                                       s)))))))))
      (map nil #'build entries)
      (let* ((ne (length entries))
             (general (map 'simple-vector (lambda (e) (zerop (logand (ia64-entry-flags e) pseudo))) entries))
             (masks (remove-duplicates (map 'list #'ia64-entry-mask entries)))
             (by-key (let ((tab (make-hash-table :test #'equal)))
                       (loop for i from (1- ne) downto 0
                             do (let ((e (aref entries i)))
                                  (push i (gethash (cons (ia64-entry-mask e) (ia64-entry-match e)) tab))))
                       tab)))
        (labels ((within (a b)
                   ;; every word of A is a word of B
                   (and (zerop (logandc2 (ia64-entry-units a) (ia64-entry-units b)))
                        (zerop (logandc2 (ia64-entry-mask b) (ia64-entry-mask a)))
                        (= (logand (ia64-entry-match a) (ia64-entry-mask b)) (ia64-entry-match b))))
                 (holders (a)
                   ;; the entries B, in table order, whose mask and match hold the words of A (units unchecked)
                   (sort (loop for m in masks
                               when (zerop (logandc2 m (ia64-entry-mask a)))
                                 append (copy-list (gethash (cons m (logand (ia64-entry-match a) m)) by-key)))
                         #'<)))
          ;; canonical: a general entry whose words no earlier general entry holds, and that no other general
          ;; entry holds with fewer fixed bits
          (dotimes (i ne)
            (let ((e (aref entries i)))
              (setf (ia64-entry-canon e)
                    (and (aref general i)
                         (notany (lambda (j)
                                   (let ((f (aref entries j)))
                                     (and (/= j i) (aref general j) (within e f) (not (and (within f e) (> j i))))))
                                 (holders e))))))
          ;; the owner of each other entry: the canonical entry that holds it
          (dotimes (i ne)
            (let ((e (aref entries i)))
              (unless (ia64-entry-canon e)
                (setf (ia64-entry-owner e)
                      (or (find-if (lambda (j) (and (ia64-entry-canon (aref entries j)) (within e (aref entries j))))
                                   (holders e))
                          (die "~A (~A): no encoding holds its words" (ia64-entry-name e) (ia64-entry-sig e)))))))
          ;; no two encodings overlap: the pairs that share a unit and the major opcode (bits 40-37), and each
          ;; pair with an entry whose mask leaves those bits
          (let ((groups (make-hash-table :test #'equal)) (wild nil) (canon nil))
            (loop for i from (1- ne) downto 0
                  do (let ((e (aref entries i)))
                       (when (ia64-entry-canon e)
                         (push i canon)
                         (if (= (ldb (byte 4 37) (ia64-entry-mask e)) #xF)
                             (dolist (u '(1 2 4 8 16))
                               (when (/= 0 (logand u (ia64-entry-units e)))
                                 (push i (gethash (cons u (ldb (byte 4 37) (ia64-entry-match e))) groups))))
                             (push i wild)))))
            (flet ((check (i j)
                     (let ((a (aref entries i)) (b (aref entries j)))
                       (when (and (/= 0 (logand (ia64-entry-units a) (ia64-entry-units b)))
                                  (zerop (logand (logxor (ia64-entry-match a) (ia64-entry-match b))
                                                 (ia64-entry-mask a) (ia64-entry-mask b))))
                         (die "~A (~A) and ~A (~A) overlap" (ia64-entry-name a) (ia64-entry-sig a)
                              (ia64-entry-name b) (ia64-entry-sig b))))))
              (maphash (lambda (k g)
                         (declare (ignore k))
                         (loop for (i . rest) on g do (dolist (j rest) (check i j))))
                       groups)
              (dolist (i wild)
                (dolist (j canon) (when (and (/= i j) (not (and (member j wild) (< j i)))) (check (min i j) (max i j)))))))
          ;; names: the mnemonic, with the operand kinds where two encodings share it
          (let ((count (make-hash-table :test #'equal)) (names (make-hash-table :test #'equal)))
            (dotimes (i ne)
              (let ((e (aref entries i)))
                (when (ia64-entry-canon e) (incf (gethash (ia64-entry-name e) count 0)))))
            (dotimes (i ne)
              (let ((e (aref entries i)))
                (when (ia64-entry-canon e)
                  (let ((n (string-downcase (if (> (gethash (ia64-entry-name e) count) 1)
                                                (format nil "~A/~A" (ia64-entry-name e) (ia64-entry-sig e))
                                                (ia64-entry-name e)))))
                    (when (gethash n names) (die "two encodings named ~A" n))
                    (setf (gethash n names) t (ia64-entry-key-name e) n))))))
          (let ((also (make-array ne :initial-element nil)))
            (loop for j from (1- ne) downto 0
                  do (let ((o (ia64-entry-owner (aref entries j)))) (when (>= o 0) (push j (aref also o)))))
            (emit-line ";;;; opcodes.lisp - IA-64 instruction encodings (generated, do not edit).")
            (emit-line ";;;; SPDX-License-Identifier: GPL-3.0-or-later")
            (emit-line ";;;;")
            (emit ";;;; GENERATED by tools/isagen (ia64.lisp) from GNU binutils ~A, opcodes/ia64-opc-*.c~%" version)
            (emit-line ";;;; and bfd/cpu-ia64-opc.c (GPL-3.0-or-later) [BINUTILS]. Do not edit: build with")
            (emit-line ";;;; -DXSPE_REGEN=ON and run the target ia64-regen (src/isa/ia64/README.md). Each")
            (emit-line ";;;; line: the name, the 44-bit word MSB first (the unit, then the slot;")
            (emit-line ";;;; tools/isagen/ia64.lisp gives the field names), binutils' type, the operand")
            (emit-line ";;;; kinds, binutils' flags, the L slot's field, the syntax and the other")
            (emit-line ";;;; spellings of the same words.")
            (emit-line)
            (emit-line "(in-package :isa.ia64)")
            (emit-line)
            (dotimes (i ne)
              (let ((e (aref entries i)))
                (when (ia64-entry-canon e)
                  (emit "(defia64enc ~A \"~A\" :type ~A~%  :ops (~{:~A~^ ~})" (ia64-entry-key-name e) (ia64-entry-enc e)
                        (third (assoc (ia64-entry-type e) types)) (mapcar #'kind (ia64-entry-operands e)))
                  (let ((fl (loop for f in flags when (/= 0 (logand (car f) (ia64-entry-flags e))) collect (cdr f))))
                    (when fl (emit " :flags (~{~A~^ ~})" fl)))
                  (when (ia64-entry-lslot e)
                    (emit " :lslot (~{~A~^ ~})" (ia64-entry-lslot e)))
                  (emit "~%  :syntax ~A" (ia64-lisp-string (ia64-entry-syntax e)))
                  (when (aref also i)
                    (emit "~%  :also (~{~A~^ ~})"
                          (mapcar (lambda (j) (ia64-lisp-string (ia64-entry-syntax (aref entries j)))) (aref also i))))
                  (emit-line ")"))))))))))

(ia64)
