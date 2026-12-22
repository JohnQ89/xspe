# SPDX-License-Identifier: GPL-3.0-or-later
"""Random C programs of floats, doubles and integers that share registers, with calls of the host's math library and
the loops cbcaot writes as one idiom (tools/cbcaot/idiom.lisp) among them. Each program is xcc's bitcode through
cbcaot, linked with the host's C library, and must print what the build's C compiler makes of it.

  randfloat.py XCC LIBC CBCAOT RUNTIME CC OUT FIRST LAST [CBCAOT OPTIONS]    the seeds FIRST to LAST
  randfloat.py SEED                                                          that program alone, to stdout

No behaviour is undefined: a float goes to an integer after a clamp, and every index is masked. C does not say which
NaN an operation gives, so a NaN's bits are printed as one value and no program reads a NaN's sign."""
import os
import random
import subprocess
import sys

HEAD = """#include <stdio.h>
#include <string.h>
#include <math.h>
typedef unsigned long long u64;
#define NOINLINE __attribute__((noinline))
#define MIX(h, x) (((h) ^ (u64)(x)) * 0x100000001b3ull + ((h) >> 29))
static u64 dbits(double d) { u64 u; if (d != d) return 0x7ff8; memcpy(&u, &d, 8); return u; }
static u64 fbits(float f) { unsigned u; if (f != f) return 0x7fc0; memcpy(&u, &f, 4); return u; }
static double dfrom(u64 u) { double d; memcpy(&d, &u, 8); return d; }
static float ffrom(unsigned u) { float f; memcpy(&f, &u, 4); return f; }
static long long dint(double d) { return d >= -1e15 && d <= 1e15 ? (long long)d : 77; }
static int fint(float f) { return f >= -1e9f && f <= 1e9f ? (int)f : -5; }
static double D[16] = {0.0, -0.0, 1.0, -1.5, 3.25e10, 1e-310, 1.7e308, -2.5, 0.1, 7.0, 1e15, -3e-5, 123456.789, 2.0,
    -1.0, 0.5};
static float F[16] = {0.0f, -0.0f, 1.0f, -1.5f, 3.25e10f, 1e-40f, 3e38f, -2.5f, 0.1f, 7.0f, 1e9f, -3e-5f, 1234.5f,
    2.0f, -1.0f, 0.5f};
static u64 U[16];
static unsigned char B[64], C[64];
static unsigned W[16] = {1, 2, 3, 0x80000000u, 5, 6, 7, 8, 9, 10, 11, 12}, V[16];
static const char text[] = "a text of some forty letters, no more than that";
"""
FLOATS = ("float", "double")
INTEGERS = ("int", "unsigned", "u64", "long long")
TYPES = ("float", "float", "double", "double") + INTEGERS


