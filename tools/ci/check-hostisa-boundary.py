#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""check-hostisa-boundary.py - reject duplicate guest command descriptions in src/hostisa/.

src/hostisa/README.md reserves src/hostisa/ for host-only APIs that are never guest ISAs, and forbids duplicate
descriptions: an ISA in src/isa/<api>/ annotates its waits in src/isa/<api>/wait.lisp, and a host back end's
file refers to that API with DEFHOSTISA :api :<api>. A DEFHOSTCMD in src/hostisa/ whose command name is also a
DEFAPICALL (or a wrapper call such as DEFVKWAIT or DEFKGSLCALL) in src/isa/<api>/wait.lisp duplicates that guest
ISA's command description.

This check cannot verify that a contributor read a README or policy file. It checks the duplicate-description
rule that src/hostisa/README.md states. LEGACY_DUPLICATES is empty after the PR #3056 Metal duplicates were
removed: any duplicate fails, and any stale legacy entry fails until it is removed.

Usage: check-hostisa-boundary.py [--root DIR]
"""
import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

LEGACY_DUPLICATES = frozenset()

MACRO_FORMS = frozenset({
    'defmacro', 'defun', 'defvar', 'defparameter', 'defconstant', 'defpackage', 'defclass', 'defstruct',
    'defmethod', 'defgeneric', 'defsetf', 'defhostisa', 'defhostcmd', 'defhostcpu', 'defhostframe',
})


def strip_comments(text):
    """Blank Lisp comments (; and nested #| |#) and character literals, keeping strings, bars and line numbers."""
    out = []
    i = 0
    n = len(text)
    in_string = False
    in_bar = False
    block = 0
    while i < n:
        ch = text[i]
        if block > 0:
            if ch == '#' and i + 1 < n and text[i + 1] == '|':
                block += 1
                out.extend((' ', ' '))
                i += 2
            elif ch == '|' and i + 1 < n and text[i + 1] == '#':
                block -= 1
                out.extend((' ', ' '))
                i += 2
            else:
                out.append('\n' if ch == '\n' else ' ')
                i += 1
        elif in_string:
            if ch == '\\' and i + 1 < n:
                out.extend((ch, text[i + 1]))
                i += 2
            else:
                if ch == '"':
                    in_string = False
                out.append(ch)
                i += 1
        elif in_bar:
            out.append(ch)
            if ch == '|':
                in_bar = False
            i += 1
        elif ch == ';':
            while i < n and text[i] != '\n':
                out.append(' ')
                i += 1
        elif ch == '#' and i + 1 < n and text[i + 1] == '|':
            block = 1
            out.extend((' ', ' '))
            i += 2
        elif ch == '#' and i + 1 < n and text[i + 1] == '\\':
            out.extend((' ', ' '))
            i += 2
            if i < n:
                out.append('\n' if text[i] == '\n' else ' ')
                i += 1
        elif ch == '"':
            in_string = True
            out.append(ch)
            i += 1
        elif ch == '|':
            in_bar = True
            out.append(ch)
            i += 1
        else:
            out.append(ch)
            i += 1
    return ''.join(out)


def tokenize(code):
    tokens = []
    i = 0
    n = len(code)
    line = 1
    while i < n:
        ch = code[i]
        if ch == '\n':
            line += 1
            i += 1
        elif ch.isspace():
            i += 1
        elif ch in '()':
            tokens.append((ch, line))
            i += 1
        elif ch == '"':
            j = i + 1
            while j < n:
                if code[j] == '\\':
                    j += 2
                elif code[j] == '"':
                    j += 1
                    break
                else:
                    j += 1
            token = code[i:j]
            tokens.append((token, line))
            line += token.count('\n')
            i = j
        elif ch == '|':
            j = i + 1
            while j < n and code[j] != '|':
                j += 1
            j = min(j + 1, n)
            token = code[i:j]
            tokens.append((token, line))
            line += token.count('\n')
            i = j
        else:
            j = i
            while j < n and not code[j].isspace() and code[j] not in '()':
                if code[j] == '\\' and j + 1 < n:
                    j += 2
                else:
                    j += 1
            tokens.append((code[i:j], line))
            i = j
    return tokens


def parse_forms(tokens):
    root = []
    stack = []
    for token, line in tokens:
        if token == '(':
            node = ('list', line, [])
            if stack:
                stack[-1][2].append(node)
            else:
                root.append(node)
            stack.append(node)
        elif token == ')':
            if stack:
                stack.pop()
        else:
            node = ('atom', token, line)
            if stack:
                stack[-1][2].append(node)
            else:
                root.append(node)
    return root


def form_nodes(form):
    return form[2] if isinstance(form, tuple) and len(form) == 3 and form[0] == 'list' else []


def is_atom(node):
    return isinstance(node, tuple) and len(node) == 3 and node[0] == 'atom'


def node_line(node):
    return node[2] if node[0] == 'atom' else node[1]


def head_token(form):
    nodes = form_nodes(form)
    if nodes and is_atom(nodes[0]):
        return nodes[0][1].lower()
    return ''


def literal(node):
    token = node[1]
    if token.startswith('#:'):
        token = token[2:]
    if len(token) >= 2 and token[0] == '"' and token[-1] == '"':
        return token[1:-1]
    if len(token) >= 2 and token[0] == '|' and token[-1] == '|':
        return token[1:-1]
    return token.lower()


def walk_lists(nodes):
    for node in nodes:
        if not is_atom(node):
            yield node
            yield from walk_lists(form_nodes(node))


def keyword_value(node):
    return literal(node).lower().lstrip(':')


def read_forms(path):
    text = path.read_text(encoding='utf-8', errors='replace')
    return parse_forms(tokenize(strip_comments(text)))


def read_guest_wait_commands(root):
    """{api: {command_lower: (rel, line)}} from src/isa/<api>/wait.lisp."""
    out = {}
    isa_dir = root / 'src' / 'isa'
    if not isa_dir.is_dir():
        return out
    for api_dir in sorted((p for p in isa_dir.iterdir() if p.is_dir()), key=lambda p: p.name):
        wait_path = api_dir / 'wait.lisp'
        if not wait_path.is_file():
            continue
        api = api_dir.name.lower()
        rel = wait_path.relative_to(root).as_posix()
        for form in read_forms(wait_path):
            head = head_token(form)
            nodes = form_nodes(form)
            if head == 'defapicall' and len(nodes) >= 3 and is_atom(nodes[1]) and is_atom(nodes[2]):
                if keyword_value(nodes[1]) == api:
                    cmd = literal(nodes[2]).lower()
                    out.setdefault(api, {}).setdefault(cmd, (rel, node_line(nodes[2])))
            elif (
                head.startswith('def')
                and head not in MACRO_FORMS
                and len(nodes) >= 2
                and is_atom(nodes[1])
                and nodes[1][1].startswith('"')
            ):
                cmd = literal(nodes[1]).lower()
                out.setdefault(api, {}).setdefault(cmd, (rel, node_line(nodes[1])))
    return out


def read_hostisa_forms(root):
    """(hostisa {name: (api, extends)}, [(rel, line, isa, command_lower), ...])."""
    hostisa = {}
    commands = []
    hostisa_dir = root / 'src' / 'hostisa'
    if not hostisa_dir.is_dir():
        return hostisa, commands
    for path in sorted(hostisa_dir.rglob('*.lisp'), key=lambda p: p.parts):
        rel = path.relative_to(root).as_posix()
        for form in walk_lists(read_forms(path)):
            head = head_token(form)
            nodes = form_nodes(form)
            if head == 'defhostisa' and len(nodes) >= 2 and is_atom(nodes[1]):
                name = literal(nodes[1]).lower()
                api = None
                extends = None
                for k in range(2, len(nodes) - 1):
                    if not is_atom(nodes[k]):
                        continue
                    prop = nodes[k][1].lower()
                    if not is_atom(nodes[k + 1]):
                        continue
                    if prop == ':api':
                        api = keyword_value(nodes[k + 1])
                    elif prop == ':extends':
                        extends = literal(nodes[k + 1]).lower()
                hostisa[name] = (api, extends)
            elif head == 'defhostcmd' and len(nodes) >= 3 and is_atom(nodes[1]) and is_atom(nodes[2]):
                commands.append(
                    (rel, node_line(nodes[2]), literal(nodes[1]).lower(), literal(nodes[2]).lower())
                )
    return hostisa, commands


def resolve_api(name, hostisa, seen=None):
    seen = set() if seen is None else seen
    if name in seen:
        return name
    seen.add(name)
    api, extends = hostisa.get(name, (None, None))
    if api:
        return api
    if extends:
        return resolve_api(extends, hostisa, seen)
    return name


def check_tree(root, legacy=LEGACY_DUPLICATES):
    root = Path(root)
    legacy = frozenset(legacy)
    guest = read_guest_wait_commands(root)
    hostisa, commands = read_hostisa_forms(root)
    errors = []
    found_legacy = set()
    for rel, line, isa, cmd in commands:
        api = resolve_api(isa, hostisa)
        declared = guest.get(api, {}).get(cmd)
        if declared is None:
            continue
        key = (rel, api, cmd)
        if key in legacy and key not in found_legacy:
            found_legacy.add(key)
            continue
        wait_rel, wait_line = declared
        errors.append(
            f'{rel}:{line}: defhostcmd {isa} {cmd!r} duplicates guest API command of :{api} declared at '
            f'{wait_rel}:{wait_line}; src/hostisa/ is strictly host-only: refer to src/isa/{api}/wait.lisp '
            'and remove the duplicate description'
        )
    for rel, api, cmd in sorted(legacy - found_legacy):
        errors.append(
            f'{rel}:1: stale LEGACY_DUPLICATES entry for {cmd!r} of :{api}; remove the entry after deleting '
            'the duplicate from src/hostisa/'
        )
    return errors


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--root', type=Path, default=ROOT, help='repository root (default: this checkout)')
    args = parser.parse_args(argv)
    errors = check_tree(args.root.resolve())
    if errors:
        for err in errors:
            print(err)
        return 1
    print('OK: hostisa boundary checks passed')
    return 0


if __name__ == '__main__':
    sys.exit(main())
