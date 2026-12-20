;;;; dagchain.lisp - a chain of bindings read as a DAG: canon, symexec and the static fold share it.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; CHN (added to tests/core/nisa.lisp's test ISA at opcode 1111, which it leaves free) binds 24 values,
;;;; each the sum of the one before with itself, and tests the last: a series as the VU's EFU describes
;;;; its functions (src/isa/vu/micro.lisp). As a tree its value has about 2^24 nodes; each step below
;;;; keeps it a DAG of about 24:
;;;;  - core LET-INLINE shares each bound value where it is read;
;;;;  - SYMEXEC takes the test on it to a guard (FOLD-TEST substitutes the assumptions with
;;;;    core SUBLIS-SHARED);
;;;;  - STATIC-FOLD walks each form once.
;;;; Before, each of these copied the tree and filled the cons container.

(in-package :core)

(defmacro def-chn ()
  (let ((names (loop for i from 1 to 24 collect (intern (format nil "A~D" i)))))
    `(definsn nrm chn "1111 rd:3 ra:3 ..0110"
       (let* ((,(first names) (wrap 32 (+ (reg gpr ra) (reg gpr ra))))
              ,@(loop for (p n) on names while n collect `(,n (wrap 32 (+ ,p ,p)))))
         (if (= ,(car (last names)) 0) (set-reg gpr rd 1) (set-reg gpr rd ,(car (last names))))))))

(def-chn)

(in-package :isel)

(defun chn-dag-size (x)
  (let ((h (make-hash-table :test 'eq)))
    (labels ((w (y) (when (and (consp y) (not (gethash y h))) (setf (gethash y h) t) (w (car y)) (w (cdr y)))))
      (w x))
    (hash-table-count h)))

(let* ((insn (find-insn 'core::nrm 'core::chn))
       (*field-widths* (guest-field-widths 'core::nrm insn))
       (*pure-fns* (guest-readers 'core::nrm))
       (*static-test-p* #'static-p)
       ;; the memos a search binds (SEARCH-INSN)
       (*static-memo* (make-hash-table :test 'eq)) (*uwidth-memo* (make-hash-table :test 'eq))
       (*const-range-memo* (make-hash-table :test 'equal)) (*simp-memo* (list nil))
       (*simp-lane-leaves* (list nil)) (*mentions-memo* (make-hash-table :test 'eq))
       (canon (insn-canon insn)))
  (format t "chn: let-inline ~:[over~;at most~] 400 conses~%" (<= (chn-dag-size (let-inline canon)) 400))
  (let* ((*assume* (guest-assumptions insn))
         (*static-guards* nil)
         (writes (symexec canon)))
    (format t "  symexec: writes ~S, ~:[over~;at most~] 400 conses~%" (mapcar #'car writes) (<= (chn-dag-size writes) 400))
    (format t "  static-fold: ~:[over~;at most~] 400 conses~%"
            (<= (chn-dag-size (static-fold (cdr (first writes)))) 400))))
