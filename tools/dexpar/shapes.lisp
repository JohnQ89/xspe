;;;; shapes.lisp - the shapes that Lisp files say again and again, to find what src/os/android/defjava.lisp can say once
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A shape is a form with its strings, numbers and variables taken out, equal ones kept equal, and what is deeper
;;;; than a depth left as _. For each: how often it occurs and how many characters it takes on one line.
;;;;
;;;; ctil --eval package.lisp forms.lisp shapes.lisp --set files=LIST [--set depth=2] [--set top=40] [--set by=bytes],
;;;; LIST a file that names each Lisp file, one path a line.

(in-package :dexpar)

(defun shapes-keep-p (x)
  "Whether the atom X stays in a shape: the vocabulary of the generator's output, keywords, and the numbers that are
often a default."
  (or (some (lambda (p) (and (>= (length x) (length p)) (string= p x :end2 (length p))))
            '("dex-" "java-" "defjava" ":"))
      (member x '("block" "let" "let*" "loop" "unless" "when" "if" "setq" "return-from" "progn" "tagbody"
                  "unwind-protect" "and" "or" "not" "b2i" "t" "nil" "this" "0" "1")
              :test #'string=)))

(defun form-size (x)
  "The characters X takes on one line."
  (if (stringp x)
      (length x)
      (let ((n (1+ (length x))))
        (dolist (e x (max 2 n)) (incf n (form-size e))))))

(defun form-shape (x depth names)
  "The text of the shape of X to DEPTH. NAMES is (count) or (count (atom . name) ...), the atoms named so far."
  (cond ((stringp x)
         (if (shapes-keep-p x)
             x
             (or (cdr (assoc x (cdr names) :test #'string=))
                 (let* ((c (char x 0))
                        (kind (cond ((char= c #\") "S")
                                    ((or (digit-char-p c)
                                         (and (char= c #\-) (> (length x) 1) (digit-char-p (char x 1)))
                                         (and (char= c #\#) (> (length x) 1) (char= (char x 1) #\x)))
                                     "N")
                                    (t "v")))
                        (name (format nil "~A~D" kind (car names))))
                   (incf (car names))
                   (push (cons x name) (cdr names))
                   name))))
        ((and x (zerop depth)) "_")
        (t (format nil "(~{~A~^ ~})" (mapcar (lambda (e) (form-shape e (1- depth) names)) x)))))

(defun shapes (forms depth top by-size)
  "Print the TOP most frequent shapes to DEPTH of every list in FORMS, or the largest with BY-SIZE."
  (let ((table (make-hash-table :test 'equal))
        (keys nil)
        (all 0)
        (todo (copy-list forms)))
    (loop
      (unless todo (return))
      (let ((x (pop todo)))
        (when (listp x)
          (let* ((s (form-shape x depth (list 0)))
                 (e (gethash s table)))
            (unless e
              (setq e (setf (gethash s table) (cons 0 0)))
              (push s keys))
            (incf (car e))
            (incf (cdr e) (form-size x))
            (incf all)
            (dolist (y x) (push y todo))))))
    (format t "~D forms, ~D shapes at depth ~D~%  count     bytes  shape~%" all (length keys) depth)
    (let ((sorted (sort (nreverse keys)
                        (lambda (a b)
                          (let ((x (gethash a table)) (y (gethash b table)))
                            (if by-size (> (cdr x) (cdr y)) (> (car x) (car y))))))))
      (loop for s in sorted
            for i below top
            do (let ((e (gethash s table)))
                 (format t "~7D ~9D  ~A~%" (car e) (cdr e) s))))))

(defun shapes-main ()
  (let ((files (cl::%setting "files")))
    (when files
      (flet ((number-setting (name default)
               (let ((v (cl::%setting name))) (if v (parse-integer v) default))))
        (let ((forms nil))
          (with-open-file (s files)
            (loop (let ((l (read-line s nil nil)))
                    (unless l (return))
                    (when (plusp (length l))
                      (setq forms (nconc forms (read-forms (read-text l))))))))
          (shapes forms (number-setting "depth" 2) (number-setting "top" 40)
                  (equal (cl::%setting "by") "bytes")))))))

#+ctil (shapes-main)
