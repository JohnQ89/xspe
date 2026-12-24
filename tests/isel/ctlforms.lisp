;;;; ctlforms.lisp - an x86 form that raises an exception matches no control goal (host-x86.lisp, X86-CONTROL-FORM).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; GLUE-CONTROL-PLAN takes the form whose effects are the goal's. A write that the list leaves out
;;;; would make a form that raises look harmless. So each form with such a write is listed with it,
;;;; and each goal with every form that matches it. A jump that also raises, made for the test,
;;;; must not be taken for a jump.

(in-package :isel)

(defparameter *ctlf-wrong* 0 "Count of failures found by CTLF-CHECK.")

(defun ctlf-key ()
  "Return :i386 when available, else :x86."
  (if (assoc :i386 isa.x86::*x86-modes*) :i386 :x86))

(defun ctlf-form (name mode)
  "Look up form NAME in MODE's form list; error if absent."
  (or (find name (isa.x86::x86-mode-list mode)
            :key #'isa.x86:x86f-name :test #'equal)
      (error "no form ~S" name)))

(defun ctlf-raises (f)
  "Return deduplicated keys of writes in F whose car is a cons and that are not (:effect set-mem)."
  (remove-duplicates
   (loop for x in (symexec
                   (split-traps (isa.x86:x86f-body f))
                   (mapcar (lambda (o) (list (first o) (first o)))
                           (isa.x86:x86f-operands f)))
         when (and (consp (car x))
                   (not (equal (car x) '(:effect set-mem))))
         collect (car x))
   :test #'equal))

(defun ctlf-kept (key mode forms)
  "check that each write of FORMS that no goal names is in its form's list; -> the names of the forms with one"
  (let ((special
          (remove-if-not
           (lambda (c)
             (ctlf-raises (ctlf-form (first c) mode)))
           forms)))
    (format t "~(~A~): the control forms with no CPUID feature that write what no goal names~%" key)
    (unless special (incf *ctlf-wrong*))
    (dolist (c special)
      (let* ((name (first c))
             (keys (ctlf-raises (ctlf-form name mode))))
        ;; the build CPU's features decide which others there are: checked, not printed
        (unless (isa.x86:x86f-cpuid (ctlf-form name mode))
          (format t "  ~(~A~): ~(~{~S~^ ~}~)~%" name keys))
        (dolist (k keys)
          (unless (assoc k (third c) :test #'equal)
            (format t "  ~(~A~): ~(~S~) is left out~%" name k)
            (incf *ctlf-wrong*)))))
    (mapcar #'first special)))

(defun ctlf-goals (host w forms special-names)
  "For each goal print matching forms and flag any special form among them."
  (multiple-value-bind (sp link)
      (glue-abi-facts host w)
    (dolist (g '(:jump :jump-reg :call-reg :return :push :pop))
      (let* ((goal (glue-control-effects g w sp link))
             (all (loop for f in forms
                       unless (eq (glue-effects-match
                                   (third f) goal (second f) w)
                                  :fail)
                       collect (first f)))
             (taken (glue-control-form g host w))
             (bad (intersection all special-names :test #'equal)))
        (format t "~(~A~): ~(~A~); taken: ~(~A~)~%" g all taken)
        (when bad
          (incf *ctlf-wrong* (length bad)))))))

(defun ctlf-made-up (host w)
  "Build a jump-reg form that also raises on zero operand and verify it does not match :jump-reg."
  (multiple-value-bind (sp link)
      (glue-abi-facts host w)
    (let* ((mode (isa.x86::x86-mode (ctlf-key)))
           (goal (glue-control-effects :jump-reg w sp link))
           (orig (ctlf-form (glue-control-form :jump-reg host w) mode))
           (made (isa.x86::copy-x86-form orig))
           (real (x86-control-form orig mode)))
      (setf (isa.x86:x86f-body made)
            (cons `(when (= ,(first (first (isa.x86:x86f-operands orig))) 0) (raise :illegal))
                  (isa.x86:x86f-body orig)))
      (let* ((form (x86-control-form made mode))
             (matches (lambda (c)
                        (not (eq (glue-effects-match (third c) goal (second c) w)
                                 :fail)))))
        (cond
          ((not (funcall matches real))
           (format t "~(~A~): does not match the goal itself~%"
                   (isa.x86:x86f-name orig))
           (incf *ctlf-wrong*))
          ((null form)
           (format t "~(~A~): the made-up form is not read~%"
                   (isa.x86:x86f-name made))
           (incf *ctlf-wrong*))
          ((funcall matches form)
           (format t "~(~A~), raising where its operand is 0: taken for a jump~%"
                   (isa.x86:x86f-name made))
           (incf *ctlf-wrong*))
          (t
           (format t "~(~A~), raising where its operand is 0: no match~%"
                   (isa.x86:x86f-name made))))))))

(defun ctlf-check ()
  "Run all checks; print results; signal error on failure."
  (let* ((key (ctlf-key))
         (mode (isa.x86::x86-mode key))
         (host (isel-host key))
         (w (if (eq key :x86) 64 32))
         (forms (x86-control-forms key))
         (special-names (ctlf-kept key mode forms)))
    (ctlf-goals host w forms special-names)
    (ctlf-made-up host w))
  (if (zerop *ctlf-wrong*)
      (format t "ctlforms: PASS~%")
      (progn
        (format t "ctlforms: FAIL (~D)~%" *ctlf-wrong*)
        (error "ctlforms: ~D failures" *ctlf-wrong*))))

(ctlf-check)
