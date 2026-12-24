;;;; same.lisp - two outputs of dexpar, before and after a change of it or of src/os/android/defjava.lisp, form for form
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Each file of OLD against the one of that name in NEW, their macros expanded (diff.lisp). After the files of the
;;;; test android_java_short (src/core, src/lib, src/os/android/package.lisp and defjava.lisp), diff.lisp and
;;;; package.lisp and forms.lisp here: ctil --eval ... same.lisp --set old=OLD --set new=NEW --set files=LIST, LIST a file that names each
;;;; .lisp of them, one name a line. It stops with an error if a form differs or a file is not there.

(in-package :os.android)

(defun same-forms (path)
  "The forms of the file at PATH, its JAVA-CLASS forms expanded."
  (let ((out nil)
        (forms (let ((*package* (find-package :os.android)))
                 (read-from-string (concatenate 'string "(" (dexpar::read-text path) ")")))))
    (setq *java-imports* nil)
    (dolist (f forms (nreverse out))
      (case (car f)
        (in-package)
        (java-imports (eval f))
        (java-class (dolist (x (java-expanded f)) (push x out)))
        (t (push f out))))))

(defun same-file (old new name)
  "(values forms differences) of the file NAME in the directories OLD and NEW."
  (let ((a (same-forms (concatenate 'string old "/" name)))
        (b (same-forms (concatenate 'string new "/" name)))
        (bad 0))
    (unless (= (length a) (length b))
      (setq bad 1)
      (format t "~A: ~D forms and ~D~%" name (length a) (length b)))
    (mapc (lambda (x y)
            (let ((d (java-difference x y)))
              (when d
                (incf bad)
                (when (< bad 5) (format t "~A: ~S ~S: ~S~%" name (cadr x) (caddr x) d)))))
          a b)
    (values (length a) bad)))

(defun same-main ()
  (let ((old (cl::%setting "old"))
        (new (cl::%setting "new"))
        (files (cl::%setting "files"))
        (count 0)
        (forms 0)
        (differ 0))
    (unless (and old new files) (error "same: give --set old=, new= and files="))
    (with-open-file (s files)
      (loop (let ((name (read-line s nil nil)))
              (unless name (return))
              (when (plusp (length name))
                (incf count)
                (multiple-value-bind (n bad) (same-file old new name)
                  (incf forms n)
                  (incf differ bad))))))
    (format t "same: ~D files, ~D forms, ~D differ~%" count forms differ)
    (when (or (plusp differ) (zerop count)) (error "same: the outputs differ"))))

#+ctil (same-main)
