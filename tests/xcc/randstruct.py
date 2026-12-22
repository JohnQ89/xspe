# SPDX-License-Identifier: GPL-3.0-or-later
"""Random C programs of small objects that live in the frame (tools/xcc/src/optframe.lisp): structs of two words, of
narrow fields, one in another, one with an array, a union, some of them volatile; copied whole, from an arm, by value to
and from calls lowered in place and calls that are not; a field's address taken in one arm; the overflow builtins; a
setjmp in some functions. The command line is randrun.py's.

Every compiler must give one answer. No behaviour is undefined: every object is set before it is read, arithmetic is
unsigned, an index is reduced, and after a setjmp nothing is read that changed since. And no order is left to the
compiler: a call changes G, so each has a statement of its own, before the one that uses its result. With the calls
inside the expressions, Clang and GCC gave two answers for a third of the programs, both of them right."""
import random

import randrun

HEAD = """#include <setjmp.h>
#include <stdio.h>
#include <string.h>
typedef unsigned long long u64;
typedef long long i64;
typedef unsigned u32;
typedef unsigned short u16;
typedef short i16;
typedef unsigned char u8;
typedef signed char i8;
#define NOINLINE __attribute__((noinline))
#define MIX(h, x) (((h) ^ (u64)(x)) * 0x100000001b3ull + ((h) >> 29))
struct A { u64 a; i64 b; };
struct B { u8 a; i8 b; u16 c; int d; u32 e; };
struct C { struct A p; u32 q; i16 r; };
struct D { u32 n; u32 v[3]; };
struct E { u8 a, b; };
union U { u64 a; u32 b; u16 c; u8 d; };
static u64 G[16];
static jmp_buf JB;
static NOINLINE void poke(u64 *p, u64 x) { *p = *p * 3 + x; }
static NOINLINE void poke4(u32 *p, u64 x) { *p ^= (u32)x; }
static NOINLINE u64 far(u64 x) { G[x & 15] += x; return x * 0x9e3779b97f4a7c15ull ^ G[(x >> 4) & 15]; }
static NOINLINE void leap(u64 x) { if ((x & 7) == 3) longjmp(JB, 1 + (int)(x >> 3 & 3)); G[3] ^= x; }
"""
FIELDS = {
    "A": [("a", "u64"), ("b", "i64")],
    "B": [("a", "u8"), ("b", "i8"), ("c", "u16"), ("d", "int"), ("e", "u32")],
    "C": [("p.a", "u64"), ("p.b", "i64"), ("q", "u32"), ("r", "i16")],
    "D": [("n", "u32"), ("v[0]", "u32"), ("v[1]", "u32"), ("v[2]", "u32")],
    "E": [("a", "u8"), ("b", "u8")],
    "U": [("a", "u64"), ("b", "u32"), ("c", "u16"), ("d", "u8")],
}
SCALARS = ["u64", "i64", "int", "u32", "u8", "i16"]
CONSTANTS = ["1ull", "0ull", "255ull", "0x80000000ull", "0xfffffffffffffffeull", "77ull"]


def c_type(t):
    return t if t not in FIELDS else ("union " if t == "U" else "struct ") + t


