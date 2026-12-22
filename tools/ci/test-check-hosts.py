#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Unit tests for tools/ci/check-hosts.py (test ci_check_hosts)."""

import importlib.util
import sys
import tempfile
from pathlib import Path

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('check_hosts', HERE / 'check-hosts.py')
checker = importlib.util.module_from_spec(spec)
spec.loader.exec_module(checker)

LAYER = '''(in-package :core)
;; (defhost-body host-in-a-comment () 0)
(defhost-bodies ("HOST-GPU") :signed -1 :unsigned 0)
(defhost-body present:host-clock () *clock*)
'''
GPU_C = 'int CTIL_N(host_gpu_open)(int (*f)(void))\n{\n\treturn f();\n}\n'
UNIX_C = '''/* uint64_t CTIL_N(host_clock)(void) { } */
uint64_t CTIL_N(host_clock)(void);
uint64_t CTIL_N(host_clock_real)(void)
{
	return CTIL_N(host_clock)() + 1;
}
'''
ROW = {'src/hostisa/x.lisp': ('gpu',)}
TREE = {'src/hostisa/x.lisp': LAYER, 'tools/ctil/resolute/gpu/gpu.c': GPU_C, 'tools/ctil/resolute/unix/unix.c': UNIX_C}


def said(files, replaces):
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        for rel, text in {**TREE, **files}.items():
            (root / rel).parent.mkdir(parents=True, exist_ok=True)
            (root / rel).write_text(text, encoding='utf-8')
        return checker.check(root, replaces)


def main():
    both = 'uint64_t CTIL_N(host_clock)(void)\n{\n\treturn 0;\n}\n'
    cases = (
        # name, files changed, rows, what each line said must have
        ('clean: declared, called or in a comment is no definition', {}, ROW, ()),
        ('a body by name and C', {'tools/ctil/resolute/unix/unix.c': UNIX_C + both}, ROW,
         ('unix/unix.c:7: host_clock is answered by src/hostisa/x.lisp',)),
        ('a body by the rule and C', {'tools/ctil/resolute/dos/dos.c': GPU_C}, ROW, ('dos/dos.c:1: host_gpu_open',)),
        ('the replaced resolute is not beside it', {}, {'src/hostisa/x.lisp': ()}, ('gpu/gpu.c:1: host_gpu_open',)),
        ('a layer with no row', {}, {}, ('src/hostisa/x.lisp: a host layer with no row',)),
        ('a row with no layer', {}, {**ROW, 'src/hostisa/y.lisp': ()}, ('names src/hostisa/y.lisp',)),
        ('a row with no resolute', {}, {'src/hostisa/x.lisp': ('gpu', 'gone')}, ('no tools/ctil/resolute/gone',)),
    )
    fails = 0
    for name, files, rows, wanted in cases:
        got = said(files, rows)
        if len(got) != len(wanted) or not all(w in g for w, g in zip(wanted, got)):
            print(f'FAIL: {name}: wanted {wanted}, got {got}', file=sys.stderr)
            fails += 1
    print(f'test-check-hosts: {len(cases) - fails}/{len(cases)} passed')
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
