;;;; brne.lisp - the recompiler's compare and branch (src/isa/rop) proved on x86-64's CMP and conditional jump.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; BR-NE writes the next pc: its target when two registers differ, else the next operation's address. On x86-64 two
;;;; forms do that, one that writes the flags and a jump that reads them. Both are read from their descriptions
;;;; (X86-CONTROL-FORM). The jump's flag is replaced by the value that the first form gives it, so the pair's next pc
;;;; is one expression over the two registers, and PROVE-SAME compares it with BR-NE's own.
;;;;
;;;; The target and the next address are free 64-bit values. What the proof takes as given:
;;;;   - the reach: the target is the next address plus a signed displacement of 32 bits (*BRNE-REACH*). The assembler
;;;;     finds the displacement and picks the form that holds it (src/core/reloc.lisp, RELOC-REACH);
;;;;   - the code of the next operation begins where the jump ends;
;;;;   - the target is canonical: else the jump raises #GP, which X86-SEMANTICS adds outside the body read here;
;;;;   - the status flags are dead after the branch (*BRNE-DEAD*). Each other place that a pair writes, or an
;;;;     exception that a body raises, refuses it.
;;;; The wrong pairs are asked under the same reach, so their counterexamples also show that it can hold.
;;;;
;;;; Then the pair is found, not named: each form that only sets flags from two registers, with each jump over 32 bits,
;;;; is a tile of the kind :NPC (BRNE-TILES). Its test is the comparison that the x86 layer finds by samples
;;;; (X86-CC-CANON), taken only when SAT proves it equal to the condition in the two descriptions. COVER picks among
;;;; the tiles by the build's prices, and the plan is proved against the descriptions again, not against its tile. The
;;;; tiles are in a table of this test alone: x86-64's own is as it was.

(in-package :isel)

(defparameter *brne-reach* '(= (wrap 64 (+ (:slot next) (sext 32 rel))) (:slot target))
  "the target is REL, 32 signed bits, past the next address")

(defparameter *brne-dead* '(isa.x86::cf isa.x86::pf isa.x86::af isa.x86::zf isa.x86::sf isa.x86::of)
  "the places that a pair may change: x86's status flags")

(defvar *brne-wrong* nil "the cases whose answer is not the expected one")

