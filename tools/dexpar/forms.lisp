;;;; forms.lisp - the forms of a Lisp text as emit.lisp holds them: a list, or an atom's text
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :dexpar)

(defun read-forms (text)
  "The forms of TEXT: a list for each pair of parentheses, and the text of each string and other atom. Comments are
left out."
  (let ((stack (list nil))
        (i 0)
        (n (length text)))
    (labels ((add (x) (push x (car stack)))
             (end-of-atom (j)
               (if (or (= j n) (member (char text j) '(#\Space #\Newline #\Tab #\( #\) #\" #\;)))
                   j
                   (end-of-atom-1 j)))
             (end-of-atom-1 (j)
               (loop (incf j)
                     (when (or (= j n) (member (char text j) '(#\Space #\Newline #\Tab #\( #\) #\" #\;)))
                       (return j)))))
      (loop
        (when (>= i n) (return))
        (let ((c (char text i)))
          (cond ((member c '(#\Space #\Newline #\Tab)) (incf i))
                ((char= c #\;)
                 (setq i (or (position #\Newline text :start i) n)))
                ((char= c #\() (push nil stack) (incf i))
                ((char= c #\))
                 (when (null (cdr stack)) (error "dexpar: a `)` closes nothing"))
                 (let ((form (nreverse (pop stack))))
                   (add form))
                 (incf i))
                ((char= c #\")
                 (let ((j (1+ i)))
                   (loop (when (>= j n) (error "dexpar: a string is not closed"))
                         (when (char= (char text j) #\") (return))
                         (incf j (if (char= (char text j) #\\) 2 1)))
                   (add (subseq text i (1+ j)))
                   (setq i (1+ j))))
                (t (let ((j (end-of-atom i)))
                     (add (subseq text i j))
                     (setq i j)))))))
    (when (cdr stack) (error "dexpar: ~D forms are not closed" (length (cdr stack))))
    (nreverse (car stack))))

(defun read-text (path)
  "The characters of the file at PATH, each line ended by a newline."
  (with-output-to-string (o)
    (with-open-file (s path)
      (loop (let ((l (read-line s nil nil)))
              (unless l (return))
              (write-string l o)
              (terpri o))))))
