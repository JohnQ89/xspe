#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# workjobs.sh LISP CTIL INPUT... - a WORKER-MAP of 4 workers beside a jobserver, a fifo of tokens in MAKEFLAGS
# (tools/btil/src/worker.c; the maps are LISP's, tests/core/workjobs.lisp). With no token to be had one worker takes every
# item, on ctil's own slot, and another one when that one has ended. Every token comes back: at the end of the map, when
# ctil stops the workers because an item failed, when an item runs past its limit, when a worker is killed (SIGKILL, its
# CPU time up), and when ctil itself is stopped (SIGTERM). A fifo takes nothing back from the dead, so it shows each loss.
# A jobserver that is not there is said, and the map runs as without one.
lisp=$1
shift
top=$(mktemp -d) || exit 2
trap 'rm -rf "$top"' EXIT
mkfifo "$top/jobs" || exit 2
exec 3<> "$top/jobs"
bad=0
want() { # NAME WANTED GOT
    [ "$2" = "$3" ] || { echo "workjobs: $1: '$3', not '$2'"; bad=1; }
}
back() { # NAME HOW-MANY: that many tokens are in the fifo now, and it is empty after
    echo . >&3
    read -r left <&3
    left=${left%.}
    want "$1: the tokens after it" "$2" "${#left}"
}
one="1 2 3 4 5 6 7 8 9 10 11 12"
export MAKEFLAGS="-j --jobserver-auth=3,4 --jobserver-auth=fifo:$top/jobs"
map() { # CASE CTIL INPUT...: its output in out, its status in rc
    c=$1
    shift
    out=$("$@" --set "case=$c" "$lisp" 2>&1 3>&-)
    rc=$?
}

map count "$@"
want "no token" "$one" "$out"
back "no token" 0

map first "$@"
want "no token, and the worker of the first item ends: how many items" 13 "$(echo "$out" | wc -w | tr -d ' ')"
back "no token, and the worker of the first item ends" 0

printf '+-+' >&3
map count "$@"
want "3 tokens: how many items" 12 "$(echo "$out" | wc -w | tr -d ' ')"
[ "$out" != "$one" ] || want "3 tokens: every item in one worker" "" "$out"
back "3 tokens" 3

printf '+++' >&3
map fail "$@"
want "an item that fails: ctil's status" 1 $rc
case $out in *"the test's search: 3, in one of 4 workers, failed: "*"no plan for 3"*) ;; *) want "an item that fails" "its error" "$out" ;; esac
back "an item that fails" 3

printf '+++' >&3
map limit "$@"
want "an item past its limit" "0 1 (:REFUSED 2) 3" "$out"
back "an item past its limit" 3

printf '+++' >&3
out=$(ulimit -t 2 && "$@" --set case=ever "$lisp" 2>&1 3>&-)
case $out in *"signal "*) ;; *) want "a worker that the system kills" "its signal" "$out" ;; esac
back "a worker that the system kills" 3

printf '+++' >&3
"$@" --set case=ever "$lisp" > /dev/null 2> "$top/err" 3>&- &
pid=$!
n=0
until [ "$(grep -c began "$top/err")" = 4 ] || [ $n = 300 ]; do sleep 0.1; n=$((n + 1)); done
kill -TERM $pid
wait $pid
want "ctil stopped: its status" 143 $?
back "ctil stopped" 3

MAKEFLAGS="--jobserver-auth=fifo:$top/none"
map count "$@"
case $out in *"ctil: the jobserver $top/none of MAKEFLAGS: "*": 4 workers without it"*) ;; *) want "no jobserver there" "said" "$out" ;; esac
[ $bad = 0 ] && echo "workjobs: ok"
exit $bad