class Function:
    """one function's body: SCALAR names with their types, OBJECTS as (name, type, volatile), FIXED names that a setjmp
    forbids to change; BEFORE the statements of the calls that the statement at work needs"""

    def __init__(self, r, signatures, k):
        self.r, self.signatures, self.k = r, signatures, k
        self.count, self.scalars, self.objects, self.fixed, self.before = 0, [], [], set(), []

    def name(self, letter):
        self.count += 1
        return "%s%d" % (letter, self.count)

    def readable(self):
        return [n for n, _ in self.scalars] + ["%s.%s" % (n, f) for n, t, _ in self.objects for f, _ in FIELDS[t]]

    def plain(self, t):
        """the objects of type T whose address may go and that may change"""
        return [n for n, u, volatile in self.objects if u == t and not volatile and n not in self.fixed]

    def value(self, depth=0):
        """an expression of type u64"""
        r, names = self.r, self.readable()
        if depth > 2 or r.random() < .3:
            if names and r.random() < .8:
                return "(u64)" + r.choice(names)
            return r.choice(CONSTANTS + ["G[%d]" % r.randrange(16)])
        k = r.randrange(12)
        if k <= 6:
            return "(%s %s %s)" % (self.value(depth + 1), r.choice("+-*^|&+"), self.value(depth + 1))
        if k == 7:
            return "(%s >> %d)" % (self.value(depth + 1), r.randrange(64))
        if k == 8:
            return "(%s ? %s : %s)" % (self.condition(depth + 1), self.value(depth + 1), self.value(depth + 1))
        if k == 9:
            return "(u64)" + self.condition(depth + 1)
        if k == 10:
            return "(u64)(%s)%s" % (r.choice(SCALARS), self.value(depth + 1))
        arrays = [n for n, t, volatile in self.objects if t == "D" and not volatile]
        if arrays:
            return "(u64)%s.v[%s %% 3]" % (r.choice(arrays), self.value(2))
        return self.first("u64", "far(%s)" % self.value(depth + 1))

    def first(self, t, call):
        """the name that holds the result, of type T, of CALL, which comes before the statement at work"""
        n = self.name("c")
        self.before.append("%s %s = %s;" % (c_type(t), n, call))
        return n

    def condition(self, depth=0):
        return "(%s%s %s %s)" % ("(i64)" if self.r.random() < .3 else "", self.value(depth + 1),
                                 self.r.choice(["<", ">", "==", "!=", "<="]), self.value(depth + 1))

    def whole(self, t, depth=0):
        """an expression of the struct or union type T"""
        r = self.r
        names = [n for n, u, volatile in self.objects if u == t and not volatile]
        calls = [j for j in range(self.k) if self.signatures[j][0] == t]
        if calls and r.random() < .4 and depth < 2:
            j = r.choice(calls)
            return self.first(t, self.call(j))
        if names and r.random() < .3 and depth < 2:
            return "(%s ? %s : %s)" % (self.condition(1), r.choice(names), self.whole(t, depth + 1))
        return r.choice(names) if names else "(%s){%s}" % (c_type(t), self.initial(t))

    def initial(self, t):
        v = self.value
        if t == "U":
            return v(1)
        if t == "C":
            return "{%s, (i64)%s}, (u32)%s, (i16)%s" % (v(1), v(2), v(1), v(2))
        if t == "D":
            return "(u32)%s, {(u32)%s, (u32)%s, (u32)%s}" % (v(1), v(2), v(2), v(2))
        return ", ".join("(%s)%s" % (u, v(1)) for _, u in FIELDS[t])

    def call(self, j):
        return "f%d(%s)" % (j, ", ".join(self.whole(t, 1) if t in FIELDS else "(%s)%s" % (t, self.value(1))
                                         for t in self.signatures[j][1]))

    def declare(self, indent):
        r = self.r
        t, volatile, n = r.choice("AAABCDEU"), r.random() < .08, self.name("o")
        head, form = "%s%s%s %s" % (indent, "volatile " if volatile else "", c_type(t), n), r.randrange(3)
        if form == 0 and not volatile:
            lines = ["%s = %s;" % (head, self.whole(t))]
        elif form == 1:
            lines = ["%s = {%s};" % (head, self.initial(t))]
        elif t == "U":
            lines = ["%s; %s.a = %s;" % (head, n, self.value())]
        else:
            lines = [head + ";"] + ["%s%s.%s = (%s)%s;" % (indent, n, f, u, self.value(1))
                                    for f, u in r.sample(FIELDS[t], len(FIELDS[t]))]
        self.objects.append((n, t, volatile))
        return lines

    def block(self, indent, depth, most):
        """up to MOST statements, whose names end with them"""
        scalars, objects, lines = len(self.scalars), len(self.objects), []
        for _ in range(self.r.randint(1, most)):
            lines += self.statement(indent, depth)
        del self.scalars[scalars:], self.objects[objects:]
        return lines

    def statement(self, indent, depth):
        """a statement's lines, after those of the calls it needs"""
        outer, self.before = self.before, []
        lines = self.one(indent, depth)
        lines, self.before = [indent + x for x in self.before] + lines, outer
        return lines

    def one(self, indent, depth):
        r = self.r
        k = r.randrange(20)
        if k <= 3:
            return self.declare(indent)
        if k == 4:
            t, v, n = r.choice(SCALARS), self.value(), self.name("v")
            self.scalars.append((n, t))
            return ["%s%s %s = (%s)%s;" % (indent, t, n, t, v)]
        if k <= 9:
            places = [("%s.%s" % (n, f), u) for n, t, _ in self.objects if n not in self.fixed for f, u in FIELDS[t]]
            places += [x for x in self.scalars if x[0] not in self.fixed]
            if places:
                n, t = r.choice(places)
                return ["%s%s = (%s)%s;" % (indent, n, t, self.value())]
        if k == 10:
            t = r.choice("ABCDEU")
            if self.plain(t):
                return ["%s%s = %s;" % (indent, r.choice(self.plain(t)), self.whole(t))]
        if k == 11 and self.plain("A"):
            return ["%sif (%s) poke(&%s.a, %s);" % (indent, self.condition(), r.choice(self.plain("A")), self.value(1))]
        if k == 12 and self.plain("D"):
            return ["%spoke4(&%s.v[%s %% 3], %s);" % (indent, r.choice(self.plain("D")), self.value(2), self.value(1))]
        if k == 13:
            t, n = r.choice(SCALARS[:5]), self.name("v")
            call = "__builtin_%s_overflow((%s)%s, (%s)%s, &%s)" % (
                r.choice(["add", "sub", "mul"]), r.choice(SCALARS[:4]), self.value(1), r.choice(SCALARS[:4]),
                self.value(1), n)
            self.scalars.append((n, t))
            return ["%s%s %s; h += (u64)%s;" % (indent, t, n, call)]
        if k == 14 and self.k:
            j = r.randrange(self.k)
            t, call = self.signatures[j][0], self.call(j)
            if t not in FIELDS:
                return ["%s{ u64 t = (u64)%s; h = MIX(h, t); }" % (indent, call)]
            n = self.name("o")
            self.objects.append((n, t, False))
            return ["%s%s %s = %s;" % (indent, c_type(t), n, call)]
        if k == 15:
            return ["%sh = MIX(h, far(%s));" % (indent, self.value(1))]
        if k == 16:
            copied = [(n, t) for n, t, volatile in self.objects if not volatile]
            if copied:
                n, t = r.choice(copied)
                return ["%s{ %s t; memcpy(&t, &%s, sizeof t); %s }"
                        % (indent, c_type(t), n, " ".join("h = MIX(h, t.%s);" % f for f, _ in FIELDS[t]))]
        if depth > 2:
            return [indent + "h += 3;"]
        if k == 17:
            return [indent + "if %s {" % self.condition()] + self.block(indent + "  ", depth + 1, 4) + [indent + "}"]
        if k == 18:
            return ([indent + "if %s {" % self.condition()] + self.block(indent + "  ", depth + 1, 4)
                    + [indent + "} else {"] + self.block(indent + "  ", depth + 1, 3) + [indent + "}"])
        i = self.name("it")
        return ([indent + "for (int %s = 0; %s < %d; %s++) {" % (i, i, r.randint(1, 6), i)]
                + self.block(indent + "  ", depth + 1, 4) + [indent + "}"])

    def body(self, jumps):
        lines = []
        for _ in range(self.r.randint(3, 12)):
            lines += self.statement("  ", 0)
        if jumps:
            # what stands before the setjmp does not change after it: C keeps its value over the longjmp
            self.fixed = {n for n, _ in self.scalars} | {n for n, _, _ in self.objects}
            to = self.value(1)
            lines, self.before = lines + ["  " + x for x in self.before], []
            lines.append("  volatile u64 kept = h; switch (setjmp(JB)) { case 0: leap(%s); kept += 1; break;"
                         " case 2: kept += 9; break; default: kept ^= 21; } h = kept;" % to)
            for _ in range(self.r.randint(1, 4)):
                lines += self.statement("  ", 1)
        return lines + ["  h = MIX(h, %s);" % n for n in self.readable()]


