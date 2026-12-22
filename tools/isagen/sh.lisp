;;;; sh.lisp - the SuperH opcode table of GNU binutils as src/isa/sh/gen/opcodes.lisp (was tools/shgen)
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Settings: in (binutils' opcodes/sh-opc.h, GPL-3.0-or-later), version (the binutils version), targets
;;;; (NAME:ARCH/NAME:ARCH...). It reads the header's macros and enums and the table sh_table[], and writes one
;;;;
;;;;   (defshenc add.i.n "0111 n:4 i:8" :in (:sh1 :sh2 :sh3 :sh4)
;;;;     :syntax "add #imm,Rn")
;;;;
;;;; per encoding of the targets. The encoding is the 16-bit instruction word MSB first, in the notation of
;;;; definsn (src/core/isa.lisp): runs of 0/1 for the fixed nibbles, name:width for an operand field. The fields,
;;;; from binutils' nibble kinds (sh_nibble_type, and the disassembler opcodes/sh-dis.c for where each kind sits):
;;;;
;;;;   n:4 m:4   REG_N, REG_M: a general register (or an FPU register: the instruction says which); binutils
;;;;             names the first register nibble n, also where the manual calls it m (LDC Rm,SR)
;;;;   dn:3      REG_N_D, the nibble nnn0: a double register DR(2 dn)
;;;;   vn:2 vm:2 REG_NM, the nibble nnmm: the vectors FV(4 vn), FV(4 vm)
;;;;   vn:2      REG_N_B01, the nibble nn01 of FTRV: FV(4 vn)
;;;;   b:3       REG_B, the nibble 1bbb: the banked register Rb_BANK
;;;;   i:8       IMM0_8S, IMM0_8U, IMM1_8: an 8-bit immediate (the semantics say whether it is signed)
;;;;   d:4 d:8 d:12   a displacement: IMM0_4, IMM1_4 and their BY2 and BY4 forms, IMM0_8BY2/BY4,
;;;;             PCRELIMM_8BY2/BY4, BRANCH_8, BRANCH_12 (the semantics scale it and say whether it is signed)
;;;;
;;;; The name of an instruction is binutils' mnemonic ('/' written '-': cmp-eq, bt-s) with a tag for each
;;;; operand, joined by '.': i (#imm), n m (Rn Rm), r0, d (a branch target), atn atm (@Rn @Rm), pin pim (@Rn+
;;;; @Rm+), pdn pdm (@-Rn @-Rm), dispn dispm (@(disp,Rn)), r0n r0m (@(R0,Rn)), dispgbr (@(disp,GBR)), r0gbr
;;;; (@(R0,GBR)), disppc (@(disp,PC)), bank (Rn_BANK), the control registers by name (sr gbr vbr ssr spc sgr dbr
;;;; mach macl pr), frn frm drn drm xdn xdm fvn fvm xmtrx fr0 fpul fpscr for the FPU. Two keys that would get
;;;; one name get -2, -3 ... in table order.
;;;;
;;;; Targets. NAME is a model (src/isa/sh/model), ARCH one of binutils' arch sets (sh1 sh2 sh2e sh-dsp sh3
;;;; sh3-nommu sh3e sh4 sh4-nofpu sh4a ...). An entry is in a target when binutils' own test,
;;;; SH_MERGE_ARCH_SET_VALID, holds for the entry's arch and the target's: a base architecture, an MMU kind and
;;;; a coprocessor kind in common. The 32-bit SH-2A entries (arch_op32) are left out.
;;;;
;;;; One encoding per key (match, mask) and target: the first entry of the table in the target names it. The
;;;; other entries of the key in the target are its other spellings, which FPSCR.PR or FPSCR.SZ choose at run
;;;; time (fadd FRm,FRn and fadd DRm,DRn) or which are aliases (bt.s, bt/s): :also lists them. A key whose
;;;; targets choose different first entries is written once per entry, each with its targets in :in.
;;;;
;;;; The output depends only on the table, so a rerun gives identical bytes.

(in-package :isagen)

;;; ---- the table

