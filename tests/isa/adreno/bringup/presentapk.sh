#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# presentapk.sh - the raw present's APK (tests/isa/adreno/presentwin.lisp): its lowered C, with the unix, adreno,
# window (android_sc) and android app resolutes, compiled with the NDK as NativeActivity's library, packed by
# tools/android/apk.sh (its key the OUT folder's own, made the first time).
#
#   presentapk.sh BUILD MODEL OUT     BUILD a tree where adreno_presentwin_MODEL was built (ninja), MODEL a610 or
#                                     a830, OUT the folder the APK goes to (OUT/presentwin-MODEL.apk)
#
# ANDROID_NDK (default ~/Android/Sdk/ndk/<the newest>); apk.sh's ANDROID_SDK and JAVA_HOME. Run on the phone:
#   adb install -r OUT/presentwin-MODEL.apk
#   adb shell am start -n dev.xspe.presentwin/android.app.NativeActivity --es args '600 0'   (presentwin.lisp's)
#   adb shell cat /sdcard/Android/data/dev.xspe.presentwin/files/kit.log
#   adb uninstall dev.xspe.presentwin
set -eu
if [ $# -ne 3 ]; then
	echo "usage: presentapk.sh BUILD MODEL OUT" >&2
	exit 2
fi
build=$1 model=$2 out=$3
case $model in
a610 | a830) ;;
*)
	echo "presentapk.sh: MODEL $model: a610 or a830" >&2
	exit 2
	;;
esac
here=$(cd "$(dirname "$0")" && pwd)
src=$(cd "$here/../../../.." && pwd)
c=$build/tests/adreno_presentwin_$model.c
[ -f "$c" ] || {
	echo "presentapk.sh: no $c: ninja -C $build adreno_presentwin_$model" >&2
	exit 1
}
sdk=${ANDROID_SDK:-$HOME/Android/Sdk}
ndk=${ANDROID_NDK:-$(ls -d "$sdk"/ndk/* | sort -V | tail -1)}
cc=$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android33-clang
rt=$src/tools/ctil/resolute
mkdir -p "$out/presentwin-$model/lib/arm64-v8a"
w=$out/presentwin-$model

# the library: the program and its resolutes, the window back end android_sc (API 29; the choreographer 33) with no
# Vulkan in it (a raw GPU loads no Vulkan loader: docs/android.md, "No Vulkan loader"). The
# lowered program takes the kit's own warnings (cmake/kit.cmake: its unused blocks, parameters and helpers are the
# lowering's), the resolutes all of -Wall -Wextra
defs="-std=gnu23 -O2 -fPIC -DCTIL_PREFIX=kit -DCTIL_ENV_PREFIX=\"KIT_\" -DCTIL_WINDOW_ANDROID -DCTIL_WINDOW_ANDROID_SC -DCTIL_WINDOW_NO_VULKAN"
inc="-I$rt/common -I$rt/unix -I$rt/adreno -I$rt/window -I$rt/android"
# shellcheck disable=SC2086
"$cc" $defs '-DCTIL_WINDOW_HOST="android_sc"' $inc -Wall -Wextra -Wno-unused-variable -Wno-unused-label \
	-Wno-unused-parameter -Wno-unused-function -Wno-unused-but-set-variable -c "$c" -o "$w/program.o"
for f in unix/unix.c unix/media.c adreno/adreno.c window/winand.c android/app.c android/state.c; do
	# shellcheck disable=SC2086
	"$cc" $defs '-DCTIL_WINDOW_HOST="android_sc"' $inc -Wall -Wextra -c "$rt/$f" -o "$w/$(basename "$f" .c).o"
done
"$cc" -shared "$w/program.o" "$w/unix.o" "$w/media.o" "$w/adreno.o" "$w/winand.o" "$w/app.o" "$w/state.o" \
	-landroid -lnativewindow -llog -lm -o "$w/lib/arm64-v8a/libpresentwin.so"

"$src/tools/android/apk.sh" "$w/lib/arm64-v8a/libpresentwin.so" presentwin "$out"
mv "$out/presentwin.apk" "$out/presentwin-$model.apk"
echo "presentapk.sh: $out/presentwin-$model.apk"