class Function:
    def __init__(self, rng, index, signatures):
        self.rng, self.index, self.signatures, self.names, self.variables = rng, index, signatures, 0, []

    def name(self):
        self.names += 1
        return "v%d" % self.names

    def variable(self, types):
        found = [n for n, t in self.variables if t in types]
        return self.rng.choice(found) if found else None

    def value(self, t, depth=0):
        """an expression of type T"""
        r = self.rng
        leaf = depth > 2 or r.random() < .2
        below = lambda x: self.value(x, depth + 1)
        if t in FLOATS:
            f = "f" if t == "float" else ""
            if leaf:
                x = self.variable([t])
                if x and r.random() < .7:
                    return x
                if r.random() < .5:
                    return "%s[%s & 15]" % ("F" if f else "D", self.value("unsigned", 3))
                return r.choice(["0.5", "-3.0", "1e-3", "1024.0", "0.0"]) + f
            k = r.randrange(12)
            if k <= 5:
                return "(%s %s %s)" % (below(t), r.choice("+-*/"), below(t))
            if k == 6:
                return "(%s)%s" % (t, below("double" if f else "float"))
            if k == 7:
                return "(%s)%s" % (t, below(r.choice(INTEGERS)))
            if k == 8:
                return "(%s ? %s : %s)" % (self.test(depth + 1), below(t), below(t))
            if k == 9:
                return "-(%s)" % self.value(t, 3)
            if k == 10:
                host = r.choice(["sqrt", "floor", "floor", "ceil", "fabs", "trunc", "fmod"])
                return "%s%s(%s%s)" % (host, f, below(t), ", " + below(t) if host == "fmod" else "")
            return "ffrom((unsigned)%s)" % below("unsigned") if f else "dfrom(%s)" % below("u64")
        if leaf:
            x = self.variable(INTEGERS)
            return "(%s)%s" % (t, x if x and r.random() < .7 else
                               r.choice(["1", "255", "65537", "0x7fffffff", "0x3f800000", "12345678901ull"]))
        k = r.randrange(10)
        if k <= 3:
            return "(%s)((u64)%s %s (u64)%s)" % (t, below(t), r.choice("+-*^|&"), below(t))
        if k == 4:
            return "(%s)(%s %s (%s | 1))" % (t, below("unsigned"), r.choice("/%"), below("unsigned"))
        source, how = r.choice([("float", "fint"), ("double", "dint"), ("float", "fbits"), ("double", "dbits")])
        return "(%s)%s(%s)" % (t, how, below(source)) if k <= 8 else "(%s)%s" % (t, self.test(depth + 1))

    def test(self, depth=0):
        t = self.rng.choice(["float", "double", "int", "u64"])
        return "(%s %s %s)" % (self.value(t, depth + 1), self.rng.choice(["<", "<=", ">", ">=", "==", "!="]),
                               self.value(t, depth + 1))

    def idiom(self):
        """one of the loops idiom.lisp knows, over B and C"""
        r, n, count = self.rng, self.name(), "(u64)(%s %% 41)" % self.value("unsigned", 3)
        to, source = r.choice([("C", "B"), ("(C + 3)", "(B + 9)"), ("C", "(C + 1)")])
        see = "h += C[%d] + C[40];" % r.randrange(48)
        loop = "for (u64 %s = 0, n = %s; %s < n; %s++) " % (n, count, n, n)
        return r.choice([
            lambda: "%s%s[%s] = %s[%s]; %s" % (loop, to, n, source, n, see),
            lambda: "%s%s[%s] = %d; %s" % (loop, to, n, r.randrange(256), see),
            lambda: "{ unsigned char *d = %s; const unsigned char *s = %s; u64 n = %s; while (n--) *d++ = *s++; %s }"
                    % (to, source, count, see),
            lambda: "{ unsigned char *d = %s; u64 n = %s; while (n--) *d++ = %d; %s }"
                    % (to, count, r.randrange(256), see),
            lambda: "{ u64 i = %d; while (text[i]) i++; h = MIX(h, i); }" % r.randrange(20),
            lambda: "{ const char *s = text + %d; while (*s) s++; h = MIX(h, s - text); }" % r.randrange(20),
            lambda: "{ u64 i, n = %s; for (i = 0; i < n; i++) if (B[i] == %d) break; h = MIX(h, i); }"
                    % (count, r.randrange(256)),
            lambda: "{ u64 t = h; for (u64 i = 0, n = %s; i < n; i++) t += B[i]; h = MIX(h, t); }" % count,
            lambda: "for (int i = 0; i < %d; i++) V[i] = W[i]; h += V[%d];"
                    % (r.choice([5, 8, 10, 12, 16]), r.randrange(16))])()

    def mixed(self, name, t):
        return "h = MIX(h, %s);" % ({"float": "fbits(%s)", "double": "dbits(%s)"}.get(t, "%s") % name)

    def declared(self, t, value):
        name = self.name()
        self.variables.append((name, t))
        return "%s %s = %s;" % (t, name, value)

    def statement(self, indent, depth):
        r, k = self.rng, self.rng.randrange(17)
        if k <= 3 or not self.variables:
            t = r.choice(TYPES)
            return [indent + self.declared(t, self.value(t))]
        if k <= 6:
            name, t = r.choice(self.variables)
            return ["%s%s = %s;" % (indent, name, self.value(t))]
        if k == 7:
            return [indent + self.mixed(*r.choice(self.variables))]
        if k == 8:
            array, t = r.choice([("F", "float"), ("D", "double"), ("U", "u64")])
            return ["%s%s[%s & 15] = %s;" % (indent, array, self.value("unsigned", 3), self.value(t))]
        if k == 9:                      # the bytes of a value, one written over, read as a float; never a NaN's
            t = r.choice(["float", "double", "unsigned", "u64"])
            line, name = self.declared(t, self.value(t)), self.variables[-1][0]
            return [indent + line + (" if (%s != %s) %s = 0;" % (name, name, name) if t in FLOATS else ""),
                    "%smemcpy(B + %d, &%s, sizeof %s); B[%d] = %d;"
                    % (indent, r.randrange(48), name, name, r.randrange(64), r.randrange(256)),
                    "%s{ float q; memcpy(&q, B + %d, 4); h = MIX(h, fbits(q)); }" % (indent, r.randrange(56))]
        if k == 10 and self.index:
            callee = r.randrange(self.index)
            result, arguments = self.signatures[callee]
            given = ", ".join(self.value(t, 2) for t in arguments)
            return [indent + self.declared(result, "f%d(%s)" % (callee, given))]
        if k >= 13:
            return [indent + self.idiom()]
        if depth > 2:
            return [indent + "h += 3;"]
        i, known = self.name(), len(self.variables)
        head = "if (%s) {" % self.test() if k == 11 else \
            "for (int %s = 0; %s < %d; %s++) {" % (i, i, r.randint(2, 9), i)
        lines = [indent + head]
        for _ in range(r.randint(1, 4)):
            lines += self.statement(indent + "\t", depth + 1)
        del self.variables[known:]
        return lines + [indent + "}"]

    def text(self):
        result, arguments = self.signatures[self.index]
        self.variables = [("a%d" % i, t) for i, t in enumerate(arguments)]
        lines = ["static NOINLINE %s" % result,
                 "f%d(%s)" % (self.index, ", ".join("%s %s" % (t, n) for n, t in self.variables)),
                 "{", "\tu64 h = %d;" % self.index]
        for _ in range(self.rng.randint(6, 14)):
            lines += self.statement("\t", 0)
        lines += ["\t" + self.mixed(*v) for v in self.variables]
        return lines + ["\tU[%d] = h;" % self.index, "\treturn %s;" % self.value(result), "}", ""]


