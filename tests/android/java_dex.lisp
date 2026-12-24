;;;; java_dex.lisp - what the methods that java_run.lisp runs are made of, as Lisp functions: the instructions of
;;;; [DEX039] that they have, the methods of the JDK that they call, and DEFJAVA to keep a method where it can be called
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A value knows what it is, as a register of the machine does not: an integer is an int, a long, a boolean, a char or
;;;; null (0); (:double N) a double, whole numbers only; (:box CLASS N) a box; (:object CLASS (FIELD . VALUE)...) an
;;;; object; a string and a vector are themselves. Each call checks its arguments and its result against the method's
;;;; type, so a box where the type says int ends the run with a line that says so.
;;;; Loaded after src/os/android/defjava.lisp, in the place of dex.lisp, and before the classes.

(in-package :os.android)

(defparameter *java-run-classes*
  '("Landroid/util/SparseBooleanArray;" "Landroid/util/SparseBooleanArray$booleanDefault;"
    "Landroid/util/SparseIntArray;" "Landroid/util/SparseIntArray$intDefault;"
    "Landroid/util/SparseLongArray;" "Landroid/util/SparseLongArray$longDefault;" "Landroid/icu/text/PluralRules;")
  "the classes whose methods are kept")
(defparameter *java-methods* nil "((CLASS NAME TYPE) STATIC . FUNCTION) of each method kept, and of the JDK's here")
(defparameter *java-statics* nil "((CLASS NAME) . VALUE) of each static field with a constant value")

(defun java-bad (&rest args)
  (throw 'java-run (list :bad (apply #'format nil args))))

;;; ---- the classes ----------------------------------------------------------------------------

(defmacro defjava-class (desc &rest options) (declare (ignore desc options)) nil)
(defmacro defjava-todo (desc name type &rest rest) (declare (ignore desc name type rest)) nil)

(defmacro defjava-field (desc name type &rest rest)
  (declare (ignore type))
  (when (and (member desc *java-run-classes* :test #'string=) (member :value rest))
    `(push (cons '(,desc ,name) ,(getf rest :value)) *java-statics*)))

(defmacro defjava (desc name type &rest rest)
  (when (member desc *java-run-classes* :test #'string=)
    (let ((args nil) (access nil))
      (loop while (keywordp (car rest))
            do (case (car rest)
                 (:args (setq args (mapcar #'car (cadr rest))))
                 (:access (setq access (cadr rest))))
               (setq rest (cddr rest)))
      (let ((static (if (member :static access) t nil)))
        (when rest
          `(push (list* '(,desc ,name ,type) ,static (lambda (,@(unless static '(this)) ,@args) ,@rest))
                 *java-methods*))))))

