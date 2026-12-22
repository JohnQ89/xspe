# SPDX-License-Identifier: GPL-3.0-or-later
# Two runs on one file system root (hand.lisp's machine, with the unix and vulkan resolutes, no GPU used). One run waits
# in the control mode with the root held while a second starts on it. With --deterministic on either side the second
# must be refused by name (exit 2), as each would get the other's writes; two runs that are not deterministic share the
# root as before; and once the first has ended, the root is free.
# cmake -DCTIL=... -DCC=... -DRT=<resolute dir> -DVKINC=... -DVKLIB=... -DINPUT="files" -DOUT=dir -P root.cmake
cmake_minimum_required(VERSION 3.28)
# ctil's options from the test (-DCTIL_OPTS=@<file>, tests/CMakeLists.txt): ctil reads no environment variable
if(CTIL_OPTS)
    list(APPEND CTIL ${CTIL_OPTS})
endif()
include(${CMAKE_CURRENT_LIST_DIR}/../caches.cmake)
include(${CMAKE_CURRENT_LIST_DIR}/../prefix.cmake)
file(MAKE_DIRECTORY ${OUT})
execute_process(COMMAND ${CTIL} --emit ${OUT}/root.c ${ctil_cache_args} -R unix,vulkan ${ctil_prefix} ${INPUT}
    ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "ctil --emit failed: ${err}")
endif()
set(flags -std=c99 -ffp-contract=off -O2 -Wall -Wextra -Werror -Wno-unused-variable -Wno-unused-label -Wno-unused-parameter
    -Wno-unused-function -Wno-unused-but-set-variable ${cc_prefix})
xspe_cc_build(${OUT}/root
    FLAGS ${flags} -I${RT}/common -I${RT}/unix -I${RT}/vulkan -I${VKINC}
    SOURCES ${OUT}/root.c ${RT}/unix/unix.c ${RT}/unix/media.c ${RT}/unix/oss.c ${RT}/vulkan/vulkan.c
        ${RT}/vulkan/present.c
    LINK ${VKLIB} -lm -pthread)
# $1 the first run's options, $2 the second's: the first waits on its stdin (the control mode) once it said its first
# line, the second runs, then a third as the second, after the first ended. Prints each one's status
set(script [=[
kit=$0; dir=$3; rm -rf "$dir/fs" "$dir/in"; mkfifo "$dir/in"
"$kit" --no-gpu --control $1 --fs-root "$dir/fs" image <"$dir/in" >"$dir/first.txt" 2>&1 & p=$!
exec 3>"$dir/in"
n=0; until grep -q '^run: machine' "$dir/first.txt"; do n=$((n + 1)); [ $n -gt 200 ] && break; sleep 0.05; done
"$kit" --no-gpu --frames 2 $2 --fs-root "$dir/fs" image 3>&-; echo "second: $?"
exec 3>&-; wait $p; echo "first: $?"
"$kit" --no-gpu --frames 2 $2 --fs-root "$dir/fs" image >/dev/null 2>&1; echo "third: $?"
]=])
set(failed "")
foreach(case "--deterministic|--deterministic|2|whose writes would take a --deterministic one another way"
        "--unpaced|--deterministic|2|whose writes would take a --deterministic one another way"
        "--deterministic|--unpaced|2|a --deterministic one, which these writes would take another way"
        "--unpaced|--unpaced|0|")
    string(REPLACE "|" ";" parts "${case}")
    list(GET parts 0 first)
    list(GET parts 1 second)
    list(GET parts 2 want)
    list(GET parts 3 why)
    execute_process(COMMAND sh -c "${script}" ${OUT}/root ${first} ${second} ${OUT}
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
    message("${first}, then ${second}:\n${out}${err}")
    if(NOT out MATCHES "second: ${want}\n" OR NOT out MATCHES "first: 0\nthird: 0\n")
        string(APPEND failed "\n  ${first}, then ${second}: wanted second ${want}, first 0, third 0:\n${out}${err}")
    endif()
    if(want EQUAL 2 AND NOT err MATCHES "file system root [(]--fs-root[)] is in use by another run, ${why}")
        string(APPEND failed "\n  ${first}, then ${second}: the refusal does not say why:\n${err}")
    endif()
endforeach()
if(failed)
    message(FATAL_ERROR "two runs on one root:${failed}")
endif()
