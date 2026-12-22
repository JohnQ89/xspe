;;;; defjava.lisp - the short forms of src/os/android/java: a class as one form, and the Java shapes of its bodies
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; tools/dexpar/jsrc.java writes each class as one JAVA-CLASS. It says once what its members share, and its
;;;; expansion is the DEFJAVA-CLASS, DEFJAVA-FIELD, DEFJAVA and DEFJAVA-TODO forms of dex.lisp:
;;;;
;;;;   (java-class "Lp/C;" (:super "Lp/S;" :access (:public) :source "p/C.java")
;;;;     (:field "count" "I" (:private))
;;;;     (:method "add" "(I)V" (n) (:public) BODY...)
;;;;     (:todo "open" "(Ljava/lang/String;)J" (path) (:public :native)))
;;;;
;;;; In a body dex-* is one Dalvik instruction [DEX039] and java-* is a shape javac or d8 makes several of; :self is
;;;; the class's own descriptor. A name that starts with % (and the blocks break, continue and method) is no Java
;;;; name, so an expansion cannot catch a variable of the program. The test android_java_short expands classes of
;;;; the sources and compares them with their long forms.

(in-package :os.android)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun java-type (desc)
    "The kind of value a type descriptor [DEXFMT] names."
    (case (char desc 0)
      (#\V :void) (#\Z :jboolean) (#\B :jbyte) (#\C :jchar) (#\S :jshort) (#\I :jint) (#\J :jlong)
      (#\F :jfloat) (#\D :jdouble) (#\[ :jarray)
      (t (cond ((string= desc "Ljava/lang/String;") :jstring)
               ((string= desc "Ljava/lang/Class;") :jclass)
               (t :jobject)))))

  (defun java-sig-types (sig)
    "The kinds of a method descriptor's parameters, and after them its return type's."
    (let ((i 1) (n (length sig)) (out nil))
      (loop while (< i n) do
        (if (char= (char sig i) #\))
            (setq i (+ i 1))
            (let ((j i))
              (loop while (char= (char sig j) #\[) do (setq j (+ j 1)))
              (when (char= (char sig j) #\L) (setq j (position #\; sig :start j)))
              (push (java-type (subseq sig i (+ j 1))) out)
              (setq i (+ j 1)))))
      (nreverse out)))

  (defun java-op (op desc)
    "OP (dex-iget, dex-aput, ...) with the suffix the instruction has for a value of type DESC."
    (case (char desc 0)
      (#\I op) (#\F op)
      (t (intern (concatenate 'string (symbol-name op)
                              (case (char desc 0)
                                (#\Z "-BOOLEAN") (#\B "-BYTE") (#\C "-CHAR") (#\S "-SHORT")
                                (#\J "-WIDE") (#\D "-WIDE") (t "-OBJECT")))
                 :os.android))))

  (defun java-progn (forms)
    (if (and forms (null (cdr forms))) (car forms) `(progn ,@forms)))

  (defun java-long (x self)
    "X with each java-* shape expanded and :self as SELF. A binding's name is not an operator."
    (cond ((eq x :self) self)
          ((atom x) x)
          ((member (car x) '(let let* dex-try-with))
           (list* (car x)
                  (mapcar (lambda (b) (cons (car b) (java-long (cdr b) self))) (cadr x))
                  (java-long (cddr x) self)))
          ((and (symbolp (car x)) (get (car x) 'java-shape)) (java-long (macroexpand-1 x) self))
          (t (let ((out nil))
               (dolist (e x (nreverse out)) (push (java-long e self) out))))))

  (defun java-member (desc member)
    "A member of the class DESC as its long form; its body stays short, in a JAVA-BODY."
    (destructuring-bind (kind name type &rest rest) member
      (if (eq kind :field)
          `(defjava-field ,desc ,name ,type :type ,(java-type type)
             ,@(when rest `(:access ,(car rest)))
             ,@(when (cdr rest) `(:value ,(cadr rest))))
          (destructuring-bind (args access &rest body) rest
            (let ((kinds (java-sig-types type)))
              `(,(ecase kind (:method 'defjava) (:todo 'defjava-todo)) ,desc ,name ,type
                :ret ,(car (last kinds)) :args ,(mapcar #'list args kinds)
                ,@(when access `(:access ,access))
                ,@(unless (or (eq kind :todo) (member :abstract access))
                    `((java-body ,desc ,@body))))))))))

(defmacro java-class (desc options &rest members)
  "The class DESC: OPTIONS are DEFJAVA-CLASS's. A member is (:field NAME TYPE [ACCESS [VALUE]]), (:method NAME TYPE
ARGS ACCESS BODY...), or (:todo NAME TYPE ARGS ACCESS), a native method or one the sources only call. The kinds of
the arguments and of the result are the type's. An :abstract method has no body; a body that starts with :form is
one form, not the statements of the block METHOD."
  `(progn (defjava-class ,desc ,@options)
          ,@(mapcar (lambda (m) (java-member desc m)) members)))

(defmacro java-body (desc &rest body)
  "A method's body in the class DESC, in its long form."
  (if (eq (car body) :form)
      (java-long (subst desc :self (cadr body)) desc)
      `(block method ,@(java-long (subst desc :self body) desc))))

(defmacro defjava-shape (name args &body body)
  "NAME a macro that JAVA-LONG expands."
  `(progn (eval-when (:compile-toplevel :load-toplevel :execute) (setf (get ',name 'java-shape) t))
          (defmacro ,name ,args ,@body)))

(defjava-shape java-return (&rest value)
  "Return from the method."
  `(return-from method ,@value))

(defjava-shape java-field (name type)
  "The field NAME of this."
  `(,(java-op 'dex-iget type) this :self ,name ,type))

(defjava-shape java-set-field (name type value)
  `(,(java-op 'dex-iput type) this :self ,name ,type ,value))

(defjava-shape java-new (class sig &rest args)
  "A new CLASS, made by its constructor SIG."
  `(let ((%new (dex-new-instance ,class)))
     (dex-invoke-direct %new ,class "<init>" ,sig ,@args)
     %new))

(defjava-shape java-array (type &rest elements)
  "A new array of TYPE that holds ELEMENTS: an initializer's, or variable arguments."
  (let ((i -1) (op (java-op 'dex-aput (subseq type 1))))
    `(let ((%array (dex-new-array ,type ,(length elements))))
       ,@(mapcar (lambda (e) (setq i (+ i 1)) `(,op %array ,i ,e)) elements)
       %array)))

(defjava-shape java-string (&rest parts)
  "PARTS joined by a StringBuilder. A part is (TYPE VALUE), TYPE as append takes it, or a constant string."
  `(let ((%builder (dex-new-instance "Ljava/lang/StringBuilder;")))
     (dex-invoke-direct %builder "Ljava/lang/StringBuilder;" "<init>" "()V")
     ,@(mapcar (lambda (p)
                 (destructuring-bind (type value)
                     (if (stringp p) `("Ljava/lang/String;" (dex-const-string ,p)) p)
                   `(dex-invoke-virtual %builder "Ljava/lang/StringBuilder;" "append"
                                        ,(concatenate 'string "(" type ")Ljava/lang/StringBuilder;") ,value)))
               parts)
     (dex-invoke-virtual %builder "Ljava/lang/StringBuilder;" "toString" "()Ljava/lang/String;")))

(defjava-shape java-instance (var type value)
  "True when VALUE is an instance of TYPE; VAR is then VALUE."
  `(let ((%object ,value))
     (and (dex-if-nez (dex-instance-of %object ,type))
          (progn (setq ,var (dex-check-cast ,type %object)) t))))

(defjava-shape java-loop ((test &rest update) &rest body)
  "Java's while and for: BODY, a continue's block, then UPDATE, while TEST holds; the block BREAK ends it."
  `(block break
     (loop (unless ,test (return-from break))
           (block continue ,(java-progn body))
           ,@update)))

(defjava-shape java-for-each ((var type value &key as (by 'dex-invoke-interface)) &rest body)
  "BODY for each element VAR of VALUE: an array, or what its class TYPE gives an iterator of by the call BY, each
element cast to the class AS (none: Object)."
  (if (char= (char type 0) #\[)
      `(let ((%array ,value) (%i 0) (,var 0))
         (block break
           (loop (unless (dex-if-lt %i (dex-array-length %array)) (return-from break))
                 (setq ,var (,(java-op 'dex-aget (subseq type 1)) %array %i))
                 (block continue ,(java-progn body))
                 (setq %i (dex-add-int %i 1)))))
      `(let ((%iterator (,by ,value ,type "iterator" "()Ljava/util/Iterator;")) (,var 0))
         (block break
           (loop (unless (dex-if-nez (dex-invoke-interface %iterator "Ljava/util/Iterator;" "hasNext" "()Z"))
                   (return-from break))
                 (setq ,var ,(let ((next '(dex-invoke-interface %iterator "Ljava/util/Iterator;" "next"
                                                                "()Ljava/lang/Object;")))
                               (if as `(dex-check-cast ,as ,next) next)))
                 (block continue ,(java-progn body)))))))
