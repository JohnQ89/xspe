#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""test-short: short.py on a file in the long forms of jsrc.java, one made for the test with each shape in it: the
short file uses every shape, expands in ctil to the same forms as the long one (same.py), and short.py leaves it as it
is. A change of one fact in the short file is seen.

Usage: test-short.py CTIL LISP..."""
import pathlib
import subprocess
import sys
import tempfile

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))  # -I leaves the folder of a script out
import short  # noqa: E402

LONG = ''';;;; t.lisp - made by test-short.py.
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Lp/q/Box;"
  (:super "Lp/q/Base;" :access (:public) :source "p/q/Box.java")
  (:field "A" "I" (:public :static :final) 1)
  (:field "B" "I" (:public :static :final) 2)
  (:field "NAME" "Ljava/lang/String;" (:public :static :final) "Lp/q/Box;")
  (:field "OTHER" "Ljava/lang/String;" (:public :static :final) "o")
  (:field "x" "I" (:private))
  (:field "y" "I" (:private))
  (:field "count" "I" (:private :static))
  (:field "that" "Lp/q/Box;" (:private))
  (:method "<init>" "(Lp/q/Box;)V" (that) (:public :constructor)
    (dex-invoke-direct this "Lp/q/Base;" "<init>" "(Lp/q/Box;)V" that))
  (:method "getX" "()I" () (:public) (java-return (java-field "x" "I")))
  (:method "getThat" "()Lp/q/Box;" () (:protected) (java-return (java-field "that" :self)))
  (:method "setX" "(I)V" (v) (:public) (java-set-field "x" "I" v))
  (:method "size" "(I)I" (n) (:public)
    (java-return (dex-invoke-virtual (java-field "that" "Lp/q/Box;") "Lp/q/Box;" "size" "(I)I" n)))
  (:method "run" "()V" () (:public)
    (dex-invoke-interface (java-field "that" "Lp/q/Box;") "Lp/q/Box;" "run" "()V"))
  (:method "use" "(Ljava/lang/Object;)V" (o) (:public :static)
    (let ((c (dex-sget :self "count" "I")))
      (dex-sput :self "count" "I" (dex-add-int c 1))
      (dex-invoke-static :self "hide" "(I)V" c)
      (dex-invoke-virtual o :self "getX" "()I")
      (dex-invoke-virtual o "Lp/q/Base;" "getX" "()I")))
  (:method "hide" "(I)V" (v) (:private :static))
  (:method "again" "()V" () (:private))
  (:method "both" "()V" () (:public) (dex-invoke-direct this :self "again" "()V"))
  (:todo "open" "(Ljava/lang/String;J)V" (a0 a1) (:public :native))
  (:todo "shut" "()V" () ()))
(java-class "Lp/q/Color;"
  (:super "Ljava/lang/Enum;" :access (:public :final :enum) :source "p/q/Color.java")
  (:field "RED" "Lp/q/Color;" (:public :static :final :enum))
  (:field "GREEN" "Lp/q/Color;" (:public :static :final :enum))
  (:method "values" "()[Lp/q/Color;" () (:public :static)
    :form
    (dex-check-cast "[Lp/q/Color;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Lp/q/Color;") "[Lp/q/Color;" "clone"
        "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Lp/q/Color;" (name) (:public :static)
    :form
    (dex-check-cast :self
      (dex-invoke-static "Ljava/lang/Enum;" "valueOf" "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;"
        (dex-const-class :self) name))))
'''

SHAPES = ["(java-imports", ":source t", "(:consts", "(:sconsts", "(:fields", "(:super-init", "(:get ", "(:set ",
          "(:delegate ", "(:delegate-i ", "(java-sget ", "(java-sput ", "(java-static ", "(java-self ", "(:stub ",
          "(:enums", "(:enum-methods", "~Box;"]


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    ctil, lisp = sys.argv[1], sys.argv[2:]
    failures = []
    same = pathlib.Path(__file__).resolve().parent / "same.py"
    text = short.shorten(LONG)
    failures += ["no " + s for s in SHAPES if s not in text]
    if short.shorten(text) != text:
        failures.append("a short file was changed again")
    with tempfile.TemporaryDirectory() as tmp:
        tmp = pathlib.Path(tmp)
        for name, t in (("long", LONG), ("short", text), ("other", text.replace('"A" 1', '"A" 3'))):
            (tmp / name).mkdir()
            (tmp / name / "t.lisp").write_text(t)
        for name, want in (("short", 0), ("other", 1)):
            r = subprocess.run([sys.executable, "-I", str(same), ctil, str(tmp / "long"), str(tmp / name), *lisp],
                               capture_output=True, text=True)
            if r.returncode != want:
                failures.append("same.py of long and %s: %d\n%s%s" % (name, r.returncode, r.stdout, r.stderr))
    for f in failures:
        print("FAIL", f)
    print("test-short: %d failures" % len(failures) if failures else "PASS")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
