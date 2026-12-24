;;;; dexpar.lisp - tools/dexpar on Java sources the test writes, and its short forms against the long ones
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; After src/core, src/lib, src/os/android/{package,defjava}.lisp, tools/dexpar/diff.lisp and the generator's files.

(in-package :dexpar)

(defvar *failures* 0)

(defun check (ok what)
  (unless ok
    (incf *failures*)
    (format t "FAIL ~A~%" what)))

(defun squeeze (text)
  "TEXT on one line: each run of white space one space, and none inside a parenthesis."
  (with-output-to-string (o)
    (let ((space nil)
          (last #\())
      (dotimes (i (length text))
        (let ((c (char text i)))
          (if (member c '(#\Space #\Newline))
              (setq space t)
              (progn
                (when (and space (char/= c #\)) (char/= last #\()) (write-char #\Space o))
                (setq space nil last c)
                (write-char c o))))))))

(defun read-all (text)
  "The forms of TEXT, read by ctil in the package os.android."
  (let ((*package* (find-package :os.android)))
    (read-from-string (concatenate 'string "(" text (string #\Newline) ")"))))

(defun expanded (forms)
  "The forms of the JAVA-CLASS forms of FORMS, their macros expanded."
  (let ((out nil))
    (setq os.android::*java-imports* nil)
    (dolist (f forms (nreverse out))
      (case (car f)
        (os.android::java-imports (eval f))
        (os.android::java-class (dolist (x (os.android::java-expanded f)) (push x out)))))))

(defun differences (a b)
  "How many of the expanded forms of A and B differ."
  (let ((x (expanded a))
        (y (expanded b)))
    (+ (abs (- (length x) (length y)))
       (loop for p in x for q in y count (os.android::java-difference p q)))))

(defun same-meaning (long short what)
  (check (zerop (differences long short)) (format nil "~A: the short forms mean something else" what)))

;;;; ---- sources that compile ----

(defparameter *shapes*
  "package p;
public class Shapes {
    static final int K = 3;
    int count;
    public Shapes(int c) { count = c; }
    public int sum(int[] xs) {
        int s = 0;
        for (int x : xs) { if (x < 0) continue; s += x; }
        return s;
    }
    public String label(int k) {
        switch (k) { case 1: return \"one\"; case 2: return \"two\"; default: return \"many\"; }
    }
    public Runnable task(int n) { return () -> count = n; }
    public native long open(String path);
    class Inner { int get() { return count; } }
    enum Mode { A, B }
    long widen(int a) { return a + 1L; }
    Shapes next;
    Shapes last() { return next == null ? this : next.last(); }
    abstract static class Named { abstract String name(); void clear() { } }
    int pairs(int n) {
        int k = 0;
        for (int i = 0; i < n; ++i) { if (i == 7) break; k++; }
        outer:
        for (int i = 0; i < n; ++i) { while (k > i) { if (k == 9) continue outer; k--; } }
        return k;
    }
    String text(java.util.ArrayList<String> names, Object o) {
        String s = \"n=\" + count + '.';
        for (String x : names) s += x;
        if (o instanceof String t) return String.format(\"%s\", t, new byte[] {1, 2});
        return s;
    }
    long total(java.util.Collection<? extends Integer> c, java.util.List<Object> l) {
        long t = 0;
        for (long x : c) t += x;
        for (Object o : l) t++;
        return t;
    }
}
")

(defparameter *extra*
  "package p;
import java.util.ArrayList;
public class Extra {
    interface Shape { int sides(); default String kind() { return \"shape\"; } }
    record Point(int x, int y) implements Shape { public int sides() { return x + y; } }
    enum Op {
        ADD(\"+\") { int apply(int a, int b) { return a + b; } };
        final String sign;
        Op(String s) { sign = s; }
        abstract int apply(int a, int b);
    }
    static final int[] TABLE;
    static { TABLE = new int[] { 1, 2, 3 }; }
    final ArrayList<Integer> seen;
    { seen = new ArrayList<>(); }
    Object lock;
    int pick(int k) {
        return switch (k) { case 1, 2 -> 10; case 3 -> { int v = k * 2; yield v; } default -> 0; };
    }
    void set(int k) { switch (k) { case 1 -> lock = null; default -> {} } }
    String folded(int n) { return \"a\" + \"b\" + n + \"c\" + \"d\"; }
    Integer maybe(boolean b) { return b ? 1 : null; }
    int[] copy() { return TABLE.clone(); }
    static int count(Object... a) { return a.length; }
    int counts() { return count() + count(1, \"two\"); }
    void close(java.io.InputStream in) throws java.io.IOException {
        try (java.io.InputStream s = in) { s.read(); } finally { lock = null; }
    }
    void guard() { synchronized (lock) { seen.add(1); } }
    void sort(ArrayList<String> l) { java.util.Collections.sort(l, (a, b) -> a.length() - b.length()); }
    Object list() { return new ArrayList<String>(4) { int extra; }; }
}
")

;; what the long forms of *SHAPES* say, each a fact of its source
(defparameter *expect*
  '("(java-class \"Lp/Shapes;\" (:super \"Ljava/lang/Object;\" :access (:public) :source \"p/Shapes.java\") "
    "(:field \"K\" \"I\" (:static :final) 3)"
    "(:field \"count\" \"I\")"
    "(:todo \"open\" \"(Ljava/lang/String;)J\" (path) (:public :native))"
    "(:method \"<init>\" \"(I)V\" (c) (:public :constructor) (dex-invoke-direct this \"Ljava/lang/Object;\" \"<init>\" \"()V\") (java-set-field \"count\" \"I\" c))"
    "(java-for-each (x \"[I\" xs) (when (dex-if-ltz x) (return-from continue)) (setq s (dex-add-int s x)))"
    "(dex-sparse-switch %switch-2 ((1) case-3) ((2) case-4) (:default case-5))"
    "(java-return (dex-invoke-custom \"Ljava/lang/Runnable;\" \"run\" \"()V\" (:invoke-direct :self \"lambda$task$0\" \"(I)V\") this n))"
    "(:method \"lambda$task$0\" \"(I)V\" (n) (:private :synthetic)"
    "(java-return (dex-add-long (dex-int-to-long a) 1))"
    "(java-class \"Lp/Shapes$Inner;\" (:super \"Ljava/lang/Object;\" :source \"p/Shapes.java\" :outer \"Lp/Shapes;\") (:field \"this$0\" \"Lp/Shapes;\" (:final :synthetic))"
    "(:method \"<init>\" \"(Lp/Shapes;)V\" (%outer) (:constructor) (java-set-field \"this$0\" \"Lp/Shapes;\" %outer)"
    "(dex-iget (java-field \"this$0\" \"Lp/Shapes;\") \"Lp/Shapes;\" \"count\" \"I\")"
    "(:method \"values\" \"()[Lp/Shapes$Mode;\" () (:public :static) :form (dex-check-cast \"[Lp/Shapes$Mode;\""
    "(dex-sput-object :self \"B\" :self (java-new :self \"(Ljava/lang/String;I)V\" (dex-const-string \"B\") 1))"
    "(:method \"<init>\" \"(Ljava/lang/String;I)V\" (%name %ordinal)"
    "(java-class \"Ljava/lang/Object;\" (:foreign 1) (:todo \"<init>\" \"()V\" () ()))"
    "(if (dex-if-eqz (java-field \"next\" :self)) this (dex-invoke-virtual (java-field \"next\" :self) :self \"last\" \"()Lp/Shapes;\"))"
    "(:method \"name\" \"()Ljava/lang/String;\" () (:abstract))"
    "(:method \"clear\" \"()V\" () ())"
    "(let* ((i 0)) (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1))) (when (dex-if-eq i 7) (return-from break)) (setq k (dex-add-int k 1))))"
    "(let* ((i-2 0)) (block break-5 (loop (unless (dex-if-lt i-2 n) (return-from break-5)) (block continue-6 (java-loop ((dex-if-gt k i-2)) (when (dex-if-eq k 9) (return-from continue-6)) (setq k (dex-sub-int k 1))))"
    "(java-string \"n=\" (\"I\" (java-field \"count\" \"I\")) (\"C\" 46))"
    "(java-for-each (x \"Ljava/util/ArrayList;\" names :as \"Ljava/lang/String;\" :by dex-invoke-virtual) (setq s (java-string (\"Ljava/lang/String;\" s) (\"Ljava/lang/String;\" x))))"
    "(java-array \"[Ljava/lang/Object;\" t% (java-array \"[B\" 1 2))"
    "(names o) () :form (let ((t% 0)) (block method "
    "(setq x (dex-int-to-long (dex-invoke-virtual (dex-check-cast \"Ljava/lang/Integer;\" (dex-invoke-interface %iterator-3 \"Ljava/util/Iterator;\" \"next\" \"()Ljava/lang/Object;\")) \"Ljava/lang/Integer;\" \"intValue\" \"()I\")))"
    "(java-for-each (o \"Ljava/util/List;\" l) (setq t%"
    "(when (java-instance t% \"Ljava/lang/String;\" o) (java-return (dex-invoke-static \"Ljava/lang/String;\" \"format\""))

(defun compile-test ()
  (load-jdk)
  (let ((classes (compile-units (list (cons "p/Extra.java" (parse-string *extra* "p/Extra.java"))
                                      (cons "p/Shapes.java" (parse-string *shapes* "p/Shapes.java"))))))
    (let ((libs (lower-classes classes))
          (long ""))
      (dolist (lib libs)
        (let ((a (library-text (car lib) (cdr lib) "a test" t))
              (b (library-text (car lib) (cdr lib) "a test" nil)))
          (write-string a)
          (setq long (concatenate 'string long a))
          ;; ctil reads each file, long and short, and the short one means the long one
          (same-meaning (read-all a) (read-all b) (car lib))))
      (let ((flat (squeeze long)))
        (dolist (e *expect*)
          (check (search e flat) (format nil "no ~A" e)))
        (check (not (search "dex-todo" flat)) "a dex-todo"))
      (check (zerop (hash-table-count *todo*)) "something was not translated"))))

;;;; ---- records [JLS21] 8.10 ----

(defparameter *records*
  "package r;
public record Span(int from, long[] marks) {
    Span() { this(0, null); }
    record Own(int n) { Own(int n) { this.n = n + 1; } public int n() { return 7; } }
    record Empty() {}
    record Box<T>(T item) {}
}
")

;; the canonical constructor, implicit beside another one too, assigns each field; each component has an accessor
;; unless one is written
(defparameter *records-say*
  '("(:method \"<init>\" \"(I[J)V\" (from marks) (:public :constructor) (dex-invoke-direct this \"Ljava/lang/Record;\" \"<init>\" \"()V\") (java-set-field \"from\" \"I\" from) (java-set-field \"marks\" \"[J\" marks))"
    "(:method \"from\" \"()I\" () (:public) (java-return (java-field \"from\" \"I\")))"
    "(:method \"marks\" \"()[J\" () (:public) (java-return (java-field \"marks\" \"[J\")))"
    "(java-set-field \"n\" \"I\" (dex-add-int n 1))"
    "(:method \"n\" \"()I\" () (:public) (java-return 7))"
    "(java-set-field \"item\" \"Ljava/lang/Object;\" item))"
    "(:method \"item\" \"()Ljava/lang/Object;\" () (:public) (java-return (java-field \"item\" \"Ljava/lang/Object;\")))"))

;;;; ---- enum constructors [JLS21] 8.9 ----

(defparameter *enums*
  "package e;
public enum Unit {
    ONE,
    TWO(2) { int twice() { return 4; } },
    THREE;
    final int size;
    Unit() { this(1); }
    Unit(int size) { this.size = size; }
}
")

(defparameter *plain*
  "package e2;
public enum Bare { X { int f() { return 1; } }, Y }
")

;; every constructor passes the constant's name and ordinal up to Enum's, a constant's class body's too
(defparameter *enums-say*
  '("(:method \"<init>\" \"(Ljava/lang/String;II)V\" (%name %ordinal size) (:private :constructor) (dex-invoke-direct this \"Ljava/lang/Enum;\" \"<init>\" \"(Ljava/lang/String;I)V\" %name %ordinal)"
    "(:method \"<init>\" \"(Ljava/lang/String;II)V\" (%name %ordinal size) (:constructor) (dex-invoke-direct this \"Le/Unit;\" \"<init>\" \"(Ljava/lang/String;II)V\" %name %ordinal size))"
    "(:method \"<init>\" \"(Ljava/lang/String;I)V\" (%name %ordinal) (:constructor) (dex-invoke-direct this \"Le2/Bare;\" \"<init>\" \"(Ljava/lang/String;I)V\" %name %ordinal))"
    "(:method \"<init>\" \"(Ljava/lang/String;I)V\" (%name %ordinal) (:private :constructor) (dex-invoke-direct this \"Ljava/lang/Enum;\" \"<init>\" \"(Ljava/lang/String;I)V\" %name %ordinal))"))

;; a conditional of two of one box is that box, and unboxes none: either may be null [JLS21] 15.25.2; of two boxes, or
;; of a box and a primitive, it is a number
(defparameter *conditionals*
  "package c;
class Boxes {
    Integer same(boolean z, Integer a, Integer b) { return z ? a : b; }
    Object truth(boolean z, Boolean a, Boolean b) { return z ? a : b; }
    long wide(boolean z, Integer a, Long b) { return z ? a : b; }
}
")
(defparameter *conditionals-say*
  '("(:method \"same\" \"(ZLjava/lang/Integer;Ljava/lang/Integer;)Ljava/lang/Integer;\" (z a b) () (java-return (if (dex-if-nez z) a b)))"
    "(:method \"truth\" \"(ZLjava/lang/Boolean;Ljava/lang/Boolean;)Ljava/lang/Object;\" (z a b) () (java-return (if (dex-if-nez z) a b)))"
    "(java-return (if (dex-if-nez z) (dex-int-to-long (dex-invoke-virtual a \"Ljava/lang/Integer;\" \"intValue\" \"()I\")) (dex-invoke-virtual b \"Ljava/lang/Long;\" \"longValue\" \"()J\")))"))

(defun fix-test (name sources says)
  "lower SOURCES, each (path . text), and see each of SAYS in the long forms"
  (let ((libs (lower-classes (compile-units (mapcar (lambda (s) (cons (car s) (parse-string (cdr s) (car s))))
                                                    sources))))
        (long ""))
    (dolist (lib libs)
      (setq long (concatenate 'string long (library-text (car lib) (cdr lib) "a test" t))))
    (let ((flat (squeeze long)))
      (dolist (e says)
        (check (search e flat) (format nil "~A: no ~A" name e))))))

;;;; ---- the shapes: a class with each in it ----

(defparameter *long*
  "(java-class \"Lp/q/Box;\"
  (:super \"Lp/q/Base;\" :access (:public) :source \"p/q/Box.java\")
  (:field \"A\" \"I\" (:public :static :final) 1)
  (:field \"B\" \"I\" (:public :static :final) 2)
  (:field \"NAME\" \"Ljava/lang/String;\" (:public :static :final) \"Lp/q/Box;\")
  (:field \"OTHER\" \"Ljava/lang/String;\" (:public :static :final) \"o\")
  (:field \"x\" \"I\" (:private))
  (:field \"y\" \"I\" (:private))
  (:field \"count\" \"I\" (:private :static))
  (:field \"that\" \"Lp/q/Box;\" (:private))
  (:method \"<init>\" \"(Lp/q/Box;)V\" (that) (:public :constructor)
    (dex-invoke-direct this \"Lp/q/Base;\" \"<init>\" \"(Lp/q/Box;)V\" that))
  (:method \"getX\" \"()I\" () (:public) (java-return (java-field \"x\" \"I\")))
  (:method \"getThat\" \"()Lp/q/Box;\" () (:protected) (java-return (java-field \"that\" :self)))
  (:method \"setX\" \"(I)V\" (v) (:public) (java-set-field \"x\" \"I\" v))
  (:method \"size\" \"(I)I\" (n) (:public)
    (java-return (dex-invoke-virtual (java-field \"that\" \"Lp/q/Box;\") \"Lp/q/Box;\" \"size\" \"(I)I\" n)))
  (:method \"run\" \"()V\" () (:public)
    (dex-invoke-interface (java-field \"that\" \"Lp/q/Box;\") \"Lp/q/Box;\" \"run\" \"()V\"))
  (:method \"use\" \"(Ljava/lang/Object;)V\" (o) (:public :static)
    (let ((c (dex-sget :self \"count\" \"I\")))
      (dex-sput :self \"count\" \"I\" (dex-add-int c 1))
      (dex-invoke-static :self \"hide\" \"(I)V\" c)
      (dex-invoke-virtual o :self \"getX\" \"()I\")
      (dex-invoke-virtual o \"Lp/q/Base;\" \"getX\" \"()I\")))
  (:method \"hide\" \"(I)V\" (v) (:private :static))
  (:method \"again\" \"()V\" () (:private))
  (:method \"both\" \"()V\" () (:public) (dex-invoke-direct this :self \"again\" \"()V\"))
  (:todo \"open\" \"(Ljava/lang/String;J)V\" (a0 a1) (:public :native))
  (:todo \"shut\" \"()V\" () ()))
(java-class \"Lp/q/Color;\"
  (:super \"Ljava/lang/Enum;\" :access (:public :final :enum) :source \"p/q/Color.java\")
  (:field \"RED\" \"Lp/q/Color;\" (:public :static :final :enum))
  (:field \"GREEN\" \"Lp/q/Color;\" (:public :static :final :enum))
  (:method \"values\" \"()[Lp/q/Color;\" () (:public :static)
    :form
    (dex-check-cast \"[Lp/q/Color;\"
      (dex-invoke-virtual (dex-sget-object :self \"$VALUES\" \"[Lp/q/Color;\") \"[Lp/q/Color;\" \"clone\"
        \"()Ljava/lang/Object;\")))
  (:method \"valueOf\" \"(Ljava/lang/String;)Lp/q/Color;\" (name) (:public :static)
    :form
    (dex-check-cast :self
      (dex-invoke-static \"Ljava/lang/Enum;\" \"valueOf\" \"(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;\"
        (dex-const-class :self) name))))
")

;; what the short text of *LONG* says
(defparameter *short-says*
  '("(java-imports" ":source t" "(:consts" "(:sconsts" "(:fields" "(:super-init" "(:get " "(:set " "(:delegate "
    "(:delegate-i " "(java-sget " "(java-sput " "(java-static " "(java-self " "(:stub " "(:enums" "(:enum-methods"
    "~Box;"))

(defun replace-once (text old new)
  (let ((i (search old text)))
    (concatenate 'string (subseq text 0 i) new (subseq text (+ i (length old))))))

(defun shapes-test ()
  (let* ((classes (read-forms *long*))
         (short (lib-text "" classes)))
    (write-string short)
    (dolist (s *short-says*)
      (check (search s short) (format nil "no ~A in the short text" s)))
    (same-meaning (read-all *long*) (read-all short) "the shapes")
    ;; the comparison sees one changed fact
    (check (= (differences (read-all *long*) (read-all (replace-once short "\"A\" 1" "\"A\" 3"))) 1)
           "a changed constant is not seen")))

;;;; ---- what is refused, by name ----

;; a package for each, and a source that is refused
(defparameter *bad*
  '(("block" . "class B { String s = \"\"\"
    x\"\"\"; }")
    ("ident" . "class B { int café; }")
    ("under" . "class B { void f(int _) {} }")
    ("record" . "class B { boolean f(Object o) { return o instanceof R(int x); } }")
    ("isect" . "class B { Object f(Object o) { return (Runnable & Cloneable) o; } }")
    ("paren" . "class B { int f( { return 0; } }")
    ("name" . "class B { int f() { return undefined; } }")
    ("field" . "class B { void f() { nowhere.length(); } }")
    ("method" . "class B { void f() { toString().nothing(); } }")
    ("type" . "class B { Missing m; }")
    ;; the line is B's, though Thread's own is read from jdk.lisp to look for the member
    ("line" . "class B {
    int f() { return Thread.NOWHERE; } }")
    ("mixed" . "class B { long f(int k) { return 1 + switch (k) { case 1 -> 2; default -> { yield 3L; } }; } }")))

(defun refusals-test ()
  (dolist (b *bad*)
    (setq *keep* 0)
    (let ((path (concatenate 'string (car b) "/B.java")))
      (catch 'class
        (let* ((*file* path)
               (tree (parse-string (concatenate 'string "package " (car b) "; " (cdr b)) path)))
          (compile-units (list (cons path tree))))))
    (check (> *keep* 0) (format nil "~A is not refused" (car b))))
  (setq *keep* nil))

(compile-test)
(fix-test "records" (list (cons "r/Span.java" *records*)) *records-say*)
(fix-test "enums" (list (cons "e/Unit.java" *enums*) (cons "e2/Bare.java" *plain*)) *enums-say*)
(fix-test "conditionals" (list (cons "c/Boxes.java" *conditionals*)) *conditionals-say*)
(shapes-test)
(refusals-test)
(format t "dexpar: ~D failures~%" *failures*)
