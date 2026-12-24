#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""plan-compare.py NEW OLD [--names N]: what the plan searches of a change found, against those before it.

NEW and OLD are folders of plan sets, a set a folder with a planfiles/ in it (what a run of xspe-ci's plans.yml keeps for each
kit, try-KIT-CPU). A plan file with other bytes may hold the same plans: lists shared otherwise, ' or QUOTE, conditions in
another order or twice. What still differs is counted by instruction and by the conditions of its variants:

  cheaper, dearer   the same conditions at another price
  new, gone         conditions that only NEW or only OLD has
  lost              an instruction without a plan now, or with conditions gone and none new

Prints a table in Markdown and the first N names of each kind. A file that is no list of an instruction set's plans (tiles, a
translator's own) is said to differ and is not priced; so is a set that only one side has. Exit 0 when nothing is dearer or
lost, 1 when something is, 2 when there is nothing to compare or a file cannot be read."""
import argparse
import collections
import multiprocessing
import os
import re
import sys

sys.setrecursionlimit(1000000)
TOKEN = re.compile(r'\s*(?:(;[^\n]*)|(#\d+=)|(#\d+#)|("(?:[^"\\]|\\.)*")|([()\'])|([^\s()"\';]+))')
QUOTE = 'COMMON-LISP:QUOTE'
KINDS = ('cheaper', 'dearer', 'new', 'gone', 'lost')


def read(text, made):
    """the forms of a plan file as tuples, equal ones one object (MADE keeps them); a shared tail is part of its list"""
    labels, stack, pending, at = {}, [[]], [None], 0

    def put(x):
        while True:
            if pending[-1] is not None:
                labels[pending[-1]], pending[-1] = x, None
            stack[-1].append(x)
            if stack[-1][0] is not None:
                return
            stack.pop()        # a quote has what it quotes
            pending.pop()
            x = made.setdefault((QUOTE, x), (QUOTE, x))
    while True:
        m = TOKEN.match(text, at)
        if not m:
            break
        at = m.end()
        comment, label, ref, string, mark, atom = m.groups()
        if comment:
            continue
        if label:
            pending[-1] = label[1:-1]
        elif ref:
            put(labels[ref[1:-1]])
        elif mark == ')':
            if len(stack) == 1:
                raise ValueError('a list ends that never began')
            t = tuple(stack.pop())
            pending.pop()
            if len(t) > 2 and t[-2] == '.' and isinstance(t[-1], tuple):
                t = t[:-2] + t[-1]
            put(made.setdefault(t, t))
        elif mark:
            stack.append([None] if mark == "'" else [])
            pending.append(None)
        else:
            put(string or atom)
    if len(stack) != 1 or text[at:].strip():
        raise ValueError('the file ends within a list')
    return stack[0]


def words(x):
    return x if isinstance(x, str) else '(' + ' '.join(map(words, x)) + ')'


def plans(forms):
    """{(name, guest): {conditions: price}} of a file that sets an instruction set's plans, (let ((p '(PLANS . NOTES))) ...);
    None for another file. The price is the least of the variants with the same conditions"""
    out = None
    for f in forms:
        if not (isinstance(f, tuple) and len(f) > 1 and str(f[0]).lower() == 'let' and isinstance(f[1], tuple) and f[1]
                and isinstance(f[1][0], tuple) and f[1][0][0] == 'p' and f[1][0][1][0] == QUOTE):
            continue
        value = f[1][0][1][1]
        out = {} if out is None else out
        for entry in value[0] if isinstance(value, tuple) and value and isinstance(value[0], tuple) else ():
            name, rest = entry[0], entry[1:]
            guest = rest[0] if rest and isinstance(rest[0], str) else ''
            for v in rest[1:] if guest else rest:
                if not (isinstance(v, tuple) and len(v) > 1 and isinstance(v[0], str) and v[0].isdigit()):
                    raise ValueError('%s has a variant without a price: %s' % (name, words(v)[:80]))
                key = frozenset(map(words, v[1])) if isinstance(v[1], tuple) else frozenset()
                here = out.setdefault((name, guest), {})
                here[key] = min(int(v[0]), here.get(key, 1 << 62))
    return out


def differences(new, old):
    """{kind: [text]} between two PLANS"""
    d = collections.defaultdict(list)
    for i in sorted(set(new) | set(old)):
        a, b, name = new.get(i, {}), old.get(i, {}), i[0].split(':')[-1].lower() + (' (%s)' % i[1].split(':')[-1].lower() if i[1] else '')
        both = [k for k in a if k in b]
        up = sorted(((a[k] - b[k], b[k], a[k]) for k in both if a[k] > b[k]), reverse=True)
        down = [k for k in both if a[k] < b[k]]
        only_new, only_old = [k for k in a if k not in b], [k for k in b if k not in a]
        if up:
            d['dearer'].append('%s %d to %d%s' % (name, up[0][1], up[0][2], ', %d variants' % len(up) if len(up) > 1 else ''))
        if down:
            d['cheaper'].append(name)
        if only_new:
            d['new'].append(name)
        if only_old:
            d['gone'].append(name)
            if not only_new:
                d['lost'].append(name if not a else '%s, %d of %d variants' % (name, len(only_old), len(b)))
    return d


def compare(job):
    """(set, file, what became of it, its differences)"""
    new, old, name, file = job
    p, q = (os.path.join(x, name, 'planfiles', file) for x in (new, old))
    if not os.path.isfile(p) or not os.path.isfile(q):
        return name, file, 'only in %s' % ('OLD' if os.path.isfile(q) else 'NEW'), {}
    a, b = open(p, encoding='utf-8').read(), open(q, encoding='utf-8').read()
    if a == b:
        return name, file, 'same bytes', {}
    made = {}
    try:
        x, y = read(a, made), read(b, made)
        if x == y:
            return name, file, 'same plans', {}
        x, y = plans(x), plans(y)
        if x is None or y is None:
            return name, file, 'not priced', {}
        d = differences(x, y)
    except ValueError as e:
        return name, file, 'unreadable', {'why': str(e)}    # an exit here would leave the pool waiting
    return name, file, 'differs' if d else 'same plans', dict(d)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0], epilog='Exit 0, 1 or 2: see the top of this file')
    ap.add_argument('new')
    ap.add_argument('old')
    ap.add_argument('--names', type=int, default=12, help='how many names of each kind (default 12)')
    a = ap.parse_args()
    sets = [{s for s in os.listdir(x) if os.path.isdir(os.path.join(x, s, 'planfiles'))} if os.path.isdir(x) else set() for x in (a.new, a.old)]
    both = sorted(sets[0] & sets[1])
    if not both:
        print('plan-compare.py: %s (%d sets) and %s (%d sets) have no set in common' % (a.new, len(sets[0]), a.old, len(sets[1])), file=sys.stderr)
        return 2
    jobs = [(a.new, a.old, s, f) for s in both
            for f in sorted(set(os.listdir(os.path.join(a.new, s, 'planfiles'))) | set(os.listdir(os.path.join(a.old, s, 'planfiles'))))]
    with multiprocessing.Pool(min(8, os.cpu_count() or 1)) as pool:
        done = pool.map(compare, jobs, 1)
    broken = ['%s in %s: %s' % (f, s, d['why']) for s, f, w, d in done if w == 'unreadable']
    if broken:
        print('plan-compare.py: %d plan files cannot be read:\n  %s' % (len(broken), '\n  '.join(broken[:a.names])), file=sys.stderr)
        return 2
    count = collections.Counter(w for _, _, w, _ in done)
    print('%d sets, %d plan files: %s' % (len(both), len(jobs), ', '.join('%d %s' % (n, w) for w, n in count.most_common())))
    for side, only in (('NEW', sets[0] - sets[1]), ('OLD', sets[1] - sets[0])):
        if only:
            print('\nOnly in %s, not compared: %s' % (side, ' '.join(sorted(only))))
    for what in ('not priced', 'only in NEW', 'only in OLD'):
        files = collections.defaultdict(list)
        for s, f, w, _ in done:
            if w == what:
                files[f].append(s)
        if files:
            print('\n%s: %s' % (what.capitalize(), ', '.join('`%s` in %d sets' % (f, len(s)) for f, s in sorted(files.items()))))
    rows, names = {}, collections.defaultdict(lambda: collections.defaultdict(set))
    for s, f, w, d in done:
        if d:
            r = rows.setdefault(f, collections.Counter())
            r['sets'] += 1
            for k in KINDS:
                r[k] += len(d.get(k, ()))
                for n in d.get(k, ()):
                    names[k][(f, n)].add(s)
    if rows:
        print('\n| plan file | sets | %s |\n|---|%s' % (' | '.join(KINDS), '---:|' * (len(KINDS) + 1)))
        for f, r in sorted(rows.items()):
            print('| `%s` | %s |' % (f, ' | '.join(str(r[k]) for k in ('sets',) + KINDS)))
        print('\nCounted: instructions, in each set for itself.')
    for k in reversed(KINDS):
        if names[k]:
            some = sorted(names[k].items(), key=lambda x: (-len(x[1]), x[0]))
            print('\n**%s**' % k.capitalize())
            for (f, n), s in some[:a.names]:
                print('- `%s`: %s, in %d of %d sets' % (f, n, len(s), len(both)))
            if len(some) > a.names:
                print('- and %d more' % (len(some) - a.names))
    bad = [k for k in ('dearer', 'lost') if names[k]]
    print('\n' + ('Something is %s.' % ' and '.join(bad) if bad else 'Nothing is dearer or lost.'))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