(defparameter *sh-archs* '("sh1" "sh2" "sh2e" "sh-dsp" "sh2a" "sh2a-nofpu" "sh3-nommu" "sh3" "sh3e" "sh3-dsp" "sh4"
                           "sh4-nofpu" "sh4-nommu-nofpu" "sh4a" "sh4a-nofpu" "sh4al-dsp"))

(defun sh-nibble-field (k)
  "the field text and width in nibbles of a nibble kind; NIL when it is not one of a 16-bit CPU instruction"
  (cond ((string= k "REG_N") (values "n:4" 1))
        ((string= k "REG_M") (values "m:4" 1))
        ((string= k "REG_N_D") (values "dn:3 0" 1))
        ((string= k "REG_NM") (values "vn:2 vm:2" 1))
        ((string= k "REG_N_B01") (values "vn:2 01" 1))
        ((string= k "REG_B") (values "1 b:3" 1))
        ((member k '("IMM0_4" "IMM0_4BY2" "IMM0_4BY4" "IMM1_4" "IMM1_4BY2" "IMM1_4BY4") :test #'string=) (values "d:4" 1))
        ((member k '("IMM0_8S" "IMM0_8U" "IMM1_8") :test #'string=) (values "i:8" 2))
        ((member k '("IMM0_8BY2" "IMM0_8BY4" "IMM1_8BY2" "IMM1_8BY4" "PCRELIMM_8BY2" "PCRELIMM_8BY4" "BRANCH_8")
                 :test #'string=)
         (values "d:8" 2))
        ((string= k "BRANCH_12") (values "d:12" 3))
        (t nil)))

(defparameter *sh-arg-tags*
  '(("A_IMM" "i" "#imm") ("A_REG_N" "n" "Rn") ("A_REG_M" "m" "Rm") ("A_R0" "r0" "R0") ("A_BDISP12" "d" "label")
    ("A_BDISP8" "d" "label") ("A_IND_N" "atn" "@Rn") ("A_IND_M" "atm" "@Rm") ("A_INC_N" "pin" "@Rn+")
    ("A_INC_M" "pim" "@Rm+") ("A_DEC_N" "pdn" "@-Rn") ("A_DEC_M" "pdm" "@-Rm") ("A_DISP_REG_N" "dispn" "@(disp,Rn)")
    ("A_DISP_REG_M" "dispm" "@(disp,Rm)") ("A_IND_R0_REG_N" "r0n" "@(R0,Rn)") ("A_IND_R0_REG_M" "r0m" "@(R0,Rm)")
    ("A_DISP_GBR" "dispgbr" "@(disp,GBR)") ("A_R0_GBR" "r0gbr" "@(R0,GBR)") ("A_DISP_PC" "disppc" "@(disp,PC)")
    ("A_REG_B" "bank" "Rb_BANK") ("A_SR" "sr" "SR") ("A_GBR" "gbr" "GBR") ("A_VBR" "vbr" "VBR") ("A_SSR" "ssr" "SSR")
    ("A_SPC" "spc" "SPC") ("A_SGR" "sgr" "SGR") ("A_DBR" "dbr" "DBR") ("A_MACH" "mach" "MACH") ("A_MACL" "macl" "MACL")
    ("A_PR" "pr" "PR") ("F_REG_N" "frn" "FRn") ("F_REG_M" "frm" "FRm") ("D_REG_N" "drn" "DRn") ("D_REG_M" "drm" "DRm")
    ("DX_REG_N" "xdn" "XDn") ("DX_REG_M" "xdm" "XDm") ("V_REG_N" "fvn" "FVn") ("V_REG_M" "fvm" "FVm")
    ("XMTRX_M4" "xmtrx" "XMTRX") ("F_FR0" "fr0" "FR0") ("FPUL_N" "fpul" "FPUL") ("FPUL_M" "fpul" "FPUL")
    ("FPSCR_N" "fpscr" "FPSCR") ("FPSCR_M" "fpscr" "FPSCR")))

;; an entry: (name args nibbles arch) from the table; built: match mask enc tags syntax
(defstruct (sh-entry (:constructor make-sh-entry (index name args nibbles arch)))
  index name args nibbles arch (match 0) (mask 0) (enc "") (tags "") (syntax ""))

