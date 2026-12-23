#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Unit tests for tools/dist/publish.py (test ci_dist_publish), with a gh that only writes down its arguments."""

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

PUBLISH = Path(__file__).resolve().parent.parent / 'dist' / 'publish.py'
OLD, NEW = '1' * 40, '2' * 40
GH = '''#!/bin/sh
echo "$*" >>"$GH_LOG"
case "$1 $2" in
"release view") case $3 in edge|nightly) cat "$GH_RELEASE" ;; *) exit 1 ;; esac ;;
"release list") echo '[]' ;;
"release edit"|"release create")
	while [ $# -gt 0 ]; do [ "$1" != --notes-file ] || cat "$2" >"$GH_NOTES"; shift; done ;;
esac
'''


def archive(sha, target):
    return f'xspe-{sha[:9]}-{target}.tar.gz'


def publish(channel, built, *args):
    """The exit status, gh's calls and the notes of one publish.py after a release of OLD with three targets."""
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        (tmp / 'bin').mkdir()
        (tmp / 'bin/gh').write_text(GH)
        (tmp / 'bin/gh').chmod(0o755)
        (tmp / 'in').mkdir()
        for target in built:
            (tmp / 'in' / archive(NEW, target)).write_text(target)
        assets = [archive(OLD, t) for t in ('linux-x86_64', 'macos-arm64', 'windows-x86_64')] + ['SHA256SUMS.txt']
        (tmp / 'release').write_text(json.dumps({'targetCommitish': OLD, 'assets': [{'name': a} for a in assets]}))
        env = dict(os.environ, PATH=f'{tmp}/bin:{os.environ["PATH"]}', GH_LOG=f'{tmp}/log', GH_NOTES=f'{tmp}/notes',
                   GH_RELEASE=f'{tmp}/release')
        p = subprocess.run([sys.executable, PUBLISH, '--repo', 'o/r', '--channel', channel, '--sha', NEW, '--artifacts',
                            tmp / 'in', '--checkout', tmp, *args], env=env, text=True, capture_output=True)
        read = [f.read_text() if f.exists() else '' for f in (tmp / 'log', tmp / 'notes')]
        return p.returncode, read[0].splitlines(), read[1], p.stderr


def deleted(calls):
    return sorted(c.split()[3] for c in calls if c.startswith('release delete-asset'))


for channel in ('edge', 'nightly'):
    # every target built: each archive of the older commit goes
    status, calls, notes, err = publish(channel, ['linux-x86_64', 'macos-arm64', 'windows-x86_64'])
    assert status == 0, err
    assert deleted(calls) == [archive(OLD, t) for t in ('linux-x86_64', 'macos-arm64', 'windows-x86_64')], calls
    assert 'Not built' not in notes, notes

    # one not built: its last archive stays, and the notes name it
    status, calls, notes, err = publish(channel, ['linux-x86_64', 'windows-x86_64'], '--require', 'linux-x86_64')
    assert status == 0, err
    assert deleted(calls) == [archive(OLD, t) for t in ('linux-x86_64', 'windows-x86_64')], calls
    assert f'- `macos-arm64`: `{archive(OLD, "macos-arm64")}`' in notes, notes

    # a required one not built: refused by name, and gh is not called
    status, calls, notes, err = publish(channel, ['macos-arm64'], '--require', 'linux-x86_64', 'macos-arm64')
    assert status == 1 and 'no archive of linux-x86_64 under' in err, (status, err)
    assert not calls, calls

print('test-dist-publish: ok')
