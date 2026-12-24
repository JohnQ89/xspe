;;;; brnerv64.lisp - the recompiler's compare and branch (src/isa/rop) proved on RV64's BNE.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; BNE does all of BR-NE. BR-NE32 is SUBW, whose result is 0 only when the low 32 bits are equal, then BNE with x0.
;;;; Read from the descriptions: the bodies, x0 (DEFREGS :zero), and the reach and the bits of the distance in each
;;;; field of the branch (relocation :BRANCH of the ABI LP64D). BNE counts from its own address: next - 4.
;;;; Taken as given: the reach; the next operation's code begins where BNE ends; without the C extension the target is
;;;; a multiple of 4, else BNE raises an exception that its description does not have; SUBW's result is a scratch.

(in-package :isel)

(defun brnerv-insn (name)
  "Return the instruction named NAME in RV64."
  (or (find name (isa-insn-list 'isa.rv64::rv64) :key #'insn-name)
      (error "~s not found in rv64" name)))

(defun brnerv-goal (op)
  "Return goal expression and register pair for ROP operation OP."
  (let ((f (cdr (assoc op (host-control-forms 'isa.rop::rop)))))
    (unless (eq (first f) :branch)
      (error "not a branch form: ~s" op))
    (values `(if ,(second f) (:slot target) (:slot next))
            '((:reg isa.rop::ra) (:reg isa.rop::rb)))))

(defun brnerv-base ()
  "BNE's own address as an expression."
  `(wrap 64 (- (:slot next) ,(/ (core::isa-word-bits (core::find-isa 'isa.rv64::rv64)) 8))))

(defun brnerv-distance (base)
  "Signed distance from BASE to target."
  `(sext 64 (wrap 64 (- (:slot target) ,base))))

(defun brnerv-reach (base &optional low high align)
  "Test that the distance is in LOW..HIGH and a multiple of ALIGN."
  (multiple-value-bind (lo hi al)
      (core::reloc-reach 'isa.rv64::lp64d :branch 'isa.rv64::rv64)
    (let* ((l (or low lo)) (h (or high hi)) (a (or align al))
           (d (brnerv-distance base))
           (k (1- (integer-length a))))
      (if (= k 0)
          `(and (<= ,l ,d) (<= ,d ,h))
          `(and (<= ,l ,d) (<= ,d ,h) (= (wrap ,k ,d) 0))))))

(defun brnerv-fields (base)
  "Alist of field name to expression for the branch relocation."
  (let ((d (brnerv-distance base)))
    (mapcar (lambda (e)
              (cons (first e)
                    (reduce (lambda (expr p)
                              `(logior (ash ,expr ,(second p))
                                       (bit-field ,d ,(first p) ,(second p))))
                            (cdr e) :initial-value 0)))
            (getf (core::abi-reloc 'isa.rv64::lp64d :branch) :slices))))

(defun brnerv-jump (jump a b base)
  "Next pc after branch JUMP with rs1=A and rs2=B (B=:zero for x0)."
  (let* ((form (host-control-form (brnerv-insn jump)))
         (expr (if (eq (first form) :branch)
                   `(if ,(second form) ,(third form) (:slot next))
                   (error "not a branch: ~s" jump))))
    (when (eq b :zero)
      (setf expr (zero-fold expr
                     (list (cons 'isa.rv64::rs2 (file-zero 'isa.rv64::rv64 :i64)))
                     'isa.rv64::rv64)))
    (sublis (list* (cons 'pc (brnerv-base))
                   (cons '(:reg isa.rv64::rs1) a)
                   (cons '(:reg isa.rv64::rs2) b)
                   (brnerv-fields base))
            expr :test #'equal)))

(defun brnerv-value (name a b)
  "What two-register instruction NAME writes to its rd, with rs1->A rs2->B."
  (let* ((insn (brnerv-insn name))
         (w (let ((*sx-state-view* t))
              (guest-writes insn (guest-assumptions insn)))))
    (unless (and (= (length w) 1) (equal (car (first w)) '(:reg isa.rv64::rd)))
      (error "expected one write from ~s" name))
    (sublis (list (cons '(:reg isa.rv64::rs1) a)
                  (cons '(:reg isa.rv64::rs2) b))
            (cdr (first w)) :test #'equal)))

(defvar *brnerv-wrong* nil "Cases where the prover gave the wrong answer.")

(defun brnerv-case (expect op jump &key first swap promise (note "")
                     (base (brnerv-base)) (reach (brnerv-reach base)))
  "Prove or refute one case and report the result."
  (multiple-value-bind (goal regs) (brnerv-goal op)
    (let ((ra (first regs)) (rb (second regs)))
      (when swap
        (setf goal (sublis '((target . next) (next . target)) goal)))
      (let* ((npc (if first
                      (brnerv-jump jump (brnerv-value first ra rb) :zero base)
                      (brnerv-jump jump ra rb base)))
             (promises (loop for how in promise for reg in regs when how
                             collect (brnerv-extended how reg)))
             (assumes (remove nil (cons reach promises)))
             (assume (when assumes `(and ,@assumes)))
             (r (let ((*prove-poly-enabled* nil))
                  (prove-same goal npc :slots '((target . 64) (next . 64))
                              :reg-width 64 :assume assume :isa nil))))
        (format t "~(~A~) by ~:[~*~(~A~)~;~(~A~), ~(~A~) x0~]~A: "
                op first first jump note)
        (cond ((eq (car r) :proved)
               (format t (if (core::expr-trivial-same-p goal npc #'simp)
                             "proved (the simplifier)" "proved (SAT)")))
              (t (format t "~(~A ~S~)" (car r) (second r))))
        (terpri)
        (unless (eq (car r) expect)
          (push (list op jump first note) *brnerv-wrong*))))))

(defun brnerv-extended (how reg)
  "Promise about a register's upper half: HOW :sign or :zero."
  (ecase how
    (:sign `(= ,reg (wrap 64 (sext 32 (wrap 32 ,reg)))))
    (:zero `(= ,reg (wrap 32 ,reg)))))

(let ((*print-pretty* nil))
  (format t "goals:~%")
  (dolist (op '(isa.rop::br-ne isa.rop::br-ne32))
    (multiple-value-bind (g r) (brnerv-goal op)
      (declare (ignore r))
      (format t "~(~A~): next pc ~(~S~)~%" op g)))
  (format t "bne next: ~(~S~)~%" (host-control-form (brnerv-insn 'isa.rv64::bne)))
  (format t "beq next: ~(~S~)~%" (host-control-form (brnerv-insn 'isa.rv64::beq)))
  (format t "subw value: ~(~S~)~%"
          (brnerv-value 'isa.rv64::subw '(:reg isa.rop::ra) '(:reg isa.rop::rb)))
  (multiple-value-bind (lo hi al)
      (core::reloc-reach 'isa.rv64::lp64d :branch 'isa.rv64::rv64)
    (format t "reach: ~a .. ~a align ~a~%" lo hi al))
  (format t "slices: ~(~S~)~%" (getf (core::abi-reloc 'isa.rv64::lp64d :branch) :slices))
  (format t "~%the forms that are the operation:~%")
  (brnerv-case :proved 'isa.rop::br-ne 'isa.rv64::bne)
  (brnerv-case :proved 'isa.rop::br-ne32 'isa.rv64::bne :first 'isa.rv64::subw)
  (brnerv-case :proved 'isa.rop::br-ne32 'isa.rv64::bne :promise '(:sign :sign) :note ", both sign-extended")
  (brnerv-case :proved 'isa.rop::br-ne32 'isa.rv64::bne :promise '(:zero :zero) :note ", both zero-extended")
  (format t "~%the forms that are not:~%")
  ;; the opposite condition
  (brnerv-case :refuted 'isa.rop::br-ne 'isa.rv64::beq)
  (brnerv-case :refuted 'isa.rop::br-ne32 'isa.rv64::beq :first 'isa.rv64::subw)
  (brnerv-case :refuted 'isa.rop::br-ne32 'isa.rv64::beq :promise '(:sign :sign) :note ", both sign-extended")
  (brnerv-case :refuted 'isa.rop::br-ne32 'isa.rv64::beq :promise '(:zero :zero) :note ", both zero-extended")
  ;; the target and the next address exchanged
  (brnerv-case :refuted 'isa.rop::br-ne 'isa.rv64::bne :swap t :note ", exchanged")
  (brnerv-case :refuted 'isa.rop::br-ne32 'isa.rv64::bne :first 'isa.rv64::subw :swap t :note ", exchanged")
  ;; a comparison of another width
  (brnerv-case :refuted 'isa.rop::br-ne 'isa.rv64::bne :first 'isa.rv64::subw)
  ;; nothing known of the upper halves
  (brnerv-case :refuted 'isa.rop::br-ne32 'isa.rv64::bne)
  ;; the upper halves of one register, or of the two in different ways
  (brnerv-case :refuted 'isa.rop::br-ne32 'isa.rv64::bne
               :promise '(:sign nil)
               :note ", ra alone sign-extended")
  (brnerv-case :refuted 'isa.rop::br-ne32 'isa.rv64::bne
               :promise '(:sign :zero)
               :note ", one of each")
  ;; the distance: beyond the reach, odd, without a bound, and from the wrong base
  (brnerv-case :refuted 'isa.rop::br-ne 'isa.rv64::bne
               :reach (brnerv-reach (brnerv-base) -8192 8190 2) :note ", 14 bits")
  (brnerv-case :refuted 'isa.rop::br-ne 'isa.rv64::bne
               :reach (brnerv-reach (brnerv-base) -4096 4095 1) :note ", an odd distance")
  (brnerv-case :refuted 'isa.rop::br-ne 'isa.rv64::bne :reach nil :note ", any distance")
  (brnerv-case :refuted 'isa.rop::br-ne 'isa.rv64::bne :base '(:slot next)
               :note ", counted from the next address")
  (if *brnerv-wrong*
      (error "wrong cases: ~a" *brnerv-wrong*)
      (format t "~%brnerv64: PASS~%")))
