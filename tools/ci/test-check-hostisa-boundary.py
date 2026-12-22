#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Unit tests for tools/ci/check-hostisa-boundary.py (test ci_check_hostisa_boundary)."""
import importlib.util
import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.dont_write_bytecode = True
CHECK_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'check-hostisa-boundary.py')
ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location('check_hostisa_boundary', CHECK_PATH)
checker = importlib.util.module_from_spec(spec)
spec.loader.exec_module(checker)

WAIT_MTL = (
    '(in-package :isa.mtl)\n'
    '(defapicall :mtl "presentDrawable:atTime:" :kind :issue :reads (drawable) :writes (queue) :gives shown)\n'
    '(defapicall :mtl "commit" :kind :issue :writes (queue) :gives done)\n'
    '(defapicall :mtl "waitUntilCompleted" :kind :wait :takes done :on :fence)\n'
)

MTL_HOSTISA = (
    '(in-package :isel)\n'
    '(defhostisa metal\n'
    '  :api :mtl\n'
    '  :row ("XSPE_GPU" "mtl"))\n'
    '(defhostcmd metal next-drawable :kind :sync :on :display :writes (layer) :gives drawable)\n'
    '(defhostcmd metal presented-handler :kind :wait :takes shown :on :vblank)\n'
)

fails = []


def check(name, cond, detail=''):
    if not cond:
        fails.append(f'{name}: {detail}')


def write_tree(root: Path, files: dict[str, str]):
    for rel, content in files.items():
        p = root / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(content, encoding='utf-8')


def make_tree(files):
    td = tempfile.TemporaryDirectory()
    root = Path(td.name)
    write_tree(root, files)
    return td, root


