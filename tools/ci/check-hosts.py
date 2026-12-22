#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""check-hosts.py - a host function has one implementation in a kit: a layer's Lisp body or a resolute's C, not both.

A host layer answers a DEFHOST in Lisp (DEFHOST-BODY and DEFHOST-BODIES, src/hostisa/body.lisp). ctil then makes no call
of the C function of that name, so a C one that is left in the same kit is dead, and the two can differ with nobody told.
This check reads every such form under src/ and every definition CTIL_N(host_...) under tools/ctil/resolute/, and
refuses a C function that a layer answers, unless its resolute is one that the layer takes the place of: REPLACES has a
row for each layer, and cmake/kit.cmake never gives a kit both.

A layer with no row fails, and so does a row with no layer or with a resolute that is not there.

Usage: check-hosts.py [--root DIR]
"""

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RESOLUTES = 'tools/ctil/resolute'

# layer: the resolutes that a kit has in its place
REPLACES = {
    'src/hostisa/gpu/none.lisp': ('vulkan', 'metal'),
}

FORMS_FILE = 'src/hostisa/body.lisp'  # defines the two forms: no layer
C_FILES = ('.c', '.h', '.m', '.inc')
ONE = re.compile(r'\(defhost-body\s+(?:[^\s():]+::?)?([^\s()]+)', re.I)
RULE = re.compile(r'\(defhost-bodies\s+\(([^()]*)\)', re.I)
C_FUNCTION = re.compile(r'CTIL_N\((host_\w+)\)\s*\(')


def lisp_code(text):
    """TEXT without its comments; a string stays"""
    return re.sub(r'("(?:\\.|[^"\\])*")|;[^\n]*|#\|.*?\|#', lambda m: m.group(1) or ' ', text, flags=re.S)


def c_code(text):
    """TEXT without its comments, its lines kept"""
    return re.sub(r'/\*.*?\*/|//[^\n]*', lambda m: '\n' * m.group().count('\n'), text, flags=re.S)


def c_name(name):
    """the C name of the host function NAME, or of a start of one, without the prefix (docs/ctil.md, "The C prefix")"""
    return name.lower().replace('-', '_')


def layers(root):
    """{file: (names, starts of names)} of the layers under src/, as C names"""
    out = {}
    for path in sorted((root / 'src').rglob('*.lisp')):
        text = path.read_text(encoding='utf-8', errors='replace')
        rel = path.relative_to(root).as_posix()
        if '(defhost-bod' not in text.lower() or rel == FORMS_FILE:
            continue
        code = lisp_code(text)
        names = {c_name(n) for n in ONE.findall(code)}
        starts = {c_name(p) for r in RULE.findall(code) for p in re.findall(r'"([^"]+)"', r)}
        if names or starts:
            out[rel] = (names, starts)
    return out


def definitions(root):
    """[(resolute, file:line, name)] of the host functions defined in C"""
    out = []
    base = root / RESOLUTES
    for path in sorted(p for p in base.rglob('*') if p.suffix in C_FILES):
        code = c_code(path.read_text(encoding='utf-8', errors='replace'))
        for m in C_FUNCTION.finditer(code):
            i, depth = m.end(), 1
            while depth and i < len(code):
                depth += {'(': 1, ')': -1}.get(code[i], 0)
                i += 1
            if code[i:].lstrip().startswith('{'):
                line = code.count('\n', 0, m.start()) + 1
                rel = path.relative_to(base)
                out.append((rel.parts[0], f'{RESOLUTES}/{rel.as_posix()}:{line}', m.group(1)))
    return out


def check(root, replaces):
    """what is wrong, a line each"""
    found, bad = layers(root), []
    defined = definitions(root)
    for rel in sorted(set(replaces) - set(found)):
        bad.append(f'check-hosts.py: REPLACES names {rel}, which has no DEFHOST-BODY or DEFHOST-BODIES')
    for rel, (names, starts) in found.items():
        if rel not in replaces:
            bad.append(f'{rel}: a host layer with no row in REPLACES (tools/ci/check-hosts.py): which resolutes does a '
                       'kit have in its place? () is none')
            continue
        for r in replaces[rel]:
            if not (root / RESOLUTES / r).is_dir():
                bad.append(f'check-hosts.py: {rel} replaces {r}, and there is no {RESOLUTES}/{r}')
        for resolute, where, name in defined:
            if resolute not in replaces[rel] and (name in names or name.startswith(tuple(starts))):
                bad.append(f'{where}: {name} is answered by {rel} too: remove the C function or the body')
    return bad


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--root', type=Path, default=ROOT, help='the source tree (default: this one)')
    root = ap.parse_args().root.resolve()
    bad = check(root, REPLACES)
    for line in bad:
        print(line, file=sys.stderr)
    if not bad:
        print(f'check-hosts: {len(REPLACES)} layer(s), no host function with a body and a C function in one kit')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
