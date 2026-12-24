#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""tools/ci/plan-compare.py on small plan sets (test ci_plan_compare): lists shared otherwise, the two ways to write a quote and
conditions twice are no difference; a price, a variant and an instruction lost are named and exit 1. Prints OK, or each case
that differs."""
import os
import subprocess
import sys
import tempfile

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'plan-compare.py')
HEAD = ';;;; toy plans. GENERATED.\n(in-package :isel)\n'


def file(plans, notes='((ISA.T::HALT "no case"))', tiles="'((ISA.X::ADD :OP 1)) "):
    return HEAD + "(let ((p '((%s) . %s))) (setq V (cons (append (car V) (car p)) (cdr p))))\n(setq W (append %sW))\n" % (plans, notes, tiles)


ADD = '(ISA.T::ADD (504 ((= ISA.T::RC 0) (/= ISA.T::RD 0)) (((:GPR ISA.T::RD) :OP ISA.X::ADD :I64 (:I64 :I64))) NIL))'
SUB = '(ISA.T::SUB (252 ((= ISA.T::RC 0)) (((:GPR ISA.T::RD) :LEAF 0)) NIL) (756 ((= ISA.T::RC 1)) (((:GPR ISA.T::RD) :LEAF 1)) NIL))'
BASE = file(ADD + ' ' + SUB)
# the same with labels, a shared tail and a condition that stands twice, in another order
SHARED = file('(ISA.T::ADD . #1=((504 ((/= ISA.T::RD . #2=(0)) (= ISA.T::RC . #2#) (/= ISA.T::RD 0)) (((:GPR . #3=(ISA.T::RD)) '
              ':OP ISA.X::ADD :I64 (:I64 . #4=(:I64)))) NIL))) (ISA.T::SUB (252 ((= ISA.T::RC . #2#)) (((:GPR . #3#) :LEAF . #2#)) NIL) '
              '(756 ((= ISA.T::RC 1)) (((:GPR . #3#) :LEAF 1)) NIL))')
QUOTED = ("(X '0 (Y '(A B)))", "(X . #1=((COMMON-LISP:QUOTE . #2=(0)) (Y (COMMON-LISP:QUOTE (A B)))))")
CASES = [  # what, NEW, OLD, exit, words that must stand in what it prints, words that must not
    ('the same bytes', BASE, BASE, 0, ['1 same bytes', 'Nothing is dearer or lost.'], ['| plan file']),
    ('shared otherwise, a condition twice', SHARED, BASE, 0, ['1 same plans', 'Nothing is dearer or lost.'], ['| plan file']),
    ('a quote written out', file(ADD, QUOTED[1]), file(ADD, QUOTED[0]), 0, ['1 same plans'], ['differs']),
    ('cheaper', BASE.replace('(504 ', '(252 '), BASE, 0, ['**Cheaper**', 'add, in 1 of 1 sets'], ['**Dearer**']),
    ('dearer', BASE.replace('(756 ', '(1008 '), BASE, 1, ['**Dearer**', 'sub 756 to 1008', 'Something is dearer.'], ['**Lost**']),
    ('an instruction lost', file(SUB), BASE, 1, ['**Lost**', 'add, in 1 of 1 sets', 'Something is lost.'], ['**Dearer**']),
    ('a variant lost', file(ADD + ' ' + SUB.replace(' (756 ((= ISA.T::RC 1)) (((:GPR ISA.T::RD) :LEAF 1)) NIL)', '')), BASE, 1,
     ['sub, 1 of 2 variants', 'Something is lost.'], ['**New**']),
    ('cut otherwise', BASE.replace('(= ISA.T::RC 1)', '(/= ISA.T::RC 0)'), BASE, 0, ['**New**', '**Gone**'], ['**Lost**']),
    ('an instruction new', BASE, file(SUB), 0, ['**New**', 'add, in 1 of 1 sets'], ['**Gone**']),
    ('a guest named beside', file(ADD.replace('ISA.T::ADD ', 'ISA.T::ADD ISA.T::T16 ')), file(ADD), 1, ['add (t16)', '**Lost**'], []),
    ('another kind of file', HEAD + '(setq T (quote (1 2)))', HEAD + '(setq T (quote (1 3)))', 0, ['Not priced: `a.lisp`'], ['| plan file']),
    ('a file cut short', BASE[:-20], BASE, 2, ['the file ends within a list'], ['Nothing is dearer']),
]


def run(new, old, name=('s', 's'), files=('a.lisp', 'a.lisp')):
    with tempfile.TemporaryDirectory() as d:
        for side, text, s, f in (('new', new, name[0], files[0]), ('old', old, name[1], files[1])):
            os.makedirs(os.path.join(d, side, s, 'planfiles'))
            with open(os.path.join(d, side, s, 'planfiles', f), 'w', encoding='utf-8') as o:
                o.write(text)
        r = subprocess.run([sys.executable, SCRIPT, os.path.join(d, 'new'), os.path.join(d, 'old')], capture_output=True, text=True, timeout=60)
        return r.returncode, r.stdout + r.stderr


def main():
    wrong = 0
    more = [('no set in common', dict(name=('s', 't')), 2, ['no set in common']),
            ('a file on one side', dict(files=('a.lisp', 'b.lisp')), 0, ['Only in new: `a.lisp`', 'Only in old: `b.lisp`'])]
    for what, got, code, has, hasnot in ([(w, run(n, o), c, h, x) for w, n, o, c, h, x in CASES]
                                         + [(w, run(BASE, BASE, **k), c, h, []) for w, k, c, h in more]):
        bad = ['exit %d, not %d' % (got[0], code)] if got[0] != code else []
        bad += ['no "%s"' % h for h in has if h not in got[1]] + ['"%s"' % h for h in hasnot if h in got[1]]
        if bad:
            wrong += 1
            print('%s: %s\n%s' % (what, '; '.join(bad), got[1]))
    print('%d of %d cases differ' % (wrong, len(CASES) + len(more)) if wrong else 'OK: %d cases' % (len(CASES) + len(more)))
    return 1 if wrong else 0


if __name__ == '__main__':
    sys.exit(main())