def main():
    # 1. Clean host-only commands under a guest API's :api pass; comments and strings are ignored.
    td, root = make_tree({
        'src/isa/mtl/wait.lisp': WAIT_MTL,
        'src/hostisa/gpu/mtl.lisp': (
            MTL_HOSTISA
            + ';; (defhostcmd metal commit :kind :issue :writes (queue))\n'
            + '(defparameter *note* "(defhostcmd metal commit :kind :issue :writes (queue))")\n'
        ),
    })
    errs = checker.check_tree(root, legacy=())
    check('clean_host_only_passes', errs == [], f'got {errs}')
    td.cleanup()

    # 2. The #3056 src/hostisa/gpu/mtl.lisp duplicates (commit, presentDrawable:atTime:) fail with no baseline.
    td, root = make_tree({
        'src/isa/mtl/wait.lisp': WAIT_MTL,
        'src/hostisa/gpu/mtl.lisp': (
            MTL_HOSTISA
            + '(defhostcmd metal commit :kind :issue :writes (queue))\n'
            + '(defhostcmd metal |presentDrawable:atTime:| :kind :issue :reads (drawable))\n'
        ),
    })
    errs = checker.check_tree(root, legacy=())
    check('metal_commit_duplicate', any('mtl.lisp:7' in e and "'commit'" in e for e in errs), f'got {errs}')
    check(
        'metal_presentdrawable_duplicate',
        any("'presentdrawable:attime:'" in e and 'src/isa/mtl/wait.lisp:2' in e for e in errs),
        f'got {errs}',
    )
    check('metal_duplicate_count', len(errs) == 2, f'got {errs}')
    td.cleanup()

    # 3. Baseline entries allow listed duplicates once, but any added duplicate still fails.
    sample_legacy = frozenset({
        ('src/hostisa/gpu/mtl.lisp', 'mtl', 'commit'),
        ('src/hostisa/gpu/mtl.lisp', 'mtl', 'presentdrawable:attime:'),
    })
    td, root = make_tree({
        'src/isa/mtl/wait.lisp': WAIT_MTL,
        'src/hostisa/gpu/mtl.lisp': (
            MTL_HOSTISA
            + '(defhostcmd metal commit :kind :issue :writes (queue))\n'
            + '(defhostcmd metal |presentDrawable:atTime:| :kind :issue :reads (drawable))\n'
        ),
    })
    errs = checker.check_tree(root, legacy=sample_legacy)
    check('legacy_baseline_passes', errs == [], f'got {errs}')
    with (root / 'src/hostisa/gpu/mtl.lisp').open('a', encoding='utf-8') as fh:
        fh.write('(defhostcmd metal waitUntilCompleted :kind :wait :on :fence)\n')
    errs = checker.check_tree(root, legacy=sample_legacy)
    check(
        'new_duplicate_in_baseline_file_fails',
        len(errs) == 1 and "'waituntilcompleted'" in errs[0] and 'mtl.lisp:9' in errs[0],
        f'got {errs}',
    )
    done = subprocess.run(
        [sys.executable, '-B', CHECK_PATH, '--root', str(root)],
        capture_output=True,
        text=True,
        timeout=30,
    )
    check(
        'cli_fail_rc',
        done.returncode == 1 and 'duplicates guest API command' in done.stdout,
        f'rc={done.returncode} out={done.stdout!r}',
    )
    with (root / 'src/hostisa/gpu/mtl.lisp').open('a', encoding='utf-8') as fh:
        fh.write('(defhostcmd metal commit :kind :issue :writes (queue))\n')
    errs = checker.check_tree(root, legacy=sample_legacy)
    check(
        'second_legacy_command_copy_fails',
        any("mtl.lisp:10" in e and "'commit'" in e for e in errs),
        f'got {errs}',
    )
    td.cleanup()

    # 4. Stale legacy entries fail until the cleanup removes them from the allowlist.
    td, root = make_tree({
        'src/isa/mtl/wait.lisp': WAIT_MTL,
        'src/hostisa/gpu/mtl.lisp': MTL_HOSTISA,
    })
    errs = checker.check_tree(root, legacy=sample_legacy)
    check(
        'stale_legacy_entries',
        len(errs) == 2 and all('stale LEGACY_DUPLICATES entry' in e for e in errs),
        f'got {errs}',
    )
    td.cleanup()

    # 5. A host-only ISA with a command name that a guest ISA also uses is allowed (different API).
    td, root = make_tree({
        'src/isa/mtl/wait.lisp': WAIT_MTL,
        'src/hostisa/window/wayland_raw.lisp': (
            '(in-package :isel)\n'
            '(defhostisa wayland-raw :row ("XSPE_WINDOW_HOST" "wayland_raw"))\n'
            '(defhostcmd wayland-raw commit :kind :sync)\n'
        ),
    })
    errs = checker.check_tree(root, legacy=())
    check('other_api_command_passes', errs == [], f'got {errs}')
    td.cleanup()

    # 6. A wrapper macro command in wait.lisp (DEFKGSLSCALL/DEFVKWAIT) still counts as a guest description.
    td, root = make_tree({
        'src/isa/vk/wait.lisp': (
            '(in-package :isa.vk)\n'
            '(defmacro defvkwait (command &rest props) `(defapicall :vk ,command ,@props))\n'
            '(defvkwait "vkQueueSubmit" :kind :issue)\n'
        ),
        'src/hostisa/gpu/vk.lisp': (
            '(in-package :isel)\n'
            '(defhostisa vulkan :api :vk :row ("XSPE_GPU" "vk"))\n'
            '(defhostcmd vulkan vkQueueSubmit :kind :issue)\n'
        ),
    })
    errs = checker.check_tree(root, legacy=())
    check('wrapper_macro_duplicate', any("'vkqueuesubmit'" in e for e in errs), f'got {errs}')
    td.cleanup()

    # 7. Nested DEFHOSTCMD forms and uninterned names still count.
    td, root = make_tree({
        'src/isa/mtl/wait.lisp': WAIT_MTL,
        'src/hostisa/gpu/mtl.lisp': (
            '(in-package :isel)\n'
            '(defhostisa metal :api :mtl)\n'
            '(progn (defhostcmd metal #:commit :kind :issue))\n'
        ),
    })
    errs = checker.check_tree(root, legacy=())
    check('nested_uninterned_duplicate', any("'commit'" in e and 'mtl.lisp:3' in e for e in errs), f'got {errs}')
    td.cleanup()

    # 8. The repository tree passes with its checked-in legacy baseline.
    errs = checker.check_tree(ROOT)
    check('repository_passes', errs == [], f'got {errs}')
    done = subprocess.run(
        [sys.executable, '-B', CHECK_PATH],
        capture_output=True,
        text=True,
        timeout=30,
    )
    check('cli_repository_rc', done.returncode == 0 and 'OK:' in done.stdout, f'rc={done.returncode} out={done.stdout!r}')

    if fails:
        for msg in fails:
            print('FAIL:', msg)
        return 1
    print('OK')
    return 0


if __name__ == '__main__':
    sys.exit(main())
