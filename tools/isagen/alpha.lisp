;;;; alpha.lisp - the Alpha AXP opcode table of GNU binutils as src/isa/alpha/gen/opcodes.lisp (was tools/alphagen)
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Settings: dir (a binutils source tree, GPL-3.0-or-later), version (its version), targets (NAME:EXT,EXT.../...:
;;;; one per CPU model of src/isa/alpha/model, with the extensions of its AMASK [AAH]: base, bwx, fix, cix, mvi).
;;;; It reads include/opcode/alpha.h and opcodes/alpha-opc.c (the macros, and the tables alpha_opcodes[] and
;;;; alpha_operands[]) and writes one
;;;;
;;;;   (defalphaenc addl.i "010000 ra:5 lit:8 1 0000000 rc:5" :in (:ev4 ...)
;;;;     :ext :base :syntax "addl Ra,#lit,Rc")
;;;;
;;;; per encoding of the targets. The encoding is the 32-bit instruction word MSB first, in the notation of
;;;; definsn (src/core/isa.lisp): runs of 0/1 for the bits of the entry's mask, name:width for an operand field,
;;;; '.' for a bit that is neither (the operate format's bits 15-13 in its register form, which the handbook
;;;; calls SBZ [AAH] 3.3.3).
;;;;
;;;; Fields, from alpha_operands[] (each operand's width and shift):
;;;;   ra rb rc    the integer registers at bits 25-21, 20-16, 4-0
;;;;   fa fb fc    the floating registers at the same places
;;;;   lit         the operate format's 8-bit literal, bits 20-13
;;;;   disp        the memory format's 16-bit displacement (bits 15-0) or the branch format's 21-bit one
;;;;               (bits 20-0)
;;;;   hint        JMP/JSR/RET/JSR_COROUTINE's 14-bit hint, bits 13-0
;;;;   palfn       CALL_PAL's 26-bit function, bits 25-0
;;;; A register operand that binutils writes as "must be R31/F31" (its fake operands ZA ZB ZC) is a field all
;;;; the same, named by its place: the decoder does not test it, the semantics read or ignore it as the handbook
;;;; says. Its class (r or f) is the class of the entry's other register operands: f when the entry has a
;;;; floating register.
;;;;
;;;; Names. An instruction is named by binutils' mnemonic, with .i for the literal form of an operate
;;;; instruction (addl, addl.i) and its qualifiers after '/' as binutils writes them (addt/sui, cvttq/svc). The
;;;; name of a key (an encoding: match and mask) is the mnemonic that binutils' disassembler prints for a general
;;;; word of it: the first entry in table order with no fake operand (or, when every entry has one, the first
;;;; entry). An entry whose words all belong to another key's general entry (sextl in addl, mov in or, halt in
;;;; call_pal, unop in ldq_u) is another spelling of that key: :also lists its syntax.
;;;;
;;;; Extensions. binutils tags its entries BASE, BWX, CIX and MAX (the handbook's MVI). Its CIX tag holds two
;;;; extensions of the handbook [AAH] 4.? *(unverified)*, AMASK bit 1 FIX (the floating-point extension: the
;;;; square roots and ITOFx of opcode 14, FTOIx of opcode 1C) and bit 2 CIX (the count extension: CTPOP CTLZ
;;;; CTTZ of opcode 1C); the generator splits it by the opcode and the function: an entry of opcode 14, or of
;;;; opcode 1C in the floating-point format, is fix, else cix. The EV4-, EV5- and EV6-specific entries
;;;; (binutils' EV4, EV5, EV6 tags: the PALcode instructions HW_MFPR, HW_LD, HW_REI ... of each chip) are left
;;;; out: those opcodes (19 1B 1D 1E 1F) are reserved for PALcode, and an instruction of them outside PAL mode
;;;; is an OPCDEC [AAH] 6.? *(unverified)*. The PALcode is the machine's (src/isa/alpha/README.md), so the
;;;; generic entries pal19 ... pal1f (binutils BASE) name them.
;;;;
;;;; An overlap of two encodings in one target is an error, as is an operand the generator does not read. The
;;;; output depends only on the table, so a rerun gives identical bytes.

(in-package :isagen)

;;; ---- the table

(defparameter *alpha-exts* '(("base" . 1) ("bwx" . 2) ("fix" . 4) ("cix" . 8) ("mvi" . 16)))

(defstruct (alpha-entry (:constructor make-alpha-entry (name opcode mask flags operands)))
  name opcode mask flags operands (match 0) (ext 0) (general t) (key-name "") (enc "") (syntax ""))

(defun alpha-macro (c name) (cpp-eval c (list (cons :id name))))

(defun alpha-ext-of (flags op)
  "the extension bit of a table entry, or 0 for one left out; FLAGS: binutils' BASE BWX CIX MAX"
  (destructuring-bind (base bwx cix max) flags
    (let ((f (alpha-entry-flags op)) (major (logand (ash (alpha-entry-opcode op) -26) #x3F)))
      (cond ((and (zerop (logand f base)) (zerop (logand f (logior bwx cix max))))
             0)                         ; an EV4/EV5/EV6 PALcode instruction
            ((/= 0 (logand f bwx)) 2)
            ((/= 0 (logand f max)) 16)
            ((/= 0 (logand f cix))
             ;; opcode 14; opcode 1C's floating-point format (FTOIT FTOIS): its mask holds the 11-bit function
             (if (or (= major #x14) (and (= major #x1C) (= (alpha-entry-mask op) #xFC00FFE0))) 4 8))
            (t 1)))))

(defun alpha ()
  (let* ((dir (need-setting "dir"))
         (version (need-setting "version"))
         (c (cpp-read (list (format nil "~A/include/opcode/alpha.h" dir) (format nil "~A/opcodes/alpha-opc.c" dir))))
         (targets (mapcar (lambda (tg)
                            (let ((colon (position #\: tg)) (exts 0))
                              (unless (and colon (plusp colon)) (die "bad target ~A (NAME:EXT,...)" tg))
                              (dolist (e (split (subseq tg (1+ colon)) ","))
                                (let ((x (assoc e *alpha-exts* :test #'string=)))
                                  (unless x (die "unknown extension ~A" e))
                                  (setq exts (logior exts (cdr x)))))
                              (cons (subseq tg 0 colon) exts)))
                          (split (need-setting "targets") "/")))
         ;; the operands: (bits shift flags), by index
         (operands (coerce (mapcar (lambda (o)
                                     (let ((f (rest o)))
                                       (list (cpp-value c (first f)) (cpp-value c (second f))
                                             (cpp-value c (fourth f)))))
                                   (cpp-array c "alpha_operands"))
                           'simple-vector))
         (flags (mapcar (lambda (n) (alpha-macro c n)) '("AXP_OPCODE_BASE" "AXP_OPCODE_BWX" "AXP_OPCODE_CIX" "AXP_OPCODE_MAX")))
         (fake (alpha-macro c "AXP_OPERAND_FAKE"))
         (fpr (alpha-macro c "AXP_OPERAND_FPR"))
         (o (let ((h (make-hash-table :test #'equal)))
              (dolist (n '("RA" "RB" "RC" "FA" "FB" "FC" "ZA" "ZB" "ZC" "PRB" "CPRB" "RBA" "RCA" "DRC1" "DRC2" "DFC1"
                           "DFC2" "LIT" "MDISP" "BDISP" "PALFN" "JMPHINT" "RETHINT") h)
                (setf (gethash n h) (alpha-macro c n)))))
         (nops (1+ (gethash "RETHINT" o)))
         (entries nil))
    (when (null targets) (die "no target"))
    (labels ((is (x n) (= x (gethash n o)))
             (is-fake (x) (/= 0 (logand (third (aref operands x)) fake)))
             (ops (e) (loop for x in (alpha-entry-operands e) for k from 0 while (and (< k 4) (/= x 0)) collect x))
             (field-name (e x)
               (let ((f (some (lambda (y) (/= 0 (logand (third (aref operands y)) fpr))) (ops e))))
                 (cond ((is x "RA") "ra")
                       ((or (is x "RB") (is x "PRB") (is x "CPRB")) "rb")
                       ((or (is x "RC") (is x "DRC1") (is x "DRC2")) "rc")
                       ((is x "FA") "fa") ((is x "FB") "fb")
                       ((or (is x "FC") (is x "DFC1") (is x "DFC2")) "fc")
                       ((is x "ZA") (if f "fa" "ra")) ((is x "ZB") (if f "fb" "rb")) ((is x "ZC") (if f "fc" "rc"))
                       ((is x "LIT") "lit")
                       ((or (is x "MDISP") (is x "BDISP")) "disp")
                       ((is x "PALFN") "palfn")
                       ((or (is x "JMPHINT") (is x "RETHINT")) "hint"))))
             (operand-syntax (x)
               (cond ((is x "RA") "Ra") ((is x "RB") "Rb")
                     ((or (is x "RC") (is x "DRC1") (is x "DRC2")) "Rc")
                     ((is x "FA") "Fa") ((is x "FB") "Fb")
                     ((or (is x "FC") (is x "DFC1") (is x "DFC2")) "Fc")
                     ((or (is x "PRB") (is x "CPRB")) "(Rb)")
                     ((is x "LIT") "#lit") ((is x "MDISP") "disp") ((is x "BDISP") "label") ((is x "PALFN") "palfn")
                     ((or (is x "JMPHINT") (is x "RETHINT")) "hint")))
             (build (e)
               (let ((owner (make-array 32 :initial-element nil)) (lit nil) (mask (alpha-entry-mask e)))
                 (setf (alpha-entry-match e) (logand (alpha-entry-opcode e) mask)
                       (alpha-entry-ext e) (alpha-ext-of flags e)
                       (alpha-entry-general e) (notany #'is-fake (ops e)))
                 (dolist (x (ops e))
                   (when (>= x nops) (die "~A: operand ~D not read" (alpha-entry-name e) x))
                   (unless (or (is x "RBA") (is x "RCA")) ; a copy of another field
                     (let ((f (or (field-name e x) (die "~A: operand ~D not read" (alpha-entry-name e) x)))
                           (d (aref operands x)))
                       (when (is x "LIT") (setq lit t))
                       (loop for b from (second d) below (+ (second d) (first d))
                             do (when (logbitp b mask) (die "~A: operand ~A over a fixed bit" (alpha-entry-name e) f))
                                (when (and (aref owner b) (string/= (aref owner b) f))
                                  (die "~A: operands ~A and ~A overlap" (alpha-entry-name e) (aref owner b) f))
                                (setf (aref owner b) f)))))
                 (setf (alpha-entry-enc e)
                       (let ((parts nil) (b 31) (match (alpha-entry-match e)))
                         (loop while (>= b 0)
                               do (cond ((logbitp b mask)
                                         (push (with-output-to-string (s)
                                                 (loop while (and (>= b 0) (logbitp b mask))
                                                       do (write-char (if (logbitp b match) #\1 #\0) s) (decf b)))
                                               parts))
                                        ((aref owner b)
                                         (let ((f (aref owner b)) (lo b))
                                           (loop while (and (> lo 0) (equal (aref owner (1- lo)) f)) do (decf lo))
                                           (push (format nil "~A:~D" f (1+ (- b lo))) parts)
                                           (setq b (1- lo))))
                                        (t
                                         (push (with-output-to-string (s)
                                                 (loop while (and (>= b 0) (not (logbitp b mask)) (not (aref owner b)))
                                                       do (write-char #\. s) (decf b)))
                                               parts))))
                         (format nil "~{~A~^ ~}" (nreverse parts))))
                 (setf (alpha-entry-key-name e) (format nil "~A~A" (alpha-entry-name e) (if lit ".i" "")))
                 (setf (alpha-entry-syntax e)
                       (let ((s (alpha-entry-name e)) (first t))
                         (dolist (x (ops e) s)
                           (let ((y (operand-syntax x)))
                             (when (and y (not (is-fake x)))
                               (setq s (if (is x "PRB") (format nil "~A~A" s y)
                                           (format nil "~A~A~A" s (if first " " ",") y))
                                     first nil)))))))))
      (dolist (elt (cpp-array c "alpha_opcodes"))
        (let* ((f (rest elt))
               (e (make-alpha-entry (cpp-string (first f)) (ldb (byte 32 0) (cpp-value c (second f)))
                                    (ldb (byte 32 0) (cpp-value c (third f))) (cpp-value c (fourth f))
                                    (mapcar (lambda (x) (cpp-value c x)) (rest (fifth f))))))
          (unless (zerop (alpha-ext-of flags e))
            (build e)
            (push e entries))))
      (let* ((entries (coerce (nreverse entries) 'simple-vector))
             (ne (length entries)) (nt (length targets))
             (tv (coerce targets 'simple-vector))
             (matches (map 'simple-vector #'alpha-entry-match entries))
             (masks (map 'simple-vector #'alpha-entry-mask entries))
             (general (map 'simple-vector #'alpha-entry-general entries))
             (exts (map 'simple-vector #'alpha-entry-ext entries))
             ;; the entries by mask, then by match: the keys that hold a word are found by a lookup per mask
             (distinct-masks (remove-duplicates (coerce masks 'list)))
             (by-key (let ((h (make-hash-table :test #'equal)))
                       (loop for i from (1- ne) downto 0
                             do (push i (gethash (cons (aref masks i) (aref matches i)) h)))
                       h))
             ;; for each distinct extension set, by its targets' exts: canon and the also lists
             (canon-of (make-hash-table))
             (also-of (make-hash-table)))
        (labels ((holders (i)
                   ;; the entries whose key holds every word of I, in table order
                   (sort (loop for m in distinct-masks
                               when (= (logand (aref masks i) m) m)
                                 append (copy-list (gethash (cons m (logand (aref matches i) m)) by-key)))
                         #'<))
                 (state (x)
                   ;; (canon . also) for the extension set X
                   (or (gethash x canon-of)
                       (let ((canon (make-array ne :initial-element nil))
                             (also (make-array ne :initial-element nil)))
                         (flet ((in (i) (/= 0 (logand (aref exts i) x))))
                           ;; the entry naming I's key, or -1 when I's words belong to another key's general entry
                           (flet ((key-owner (i)
                                    (if (some (lambda (j) (and (in j) (aref general j)
                                                               (not (and (= (aref masks j) (aref masks i))
                                                                         (= (aref matches j) (aref matches i))))))
                                              (holders i))
                                        -1
                                        (let ((same (remove-if-not #'in (gethash (cons (aref masks i) (aref matches i)) by-key))))
                                          (or (find-if (lambda (j) (aref general j)) same) (first same) -1)))))
                             (dotimes (i ne)
                               (when (and (in i) (= (key-owner i) i)) (setf (aref canon i) t)))
                             ;; the canonical entry whose key holds I's words, for each I not canonical
                             (dotimes (j ne)
                               (when (and (in j) (not (aref canon j)))
                                 (let ((o (find-if (lambda (k) (and (in k) (aref canon k))) (holders j))))
                                   (when o (push j (aref also o))))))))
                         (dotimes (i ne) (setf (aref also i) (nreverse (aref also i))))
                         (setf (gethash x also-of) also)
                         (setf (gethash x canon-of) canon))))
                 (canon-p (ti i) (aref (state (cdr (aref tv ti))) i)))
          ;; no two canonical encodings of a target overlap
          (let ((checked nil))
            (dotimes (ti nt)
              (let ((x (cdr (aref tv ti))))
                (unless (member x checked)
                  (push x checked)
                  (let ((cs (let ((canon (state x))) (loop for i below ne when (aref canon i) collect i))))
                    (loop for (i . rest) on cs
                          do (let ((ma (aref matches i)) (ka (aref masks i)))
                               (dolist (j rest)
                                 (when (zerop (logand (logxor ma (aref matches j)) ka (aref masks j)))
                                   (die "~A and ~A overlap in target ~A" (alpha-entry-key-name (aref entries i))
                                        (alpha-entry-key-name (aref entries j)) (car (aref tv ti))))))))))))
          ;; one name per key
          (let ((names (make-hash-table :test #'equal)))
            (dotimes (i ne)
              (when (loop for ti below nt thereis (canon-p ti i))
                (let* ((n (alpha-entry-key-name (aref entries i))) (k (gethash n names)))
                  (if (and k (not (and (= (aref masks k) (aref masks i)) (= (aref matches k) (aref matches i)))))
                      (die "two keys named ~A" n)
                      (unless k (setf (gethash n names) i)))))))
          (emit-line ";;;; opcodes.lisp - Alpha AXP instruction encodings (generated, do not edit).")
          (emit-line ";;;; SPDX-License-Identifier: GPL-3.0-or-later")
          (emit-line ";;;;")
          (emit ";;;; GENERATED by tools/isagen (alpha.lisp) from GNU binutils ~A, opcodes/alpha-opc.c~%" version)
          (emit ";;;; (GPL-3.0-or-later) [BINUTILS], for the targets~{ ~A~}.~%" (mapcar #'car targets))
          (emit-line ";;;; Do not edit: build with -DXSPE_REGEN=ON and run the target alpha-regen")
          (emit-line ";;;; (src/isa/alpha/README.md). Each line: the instruction word MSB first")
          (emit-line ";;;; (tools/isagen/alpha.lisp gives the field names), the models that have")
          (emit-line ";;;; the encoding, its extension, binutils' syntax, and the other spellings of")
          (emit-line ";;;; the same words.")
          (emit-line)
          (emit-line "(in-package :isa.alpha)")
          (emit-line)
          (dotimes (i ne)
            (when (loop for ti below nt thereis (canon-p ti i))
              (let ((e (aref entries i))
                    ;; the other spellings of these words in these targets
                    (also (sort (remove-duplicates
                                 (loop for ti below nt
                                       when (canon-p ti i) append (copy-list (aref (gethash (cdr (aref tv ti)) also-of) i))))
                                #'<)))
                (emit "(defalphaenc ~A \"~A\" :in (~{:~A~^ ~}) :ext :~A~%  :syntax \"~A\"" (alpha-entry-key-name e)
                      (alpha-entry-enc e) (loop for ti below nt when (canon-p ti i) collect (car (aref tv ti)))
                      (car (rassoc (alpha-entry-ext e) *alpha-exts*)) (alpha-entry-syntax e))
                (when also
                  (emit "~%  :also (~{\"~A\"~^ ~})" (mapcar (lambda (j) (alpha-entry-syntax (aref entries j))) also)))
                (emit-line ")")))))))))

(alpha)
