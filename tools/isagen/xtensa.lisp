;;;; xtensa.lisp - the Xtensa configurations' tables in QEMU as src/isa/xtensa/gen/opcodes.lisp
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Settings: dir (QEMU's target/xtensa), version (QEMU's commit), configs (MODEL:CORE/...: a model of
;;;; src/isa/xtensa/model and QEMU's core-CORE of it). It reads each core's xtensa-modules.c.inc (Tensilica's
;;;; generated table of the processor's instructions, MIT) and, for its byte order, core-isa.h. It writes one
;;;;
;;;;   (defxtenc extui :in (:de233 :kc705be :lx106) :le "0000 010 saehi:1 rr:4 saelo:4 tt:4 0000" :be "..."
;;;;     :ar (rr tt) :syntax "extui arr, art, sae, op2p1")
;;;;
;;;; per opcode that a 16- or 24-bit instruction of the configurations holds.
;;;;
;;;; The word is the 24 bits that src/isa/xtensa fetches: a 16-bit instruction is its first two bytes, the low
;;;; ones little-endian (:le), the high ones big-endian (:be), and the third byte is not decoded.
;;;;
;;;; Fixed bits. What the table's own decoder (Slot_<slot>_decode, tests of fields that return an opcode) tests
;;;; on the way to the opcode. The template of its encoder (Opcode_<name>_Slot_<slot>_encode) must agree. An
;;;; operand that the table calls invisible (RET's a0 in the s field) is no operand of the assembler's: the
;;;; template's bits are the field's one value ([XTISA] 7.3: "RET (s=0)"), and they are fixed here, though the
;;;; table's decoder does not test them.
;;;;
;;;; Fields. A free bit belongs to the field that an operand of the opcode reads (its instruction class's
;;;; arguments, each operand's field, Field_<f>_Slot_<slot>_get), under the table's name of the field. A field
;;;; in pieces in the word of either byte order is <f>hi and <f>lo. The fields r, s and t are RR, SS and TT (T is
;;;; Lisp's), and they take each free nibble at their places: an operand that reads a part of one (ANY4's bs, a
;;;; multiple of 4) or none (a word whose s and t the table does not test) leaves the rest visible to the body.
;;;;
;;;; :ar     the AR registers that the instruction names, for the window overflow test [XTISA] 4.7.1.3: a
;;;;         field, or the number of one that the opcode implies (CALL8's a8)
;;;; :syntax the operands in the assembler's order, by the table's names
;;;; :bytes  a format longer than 24 bits, a bundle of operations: its first 24 bits. The operations that only a
;;;;         bundle holds are in a comment after it
;;;;
;;;; Two encodings of one configuration that overlap, an opcode whose words are not one pattern of bits, or a
;;;; statement of the C that is not of the forms below stop the run.

(in-package :isagen)

(defstruct (xtt (:constructor make-xtt (model c big places)))
  "a configuration's table: its arrays and fields as read, FORMS by name in ORDER, and LONGER, ((name mask match
   bytes) ...), its formats of more than 24 bits, whose operations with no form of their own are ONLY"
  model c big places (arrays (make-hash-table :test #'equal)) (bits (make-hash-table :test #'equal))
  (forms (make-hash-table :test #'equal)) (order nil) (longer nil) (only nil))

(defstruct (xt-form (:constructor make-xt-form (name mask match owner args ar)))
  "an opcode in the 24-bit word: OWNER has, for each bit, (field . the bit's number in it) or NIL; AR a place in
   the word or (:number . n)"
  name mask match owner args ar)

(defun xt-body (tb name)
  "the index of the '{' of the function or array NAME"
  (or (gethash name (xtt-places tb)) (die "~A: no ~A" (xtt-model tb) name)))

(defun xt-array (tb name)
  "the elements of the array NAME, a vector"
  (or (gethash name (xtt-arrays tb))
      (setf (gethash name (xtt-arrays tb))
            (coerce (values (cpp-init-at (cpp-tokens (xtt-c tb)) (xt-body tb name))) 'simple-vector))))

(defun xt-row (tb name i)
  "the row I of the table NAME: its columns"
  (rest (aref (xt-array tb name) i)))

(defun xt-enum (tb name) (cpp-value (xtt-c tb) (list (cons :id name))))

(defun xt-statements (tb name)
  "the statements of the function NAME, each a list of tokens"
  (let ((v (cpp-tokens (xtt-c tb))) (out nil) (cur nil))
    (loop for i from (1+ (xt-body tb name))
          for tk = (aref v i)
          until (equal tk "}")
          do (if (equal tk ";") (progn (push (nreverse cur) out) (setq cur nil)) (push tk cur)))
    (nreverse out)))

(defun xt-shape (toks shape)
  "the integers of TOKS where SHAPE (tokens) has integers, when the two are alike otherwise, else NIL"
  (and (= (length toks) (length shape))
       (every (lambda (a b) (or (equal a b) (and (consp a) (consp b) (eq (car a) :int) (eq (car b) :int)))) toks shape)
       (loop for a in toks when (and (consp a) (eq (car a) :int)) collect (cdr a))))

(defparameter *xt-piece* (cpp-lex "tie_t = (tie_t << 0) | ((insn[0] << 0) >> 0)"))
(defparameter *xt-number* (cpp-lex "return 0"))
(defparameter *xt-template* (cpp-lex "slotbuf[0] = 0"))
(defparameter *xt-format* (cpp-lex "if ((insn[0] & 0) == 0 && (insn[1] & 0) == 0) return 0"))

(defun xt-bits (tb fn)
  "what the field function FN reads: the places of its bits in the slot, the most significant first, or the
   number that it gives for every word (a register that the opcode implies)"
  (or (gethash fn (xtt-bits tb))
      (setf (gethash fn (xtt-bits tb))
            (let ((st (xt-statements tb fn)) (out nil))
              (or (first (xt-shape (first st) *xt-number*))
                  (dolist (s (butlast (rest st)) (nreverse out))
                    (destructuring-bind (&optional n k l r) (xt-shape s *xt-piece*)
                      (unless (and n (= n (- 32 r))) (die "~A: a statement not read: ~S" fn s))
                      (dotimes (j n) (push (- (+ (* 32 k) 31) l j) out)))))))))

(defun xt-slot-field (tb slot field)
  "XT-BITS of the field FIELD (its enumerator) in SLOT (a row of slots)"
  (xt-bits tb (cpp-name (aref (xt-array tb (cpp-name (sixth slot))) (xt-enum tb field)))))

;;; ---- the decoder

(defun xt-paths (tb fn)
  "each way through the decode function FN to an opcode: (its enumerator (bits . value) ...), the fields tested"
  (let ((v (cpp-tokens (xtt-c tb))) (i (1+ (xt-body tb fn))) (out nil))
    (labels ((peek () (aref v i))
             (next () (prog1 (aref v i) (incf i)))
             (at (x) (when (or (equal (peek) x) (cpp-id-p (peek) x)) (incf i) t))
             (expect (x) (unless (at x) (die "~A: ~A expected at ~S" fn x (subseq v i (+ i 6)))))
             (field () (let ((f (cdr (next)))) (expect "(") (expect "insn") (expect ")") (xt-bits tb f)))
             (int () (let ((tk (next)))
                       (unless (and (consp tk) (eq (car tk) :int)) (die "~A: no number: ~S" fn tk))
                       (cdr tk)))
             ;; a condition is its alternatives, each a list of tests
             (test ()
               (if (at "(")
                   (prog1 (any) (expect ")"))
                   (let ((f (field))) (expect "==") (list (list (cons f (int)))))))
             (both (a b) (loop for x in a append (loop for y in b collect (append x y))))
             (all () (let ((a (test))) (loop while (at "&&") do (setq a (both a (test)))) a))
             (any () (let ((a (all))) (loop while (at "||") do (setq a (append a (all)))) a))
             (switch (ways f)
               ;; CASES: the labels in force; OPEN: the last thing read is a label, which another may join
               (let ((cases nil) (open nil))
                 (loop until (at "}")
                       do (cond ((at "case")
                                 (when (and cases (not open)) (die "~A: a case that falls through" fn))
                                 (push (list (cons f (int))) cases) (expect ":") (setq open t))
                                ((at "break") (expect ";") (setq cases nil open nil))
                                (t (let ((ends (cpp-id-p (peek) "return")))
                                     (statement (both ways cases))
                                     (setq open nil)
                                     (when ends (setq cases nil))))))))
             (statement (ways)
               (cond ((at "{") (loop until (at "}") do (statement ways)))
                     ((at "if") (expect "(") (let ((c (any))) (expect ")") (statement (both ways c))))
                     ((at "switch") (expect "(") (let ((f (field))) (expect ")") (expect "{") (switch ways f)))
                     ((at "return")
                      (let ((op (cdr (next))))
                        (expect ";")
                        (unless (string= op "XTENSA_UNDEFINED") (dolist (w ways) (push (cons op w) out)))))
                     (t (die "~A: a statement not read at ~S" fn (subseq v i (+ i 6)))))))
      (loop until (at "}") do (statement (list nil))))
    (nreverse out)))

(defun xt-put (word bits value)
  "WORD with VALUE's bits at the places BITS, the most significant first"
  (loop for b in (reverse bits) for k from 0 do (setq word (dpb (ldb (byte 1 k) value) (byte 1 b) word)))
  word)

(defun xt-cube (name tests)
  "(mask . match), the words that pass TESTS ((bits . value) ...)"
  (let ((mask 0) (match 0))
    (dolist (x tests (cons mask match))
      (let ((m (xt-put 0 (car x) -1)) (v (xt-put 0 (car x) (cdr x))))
        (unless (= 0 (logand mask m (logxor match v))) (die "~A: a way through the decoder that no word takes" name))
        (setq mask (logior mask m) match (logior match v))))))

(defun xt-one-cube (name cubes)
  "the one (mask . match) of the words of CUBES, no two of which share a word"
  (let* ((match (cdr (first cubes)))
         (mask (reduce #'logand (mapcar (lambda (c) (logandc2 (car c) (logxor (cdr c) match))) cubes))))
    (flet ((words (m) (ash 1 (- 64 (logcount m)))))
      (unless (= (words mask) (reduce #'+ (mapcar (lambda (c) (words (car c))) cubes)))
        (die "~A: its words are not one pattern of bits: ~S" name cubes)))
    (cons mask (logand match mask))))

;;; ---- an opcode's word

(defun xt-operands (tb iclass)
  "the operands of the instruction class ICLASS (its enumerator): (name field regfile invisible) ..."
  (let ((args (cpp-name (second (xt-row tb "iclasses" (xt-enum tb iclass))))))
    (unless (eql args 0)
      (map 'list (lambda (a)
                   (let ((o (xt-row tb "operands" (xt-enum tb (cpp-name (second (second a)))))))
                     (list (cpp-string (first o)) (cpp-name (second o)) (third o)
                           (find-if (lambda (tk) (cpp-id-p tk "XTENSA_OPERAND_IS_INVISIBLE")) (fifth o)))))
           (xt-array tb args)))))

(defun xt-name-nibbles (mask owner nibbles)
  "give each of NIBBLES (field . its places, the most significant first) that is free whole to its field, unless
   an operand's field lies over its edge or has its bits in another order"
  (loop for (f . bits) in nibbles
        for owners = (remove nil (mapcar (lambda (b) (car (aref owner b))) bits))
        for moved = (loop for b in (reverse bits) for k from 0 when (aref owner b) collect (- k (cdr (aref owner b))))
        do (when (and (notany (lambda (b) (logbitp b mask)) bits)
                      (loop for x across owner for b from 0
                            always (or (null x) (not (member (car x) owners :test #'string=)) (member b bits)))
                      (null (rest (remove-duplicates moved))))
             (loop for b in (reverse bits) for k from 0 do (setf (aref owner b) (cons f k))))))

(defun xt-make-form (tb slot shift name cube template operands)
  "the opcode NAME of SLOT, whose words are CUBE, in the 24-bit word, SHIFT bits up"
  (let ((mask (car cube)) (match (cdr cube)) (owner (make-array 24 :initial-element nil)) (args nil) (ar nil))
    (unless (= (logand template mask) match) (die "~A: the encoder and the decoder differ" name))
    (loop for (oname field regfile invisible) in operands
          for bits = (xt-slot-field tb slot field)
          for ar-p = (equal regfile '((:id . "REGFILE_AR")))
          do (cond ((integerp bits) (when (and ar-p (> bits 3)) (push (cons :number bits) ar)))
                   (invisible (let ((m (xt-put 0 bits -1)))
                                (setq mask (logior mask m) match (logior match (logand template m)))))
                   (t
                    (push oname args)
                    (when ar-p (push (+ shift (first bits)) ar))
                    (loop for b in (reverse bits) for k from 0
                          for mine = (cons (subseq field 6) k)
                          for at = (+ b shift)
                          do (when (logbitp b mask) (die "~A: the operand ~A is over a fixed bit" name oname))
                             (unless (or (null (aref owner at)) (equal (aref owner at) mine))
                               (die "~A: two operands share a bit" name))
                             (setf (aref owner at) mine)))))
    (setq mask (ash mask shift) match (ash match shift))
    (xt-name-nibbles mask owner
                     (loop for (f . as) in '(("FIELD_r" . "rr") ("FIELD_s" . "ss") ("FIELD_t" . "tt"))
                           collect (cons as (mapcar (lambda (b) (+ b shift)) (xt-slot-field tb slot f)))))
    (make-xt-form name mask match owner (nreverse args) (nreverse ar))))

(defun xt-read-format (tb format bytes)
  "the opcodes of FORMAT (a row of formats), one instruction of BYTES bytes, into TB's forms"
  (let* ((at (cpp-value (xtt-c tb) (aref (xt-array tb (cpp-name (fifth format))) 0))) ; its one slot
         (slot (xt-row tb "slots" at)) (ways (make-hash-table :test #'equal)) (ops nil))
    (loop for (op . tests) in (xt-paths tb (cpp-name (eighth slot)))
          do (unless (gethash op ways) (push op ops))
             (push (xt-cube op tests) (gethash op ways)))
    (dolist (op (nreverse ops))
      (destructuring-bind (name iclass flags encoders &rest uses) (xt-row tb "opcodes" (xt-enum tb op))
        (declare (ignore flags uses))
        (let* ((name (cpp-string name))
               (encoder (xt-statements tb (cpp-name (aref (xt-array tb (cpp-name encoders)) at))))
               (template (or (second (xt-shape (first encoder) *xt-template*)) (die "~A: no template" name))))
          (when (gethash name (xtt-forms tb)) (die "~A is in two slots" name))
          (setf (gethash name (xtt-forms tb))
                (xt-make-form tb slot (if (xtt-big tb) (* 8 (- 3 bytes)) 0) name
                              (xt-one-cube name (gethash op ways)) template (xt-operands tb (cpp-name iclass)))))))))

(defun xt-longer-format (tb n name bytes)
  "the format N of TB, more than 24 bits: (name mask match bytes), its test of the first 24 bits, which are the top
   of a big-endian buffer"
  (dolist (s (xt-statements tb "format_decoder") (die "~A: its test is not read" name))
    (destructuring-bind (&optional k0 m0 v0 k1 m1 v1 result) (xt-shape s *xt-format*)
      (declare (ignore k0 k1))
      (when (eql result n)
        (return (if (xtt-big tb)
                    (list name (ash m1 -8) (ash v1 -8) bytes)
                    (list name (ldb (byte 24 0) m0) (ldb (byte 24 0) v0) bytes)))))))

(defun xt-check-overlap (tb)
  "no word is of two of TB's forms"
  (flet ((word (name) (let ((f (gethash name (xtt-forms tb)))) (list name (xt-form-mask f) (xt-form-match f)))))
    (loop for (a . rest) on (append (mapcar #'word (xtt-order tb)) (xtt-longer tb))
          do (dolist (b rest)
               (when (= 0 (logand (second a) (second b) (logxor (third a) (third b))))
                 (die "~A: ~A and ~A overlap" (xtt-model tb) (first a) (first b)))))))

(defun xt-read (dir spec)
  "the table of SPEC (MODEL:CORE)"
  (let* ((colon (or (position #\: spec) (die "bad configuration ~A (MODEL:CORE)" spec)))
         (c (cpp-read (loop for f in '("core-isa.h" "xtensa-modules.c.inc")
                            collect (format nil "~A/core-~A/~A" dir (subseq spec (1+ colon)) f))))
         (big (= 1 (cpp-eval c (list (cons :id "XCHAL_HAVE_BE")))))
         (tb (make-xtt (subseq spec 0 colon) c big (cpp-places c))))
    (dotimes (n (length (xt-array tb "formats")))
      (let* ((format (xt-row tb "formats" n)) (bytes (cpp-value c (second format))))
        (if (<= bytes 3)
            (xt-read-format tb format bytes)
            (push (xt-longer-format tb n (cpp-string (first format)) bytes) (xtt-longer tb)))))
    (loop for o across (xt-array tb "opcodes")
          for name = (cpp-string (second o))
          do (if (gethash name (xtt-forms tb)) (push name (xtt-order tb)) (push name (xtt-only tb))))
    (setf (xtt-order tb) (nreverse (xtt-order tb)) (xtt-only tb) (nreverse (xtt-only tb)))
    (xt-check-overlap tb)
    tb))

;;; ---- the output

(defun xt-same-p (name a b)
  "is the opcode NAME one instruction in the tables A and B: the same word, or in the two byte orders the same
   operands beside as many fixed bits? A class that lists no operands (lx106's RER and WER) is like any"
  (let ((x (gethash name (xtt-forms a))) (y (gethash name (xtt-forms b))))
    (and (or (null (xt-form-args x)) (null (xt-form-args y)) (equal (xt-form-args x) (xt-form-args y)))
         (if (eq (xtt-big a) (xtt-big b))
             (and (= (xt-form-mask x) (xt-form-mask y)) (= (xt-form-match x) (xt-form-match y)))
             (= (logcount (xt-form-mask x)) (logcount (xt-form-mask y)))))))

(defun xt-cuts (forms)
  "where the fields of FORMS (one opcode in each byte order) are in pieces: (field . k) for each bit K of a field
   whose next bit is not beside it in one of the words"
  (let ((cuts nil))
    (dolist (f forms cuts)
      (loop with owner = (xt-form-owner f)
            for x across owner for b from 0
            do (when (and x (find (cons (car x) (1+ (cdr x))) owner :test #'equal)
                          (not (and (< b 23) (equal (aref owner (1+ b)) (cons (car x) (1+ (cdr x)))))))
                 (pushnew x cuts :test #'equal))))))

(defun xt-piece-name (name field cuts)
  "FIELD ((name . bit)) by its piece's name"
  (let ((mine (remove (car field) cuts :key #'car :test-not #'string=)))
    (when (rest mine) (die "~A: the field ~A is in more than two pieces" name (car field)))
    (cond ((null mine) (car field))
          ((> (cdr field) (cdr (first mine))) (format nil "~Ahi" (car field)))
          (t (format nil "~Alo" (car field))))))

(defun xt-encoding (form cuts)
  "the word of FORM as DEFINSN writes it: from its top bit, fixed bits by fours, fields, - for what is not decoded"
  (let ((parts nil) (b 23) (name (xt-form-name form)) (owner (xt-form-owner form)))
    (labels ((kind (b) (cond ((logbitp b (xt-form-mask form)) :fixed)
                             ((aref owner b) (xt-piece-name name (aref owner b) cuts))
                             (t :free)))
             (run (b same) (let ((lo b)) (loop while (and (> lo 0) (funcall same (1- lo))) do (decf lo)) lo)))
      (loop while (>= b 0)
            do (let* ((k (kind b))
                      (lo (run b (lambda (x) (and (equal (kind x) k) (or (stringp k) (/= 3 (mod x 4))))))))
                 (push (cond ((stringp k) (format nil "~A:~D" k (1+ (- b lo))))
                             ((eq k :free) (make-string (1+ (- b lo)) :initial-element #\-))
                             (t (format nil "~v,'0B" (1+ (- b lo)) (ldb (byte (1+ (- b lo)) lo) (xt-form-match form)))))
                       parts)
                 (setq b (1- lo)))))
    (format nil "~{~A~^ ~}" (nreverse parts))))

(defun xt-ar (form cuts)
  (remove-duplicates
   (mapcar (lambda (a) (if (consp a) (cdr a) (xt-piece-name (xt-form-name form) (aref (xt-form-owner form) a) cuts)))
           (xt-form-ar form))
   :test #'equal :from-end t))

(defun xt-emit-form (name tables)
  "the opcode NAME of TABLES: a form for the configurations where it is one instruction (SIMCALL has an operand in
   some, and a 0 there in others)"
  (let* ((all (remove-if-not (lambda (tb) (gethash name (xtt-forms tb))) tables))
         (mine (remove-if-not (lambda (tb) (xt-same-p name (first all) tb)) all)))
    (flet ((of (big)
             (let ((fs (loop for tb in mine when (eq big (xtt-big tb)) collect (gethash name (xtt-forms tb)))))
               (or (find-if #'xt-form-args fs) (first fs)))))
      (let* ((le (of nil)) (be (of t)) (cuts (xt-cuts (remove nil (list le be)))) (ar (xt-ar (or le be) cuts)))
        (when (and le be (not (equal ar (xt-ar be cuts))))
          (die "~A: its registers differ between the byte orders" name))
        (emit "(defxtenc ~A :in (~{:~A~^ ~})~@[~%  :le ~S~]~@[~%  :be ~S~]~%  ~@[:ar (~{~A~^ ~}) ~]:syntax ~S)~%" name
              (mapcar #'xtt-model mine) (and le (xt-encoding le cuts)) (and be (xt-encoding be cuts)) ar
              (format nil "~A~@[ ~{~A~^, ~}~]" name (xt-form-args (or le be))))))
    (let ((others (set-difference all mine)))
      (when others (xt-emit-form name (remove-if-not (lambda (tb) (member tb others)) tables))))))

(defun xt-emit-longer (tb)
  "TB's formats of more than 24 bits, and the operations that only they hold"
  (loop for (name mask match bytes) in (xtt-longer tb)
        for form = (make-xt-form name mask match (make-array 24 :initial-element nil) nil nil)
        do (emit "(defxtenc ~A :in (:~A)~%  :~A ~S~%  :bytes ~D :syntax ~S)~%" name (xtt-model tb)
                 (if (xtt-big tb) "be" "le") (xt-encoding form nil) bytes name))
  (when (xtt-only tb)
    (emit ";; ~A: ~D operations that only a bundle holds:~%" (xtt-model tb) (length (xtt-only tb)))
    (let ((col 0))
      (dolist (n (xtt-only tb))
        (when (> (+ col (length n) 1) 108) (emit-line) (setq col 0))
        (when (= col 0) (emit ";;  ") (setq col 4))
        (emit " ~A" n)
        (incf col (1+ (length n))))
      (emit-line))))

(defun xtensa ()
  (let* ((dir (need-setting "dir"))
         (configs (split (need-setting "configs") "/"))
         (tables (mapcar (lambda (s) (xt-read dir s)) configs))
         (seen (make-hash-table :test #'equal)))
    (emit-line ";;;; opcodes.lisp - Xtensa instruction encodings (generated, do not edit).")
    (emit-line ";;;; SPDX-License-Identifier: GPL-3.0-or-later AND MIT")
    (emit-line ";;;;")
    (emit ";;;; GENERATED by tools/isagen (xtensa.lisp) from QEMU ~A,~%" (need-setting "version"))
    (emit ";;;; target/xtensa/core-*/xtensa-modules.c.inc [QEMUXT] (MIT, Copyright (c) 2003-2020 Tensilica Inc.),~%")
    (emit ";;;; for the configurations~{ ~A~}.~%" configs)
    (emit-line ";;;; Do not edit: build with -DXSPE_REGEN=ON and run the target xtensa-regen")
    (emit-line ";;;; (src/isa/xtensa/README.md). tools/isagen/xtensa.lisp says what each part of a form is.")
    (emit-line)
    (emit-line "(in-package :isa.xtensa)")
    (emit-line)
    (dolist (tb tables)
      (dolist (n (xtt-order tb))
        (unless (gethash n seen)
          (setf (gethash n seen) t)
          (xt-emit-form n tables))))
    (dolist (tb tables) (xt-emit-longer tb))))

(xtensa)