def argument(t, j):
    """main's argument J, of type T"""
    g = "G[(i + %d) & 15]" % j
    if t not in FIELDS:
        return "(%s)%s" % (t, g)
    first = {"U": g, "C": "{%s, (i64)%s}, 7, (i16)%s" % (g, g, g), "D": "(u32)%s, {1, 2, (u32)%s}" % (g, g)}
    return "(%s){%s}" % (c_type(t), first.get(t) or ", ".join("(%s)%s" % (u, g) for _, u in FIELDS[t]))


def program(seed):
    r = random.Random(seed)
    # each function: its result, its arguments, whether it stays a call, whether it has a setjmp
    signatures = [(r.choice(list("AABCDEU") + SCALARS[:4]),
                   [r.choice(list("AABCDEU") + SCALARS[:4] * 2) for _ in range(r.randint(1, 5))],
                   r.random() < .5, r.random() < .25) for _ in range(r.randint(4, 7))]
    text = [HEAD]
    for k, (result, arguments, call, jumps) in enumerate(signatures):
        f = Function(r, signatures, k)
        for j, t in enumerate(arguments):
            if t in FIELDS:
                f.objects.append(("a%d" % j, t, False))
            else:
                f.scalars.append(("a%d" % j, t))
        text.append("static %s%s\nf%d(%s)\n{\n  u64 h = %d;"
                    % ("NOINLINE " if call else "inline ", c_type(result), k,
                       ", ".join("%s a%d" % (c_type(t), j) for j, t in enumerate(arguments)), k))
        text += f.body(call and jumps)
        back = f.whole(result) if result in FIELDS else "(%s)%s" % (result, f.value())
        text += ["  G[%d] ^= h;" % k] + ["  " + x for x in f.before] + ["  return %s;\n}\n" % back]
    text.append("int\nmain(void)\n{\n  u64 h = 1;\n"
                "  for (int i = 0; i < 16; i++) G[i] = (u64)i * 0x123456789abcdefull;")
    for k, (result, arguments, _, _) in enumerate(signatures):
        fields = ["v." + f for f, _ in FIELDS[result]] if result in FIELDS else ["v"]
        text.append("  for (int i = 0; i < 30; i++) { %s v = f%d(%s); %s h = MIX(h, G[%d]); }\n"
                    "  printf(\"f%d %%016llx\\n\", h);"
                    % (c_type(result), k, ", ".join(argument(t, j) for j, t in enumerate(arguments)),
                       " ".join("h = MIX(h, %s);" % n for n in fields), k, k))
    text.append("  for (int i = 0; i < 16; i++) h = MIX(h, G[i]);\n  printf(\"end %016llx\\n\", h);\n  return 0;\n}\n")
    return "\n".join(text)


randrun.main("randstruct", program)