(defun brne-goal (op)
  "-> the next pc that operation OP of src/isa/rop writes, over a free target and a free next address, and the
   registers it reads, in their order"
  (let ((f (cdr (assoc op (host-control-forms 'isa.rop::rop)))) (regs nil))
    (unless (eq (first f) :branch) (error "~S is no compare and branch: ~S" op f))
    (labels ((walk (x)
               (cond ((atom x) nil)
                     ((eq (car x) :reg) (pushnew x regs :test #'equal))
                     (t (mapc #'walk x)))))
      (walk (second f)))
    (values `(if ,(second f) (:slot target) (:slot next)) (reverse regs))))

(defun brne-form (name regs)
  "what x86-64 form NAME writes, ((place . value) ...): its register operands are REGS in their order, each read at
   the operand's width, its displacement the low bits of REL; the next pc is the place :NPC"
  (let* ((f (isa.x86:x86-form-named name))
         (form (x86-control-form f (isa.x86:x86-mode :x86)))
         (binds (list (cons 'next '(:slot next)))))
    (unless form (error "~S: its body is not read" name))
    (dolist (o (isa.x86:x86f-operands f))
      (let ((p (first o)) (w (fourth o)))
        (if (eq (second o) :imm)
            (push (cons p `(wrap ,w rel)) binds)
            (let ((r (pop regs)))
              (push (cons (list :reg p) r) binds)
              (push (cons p (if (< w 64) `(wrap ,w ,r) r)) binds)))))
    (sublis binds (third form) :test #'equal)))

(defun brne-raises (name)
  "the effects of x86-64 form NAME that X86-CONTROL-FORM leaves out: each but a store, so an exception, raised always
   (:EFFECT RAISE) or under a test (:EFFECT TRAP-COND)"
  (let ((f (isa.x86:x86-form-named name)))
    (loop for x in (symexec (split-traps (isa.x86:x86f-body f))
                            (mapcar (lambda (o) (list (first o) (first o))) (isa.x86:x86f-operands f)))
          when (and (consp (car x)) (not (equal (car x) '(:effect set-mem)))) collect (car x))))

(defun brne-live (places)
  "those of PLACES that an operation may not change: all but the status flags"
  (remove-if (lambda (p) (member p *brne-dead*)) places))

(defun brne-pair (producer jump regs)
  "-> the next pc after PRODUCER and then JUMP, each place that the jump reads as the producer leaves it, and every
   other place that the two write"
  (let ((first-writes (brne-form producer regs)) (jump-writes (brne-form jump nil)))
    (values (sublis first-writes (cdr (assoc :npc jump-writes)) :test #'equal)
            (append (mapcar #'car first-writes) (remove :npc (mapcar #'car jump-writes))
                    (brne-raises producer) (brne-raises jump)))))

(defun brne-case (expect op producer jump &key swap (assume *brne-reach*) (note "") registers)
  "ask whether PRODUCER and JUMP are operation OP (with SWAP, its target and next address exchanged) where ASSUME
   holds, print the answer, and keep the case when it is not EXPECT: :PROVED, :REFUTED (another next pc), or
   :CHANGES (the right next pc, and a place written that is not dead). The producer reads REGISTERS, by default OP's"
  (multiple-value-bind (goal regs) (brne-goal op)
    (when swap (setq goal (sublis '((target . next) (next . target)) goal)))
    (multiple-value-bind (npc places) (brne-pair producer jump (or registers regs))
      (let* ((r (let ((*prove-poly-enabled* nil))
                  (prove-same goal npc :fields '((rel . 32)) :slots '((target . 64) (next . 64)) :reg-width 64
                                       :assume assume :isa nil)))
             (live (brne-live places))
             (got (cond ((not (eq (car r) :proved)) (car r)) (live :changes) (t :proved))))
        (format t "~(~A~) by ~(~A~), ~(~A~)~A: ~(~A~)" op producer jump note got)
        (case got
          (:proved (format t " (~A)" (if (core::expr-trivial-same-p goal npc #'simp) "the simplifier" "SAT")))
          (:changes (format t " ~(~S~)" live))
          (t (format t " ~(~S~)" (second r))))
        (terpri)
        (unless (eq got expect) (push (list op producer jump note got) *brne-wrong*))))))

(defun brne-jumps ()
  "((name . condition over the flags) ...): x86-64's forms that write the next pc and nothing else, a displacement of
   32 bits past the next address where the condition holds"
  (loop for (name params effects) in (x86-64-control-forms)
        for e = (cdr (assoc :npc effects))
        when (and (= (length effects) 1) (= (length params) 1) (consp e) (eq (car e) 'if)
                  (equal (third e) `(wrap 64 (+ next (sext 32 ,(first params))))) (eq (fourth e) 'next))
          collect (cons name (second e))))

(defun brne-tiles ()
  "-> the tiles of the kind :NPC, one for each x86-64 form that only sets flags, from two registers of one width, and
   each jump of BRNE-JUMPS; then how many pairs give none: those that change more than the flags or raise (BRNE-LIVE),
   those with no comparison (X86-CC-CANON), and those whose condition SAT did not prove equal to the comparison"
  (let ((mode (isa.x86:x86-mode :x86)) (jumps (brne-jumps)) (tiles nil) (more 0) (none 0) (unproved 0))
    (dolist (f (remove-if-not #'x86-only-flags-p (isa.x86:x86-form-list mode)))
      (let* ((ops (isa.x86:x86f-operands f)) (w (fourth (first ops))) (name (isa.x86:x86f-name f)))
        (when (and (eql w (fourth (second ops)))
                   (every (lambda (o) (eq (x86-mode-operand-kind o mode) :i64)) ops))
          (dolist (j jumps)
            (multiple-value-bind (npc places) (brne-pair name (car j) '((:reg pa) (:reg pb)))
              (let* ((*seed* (x86-cc-seed f (isa.x86:x86-form-named (car j)))) (canon (x86-cc-canon f (cdr j)))
                     (at-width (lambda (r) (if (< w 64) `(wrap ,w ,r) r)))
                     (test (sublis (list (cons (first (first ops)) (funcall at-width '(:reg pa)))
                                         (cons (first (second ops)) (funcall at-width '(:reg pb))))
                                   canon)))
                (cond ((brne-live places) (incf more))
                      ((null canon) (incf none))
                      ((not (eq (car (prove-same `(b2i ,(second npc)) `(b2i ,test) :reg-width 64 :isa nil)) :proved))
                       (incf unproved))
                      (t (push (list :op (list :npc name (car j)) :rkind :npc :params '(pa pb target)
                                     :okinds '(:i64 :i64 (:target 32))
                                     :body (simp (sublis '(((:reg pa) . pa) ((:reg pb) . pb))
                                                         `(if ,test target (:slot next)) :test #'equal)))
                               tiles)))))))))
    (values (nreverse tiles) more none unproved)))

(defun brne-price (op kind)
  "the price of a tile: of the kind :NPC, its two forms'"
  (if (eq (first op) :npc)
      (+ (isa.x86::x86-form-cost-units (second op)) (isa.x86::x86-form-cost-units (third op)))
      (x86-cost op kind)))

(defun brne-leaf-p (e kind leaves)
  "is E an operand of KIND as it stands: the free target within the jump's reach, else as x86-64's table says"
  (if (equal kind '(:target 32)) (equal e '(:slot target)) (x86-leaf-p e kind leaves)))

(defun brne-cover (op tiles)
  "-> cost and plan of operation OP on TILES (BRNE-TILES), nil when they do not cover it"
  (let ((host (list* :tiles (lambda () tiles) :cost #'brne-price :plan-cost nil :leaf-p #'brne-leaf-p
                     (isel-host :x86)))
        (goal (brne-goal op)))
    (with-isel-host (host)
      (let ((*uwidth-leaf* (lambda (x) (and (consp x) (member (car x) '(:reg :slot)) 64))))
        (cover (simp goal) :npc nil (make-hash-table :test 'equal))))))

(let ((*print-pretty* nil))
  (dolist (op '(isa.rop::br-ne isa.rop::br-ne32))
    (format t "~(~A~): next pc ~(~S~)~%" op (brne-goal op)))
  (dolist (jump '(isa.x86::jne.rel32 isa.x86::jz.rel32))
    (format t "~(~A~): next pc ~(~S~)~%" jump (cdr (assoc :npc (brne-form jump nil)))))
  (format t "cmp.r/m64.r64, jne.rel32: next pc ~(~S~)~%"
          (brne-pair 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel32 (nth-value 1 (brne-goal 'isa.rop::br-ne))))
  (format t "~%the pairs that are the operation:~%")
  (brne-case :proved 'isa.rop::br-ne 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel32)
  (brne-case :proved 'isa.rop::br-ne 'isa.x86::cmp.r64.r/m64 'isa.x86::jne.rel32)
  (brne-case :proved 'isa.rop::br-ne32 'isa.x86::cmp.r/m32.r32 'isa.x86::jne.rel32)
  (brne-case :proved 'isa.rop::br-ne32 'isa.x86::cmp.r32.r/m32 'isa.x86::jne.rel32)
  (format t "~%the pairs that are not:~%")
  ;; the opposite condition
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::cmp.r/m64.r64 'isa.x86::jz.rel32)
  (brne-case :refuted 'isa.rop::br-ne32 'isa.x86::cmp.r/m32.r32 'isa.x86::jz.rel32)
  ;; the target and the next address exchanged
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel32 :swap t :note ", exchanged")
  (brne-case :refuted 'isa.rop::br-ne32 'isa.x86::cmp.r/m32.r32 'isa.x86::jne.rel32 :swap t :note ", exchanged")
  ;; a comparison of another width
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::cmp.r/m32.r32 'isa.x86::jne.rel32)
  (brne-case :refuted 'isa.rop::br-ne32 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel32)
  ;; TEST compares with 0, not two registers
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::test.r/m64.r64 'isa.x86::jne.rel32)
  ;; the right next pc, but SUB changes the first register
  (brne-case :changes 'isa.rop::br-ne 'isa.x86::sub.r/m64.r64 'isa.x86::jne.rel32)
  ;; the reach: 8 bits of the displacement do not hold 32, and without the assumption 32 do not hold every target
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel8)
  (brne-case :refuted 'isa.rop::br-ne 'isa.x86::cmp.r/m64.r64 'isa.x86::jne.rel32 :assume nil :note ", any distance")
  (multiple-value-bind (tiles more none unproved) (brne-tiles)
    (format t "~%the pairs as tiles: ~D proved; ~D change more or raise, ~D have no comparison, ~D are not proved~%"
            (length tiles) more none unproved)
    (dolist (op '(isa.rop::br-ne isa.rop::br-ne32))
      (multiple-value-bind (cost plan) (brne-cover op tiles)
        (format t "~(~A~): cost ~D, plan ~(~S~)~%" op cost plan)
        (if (null plan)
            (push (list op :no-cover) *brne-wrong*)
            (destructuring-bind (producer jump) (rest (second plan))
              (brne-case :proved op producer jump :note ", found"
                         :registers (list (second (fifth plan)) (second (sixth plan))))))
        ;; without the jumps of JNE's condition nothing covers it
        (let* ((ne (loop for (name . test) in (brne-jumps) when (equal test '(= isa.x86::zf 0)) collect name))
               (rest-of (remove-if (lambda (tl) (member (third (getf tl :op)) ne)) tiles)))
          (multiple-value-bind (c p) (brne-cover op rest-of)
            (declare (ignore c))
            (format t "~(~A~) on the ~D tiles without JNE: ~:[no cover~;~:*~(~S~)~]~%" op (length rest-of) p)
            (when p (push (list op :covered-without-jne) *brne-wrong*)))))))
  (when *brne-wrong* (error "brne: ~D cases with another answer: ~S" (length *brne-wrong*) *brne-wrong*))
  (format t "~%brne: PASS~%"))
