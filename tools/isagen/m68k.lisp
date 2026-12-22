;;;; m68k.lisp - the 680x0 opcode table of GNU binutils as src/isa/m68k/gen/opcodes.lisp (was tools/m68kgen)
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Settings: dir (a binutils source tree, GPL-3.0-or-later), version (its version), targets
;;;; (NAME:FLAG,FLAG...[:-UNIT...] apart by '/'). It reads include/opcode/m68k.h and opcodes/m68k-opc.c as the
;;;; preprocessor gives them, and the table m68k_opcodes[]. It writes one
;;;;
;;;;   (defm68kenc addb.ea.d "1101 dx:3 000 em:3 er:3 | ................" :in (:m68000 ...)
;;;;               :args ";bDd" :words 1)
;;;;
;;;; per encoding of the targets. The encoding is the instruction's first two words MSB first, in the notation
;;;; of definsn (src/core/isa.lisp): runs of 0/1 for the bits of the entry's mask, name:width for an operand
;;;; field, '.' for the bits neither fixed nor an operand's (the immediate data and the extension words, which
;;;; the semantics fetch). :words is the number of opcode words (1 or 2: the second is an extension of the
;;;; operation, MULS.L's register word, a coprocessor's command word); a one-word instruction's second word is
;;;; all '.'.
;;;;
;;;; Fields, from binutils' places (include/opcode/m68k.h and the disassembler's fetch_arg) and its kinds'
;;;; widths:
;;;;   em:3 er:3   a general effective address (mode bits 5-3, register 2-0), two fields as [M68000PM] draws
;;;;               them (Mode, Register)
;;;;   dr:3 dm:3   MOVE's destination (register bits 11-9, mode 8-6)
;;;;   dy dx       a data register at bits 2-0 (place s) / 11-9 (place d);
;;;;   ay ax       an address register likewise (also (An), (An)+, -(An), d16(An))
;;;;   q           an ADDQ/SUBQ/shift count, bits 11-9 (0 means 8)
;;;;   m           MOVEQ's 8-bit data; disp the 8-bit branch displacement
;;;;   t           TRAP's 4-bit vector / BKPT's 3-bit number
;;;;   d1 d2 d3, r1, a1, fp7 fp8 fp3, o2 o3, k, creg, list3, ctl8, n3, preg8, fc3 ...  a second-word field: the
;;;;               kind (d data, a address, r either register, fp an FPU register, o a bit field's offset or
;;;;               width, k a K-factor, creg MOVEC's register, list an FMOVEM list, ctl FPU control registers, n
;;;;               data, preg a PMMU register, fc a function code) and the place (the bit position the field's
;;;;               low bit is at, as binutils numbers its places: 1 bit 12, 2 bit 6, 3 bit 0, 7 bit 7, 8 bit 10,
;;;;               9 bit 5)
;;;;   cache       CINV/CPUSH's cache field, bits 7-6
;;;; The names of instructions are binutils' mnemonics (size letter included, addb) with a tag for each
;;;; operand: ea, d, a, r (either kind), ri ((Rn) of CAS2), fp, pi ((An)+), pd (-(An)), ai ((An)), di (d16(An)),
;;;; i (data), rel (a branch target), ccr sr usp, creg, list, fpcr, k, bf (a bit field), cache, abs, preg, fc:
;;;; addb.ea.d, addb.d.ea. Two keys that would get one name get -2, -3 ... in table order.
;;;;
;;;; Targets. NAME is a model (src/isa/m68k/model), FLAGs binutils' arch flags (m68000 m68010 m68020 m68030
;;;; m68040 m68060 m68881 m68851 cpu32), -UNITs leave out a unit the model lacks: -fpu the floating-point
;;;; coprocessor's (cpid 1), -mmu the PMMU's (68851/68030: cpid 0) and the 68040/060 MMU's (F5xx), as the units
;;;; sit in the F-line by their encoding. An entry is in a target if its arch has one of the target's flags and
;;;; its unit is not left out.
;;;;
;;;; One encoding per key (match, mask) and target: the first entry of the table in the target (the assembler's
;;;; preferred spelling: addqb before addb's quick form, dbf before dbra), whose operand string (:args) says
;;;; which addressing modes each operand allows in that target (tstb ";b" on the 68020 and up, "$b" on the
;;;; 68000). A key whose targets choose different operand strings is written once per string, each with its
;;;; targets in :in.
;;;;
;;;; Left out: ColdFire's and Fido's own entries (their flags), the assembler's variable-size branches (place g:
;;;; jbsr, jra, jhi, the aliases of the sized ones), and the debugger pseudo-instructions swbeg and swbegl
;;;; (0x4AFC, ILLEGAL, with a table size after it). The coprocessor ID of an FPU entry, free in binutils' mask
;;;; (the "I" operand; one fmovem entry's mask, 0xF2C0, leaves it half free), is fixed to 1: the 68040 and 68060
;;;; decode their FPU at ID 1 only, and 68881/68882 systems put it there [M68000PM] 9.1 *(unverified)*.
;;;;
;;;; The output depends only on the table, so a rerun gives identical bytes.

(in-package :isagen)

;;; ---- the table

(defparameter *m68k-flags* '("m68000" "m68010" "m68020" "m68030" "m68040" "m68060" "m68881" "m68851" "cpu32"))

(defstruct (m68k-entry (:constructor make-m68k-entry (name match mask args arch)))
  name match mask args arch (words 1) (unit :int) (fields nil) (tags ""))

(defun m68k-general-p (k) (find k "*~%;@!&$?/<>|"))

(defun m68k-kind-width (k p)
  "the width of an operand field of kind K at place P, 0 for none (data in the extension words, or nothing to
   store)"
  (case k
    ((#\D #\A #\F #\+ #\- #\a #\d #\Q #\t) 3)
    ((#\R #\r #\T) 4)
    (#\O 6)
    (#\J 12)
    (#\k (if (char= p #\C) 7 3))
    ((#\# #\^) (case p (#\s 4) (#\C 7) (#\8 3) (#\3 8) (t 0)))
    (#\M (if (char= p #\s) 8 0))
    (#\B (if (char= p #\B) 8 0))
    ((#\L #\l) (case p (#\3 8) (#\8 3) (t 0)))
    (#\s 3)
    (#\c 2)
    ((#\0 #\1 #\2 #\3 #\W #\X #\Y #\Z #\f) 5)
    (t 0)))

(defun m68k-place-lo (p)
  "the low bit of place P in the 32-bit word (the first word is bits 31-16), -1 for a place outside the first
   two words"
  (case p
    ((#\s #\b #\w #\l #\f #\F #\x #\p #\B) 16)
    (#\d 25) (#\e 22) (#\1 12) (#\2 6) ((#\3 #\j #\C) 0) (#\7 7) (#\8 10) (#\9 5) (#\E 9) (#\k 4)
    (t -1)))

(defun m68k-kind-base (k)
  (case k
    (#\D "d") ((#\A #\+ #\- #\a #\d) "a") (#\F "fp") (#\Q "q") ((#\R #\r) "r") ((#\T #\t) "t") (#\O "o")
    (#\J "creg") (#\k "k") ((#\# #\^) "n") (#\M "m") (#\B "disp") ((#\L #\l) "list") (#\s "ctl") (#\c "cache")
    ((#\0 #\1 #\2 #\3 #\W #\X #\Y #\Z) "preg") (#\f "fc")))

(defun m68k-kind-tag (k)
  "the tag of kind K; NIL for the coprocessor ID (not an operand), \"\" for an unknown kind"
  (if (m68k-general-p k)
      "ea"
      (case k
        (#\D "d") (#\A "a") (#\R "r") (#\r "ri") (#\F "fp") (#\+ "pi") (#\- "pd") (#\a "ai") (#\d "di")
        ((#\Q #\M #\# #\^ #\T #\t) "i") (#\B "rel") (#\C "ccr") (#\S "sr") (#\U "usp") (#\J "creg")
        ((#\L #\l) "list") (#\s "fpcr") (#\k "k") (#\O "bf") (#\c "cache") (#\_ "abs")
        ((#\0 #\1 #\2 #\3 #\W #\X #\Y #\Z #\V) "preg") (#\f "fc") (#\I nil)
        (t ""))))

(defun m68k-add-field (e base suffix lo width)
  "add the field BASE (named by SUFFIX, a place or NIL) at LO, WIDTH bits, to E"
  (let ((name (cond ((eql suffix #\s) (format nil "~Ay" base))
                    ((eql suffix #\d) (format nil "~A~A" base (if (string= base "q") "" "x")))
                    ((and suffix (find suffix "123789E"))
                     (format nil "~A~C" base (if (char= suffix #\E) #\e suffix)))
                    (t base)))
        (mask (m68k-entry-mask e)))
    ;; the bits the mask fixes are not the field's: keep the field only when none is fixed (a field wholly
    ;; fixed by the mask is dropped)
    (let ((bits (ldb (byte 32 0) (ash (1- (ash 1 width)) lo))))
      (when (= (logand mask bits) bits) (return-from m68k-add-field nil))
      (when (/= 0 (logand mask bits))
        ;; partly fixed (PFLUSH's fc: the mask fixes the kind, one bit is SFC/DFC): the free bits, if one run
        (let ((free (logandc2 bits mask)) (l 0) (w 0))
          (loop until (logbitp l free) do (incf l))
          (loop while (and (< (+ l w) 32) (logbitp (+ l w) free)) do (incf w))
          (unless (zerop (ash free (- (+ l w))))
            (die "~A: field ~A split by the mask ~8,'0x" (m68k-entry-name e) name mask))
          (setq lo l width w))))
    (dolist (f (m68k-entry-fields e))
      (destructuring-bind (fname flo fwidth) f
        (when (and (< flo (+ lo width)) (< lo (+ flo fwidth)))
          (when (and (= flo lo) (= fwidth width))
            (return-from m68k-add-field nil)) ; the same bits again (Ft: fp7 fp8 both; DD)
          (die "~A ~A: fields ~A and ~A overlap" (m68k-entry-name e) (m68k-entry-args e) fname name))
        (when (string= fname name)
          (die "~A ~A: two fields ~A" (m68k-entry-name e) (m68k-entry-args e) name))))
    (when (= (length (m68k-entry-fields e)) 12) (die "~A: too many fields" (m68k-entry-name e)))
    (setf (m68k-entry-fields e) (append (m68k-entry-fields e) (list (list name lo width))))))

(defun m68k-classify (e)
  (let ((w1 (ash (m68k-entry-match e) -16)))
    (if (/= (logand w1 #xF000) #xF000)
        :int
        (case (logand (ash w1 -9) 7)
          (0 :mmu)                      ; 68851, the 68030's PMMU
          (1 :fpu)
          (2 (if (/= 0 (logand w1 #x0100)) :mmu :cache)) ; F5xx: 68040/060 MMU; F4xx CINV/CPUSH
          (t :int)))))                  ; F6xx MOVE16, F8xx LPSTOP/TBL

(defun m68k-build (e)
  (let* ((args (m68k-entry-args e)) (a 0) (two nil) (n (length args)))
    (when (and (plusp n) (char= (char args 0) #\.)) (setq two t a 1))
    ;; the FPU's coprocessor ID, free in binutils' mask: 1 (header)
    (when (find #\I args)
      (setf (m68k-entry-mask e) (logior (m68k-entry-mask e) #x0E000000)
            (m68k-entry-match e) (logior (logandc2 (m68k-entry-match e) #x0E000000) #x02000000)))
    (when (/= 0 (logand (m68k-entry-mask e) #xFFFF)) (setq two t))
    (loop while (< (1+ a) n)
          do (let* ((k (char args a)) (p (char args (1+ a))) (tag (m68k-kind-tag k)) (tags (m68k-entry-tags e)))
               (when (equal tag "") (die "~A ~A: unknown operand kind ~C" (m68k-entry-name e) args k))
               (when tag
                 ;; bit-field offset and width are one operand {o:w}
                 (unless (and (string= tag "bf") (>= (length tags) 2) (string= (subseq tags (- (length tags) 2)) "bf"))
                   (setf (m68k-entry-tags e) (format nil "~A~A~A" tags (if (plusp (length tags)) "." "") tag))))
               (when (char= k #\X) (setq p #\8))
               (cond ((m68k-general-p k)
                      (cond ((char= p #\d) (m68k-add-field e "dr" nil 25 3) (m68k-add-field e "dm" nil 22 3))
                            ((or (= (m68k-place-lo p) 16) (char= p #\/))
                             (m68k-add-field e "em" nil 19 3) (m68k-add-field e "er" nil 16 3))
                            (t (die "~A ~A: general operand at place ~C" (m68k-entry-name e) args p))))
                     (t
                      (let ((w (m68k-kind-width k p)))
                        (cond ((zerop w))
                              ((or (char= p #\D) (char= p #\t))
                               (let ((p1 (if (char= p #\D) #\1 #\7)) (p2 (if (char= p #\D) #\3 #\8)))
                                 (m68k-add-field e (m68k-kind-base k) p1 (m68k-place-lo p1) w)
                                 (m68k-add-field e (m68k-kind-base k) p2 (m68k-place-lo p2) w)
                                 (setq two t)))
                              (t
                               (let ((lo (m68k-place-lo p)))
                                 ;; lo < 0: the third word (CAS2): the semantics read it
                                 (when (>= lo 0)
                                   (when (< lo 16) (setq two t))
                                   (m68k-add-field e (m68k-kind-base k) p lo w)))))))))
             (incf a 2))
    (setf (m68k-entry-words e) (if two 2 1)
          (m68k-entry-unit e) (m68k-classify e))))

(defun m68k-encoding (e)
  (let ((bit 31) (out (make-string-output-stream)) (fields (m68k-entry-fields e))
        (mask (m68k-entry-mask e)) (match (m68k-entry-match e)))
    (flet ((top (b) (let ((f nil)) (dolist (x fields f) (when (= (+ (second x) (third x) -1) b) (setq f x))))))
      (loop while (>= bit 0)
            do (when (= bit 15)
                 (write-string " |" out)
                 (when (= (m68k-entry-words e) 1)
                   (write-string " ................" out)
                   (return)))
               (let ((f (top bit)))
                 (if f
                     (progn (format out " ~A:~D" (first f) (third f)) (decf bit (third f)))
                     ;; a run of fixed and free bits, up to a field or the word's end
                     (progn
                       (write-char #\Space out)
                       (loop (write-char (if (logbitp bit mask) (if (logbitp bit match) #\1 #\0) #\.) out)
                             (decf bit)
                             (unless (and (>= bit 0) (/= bit 15) (null (top bit))) (return))))))))
    (string-left-trim " " (get-output-stream-string out))))

(defun m68k ()
  (let* ((dir (need-setting "dir"))
         (version (need-setting "version"))
         (c (cpp-read-pp (list (format nil "~A/include/opcode/m68k.h" dir) (format nil "~A/opcodes/m68k-opc.c" dir))
                            '(("NULL" . 0))))
         (flag (lambda (n) (cpp-eval c (list (cons :id n)))))
         (all (reduce #'logior (mapcar flag *m68k-flags*)))
         (targets (mapcar (lambda (tg)
                            (let ((colon (position #\: tg)) (flags 0) (no-fpu nil) (no-mmu nil))
                              (unless colon (die "bad target ~A (NAME:FLAG,...[:-UNIT...])" tg))
                              (dolist (x (split (subseq tg (1+ colon)) ",:" :keep-empty t))
                                (cond ((zerop (length x)) (die "bad target ~A" tg))
                                      ((string= x "-fpu") (setq no-fpu t))
                                      ((string= x "-mmu") (setq no-mmu t))
                                      ((char= (char x 0) #\-) (die "unknown unit ~A" x))
                                      ((member x *m68k-flags* :test #'string=) (setq flags (logior flags (funcall flag x))))
                                      (t (die "unknown arch flag ~A" x))))
                              (list (subseq tg 0 colon) flags no-fpu no-mmu)))
                          (split (need-setting "targets") "/")))
         (entries nil))
    (when (null targets) (die "no target"))
    (dolist (elt (cpp-array c "m68k_opcodes" nil))
      (let* ((f (rest elt))
             (e (make-m68k-entry (cpp-string (first f)) (ldb (byte 32 0) (cpp-value c (third f)))
                                 (ldb (byte 32 0) (cpp-value c (fourth f))) (cpp-string (fifth f))
                                 (cpp-value c (sixth f))))
             (args (m68k-entry-args e)))
        (unless (or (zerop (logand (m68k-entry-arch e) all))
                    (member (m68k-entry-name e) '("swbeg" "swbegl") :test #'string=)
                    (loop for a from (if (and (plusp (length args)) (char= (char args 0) #\.)) 1 0)
                            below (1- (length args)) by 2
                          thereis (char= (char args (1+ a)) #\g)))
          (m68k-build e)
          (push e entries))))
    (let* ((entries (coerce (nreverse entries) 'simple-vector))
           (ne (length entries))
           (keys (make-hash-table :test #'equal))
           ;; each target's entry for each key: the first in table order
           (chosen (mapcar (lambda (tg)
                             (let ((h (make-hash-table :test #'equal)))
                               (dotimes (i ne h)
                                 (let ((e (aref entries i)))
                                   (when (and (/= 0 (logand (m68k-entry-arch e) (second tg)))
                                              (not (and (eq (m68k-entry-unit e) :fpu) (third tg)))
                                              (not (and (eq (m68k-entry-unit e) :mmu) (fourth tg))))
                                     (let ((k (cons (m68k-entry-match e) (m68k-entry-mask e))))
                                       (unless (gethash k h) (setf (gethash k h) i))))))))
                           targets))
           (names nil))
      (emit-line ";;;; opcodes.lisp - 680x0 instruction encodings (generated, do not edit).")
      (emit-line ";;;; SPDX-License-Identifier: GPL-3.0-or-later")
      (emit-line ";;;;")
      (emit ";;;; GENERATED by tools/isagen (m68k.lisp) from GNU binutils ~A, opcodes/m68k-opc.c~%" version)
      (emit ";;;; (GPL-3.0-or-later) [BINUTILS], for the targets~{ ~A~}.~%" (mapcar #'first targets))
      (emit-line ";;;; Do not edit: build with -DXSPE_REGEN=ON and run the target m68k-regen")
      (emit-line ";;;; (src/isa/m68k/README.md). Each line: the first two opcode words MSB first")
      (emit-line ";;;; (tools/isagen/m68k.lisp gives the field names), the models that have")
      (emit-line ";;;; the encoding, binutils' operand string and the number of opcode words.")
      (emit-line)
      (emit-line "(in-package :isa.m68k)")
      (emit-line)
      ;; keys in table order of their first entry; per key, one line per distinct chosen entry's operand string
      (dotimes (i ne)
        (let* ((ei (aref entries i)) (k (cons (m68k-entry-match ei) (m68k-entry-mask ei))))
          (unless (gethash k keys)
            (setf (gethash k keys) t)
            (let* ((cs (mapcar (lambda (h) (gethash k h)) chosen))
                   (seen nil))
              (dolist (cj cs)
                (when (and cj (not (find (m68k-entry-args (aref entries cj)) seen
                                         :key (lambda (s) (m68k-entry-args (aref entries s))) :test #'string=)))
                  (setq seen (append seen (list cj)))))
              (dolist (sj seen)
                (let* ((e (aref entries sj))
                       (base (format nil "~A~A~A" (m68k-entry-name e) (if (plusp (length (m68k-entry-tags e))) "." "")
                                     (m68k-entry-tags e)))
                       ;; a name another key took: -2, -3 ... (header)
                       (name (loop for dup from 1
                                   for cand = (if (= dup 1) base (format nil "~A-~D" base dup))
                                   unless (find-if (lambda (x) (and (string= (car x) cand) (/= (cdr x) i))) names)
                                     return cand)))
                  (unless (assoc name names :test #'string=)
                    (setq names (append names (list (cons name i)))))
                  (emit "(defm68kenc ~A \"~A\" :in (~{:~A~^ ~})~%  :args \"" name (m68k-encoding e)
                        (loop for tg in targets for cj in cs
                              when (and cj (string= (m68k-entry-args (aref entries cj)) (m68k-entry-args e)))
                                collect (first tg)))
                  (loop for ch across (m68k-entry-args e)
                        do (when (find ch "\"\\") (emit "\\")) (emit "~C" ch))
                  (emit "\" :words ~D)~%" (m68k-entry-words e)))))))))))

(m68k)
