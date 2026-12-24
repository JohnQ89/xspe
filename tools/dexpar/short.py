#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""short: jsrc.java's output in the short forms of src/os/android/defjava.lisp, in place. Each repeated shape is said
once: the imported classes of a file (java-imports, "~C;" in a descriptor), getters, setters, constructors that only
call super, delegations, stubs, constants, runs of fields, an enum's methods, and the type or signature that a use of
a class's own member repeats. A shape is written only where it expands to exactly what stood there (same.py checks
that). A file that is short already is left as it is.

Usage: short.py DIR|FILE.lisp...
jsrc.java's output is made short by this tool, always: java tools/dexpar/jsrc.java --out DIR ... && short.py DIR"""
import collections
import pathlib
import re
import sys

TOKEN = re.compile(r'\s+|;[^\n]*|"(?:[^"\\]|\\.)*"|\(|\)|[^\s();"]+')
DESC = re.compile(r'L([\w$]+(?:/[\w$]+)*/)([\w$]+);')
SHORT = re.compile(r'~[\w$]+;')
WIDTH = 110
# the arguments of a form that stay on its first line, before a body printed one form a line (jsrc.java's HEAD)
HEAD = {"java-class": 1, ":method": 4, "let": 1, "let*": 1, "block": 1, "when": 1, "unless": 1, "if": 1,
        "java-loop": 1, "java-for-each": 1, "loop": 0, "progn": 0, "tagbody": 0, "and": 0, "or": 0, "dex-try": 0,
        "dex-try-with": 1, "unwind-protect": 0, ":catch": 2, ":finally": 0, "java-imports": 0}


def parse(text):
    stack = [[]]
    pos = 0
    for m in TOKEN.finditer(text):
        if m.start() != pos:
            raise ValueError("cannot read: " + text[pos:pos + 60])
        pos = m.end()
        t = m.group()
        if t[0].isspace() or t[0] == ";":
            continue
        if t == "(":
            stack.append([])
        elif t == ")":
            done = stack.pop()
            stack[-1].append(done)
        else:
            stack[-1].append(t)
    if pos != len(text) or len(stack) != 1:
        raise ValueError("unbalanced")
    return stack[0]


# ---- the printer of jsrc.java ----

def flat(x):
    return x if isinstance(x, str) else "(" + " ".join(map(flat, x)) + ")"


def width(items, i):
    w = len(flat(items[i]))
    key = isinstance(items[i], str) and items[i].startswith(":") and i + 1 < len(items) \
        and not (isinstance(items[i + 1], str) and items[i + 1].startswith(":"))
    return w + 1 + len(flat(items[i + 1])) if key else w


class Printer:
    def __init__(self):
        self.parts = []
        self.column = 0

    def put(self, s):
        self.parts.append(s)
        nl = s.rfind("\n")
        self.column = self.column + len(s) if nl < 0 else len(s) - nl - 1

    def show(self, x):
        at = self.column
        f = flat(x)
        if isinstance(x, str) or len(f) + at <= WIDTH or f == "()":
            self.put(f)
            return
        self.put("(")
        if not isinstance(x[0], str):
            for i, e in enumerate(x):
                if i > 0:
                    self.put("\n" + " " * (at + 1))
                self.show(e)
            self.put(")")
            return
        h = x[0]
        self.put(h)
        head = HEAD.get(h)
        for i in range(1, len(x)):
            e = x[i]
            if head is not None and i > head:
                self.put("\n" + " " * (at + 2))
            elif (self.column + 1 + width(x, i) <= WIDTH or (head is not None and h != ":method")
                  or (i == len(x) - 1 and isinstance(e, list) and self.column - at <= 24)):
                self.put(" ")
            else:
                self.put("\n" + " " * (at + (4 if head is not None else 2)))
            self.show(e)
        self.put(")")


# ---- the shapes ----

def q(s):
    return '"' + s + '"'


def java_types(sig):
    """The parameter descriptors of a method descriptor, and its return's."""
    params, ret = sig[1:-1].split(")")
    return re.findall(r"\[*(?:L[^;]*;|[A-Z])", params), ret


def java_source(desc):
    d = desc[1:-1]
    return q(d[1:].split("$")[0] + ".java") if "$" in d else q(d[1:-1] + ".java")


