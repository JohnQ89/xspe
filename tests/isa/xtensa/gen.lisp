;;;; gen.lisp - the generated Xtensa encodings (src/isa/xtensa/gen/opcodes.lisp) against the ISA, and the forms that no other test runs.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Each form of the table is an instruction of the ISA, its word with every
;;;; field 0 and with every field all ones decodes to it, and the assembler
;;;; takes as many operands as the table names. The forms with no source are
;;;; listed: the golden file is where one more is seen. Then the result of
;;;; each form whose source is QEMU [QEMUXT] or a page of [XTISA] that sem.lisp
;;;; does not test.

(in-package :isa.xtensa)

;;; ---- the table ----

(defun name= (a b) (string-equal (symbol-name a) b))
(defun ones-word (insn)
  "the word of INSN with each of its fields all ones"
  (let ((w (insn-match insn)))
    (loop for (nil pos width) in (insn-fields insn) do (setq w (dpb -1 (byte width pos) w)))
    w))
(defun commas (string) (count #\, string))

(let ((insns (make-hash-table :test 'eq)) (missing nil) (wrong nil) (operands nil) (none nil))
  (dolist (i (isa-insn-list 'xtensa)) (setf (gethash (insn-name i) insns) i))
  (dolist (n (xt-names))
    (let ((i (gethash n insns)))
      (if (null i)
          (push n missing)
          (destructuring-bind (encoding ar syntax bytes) (xt-entry n)
            (declare (ignore ar bytes))
            (unless (and (string= encoding (insn-encoding i))
                         (= (insn-index i) (xtensa-decode (insn-match i)) (xtensa-decode (ones-word i))))
              (push n wrong))
            ;; ENTRY's as is twice in the table's operands; SIMCALL's and RFDO's are in no assembler's syntax [XTISA] 6
            (when (and (insn-asm i) (rest (insn-asm i)) (not (name= n "ENTRY"))
                       (/= (length (rest (insn-asm i))) (if (find #\Space syntax) (1+ (commas syntax)) 0)))
              (push n operands))
            (when (eq (first (first (insn-body i))) 'unsourced) (push n none))))))
  (format t "~D forms in the table, ~D instructions~%" (length (xt-names)) (length (isa-insn-list 'xtensa)))
  (format t "no instruction:~{ ~(~A~)~}~%another word:~{ ~(~A~)~}~%another number of operands:~{ ~(~A~)~}~%"
          missing wrong operands)
  (format t "~D unsourced:~%~{  ~(~A~)~%~}" (length none) (reverse none)))

;;; ---- the results ----

(defun there-p (name) (find-if (lambda (n) (name= n name)) (xt-names)))
(defun form-name (form) (symbol-name (first form)))

;; the EXCCAUSE that the one instruction FORM leaves in ring RING, NIL for no exception
(defun cause-of (form init &optional (ring 0))
  (let ((cpu (setup (list form))))
    (loop for (r v) in init do (set-ar cpu r v))
    (setf (xtensa-exccause cpu) 63
          (xtensa-ps cpu) (dpb ring (byte 2 6) (xtensa-ps cpu)))
    (steps cpu 1)
    (if (= (xtensa-pc cpu) (+ #x1000 (xt-form-size form #x1000))) nil (xtensa-exccause cpu))))

(defun check-cause (form expected &optional (ring 0))
  (when (there-p (form-name form))
    (want (format nil "~(~A~), ring ~D: EXCCAUSE (FF none)" (form-name form) ring)
          (or (cause-of form '((3 #x2000) (4 #x2000)) ring) #xFF) (or expected #xFF))))

;; FORMS leave EXPECTED in a3
(defun check-a3 (what forms init expected)
  (when (every (lambda (f) (there-p (form-name f))) forms)
    (want what (ar (run-forms forms init (length forms)) 3) expected)))

(check-a3 "salt -1 < 1" '((salt a3 a4 a5)) '((4 #xFFFFFFFF) (5 1)) 1)
(check-a3 "salt 1 < 1" '((salt a3 a4 a5)) '((4 1) (5 1)) 0)
(check-a3 "saltu -1 < 1" '((saltu a3 a4 a5)) '((4 #xFFFFFFFF) (5 1)) 0)
(check-a3 "saltu 1 < 2" '((saltu a3 a4 a5)) '((4 1) (5 2)) 1)
(check-a3 "s32nb a5, a4, 60" '((s32nb a5 a4 60) (l32i a3 a4 60)) '((4 #x2000) (5 #x12345678)) #x12345678)
(check-cause '(s32nb a3 a4 0) nil)

(check-a3 "eraccess keeps 16 bits" '((wsr.eraccess a4) (rsr.eraccess a3)) '((4 #xFFFF1234)) #x1234)
(check-a3 "xsr.eraccess gives the old" '((wsr.eraccess a4) (xsr.eraccess a3)) '((4 #x55)) #x55)
(check-a3 "atomctl keeps 6 bits" '((wsr.atomctl a4) (rsr.atomctl a3)) '((4 #xFFFFFFD5)) #x15)
(check-a3 "xsr.atomctl gives the old" '((wsr.atomctl a4) (xsr.atomctl a3)) '((4 #x15)) #x15)
(check-a3 "prefctl" '((wsr.prefctl a4) (rsr.prefctl a3)) '((4 #x44)) #x44)
(check-a3 "xsr.prefctl gives the old" '((wsr.prefctl a4) (xsr.prefctl a3)) '((4 #x44)) #x44)
(when (there-p "RSR.176")
  (let ((cpu (setup '((rsr.176 a3) (rsr.208 a4)))))
    (setf (xtensa-configid0 cpu) #xC28CDAFA (xtensa-configid1 cpu) #x1234)
    (steps cpu 2)
    (want "rsr.176 is CONFIGID0" (ar cpu 3) #xC28CDAFA)
    (want "rsr.208 is CONFIGID1" (ar cpu 4) #x1234)))

(check-a3 "wur.threadptr, rur.threadptr" '((wur.threadptr a4) (rur.threadptr a3)) '((4 #xCAFE)) #xCAFE)
(when (and (big-p) (there-p "WUR.THREADPTR"))
  ;; WUR's user register number is one unit of 8 bits in the word [XTISA] 6, WUR (RSR format)
  (want "wur.threadptr a4: the big-endian word"
        (reduce (lambda (a b) (+ (* a 256) b)) (xtensa-assemble '((wur.threadptr a4)) 0)) #x04E73F))
(check-a3 "wur.expstate, rur.expstate" '((wur.expstate a4) (rur.expstate a3)) '((4 #x80000001)) #x80000001)
(check-a3 "setb_expstate 31" '((wur.expstate a4) (setb_expstate 31) (rur.expstate a3)) '((4 1)) #x80000001)
(check-a3 "clrb_expstate 4" '((wur.expstate a4) (clrb_expstate 4) (rur.expstate a3)) '((4 #x11)) 1)
(check-a3 "wrmsk_expstate" '((wrmsk_expstate a4 a5) (rur.expstate a3)) '((4 #xFF0) (5 #x3C)) #x30)
(check-a3 "read_impwire" '((read_impwire a3)) '((3 5)) 0)

;; the TLBs: with the MMU Option an entry by its way and index, with the
;; Region Protection Option an attribute for each 512 MB [XTISA] 4.6.3.2
(on :mmu
  (check-a3 "ritlb0: page and ASID" '((witlb a5 a4) (ritlb0 a3 a4)) '((4 #x10002) (5 #x50007)) #x10001)
  (check-a3 "ritlb1: translation" '((witlb a5 a4) (ritlb1 a3 a4)) '((4 #x10002) (5 #x50007)) #x50007)
  (check-a3 "pitlb: the page, hit, the way" '((witlb a5 a4) (pitlb a3 a4)) '((4 #x10002) (5 #x50007)) #x1000A)
  (check-a3 "pdtlb: the page, hit, the way" '((wdtlb a5 a4) (pdtlb a3 a4)) '((4 #x10002) (5 #x50007)) #x10012)
  (check-a3 "iitlb, pitlb: miss" '((witlb a5 a4) (iitlb a4) (pitlb a3 a4)) '((4 #x10002) (5 #x50007)) 0)
  (check-a3 "witlb leaves the data TLB" '((witlb a5 a4) (pdtlb a3 a4)) '((4 #x10002) (5 #x50007)) 0))
(on :region-protection
  (check-a3 "ritlb0: 0" '((ritlb0 a3 a4)) '((3 5) (4 #x60001234)) 0)
  (check-a3 "rdtlb0: 0" '((rdtlb0 a3 a4)) '((3 5) (4 #x60001234)) 0)
  (check-a3 "ritlb1: attribute 2 after reset" '((ritlb1 a3 a4)) '((4 #x60001234)) #x60000002)
  (check-a3 "witlb, ritlb1" '((witlb a5 a4) (ritlb1 a3 a4)) '((4 #x60001234) (5 #x1F)) #x6000000F)
  (check-a3 "witlb leaves the data TLB" '((witlb a5 a4) (rdtlb1 a3 a4)) '((4 #x60001234) (5 #x1F)) #x60000002)
  (check-a3 "wdtlb, rdtlb1" '((wdtlb a5 a4) (rdtlb1 a3 a4)) '((4 #xE0000000) (5 1)) #xE0000001)
  (check-a3 "iitlb removes nothing" '((witlb a5 a4) (iitlb a4) (ritlb1 a3 a4)) '((4 #x60001234) (5 4)) #x60000004)
  (check-a3 "idtlb removes nothing" '((wdtlb a5 a4) (idtlb a4) (rdtlb1 a3 a4)) '((4 #x60001234) (5 4)) #x60000004)
  (check-a3 "pitlb always hits" '((pitlb a3 a4)) '((4 #x60001234)) #x60000001)
  (check-a3 "pdtlb always hits" '((pdtlb a3 a4)) '((4 #x60001234)) #x60000001))

;; the caches: nothing changes but diwbui.p's as and what a tag or a word reads
(check-a3 "diwbui.p: the next line" '((diwbui.p a3)) '((3 #x2000)) #x2020)
(dolist (n '(lict licw ldct)) (check-a3 (format nil "~(~A~): 0" n) `((,n a3 a4)) '((3 5)) 0))
(check-a3 "ldcw leaves at" '((ldcw a3 a4)) '((3 5)) 5)
(dolist (n '(dpfr dpfw dpfro dpfwo dhwb dhwbi ihi ipf))
  (check-cause `(,n a4 1020) nil 1))
(dolist (n '(dhi dii iii))
  (check-cause `(,n a4 1020) nil)
  (check-cause `(,n a4 1020) 8 1))
(dolist (n '(dpfl dhu diu diwb diwbi ipfl ihu iiu))
  (check-cause `(,n a4 240) nil)
  (check-cause `(,n a4 240) 8 1))
(dolist (n '(diwbui.p)) (check-cause `(,n a4) 8 1))
(dolist (n '(lict licw ldct ldcw sict sicw sdct sdcw))
  (check-cause `(,n a3 a4) nil)
  (check-cause `(,n a3 a4) 8 1))

;; the encodings that are illegal instructions, in every ring
(dolist (n '(rfdo rfdd hwwitlba hwwdtlba ldpte)) (check-cause (list n) 0))
(dolist (n '(wsr.debugcause xsr.debugcause wsr.mmid wsr.configid0 wsr.176)) (check-cause (list n 'a3) 0))
(on :extended-l32r (check-a3 "litbase" '((wsr.litbase a4) (rsr.litbase a3)) '((4 #x12345FFF)) #x12345001))
(unless (xt-model-has :extended-l32r)
  (dolist (n '(rsr.litbase wsr.litbase xsr.litbase)) (check-cause (list n 'a3) 0)))
;; illegal up to the hardware RE.2, then no operation
(check-cause '(simcall) (if (<= (xt-prop :hw-version) 250002) 0 nil))
(summary)