(defun sh-build (c e op32)
  "fill E's encoding and text: T when E is a 16-bit instruction this generator reads"
  (unless (zerop (logand (sh-entry-arch e) op32))
    (return-from sh-build nil))
  (let ((pos 16) (match 0) (mask 0) (enc nil) (hexf (gethash "HEX_F" (cpp-enums c))))
    (loop for k from 0 below 9 while (> pos 0)
          do (let* ((tn (or (nth k (sh-entry-nibbles e)) 0))
                    (tv (if (eql tn 0) 0 (gethash tn (cpp-enums c)))))
               (if (<= tv hexf)
                   (progn (decf pos 4)
                          (setq match (logior match (ash tv pos)) mask (logior mask (ash #xF pos)))
                          (push (format nil "~4,'0B" tv) enc))
                   (multiple-value-bind (f nibs) (sh-nibble-field tn)
                     (unless f (return-from sh-build nil))
                     (decf pos (* 4 nibs))
                     (cond ((string= tn "REG_N_D") (setq mask (logior mask (ash 1 pos))))
                           ((string= tn "REG_N_B01") (setq mask (logior mask (ash 3 pos)) match (logior match (ash 1 pos))))
                           ((string= tn "REG_B") (setq mask (logior mask (ash 8 pos)) match (logior match (ash 8 pos)))))
                     (push f enc)))))
    (unless (zerop pos) (die "~A: ~D bits" (sh-entry-name e) (- 16 pos)))
    (let ((tags nil) (syntax (sh-entry-name e)) (a 0))
      (loop for arg in (sh-entry-args e) while (and (< a 4) (not (eql arg 0)) (string/= arg "A_END"))
            do (let ((x (assoc arg *sh-arg-tags* :test #'string=)))
                 (unless x (return-from sh-build nil))
                 (push (second x) tags)
                 (setq syntax (format nil "~A~A~A" syntax (if (zerop a) " " ",") (third x)))
                 (incf a)))
      (setf (sh-entry-match e) match (sh-entry-mask e) mask
            (sh-entry-enc e) (format nil "~{~A~^ ~}" (reverse enc))
            (sh-entry-tags e) (format nil "~{~A~^.~}" (reverse tags))
            (sh-entry-syntax e) syntax)
      t)))

(defun sh-lisp-string (s)
  (with-output-to-string (o)
    (write-char #\" o)
    (loop for c across s do (when (find c "\"\\") (write-char #\\ o)) (write-char c o))
    (write-char #\" o)))

(defun sh ()
  (let* ((c (cpp-read (need-setting "in")))
         (version (need-setting "version"))
         (targets (mapcar (lambda (tg)
                            (let ((colon (position #\: tg)))
                              (unless (and colon (plusp colon)) (die "bad target ~A (NAME:ARCH)" tg))
                              (let ((arch (subseq tg (1+ colon))))
                                (unless (member arch *sh-archs* :test #'string=) (die "unknown arch ~A" arch))
                                (cons (subseq tg 0 colon)
                                      (cpp-eval c (list (cons :id (format nil "arch_~A" (substitute #\_ #\- arch)))))))))
                          (split (need-setting "targets") "/")))
         (op32 (cpp-eval c (list (cons :id "arch_op32"))))
         (valid (make-hash-table :test #'equal))
         (table (loop for elt in (cpp-array c "sh_table") for i from 0
                      for f = (rest elt)
                      while (cpp-string (first f))
                      collect (make-sh-entry i (cpp-string (first f))
                                             (mapcar #'cpp-name (rest (second f)))
                                             (mapcar #'cpp-name (rest (third f)))
                                             (ldb (byte 32 0) (cpp-value c (fourth f))))))
         (entries nil))
    (when (null targets) (die "no target"))
    (labels ((in-target (e tg)
               (let ((key (cons (sh-entry-arch e) (cdr tg))))
                 (multiple-value-bind (v found) (gethash key valid)
                   (if found v
                       (setf (gethash key valid)
                             (/= 0 (cpp-eval c (list (cons :id "SH_MERGE_ARCH_SET_VALID") "("
                                                      (cons :int (car key)) "," (cons :int (cdr key)) ")"))))))))
             (same-key (a b) (and (= (sh-entry-match a) (sh-entry-match b)) (= (sh-entry-mask a) (sh-entry-mask b)))))
      (dolist (e table)
        (when (and (sh-build c e op32) (some (lambda (tg) (in-target e tg)) targets))
          (push e entries)))
      (setq entries (coerce (nreverse entries) 'simple-vector))
      ;; an entry of a target that the generator cannot read is an error
      (dolist (e table)
        (when (zerop (logand (sh-entry-arch e) op32))
          (dolist (tg targets)
            (when (and (in-target e tg) (not (sh-build c e op32)))
              (die "~A (table entry ~D) in target ~A: an operand sh.lisp does not read"
                   (sh-entry-name e) (sh-entry-index e) (car tg))))))
      (let* ((ne (length entries)) (nt (length targets))
             (chosen (let ((v (make-array nt))) (dotimes (k nt v) (setf (aref v k) (make-array ne :initial-element nil)))))
             (done (make-array ne :initial-element nil))
             (names nil))
        ;; each target's entry for each key: the first in table order
        (loop for tg in targets for ti from 0
              do (dotimes (i ne)
                   (when (and (in-target (aref entries i) tg)
                              (loop for j from 0 below i
                                    never (and (same-key (aref entries j) (aref entries i))
                                               (in-target (aref entries j) tg))))
                     (setf (aref (aref chosen ti) i) t))))
        (emit-line ";;;; opcodes.lisp - SuperH instruction encodings (generated, do not edit).")
        (emit-line ";;;; SPDX-License-Identifier: GPL-3.0-or-later")
        (emit-line ";;;;")
        (emit ";;;; GENERATED by tools/isagen (sh.lisp) from GNU binutils ~A, opcodes/sh-opc.h~%" version)
        (emit ";;;; (GPL-3.0-or-later) [BINUTILS], for the targets~{ ~A~}.~%" (mapcar #'car targets))
        (emit-line ";;;; Do not edit: build with -DXSPE_REGEN=ON and run the target sh-regen")
        (emit-line ";;;; (src/isa/sh/README.md). Each line: the instruction word MSB first")
        (emit-line ";;;; (tools/isagen/sh.lisp gives the field names), the models that have the")
        (emit-line ";;;; encoding, binutils' syntax, and the other spellings of the same word.")
        (emit-line)
        (emit-line "(in-package :isa.sh)")
        (emit-line)
        (dotimes (i ne)
          (unless (aref done i)
            (let ((ei (aref entries i)) (seen nil))
              (loop for j from i below ne do (when (same-key (aref entries j) ei) (setf (aref done j) t)))
              (flet ((first-of (ti)
                       (loop for j from i below ne
                             when (and (aref (aref chosen ti) j) (same-key (aref entries j) ei)) return j)))
                ;; the distinct first entries of this key, in target order
                (dotimes (ti nt)
                  (let ((cj (first-of ti)))
                    (when (and cj (not (member cj seen))) (setq seen (append seen (list cj))))))
                (dolist (sj seen)
                  (let* ((e (aref entries sj))
                         (base (format nil "~A~A~A" (substitute #\- #\/ (sh-entry-name e))
                                       (if (plusp (length (sh-entry-tags e))) "." "") (sh-entry-tags e)))
                         (name (loop for dup from 1
                                     for cand = (if (= dup 1) base (format nil "~A-~D" base dup))
                                     unless (find-if (lambda (x) (and (string= (car x) cand) (/= (cdr x) sj))) names)
                                       return cand))
                         (also nil))
                    (setq names (append names (list (cons name sj))))
                    (emit "(defshenc ~A \"~A\" :in (~{:~A~^ ~})~%  :syntax ~A" name (sh-entry-enc e)
                          (loop for tg in targets for ti from 0 when (eql (first-of ti) sj) collect (car tg))
                          (sh-lisp-string (sh-entry-syntax e)))
                    ;; the other spellings of the key in these targets
                    (dotimes (j ne)
                      (let ((x (aref entries j)))
                        (when (and (/= j sj) (same-key x e)
                                   (loop for tg in targets for ti from 0
                                         thereis (and (eql (first-of ti) sj) (in-target x tg))))
                          (emit (if also " " "~%  :also ("))
                          (emit "~A" (sh-lisp-string (sh-entry-syntax x)))
                          (setq also t))))
                    (emit-line (if also "))" ")"))))))))))))

(sh)