class Class:
    def __init__(self, form):
        self.desc, self.options, self.members = form[1], form[2], form[3:]
        self.fields = {m[1]: m[2] for m in self.members if m[0] == ":field"}
        methods = [m for m in self.members if m[0] in (":method", ":todo")]
        count = collections.Counter(m[1] for m in methods)
        self.methods = {m[1]: (m[2], m[4]) for m in methods if count[m[1]] == 1}
        opts = dict(zip(self.options[::2], self.options[1::2]))
        self.super = opts.get(":super")

    def body(self, x):
        """X with the type or signature of this class's own members left out."""
        if not isinstance(x, list) or not x:
            return x
        x = [self.body(e) for e in x]
        h = x[0]
        if not isinstance(h, str):
            return x
        if h == "java-field" and len(x) == 3 and self.fields.get(x[1]) == x[2]:
            return ["java-field", x[1]]
        if h == "java-set-field" and len(x) == 4 and self.fields.get(x[1]) == x[2]:
            return ["java-set-field", x[1], x[3]]
        for op, short, args in (("dex-sget", "java-sget", 4), ("dex-sput", "java-sput", 5)):
            if h.startswith(op) and len(x) == args and x[1] == ":self" and self.fields.get(x[2]) == x[3] \
                    and h == op + slot(x[3]):
                return [short, x[2]] + x[4:]
        if h in ("dex-invoke-virtual", "dex-invoke-direct") and len(x) >= 5 and x[2] == ":self" and x[3] in self.methods:
            sig, access = self.methods[x[3]]
            direct = x[3] == q("<init>") or ":private" in access
            if sig == x[4] and h == ("dex-invoke-direct" if direct else "dex-invoke-virtual"):
                return ["java-self", x[3], x[1]] + x[5:]
        if h == "dex-invoke-static" and len(x) >= 4 and x[1] == ":self" and x[2] in self.methods \
                and self.methods[x[2]][0] == x[3]:
            return ["java-static", x[2]] + x[4:]
        return x

    def member(self, m):
        """The shortest shape that says the member M."""
        if m[0] == ":field":
            if len(m) == 5 and m[3] == [":public", ":static", ":final"]:
                if m[2] == q("I"):
                    return [":const", m[1], m[4]]
            return m
        if m[0] == ":todo":
            sig, args, access = m[2], m[3], m[4]
            if args == ["a%d" % i for i in range(len(java_types(sig[1:-1])[0]))]:
                return [":stub", m[1], sig] + ([access] if access else [])
            return m
        name, sig, args, access, body = m[1], m[2], m[3], m[4], m[5:]
        if len(body) == 1 and isinstance(body[0], list):
            b = body[0]
            tail = [] if access == [":public"] else [access]
            value = b[1] if b[0] == "java-return" and len(b) == 2 else None
            if isinstance(value, list) and value[0] == "java-field" and not args and len(value) == 3 \
                    and self.fields.get(value[1]) == value[2] and sig == q("()" + value[2][1:-1]):
                return [":get", name, value[1]] + tail
            if b[0] == "java-set-field" and len(args) == 1 and len(b) == 4 and b[3] == args[0] \
                    and self.fields.get(b[1]) == b[2] and sig == q("(%s)V" % b[2][1:-1]):
                return [":set", name, b[1], args[0]] + tail
            if name == q("<init>") and b[:2] == ["dex-invoke-direct", "this"] and b[2] == self.super \
                    and b[3] == name and b[4] == sig and b[5:] == args:
                return [":super-init", sig, args] + ([] if access == [":public", ":constructor"] else [access])
            call = value if value is not None else b
            if isinstance(call, list) and call[0] in ("dex-invoke-virtual", "dex-invoke-interface") \
                    and isinstance(call[1], list) and call[1][0] == "java-field" and len(call[1]) == 3 \
                    and self.fields.get(call[1][1]) == call[1][2] == call[2] and call[3] == name \
                    and call[4] == sig and call[5:] == args and (value is None) == sig.endswith(')V"'):
                head = ":delegate" if call[0] == "dex-invoke-virtual" else ":delegate-i"
                return [head, name, sig, args, call[1][1]] + tail
        return m[:5] + [self.body(e) for e in body]

    def enum_methods(self):
        """The members with an enum's values and valueOf, as javac has them, as one shape."""
        array = q("[" + self.desc[1:-1])
        values = [":method", q("values"), q("()[" + self.desc[1:-1]), [], [":public", ":static"], ":form",
                  ["dex-check-cast", array,
                   ["dex-invoke-virtual", ["dex-sget-object", ":self", q("$VALUES"), array], array, q("clone"),
                    q("()Ljava/lang/Object;")]]]
        value_of = [":method", q("valueOf"), q("(Ljava/lang/String;)" + self.desc[1:-1]), ["name"],
                    [":public", ":static"], ":form",
                    ["dex-check-cast", ":self",
                     ["dex-invoke-static", q("Ljava/lang/Enum;"), q("valueOf"),
                      q("(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;"), ["dex-const-class", ":self"],
                      "name"]]]
        for i in range(len(self.members) - 1):
            if self.members[i] == values and self.members[i + 1] == value_of:
                return self.members[:i] + [[":enum-methods"]] + self.members[i + 2:]
        return self.members

    def form(self):
        self.members = self.enum_methods()
        members = group([m if m[0] == ":enum-methods" else self.member(m) for m in self.members], self.desc)
        options = list(self.options)
        for i in range(0, len(options), 2):
            if options[i] == ":source" and options[i + 1] == java_source(self.desc):
                options[i + 1] = "t"
        return ["java-class", self.desc, options] + members


