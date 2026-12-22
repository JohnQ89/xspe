;;;; undefined-names.lisp - the names that loaded functions call and nobody defines (check-machines.py --names).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Loaded last, after a machine's files. ctil finds an undefined function when a form that calls it runs or is
;;;; lowered, so a call that no entry reaches is never seen. This walks the body of each function there is
;;;; (%FN-LAMBDA), from the names the files define (UN-SEED) on through every function they call, expands each
;;;; macro in the environment it stands in, and says each name in a call, a #' or a (FUNCALL 'NAME) that has no
;;;; definition. It lowers nothing and runs no function of the machine.
;;;;
;;;; Not said: a name that the same function asks FBOUNDP for, and the branch that a constant test never takes.
;;;; Lines it prints: "@ F" (F is walked next: the last one is where a macro that refuses its form ended the walk),
;;;; "? NAME F" (F calls NAME, which nobody defines) and "= N" (the walk's end, N functions).

(in-package :core)

(defvar *un-queue* nil "functions still to walk")
(defvar *un-owner* nil "the function being walked")
(defvar *un-guarded* nil "the names *UN-OWNER* asks FBOUNDP for")
(defvar *un-missed* nil "the names said of *UN-OWNER* already")
(defvar *un-layers* nil "the MACROLETs around the form, the innermost first: their definitions")
(defvar *un-env* nil "the macro environment *UN-LAYERS* make")
(defvar *un-captured* nil)

(defun un-push (name)
  (unless (get name 'un-seen)
    (setf (get name 'un-seen) t)
    (push name *un-queue*)))

(defun un-skip (package name)
  "leave the function NAME of PACKAGE (strings) out: a macro in it refused its form in a walk before"
  (let ((s (and (find-package package) (find-symbol name package))))
    (when s (setf (get s 'un-seen) t))))

(defun un-seed (package name)
  "walk the function NAME of PACKAGE (strings), when they name one"
  (let ((s (and (find-package package) (find-symbol name package))))
    (when (and s (fboundp s) (not (macro-function s))) (un-push s))))

(defun un-guards (x)
  "the names X asks FBOUNDP for, onto *UN-GUARDED*"
  (loop while (consp x)
        do (let ((a (car x)))
             (cond ((and (eq a 'fboundp) (consp (cdr x)) (consp (cadr x)) (eq (car (cadr x)) 'quote))
                    (push (cadr (cadr x)) *un-guarded*))
                   ((consp a) (un-guards a))))
           (setf x (cdr x))))

(defun un-name (name local)
  "a function's NAME in a call or a #': walk it too, or say that nobody defines it"
  (cond ((or (not (symbolp name)) (member name local) (macro-function name)) nil)
        ((fboundp name) (un-push name))
        ((or (special-operator-p name) (member name *un-guarded*) (member name *un-missed*)) nil)
        (t (push name *un-missed*)
           (format t "? ~S ~S~%" name *un-owner*))))

(defmacro un-environment (&environment env)
  (setf *un-captured* env)
  nil)

(defun un-capture (layers)
  "the environment a macro gets inside the MACROLETs LAYERS"
  (let ((form '(un-environment)))
    (dolist (l layers) (setf form (list 'macrolet l form)))
    (eval form)
    *un-captured*))

(defun un-operator-p (x names)
  "X is a symbol of one of NAMES (the reader's symbols of a backquote)"
  (and (symbolp x) (member (symbol-name x) names :test #'equal) t))

(defun un-walk-all (forms local macros)
  (loop while (consp forms)
        do (un-walk (car forms) local macros)
           (setf forms (cdr forms))))

(defun un-walk-but-last (forms local macros)
  "walk FORMS but the last -> the last"
  (loop while (consp (cdr forms))
        do (un-walk (car forms) local macros)
           (setf forms (cdr forms)))
  (car forms))

(defun un-walk-template (x local macros)
  "the evaluated parts of the backquote template X"
  (loop while (consp x)
        do (cond ((un-operator-p (car x) '("UNQUOTE" "UNQUOTE-SPLICING")) (un-walk-all (cdr x) local macros) (setf x nil))
                 (t (un-walk-template (car x) local macros) (setf x (cdr x))))))

(defun un-walk-lambda (params body local macros)
  (loop while (consp params)
        do (let ((p (car params)))
             (when (and (consp p) (consp (cdr p))) (un-walk (cadr p) local macros)))
           (setf params (cdr params)))
  (un-walk-all body local macros))

(defun un-walk (x local macros)
  "the calls of the form X, inside FLETs and LABELS of the names LOCAL and MACROLETs of the names MACROS"
  ;; a loop and no recursion for a form in the last place: a COND of a thousand clauses is a thousand IFs deep
  (loop while (consp x)
        do (setf x (un-walk-step x local macros))))

(defun un-walk-step (x local macros)
  "walk the form X but for the form in its last place, or for what the macro X makes -> that form, else NIL"
  (let ((op (car x)))
    (cond
      ((consp op)                       ; ((lambda ...) ...)
       (un-walk-lambda (cadr op) (cddr op) local macros)
       (un-walk-but-last (cdr x) local macros))
      ((member op local) (un-walk-but-last (cdr x) local macros))
      ((member op macros) (macroexpand-1 x *un-env*))
      ((member op '(quote declare go)) nil)
      ((eq op 'function)
       (let ((f (cadr x)))
         (if (and (consp f) (eq (car f) 'lambda))
             (un-walk-lambda (cadr f) (cddr f) local macros)
             (un-name f local)))
       nil)
      ((eq op 'lambda) (un-walk-lambda (cadr x) (cddr x) local macros) nil)
      ((member op '(let let*))
       (dolist (b (cadr x)) (when (consp b) (un-walk (cadr b) local macros)))
       (un-walk-but-last (cddr x) local macros))
      ((member op '(flet labels))
       (let ((inner (append (mapcar #'car (cadr x)) local)))
         (dolist (f (cadr x)) (un-walk-lambda (cadr f) (cddr f) (if (eq op 'labels) inner local) macros))
         (un-walk-all (cddr x) inner macros))
       nil)
      ((eq op 'macrolet)
       (let* ((*un-layers* (cons (cadr x) *un-layers*))
              (*un-env* (un-capture *un-layers*)))
         (un-walk-all (cddr x) local (append (mapcar #'car (cadr x)) macros)))
       nil)
      ;; ctil never expands the branch that a constant test leaves out: COND's clauses after (T ...)
      ((and (eq op 'if) (eq (cadr x) t)) (caddr x))
      ((and (eq op 'if) (null (cadr x))) (cadddr x))
      ((member op '(block return-from eval-when the multiple-value-bind)) (un-walk-but-last (cddr x) local macros))
      ((eq op 'setq)
       (let ((p (cdr x)))
         (loop while (consp p)
               do (un-walk (cadr p) local macros)
                  (setf p (cddr p))))
       nil)
      ((eq op 'tagbody) (dolist (f (cdr x)) (un-walk f local macros)) nil)
      ((un-operator-p op '("QUASIQUOTE")) (un-walk-template (cadr x) local macros) nil)
      ((macro-function op) (macroexpand-1 x *un-env*))
      (t (un-name op local)
         (when (and (member op '(funcall apply)) (consp (cadr x)) (eq (car (cadr x)) 'quote))
           (un-name (cadr (cadr x)) nil))
         (un-walk-but-last (cdr x) local macros)))))

(defun un-run ()
  (let ((n 0))
    (loop while *un-queue*
          do (let* ((f (pop *un-queue*)) (def (%fn-lambda f)))
               (when def
                 (incf n)
                 (setf *un-owner* f *un-guarded* nil *un-missed* nil)
                 (format t "@ ~S~%" f)
                 (un-guards (cdr def))
                 (un-walk-lambda (car def) (cdr def) nil nil))))
    (format t "= ~D~%" n)))
