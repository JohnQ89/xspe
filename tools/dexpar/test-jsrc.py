#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""test-jsrc: jsrc.java on Java sources this test writes (a field, a constant, a constructor, a for-each with continue,
a compound assignment, a switch, a lambda, an inner class, an enum, a widening and a native method; loops, a jump out of
two of them, arrays, variable arguments, string concatenation, a pattern variable, an abstract method, casts of an Object
to a primitive type and switch expressions whose values are of several types), its forms checked; then ctil reads every file it wrote.

Usage: test-jsrc.py JAVA [CTIL]   (JAVA: a JDK 21 or later's java; CTIL: ctil, for the read)"""
import pathlib
import re
import subprocess
import sys
import tempfile

HERE = pathlib.Path(__file__).resolve().parent

SOURCE = """package p;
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
        switch (k) { case 1: return "one"; case 2: return "two"; default: return "many"; }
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
        String s = "n=" + count + '.';
        for (String x : names) s += x;
        if (o instanceof String t) return String.format("%s", t, new byte[] {1, 2});
        return s;
    }
    long total(java.util.Collection<? extends Integer> c, java.util.List<Object> l) {
        long t = 0;
        for (long x : c) t += x;
        for (Object o : l) t++;
        return t;
    }
    static long unboxed(Object o) { return (long) o; }
    static <T> int first(T x_) { return (int) x_; }
    static double pick(int k) { return switch (k) { case 1 -> 5; case 2 -> { yield k; } default -> 6.5; }; }
    static Integer box(int k) { return switch (k) { case 1 -> k; default -> null; }; }
}
"""

EXPECT = [
    '(java-class "Lp/Shapes;" (:super "Ljava/lang/Object;" :access (:public) :source "p/Shapes.java") ',
    '(:field "K" "I" (:static :final) 3)',
    '(:field "count" "I")',
    '(:todo "open" "(Ljava/lang/String;)J" (path) (:public :native))',
    '(:method "<init>" "(I)V" (c) (:public :constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V") '
    '(java-set-field "count" "I" c))',
    '(java-for-each (x "[I" xs) (when (dex-if-ltz x) (return-from continue)) (setq s (dex-add-int s x)))',
    '(dex-sparse-switch %switch-2 ((1) case-3) ((2) case-4) (:default case-5))',
    '(java-return (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" '
    '(:invoke-direct :self "lambda$task$0" "(I)V") this n))',
    '(:method "lambda$task$0" "(I)V" (n) (:private :synthetic)',
    '(java-return (dex-add-long (dex-int-to-long a) 1))',
    '(java-class "Lp/Shapes$Inner;" (:super "Ljava/lang/Object;" :source "p/Shapes.java" :outer "Lp/Shapes;") '
    '(:field "this$0" "Lp/Shapes;" (:final :synthetic))',
    '(:method "<init>" "(Lp/Shapes;)V" (%outer) (:constructor) (java-set-field "this$0" "Lp/Shapes;" %outer)',
    '(dex-iget (java-field "this$0" "Lp/Shapes;") "Lp/Shapes;" "count" "I")',
    '(:method "values" "()[Lp/Shapes$Mode;" () (:public :static) :form (dex-check-cast "[Lp/Shapes$Mode;"',
    '(dex-sput-object :self "B" :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "B") 1))',
    '(:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal)',
    '(java-class "Ljava/lang/Object;" (:foreign 1) (:todo "<init>" "()V" () ()))',
    '(if (dex-if-eqz (java-field "next" :self)) this '
    '(dex-invoke-virtual (java-field "next" :self) :self "last" "()Lp/Shapes;"))',
    '(:method "name" "()Ljava/lang/String;" () (:abstract))',
    '(:method "clear" "()V" () ())',
    # a loop's own jumps are to break and continue; the loop an inner one jumps out of keeps names of its own
    '(let* ((i 0)) (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1))) '
    '(when (dex-if-eq i 7) (return-from break)) (setq k (dex-add-int k 1))))',
    '(let* ((i-2 0)) (block break-5 (loop (unless (dex-if-lt i-2 n) (return-from break-5)) (block continue-6 '
    '(java-loop ((dex-if-gt k i-2)) (when (dex-if-eq k 9) (return-from continue-6)) (setq k (dex-sub-int k 1))))',
    '(java-string "n=" ("I" (java-field "count" "I")) ("C" 46))',
    '(java-for-each (x "Ljava/util/ArrayList;" names :as "Ljava/lang/String;" :by dex-invoke-virtual) '
    '(setq s (java-string ("Ljava/lang/String;" s) ("Ljava/lang/String;" x))))',
    '(java-array "[Ljava/lang/Object;" t% (java-array "[B" 1 2))',
    '(names o) () :form (let ((t% 0)) (block method ',
    # an element is cast to the variable's class; for a primitive one to its box, then unboxed and widened
    '(setq x (dex-int-to-long (dex-invoke-virtual (dex-check-cast "Ljava/lang/Integer;" '
    '(dex-invoke-interface %iterator-3 "Ljava/util/Iterator;" "next" "()Ljava/lang/Object;")) '
    '"Ljava/lang/Integer;" "intValue" "()I")))',
    '(java-for-each (o "Ljava/util/List;" l) (setq t%',
    # a reference that is no box, cast to a primitive type: to its box, then unboxed
    '(java-return (dex-invoke-virtual (dex-check-cast "Ljava/lang/Long;" o) "Ljava/lang/Long;" "longValue" "()J"))',
    '(java-return (dex-invoke-virtual (dex-check-cast "Ljava/lang/Integer;" x_) "Ljava/lang/Integer;" "intValue" "()I"))',
    # each value of a switch expression is made its type
    'case-3 (return-from switch-1 (dex-int-to-double 5)) case-4 (return-from switch-1 (dex-int-to-double k))',
    'case-3 (return-from switch-1 (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" k)) '
    'case-4 (return-from switch-1 0)',
    '(when (java-instance t% "Ljava/lang/String;" o) (java-return (dex-invoke-static "Ljava/lang/String;" "format"',
]


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    java, ctil = sys.argv[1], (sys.argv[2] if len(sys.argv) > 2 else None)
    fails = []
    with tempfile.TemporaryDirectory() as tmp:
        tmp = pathlib.Path(tmp)
        (tmp / "src/p").mkdir(parents=True)
        (tmp / "src/p/Shapes.java").write_text(SOURCE)
        r = subprocess.run([java, str(HERE / "jsrc.java"), "--out", str(tmp / "out"), "--source", "a test",
                            str(tmp / "src")], capture_output=True, text=True)
        if r.returncode:
            fails.append(f"jsrc failed ({r.returncode}): {r.stdout[-500:]} {r.stderr[-1500:]}")
        else:
            text = " ".join(f.read_text() for f in sorted((tmp / "out").glob("*.lisp")))
            flat = re.sub(r"\s+", " ", text).replace("( ", "(").replace(" )", ")")
            for e in EXPECT:
                if e not in flat:
                    fails.append(f"no {e}")
            if "dex-todo" in flat:
                fails.append("a dex-todo: " + flat[flat.index("dex-todo") - 200:flat.index("dex-todo") + 60])
            if ctil:
                files = [str(f) for f in sorted((tmp / "out").glob("*.lisp"))]
                r = subprocess.run([ctil, "--read", *files], capture_output=True, text=True)
                if r.returncode:
                    fails.append(f"ctil --read: {r.stderr.strip()[:500]}")
        (tmp / "bad/q").mkdir(parents=True)
        (tmp / "bad/q/Bad.java").write_text("package q; class Bad { int f() { return undefined; } }\n")
        r = subprocess.run([java, str(HERE / "jsrc.java"), "--out", str(tmp / "bad-out"), str(tmp / "bad")],
                           capture_output=True, text=True)
        if r.returncode != 1 or "the sources must compile" not in r.stderr:
            fails.append(f"a source that does not compile: rc {r.returncode}, stderr {r.stderr.strip()[-300:]!r}")
    for f in fails:
        print("FAIL:", f)
    print("PASS" if not fails else f"{len(fails)} failures")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