(defmacro defjdk (desc name type args &body body)
  "A method of the JDK; a static one's ARGS start with :static."
  (let ((static (eq (car args) :static)))
    `(push (list* '(,desc ,name ,type) ,static (lambda ,(if static (cdr args) args) ,@body)) *java-methods*)))

;;; ---- values ---------------------------------------------------------------------------------

(defun java-class-of (x)
  (cond ((stringp x) "Ljava/lang/String;")
        ((vectorp x) "an array")
        ((integerp x) "an int")
        ((eq (car x) :double) "a double")
        (t (cadr x))))

(defun java-kind-p (x kind)
  "whether the value X may stand where a method's type says KIND"
  (case kind
    ((:jdouble :jfloat) (and (consp x) (eq (car x) :double)))
    ((:jobject :jstring :jclass :jarray)
     (or (eql x 0) (not (or (integerp x) (string= (java-class-of x) "a double")))))
    (:void t)
    (t (integerp x))))

(defun java-call (class name sig args)
  "call the method, ARGS with the receiver first when it has one"
  (let ((m (cdr (assoc (list class name sig) *java-methods* :test #'equal)))
        (kinds (java-sig-types sig)))
    (unless m (java-bad "no method ~A ~A ~A" class name sig))
    (flet ((check (x kind what)
             (unless (java-kind-p x kind)
               (java-bad "~A of ~A ~A~A is ~A, not a ~(~A~)" what class name sig (java-class-of x) kind))))
      (loop for x in (if (car m) args (cdr args)) for kind in kinds do (check x kind "an argument"))
      (let ((result (apply (cdr m) args)))
        (check result (car (last kinds)) "the result")
        result))))

;;; ---- the instructions [DEX039] ---------------------------------------------------------------

(defun dex-invoke-static (class name sig &rest args) (java-call class name sig args))
(defun dex-invoke-virtual (this class name sig &rest args) (java-call class name sig (cons this args)))
(defun dex-invoke-direct (this class name sig &rest args) (java-call class name sig (cons this args)))

(defun dex-new-instance (class) (list :object class))
(defun dex-iget (this class name type)
  (declare (ignore class type))
  (let ((f (assoc name (cddr this) :test #'string=))) (if f (cdr f) 0)))
(defun dex-iput (this class name type value)
  (declare (ignore class type))
  (rplacd (cdr this) (cons (cons name value) (cddr this)))
  value)
(defun dex-iget-object (this class name type) (dex-iget this class name type))
(defun dex-iput-object (this class name type value) (dex-iput this class name type value))
(defun dex-sget (class name type)
  (declare (ignore type))
  (let ((f (assoc (list class name) *java-statics* :test #'equal)))
    (if f (cdr f) (java-bad "no static ~A ~A" class name))))
(defun dex-sget-boolean (class name type) (dex-sget class name type))
(defun dex-sget-wide (class name type) (dex-sget class name type))

(defun dex-check-cast (class x)
  (unless (or (eql x 0) (string= class (java-class-of x)) (string= class "Ljava/lang/Object;"))
    (java-bad "a check-cast to ~A of ~A" class (java-class-of x)))
  x)

(defun dex-new-array (type n) (declare (ignore type)) (make-array n :initial-element 0))
(defun dex-array-length (a) (length a))
(defun dex-aget (a i) (svref a i))
(defun dex-aget-boolean (a i) (svref a i))
(defun dex-aget-object (a i) (svref a i))
(defun dex-aget-wide (a i) (svref a i))
(defun dex-aput (a i x) (setf (svref a i) x))
(defun dex-aput-boolean (a i x) (setf (svref a i) x))
(defun dex-aput-wide (a i x) (setf (svref a i) x))

(defun dex-const-string (s) s)
(defun dex-add-int (a b) (+ a b))
(defun dex-sub-int (a b) (- a b))
(defun dex-mul-int (a b) (* a b))
(defun dex-or-int (a b) (logior a b))
(defun dex-not-int (a) (lognot a))
(defun dex-int-to-double (x) (list :double x))
(defun dex-long-to-double (x) (list :double x))

(defun java-whole (x)
  (if (and (consp x) (eq (car x) :double)) (cadr x) (java-bad "~S, ~A, where a double is" x (java-class-of x))))
(defun dex-cmpl-double (a b) (signum (- (java-whole a) (java-whole b))))
(defun dex-cmpg-double (a b) (dex-cmpl-double a b))
(defun dex-rem-double (a b) (list :double (rem (java-whole a) (java-whole b))))

(defun dex-if-eq (a b) (eql a b))
(defun dex-if-ne (a b) (not (eql a b)))
(defun dex-if-lt (a b) (< a b))
(defun dex-if-eqz (a) (eql a 0))
(defun dex-if-nez (a) (not (eql a 0)))
(defun dex-if-ltz (a) (< a 0))
(defun dex-if-gez (a) (>= a 0))
(defun dex-if-gtz (a) (> a 0))
(defun dex-if-lez (a) (<= a 0))

(defmacro dex-sparse-switch (x &rest cases)
  `(case ,x ,@(mapcar (lambda (c) `(,(if (eq (car c) :default) t (car c)) (go ,(cadr c)))) cases)))
(defun dex-throw (x) (java-bad "~A is thrown" (java-class-of x)))

;;; ---- the JDK's methods -----------------------------------------------------------------------

(defjdk "Ljava/lang/Object;" "<init>" "()V" (this) this)

(defmacro java-boxes (&rest boxes)
  "valueOf and the way back of each (BOX PRIMITIVE NAME)."
  `(progn
     ,@(mapcan (lambda (b)
                 (destructuring-bind (class type name) b
                   (list `(defjdk ,class "valueOf" ,(concatenate 'string "(" type ")" class) (:static x)
                            (list :box ,class x))
                         `(defjdk ,class ,name ,(concatenate 'string "()" type) (this)
                            (if (and (consp this) (eq (car this) :box) (string= (cadr this) ,class))
                                (caddr this)
                                (java-bad "~A of ~S" ,name this))))))
               boxes)))
(java-boxes ("Ljava/lang/Integer;" "I" "intValue") ("Ljava/lang/Long;" "J" "longValue")
            ("Ljava/lang/Boolean;" "Z" "booleanValue"))

(defjdk "Ljava/util/Arrays;" "binarySearch" "([IIII)I" (:static a from to key)
  (let ((i from))
    (loop while (and (< i to) (< (svref a i) key)) do (setq i (+ i 1)))
    (if (and (< i to) (= (svref a i) key)) i (- (- i) 1))))
(defjdk "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V" (:static a i b j n)
  (let ((part (subseq a i (+ i n)))) (dotimes (k n) (setf (svref b (+ j k)) (svref part k)))))

(defun java-find (s what start)
  "where the string WHAT is in S from START on, or -1"
  (let ((n (length what)))
    (loop for i from start to (- (length s) n)
          do (when (string= (subseq s i (+ i n)) what) (return-from java-find i)))
    -1))

(defjdk "Ljava/lang/String;" "contains" "(Ljava/lang/CharSequence;)Z" (s x) (b2i (>= (java-find s x 0) 0)))
(defjdk "Ljava/lang/String;" "indexOf" "(Ljava/lang/String;)I" (s x) (java-find s x 0))
(defjdk "Ljava/lang/String;" "indexOf" "(I)I" (s c) (java-find s (string (code-char c)) 0))
(defjdk "Ljava/lang/String;" "charAt" "(I)C" (s i) (char-code (char s i)))
(defjdk "Ljava/lang/String;" "substring" "(I)Ljava/lang/String;" (s from) (subseq s from))
(defjdk "Ljava/lang/String;" "substring" "(II)Ljava/lang/String;" (s from to) (subseq s from to))
(defjdk "Ljava/lang/String;" "trim" "()Ljava/lang/String;" (s) (string-trim " " s))
(defjdk "Ljava/lang/String;" "split" "(Ljava/lang/String;)[Ljava/lang/String;" (s x)
  (let ((parts nil) (start 0))
    (loop
      (let ((end (java-find s x start)))
        (when (< end 0) (return (coerce (nreverse (cons (subseq s start) parts)) 'vector)))
        (push (subseq s start end) parts)
        (setq start (+ end (length x)))))))
(defjdk "Ljava/lang/Long;" "parseLong" "(Ljava/lang/String;)J" (:static s)
  (let ((n 0)) (dotimes (i (length s) n) (setq n (+ (* n 10) (digit-char-p (char s i)))))))
(defjdk "Ljava/lang/Math;" "floor" "(D)D" (:static x) x)