def program(seed):
    rng = random.Random(seed)
    signatures = [(rng.choice(TYPES), [rng.choice(TYPES) for _ in range(rng.randint(1, 6))])
                  for _ in range(rng.randint(4, 7))]
    lines = [HEAD]
    for k in range(len(signatures)):
        lines += Function(rng, k, signatures).text()
    lines += ["int", "main(void)", "{", "\tu64 h = 1;", "\tfor (int i = 0; i < 16; i++)",
              "\t\tU[i] = (u64)i * 0x123456789abcdefull;", "\tfor (int i = 0; i < 64; i++)", "\t\tB[i] = i * 5;"]
    for k, (result, arguments) in enumerate(signatures):
        given = ", ".join({"float": "F[(i + %d) & 15]", "double": "D[(i * 3 + %d) & 15]"}
                          .get(t, "(" + t + ")U[(i + %d) & 15]") % j for j, t in enumerate(arguments))
        lines += ["\tfor (int i = 0; i < 40; i++) {", "\t\t%s v = f%d(%s);" % (result, k, given),
                  "\t\t" + Function(rng, k, signatures).mixed("v", result), "\t\th = MIX(h, U[%d]);" % k, "\t}",
                  '\tprintf("f%d %%016llx\\n", h);' % k]
    return "\n".join(lines + ["\tfor (int i = 0; i < 16; i++) {", "\t\th = MIX(h, fbits(F[i]));",
                              "\t\th = MIX(h, dbits(D[i]));", "\t\th = MIX(h, U[i]);", "\t}",
                              '\tprintf("end %016llx\\n", h);', "\treturn 0;", "}", ""])


def run(*command, **more):
    p = subprocess.run(command, stderr=subprocess.PIPE, timeout=120, **more)
    if p.returncode:
        sys.exit("%s: %d\n%s" % (" ".join(command), p.returncode, p.stderr.decode()[-2000:]))
    return p.stdout


def main():
    if len(sys.argv) == 2:
        print(program(int(sys.argv[1])), end="")
        return
    xcc, libc, cbcaot, runtime, cc, out = sys.argv[1:7]
    first, last, options = int(sys.argv[7]), int(sys.argv[8]), sys.argv[9:]
    os.makedirs(out, exist_ok=True)
    path = lambda name: os.path.join(out, name)
    library = [os.path.join(libc, x) for x in
               ("start.c", "stdio.c", "sys.c", "malloc.c", "string.c", "ctype.c", "stdlib.c")]
    wrong = []
    for seed in range(first, last + 1):
        with open(path("t.c"), "w") as f:
            f.write(program(seed))
        # not optimized: Clang 23.1.6 at -O1 makes (0.0 / v) * w of a v that is 0 to w * 0.0, no NaN
        run(cc, "-w", "-O0", "-fno-builtin", "-ffp-contract=off", path("t.c"), "-o", path("cc"), "-lm")
        want = run(path("cc"), stdout=subprocess.PIPE)
        for level in ("-O0", "-O2"):
            run(xcc, level, "--native", "--exe", path("t.img"), path("t.c"), *library)
            with open(path("t.o"), "wb") as f:
                run(cbcaot, *options, path("t.img"), stdout=f)
            run(cc, path("t.o"), runtime, "-o", path("t"), "-lm", "-lpthread")
            p = subprocess.run([path("t")], stdout=subprocess.PIPE, timeout=120)
            if p.returncode or p.stdout != want:
                differs = [g for g, w in zip(p.stdout.split(b"\n"), want.split(b"\n")) if g != w]
                print("seed %d %s: status %d, first wrong line: %s"
                      % (seed, level, p.returncode, differs[0].decode() if differs else "none"))
                wrong.append(seed)
    if wrong:
        sys.exit("randfloat: %d of %d programs wrong" % (len(set(wrong)), last - first + 1))
    print("randfloat ok: %d programs" % (last - first + 1))


main()
