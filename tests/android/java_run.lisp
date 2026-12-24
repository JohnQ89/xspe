;;;; java_run.lisp - methods of the Java classes in src/os/android/java, run on java_dex.lisp: what they give, against
;;;; what [JLS21] says of their sources
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :os.android)

(defparameter *java-run-count* 0)
(defparameter *java-run-fail* 0)

(defun java-check-run (what expected thunk)
  (let ((got (catch 'java-run (funcall thunk))))
    (setq *java-run-count* (+ *java-run-count* 1))
    (unless (equal got expected)
      (setq *java-run-fail* (+ *java-run-fail* 1))
      (format t "FAIL ~A: ~S, not ~S~%" what got expected))))

;;; get(key) of a sparse array hands its default over as `(int) (Object) defaultValue()`: the box is cast and unboxed
;;; [JLS21] 5.5.
(dolist (c '(("Landroid/util/SparseBooleanArray;" "Z" 1) ("Landroid/util/SparseIntArray;" "I" 30)
             ("Landroid/util/SparseLongArray;" "J" 30)))
  (destructuring-bind (class type value) c
    (flet ((get-of (key)
             (let ((a (dex-new-instance class)))
               (dex-invoke-direct a class "<init>" "()V")
               (dex-invoke-virtual a class "put" (concatenate 'string "(I" type ")V") 3 value)
               (dex-invoke-virtual a class "get" (concatenate 'string "(I)" type) key))))
      (java-check-run (format nil "~A get of a key that is there" class) value (lambda () (get-of 3)))
      (java-check-run (format nil "~A get of a key that is not" class) 0 (lambda () (get-of 4))))))

;;; holds(relation, operands) takes one of the operands n i v w f t by a switch expression of doubles, whose value for e
;;; and c is an int 0: it is made a double [JLS21] 15.28.1.
(dolist (c '(("n = 1" 0) ("n = 21" 1) ("i % 10 = 1" 1) ("v != 0" 1) ("t = 0" 1) ("n = 2..4,20..29" 1) ("n = 2..4" 0)
             ("e = 0" 1) ("c != 0" 0) ("c = 0..5" 1)))
  (java-check-run (format nil "holds ~S" (car c)) (cadr c)
                  (lambda ()
                    (dex-invoke-static "Landroid/icu/text/PluralRules;" "holds" "(Ljava/lang/String;[D)Z" (car c)
                                       (coerce (mapcar #'dex-int-to-double '(21 21 2 0 10 0)) 'vector)))))

(format t "android_java_run: ~D runs, ~D failures~%" *java-run-count* *java-run-fail*)
