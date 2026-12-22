#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# worksig.sh CTIL INPUT... - a worker that the system kills (SIGKILL: its CPU time is up, as the OOM killer's would
# be) fails no item of a map with :failed (tests/core/worksig.lisp, ctil --workers 2): the item is done again, and
# when a round ends none, ctil ends with the signal named. The item must not have :failed's result.
ctil=$1
shift
ulimit -t 6 || exit 2
out=$("$ctil" --workers 2 --eval "$@" 2>&1)
rc=$?
echo "exit $rc: $out"
[ $rc -eq 1 ] || { echo "worksig: ctil did not end with an error"; exit 1; }
case $out in
*"failed: "*refused*|*"refused: "*) echo "worksig: the killed worker's item was refused"; exit 1 ;;
*"the test's map: a worker of "[12]" failed: signal 9 (killed: "*) ;;
*) echo "worksig: ctil does not name the signal"; exit 1 ;;
esac
