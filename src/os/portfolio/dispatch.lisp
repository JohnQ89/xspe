;;;; dispatch.lisp - a call by its number: its DEFPF, else a refusal that names it.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Made at transpile time from svc.lisp's table and the DEFPF forms: a CASE, no
;;;; table at run time.

(in-package :os.portfolio)

(defmacro define-pf-dispatch ()
  (let ((done (remove-if-not (lambda (d) (member (first d) *pf-implemented*)) *svc-decls*)))
    `(progn
       (defun pf-say-name (n)
         "write the name of call N"
         (declare (type u32 n))
         (case n
           ,@(mapcar (lambda (d) `(,(first d) (host-write-string ,(third d)))) *svc-decls*)
           (t (host-write-string "unknown"))))
       (defun pf-implemented-p (n)
         "1 when call N has a DEFPF"
         (declare (type u32 n))
         (case n (,(mapcar #'first done) 1) (t 0)))
       (defun pf-run-call (n)
         (declare (type u32 n))
         (case n
           ,@(mapcar (lambda (d) `(,(first d) (,(intern (format nil "PF/~A" (symbol-name (second d)))))))
                     done)
           (t (pf-refuse-call n)))))))

(defun pf-say-folio (folio)
  (declare (type u32 folio))
  (case folio
    (1 (host-write-string "Kernel"))
    (2 (host-write-string "Graphics"))
    (3 (host-write-string "File"))
    (4 (host-write-string "audio"))
    (5 (host-write-string "Operamath"))
    (15 (host-write-string "International"))
    (t (host-write-string "folio ") (host-write-udec folio))))

(declaim (notinline pf-say-name))

(defun pf-say-call (n)
  "write which call N is: its number, or its folio and offset, and its name"
  (declare (type u32 n))
  (if (>= n #xF00000)
      (progn
        (pf-say-folio (logand (ash n -16) 15))
        (host-write-string " vector -")
        (host-write-udec (* 4 (logand n #xFFFF))))
      (progn
        (host-write-string "SWI ")
        (host-write-hex n 6)))
  (host-write-string " ")
  (pf-say-name n)
  nil)

(defun pf-refuse-call (n)
  "say which call N is and that it is not implemented, and stop the program"
  (declare (type u32 n))
  (when (>= *fmt-verbose* 0)
    (host-write-string "portfolio: refused: ")
    (pf-say-call n)
    (host-write-string " is not implemented")
    (host-newline))
  (pf-halt +pf-halt-refused+ n)
  nil)

(define-pf-dispatch)

(defun pf-call (n)
  "software interrupt N of the program"
  (declare (type u32 n))
  (when (= *pf-halted* 0)
    (setq *pf-call* n)
    (pf-run-call n))
  nil)
