#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""shapes: the shapes that Lisp files say again and again (jsrc.java's output, src/os/android/java): each form with its
strings, numbers and variables taken out, equal ones kept equal, and what is deeper than a depth left as _; how often
each shape occurs and how many bytes it takes on one line.

Usage: shapes.py [--depth N] [--top N] [--by count|bytes] FILE.lisp..."""
import argparse
import collections
import pathlib
import re

TOKEN = re.compile(r'\s+|;[^\n]*|("(?:\\.|[^"\\])*")|(\()|(\))|([^\s()";]+)')
# what stays in a shape: the vocabulary of the tool's output, keywords, and the numbers that are often a default
KEEP = re.compile(r"^(dex-|java-|defjava|:|(block|let\*?|loop|unless|when|if|setq|return-from|progn|tagbody|"
                  r"unwind-protect|and|or|not|b2i|t|nil|this|0|1)$)")


def read(text):
    """the forms of TEXT: a list is a tuple, an atom a str"""
    stack = [[]]
    for m in TOKEN.finditer(text):
        string, opens, closes, atom = m.groups()
        if opens:
            stack.append([])
        elif closes:
            form = tuple(stack.pop())
            stack[-1].append(form)
        elif string or atom:
            stack[-1].append(string or atom)
    if len(stack) != 1:
        raise ValueError(f"{len(stack) - 1} forms not closed")
    return stack[0]


def size(x):
    return len(x) if isinstance(x, str) else max(2, len(x) + 1 + sum(map(size, x)))


def shape(x, depth, names):
    if isinstance(x, str):
        if KEEP.match(x):
            return x
        kind = "S" if x[0] == '"' else "N" if re.match(r"-?\d|#x", x) else "v"
        return names.setdefault(x, f"{kind}{len(names)}")
    if x and not depth:
        return "_"
    return "(" + " ".join(shape(e, depth - 1, names) for e in x) + ")"


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--depth", type=int, default=2)
    ap.add_argument("--top", type=int, default=40)
    ap.add_argument("--by", choices=("count", "bytes"), default="count")
    ap.add_argument("files", nargs="+", type=pathlib.Path)
    a = ap.parse_args()
    count, total = collections.Counter(), collections.Counter()
    todo = [f for p in a.files for f in read(p.read_text())]
    while todo:
        x = todo.pop()
        if isinstance(x, str):
            continue
        s = shape(x, a.depth, {})
        count[s] += 1
        total[s] += size(x)
        todo.extend(x)
    print(f"{sum(count.values())} forms, {len(count)} shapes at depth {a.depth}\n  count     bytes  shape")
    for s, _ in (count if a.by == "count" else total).most_common(a.top):
        print(f"{count[s]:7} {total[s]:9}  {s}")


if __name__ == "__main__":
    main()
