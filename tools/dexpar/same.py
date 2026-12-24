#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""same: two outputs of jsrc.java, before and after a change of it or of src/os/android/defjava.lisp, form for form: each
file of OLD against the one of that name in NEW, their macros expanded by ctil. Only the numbers of the names the tool
makes (%new-3, break-1) may differ (JAVA-DIFFERENCE, tests/android/java_short.lisp).

Usage: same.py CTIL OLD NEW LISP...
LISP: the files that define the packages CORE and LIB, as the test android_java_short loads them.
Exit 1: a form differs, a file is on one side alone, or ctil failed."""
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
COMPARE = """
(let ((old nil) (new nil) (bad 0))
  (dolist (f *old*)
    (case (car f)
      (java-imports (eval f))
      (java-class (dolist (x (java-expanded f)) (push x old)))
      (t (push f old))))
  (setq *java-imports* nil)
  (dolist (f *new*)
    (case (car f)
      (java-imports (eval f))
      (java-class (dolist (x (java-expanded f)) (push x new)))
      (t (push f new))))
  (unless (= (length old) (length new)) (setq bad 1) (format t "  ~D forms and ~D~%" (length old) (length new)))
  (mapc (lambda (a b)
          (let ((d (java-difference a b)))
            (when d (setq bad (+ bad 1)) (when (< bad 5) (format t "  ~S ~S: ~S~%" (cadr a) (caddr a) d)))))
        (reverse old) (reverse new))
  (format t "forms ~D differ ~D~%" (length old) bad))
"""


def main():
    if len(sys.argv) < 5:
        print(__doc__)
        return 2
    ctil, old, new, lisp = sys.argv[1], pathlib.Path(sys.argv[2]), pathlib.Path(sys.argv[3]), sys.argv[4:]
    names = sorted({p.name for d in (old, new) for p in d.glob("*.lisp")})
    forms = differ = 0
    with tempfile.TemporaryDirectory() as tmp:
        case = pathlib.Path(tmp) / "case.lisp"
        for name in names:
            if not ((old / name).is_file() and (new / name).is_file()):
                print(f"{name}: only in {old if (old / name).is_file() else new}")
                differ += 1
                continue
            text = ["(in-package :os.android)"]
            for var, path in (("*old*", old / name), ("*new*", new / name)):
                body = path.read_text().replace("\n(in-package :os.android)\n", "\n", 1)
                text.append(f"(defparameter {var} '(\n{body}\n))")
            case.write_text("\n".join(text) + COMPARE)
            r = subprocess.run([ctil, "--eval", *lisp, str(ROOT / "src/os/android/package.lisp"),
                                str(ROOT / "src/os/android/defjava.lisp"), str(ROOT / "tests/android/java_short.lisp"),
                                str(case)], capture_output=True, text=True)
            m = re.search(r"^forms (\d+) differ (\d+)$", r.stdout, re.M)
            if r.returncode or not m:
                print(f"{name}: ctil failed ({r.returncode}): {r.stderr.strip()[-500:]}")
                differ += 1
                continue
            forms += int(m[1])
            differ += int(m[2])
            if m[2] != "0":
                print(f"{name}:\n{r.stdout[r.stdout.index(chr(10)) + 1:].rstrip()[:2000]}")
    print(f"same: {len(names)} files, {forms} forms, {differ} differ")
    return 1 if differ or not names else 0


if __name__ == "__main__":
    sys.exit(main())