def slot(desc):
    """The suffix of an iget, sget, ... of a value of type DESC (jsrc.java's slot)."""
    return {"Z": "-boolean", "B": "-byte", "C": "-char", "S": "-short", "I": "", "F": "", "J": "-wide",
            "D": "-wide"}.get(desc[1], "-object")


def group(members, desc):
    """Runs of constants, of an enum's constants and of fields of one type and access, each as one member."""
    def key(m):
        if m[0] == ":const":
            return (":consts",)
        if m[0] == ":field" and len(m) == 5 and m[2] == q("Ljava/lang/String;") \
                and m[3] == [":public", ":static", ":final"] and isinstance(m[4], str) and m[4].startswith('"'):
            return (":sconsts",)
        if m[0] == ":field" and len(m) == 4 and m[2] == desc and m[3] == [":public", ":static", ":final", ":enum"]:
            return (":enums",)
        if m[0] == ":field" and len(m) == 4:
            return (":fields", m[2], flat(m[3]))
        return None

    out, i = [], 0
    while i < len(members):
        k = key(members[i])
        j = i + 1
        while k and j < len(members) and key(members[j]) == k:
            j += 1
        run = members[i:j]
        if k == (":enums",):
            out.append([":enums"] + [m[1] for m in run])
        elif len(run) < 2:
            out += run
        elif k == (":consts",):
            out.append([":consts"] + [m[1:] for m in run])
        elif k == (":sconsts",):
            out.append([":sconsts"] + [[m[1], m[4]] for m in run])
        else:
            out.append([":fields", run[0][2], run[0][3]] + [m[1] for m in run])
        i = j
    return out


# ---- the imports ----

def strings(x):
    if isinstance(x, list):
        for e in x:
            yield from strings(e)
    elif x.startswith('"'):
        yield x


def imports(forms):
    """The java-imports of FORMS, and the descriptor that each imported one is written as."""
    uses = collections.Counter()
    for s in strings(forms):
        if SHORT.search(s):
            raise ValueError("a string already has the form of an imported name: " + s)
        for m in DESC.finditer(s):
            uses[(m.group(2), m.group(1))] += 1
    best = {}
    for (name, package), n in sorted(uses.items()):
        # an import costs its quoted name once; each use saves the package and the L for the ~
        if n * len(package) > len(name) + 3 and (name not in best or n > best[name][1]):
            best[name] = (package, n)
    packages = collections.defaultdict(list)
    for name, (package, _) in best.items():
        packages[package].append(name)
    form = ["java-imports"] + [[q(p)] + [q(n) for n in sorted(packages[p])] for p in sorted(packages)]
    return form, {"L%s%s;" % (p, n): "~%s;" % n for n, (p, _) in best.items()}


def rename(x, table):
    if isinstance(x, list):
        return [rename(e, table) for e in x]
    if x.startswith('"'):
        return DESC.sub(lambda m: table.get(m.group(), m.group()), x)
    return x


def shorten(text):
    """The text of a file of jsrc.java in the short forms; TEXT itself when it has them already."""
    forms = parse(text)
    if any(f[0] == "java-imports" for f in forms):
        return text
    classes = [Class(f).form() for f in forms if f[0] == "java-class"]
    form, table = imports(classes)
    head = text[:text.index("\n(in-package :os.android)\n")]
    head = head.replace(";;;; dex-* names", ";;;; Made short by tools/dexpar/short.py.\n;;;; dex-* names")
    out = [head, "\n(in-package :os.android)\n"]
    for f in ([form] if len(form) > 1 else []) + [rename(c, table) for c in classes]:
        p = Printer()
        p.show(f)
        out.append("\n" + "".join(p.parts))
    out.append("\n")
    if [f[0] for f in forms] != ["in-package"] + ["java-class"] * len(classes):
        raise ValueError("a form that is no class")
    return "".join(out)


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    paths = []
    for a in map(pathlib.Path, sys.argv[1:]):
        paths += sorted(a.glob("*.lisp")) if a.is_dir() else [a]
    for path in paths:
        text = path.read_text(encoding="utf-8")
        new = shorten(text)
        if new != text:
            path.write_text(new, encoding="utf-8")
    print("short: %d files" % len(paths))
    return 0


if __name__ == "__main__":
    sys.exit(main())
