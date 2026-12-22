# SPDX-License-Identifier: GPL-3.0-or-later
# Q1: verify xcc's /proc/cpuinfo fallback (when host-cpuid-ok is 0, simulated by --set xcc-no-cpuid=1)
# gives the same vendor, family, model, features and -march=native core as hardware host-cpuid (xcc --host-cpu).
# cmake -DCTIL=... -DXCC=... -DCC=... -DSRC=... -DGEN=... -DOUT=... -P proccpu.cmake
cmake_minimum_required(VERSION 3.28)
include(${CMAKE_CURRENT_LIST_DIR}/../caches.cmake)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT})

set(srcs
    ${SRC}/src/core/package.lisp ${SRC}/src/core/types.lisp ${SRC}/src/core/bits.lisp
    ${SRC}/src/core/host.lisp ${SRC}/src/core/console.lisp ${SRC}/src/core/setting.lisp
    ${SRC}/src/core/mem.lisp ${SRC}/src/core/float.lisp
    ${SRC}/src/lib/package.lisp ${SRC}/src/lib/hosts.lisp
    ${SRC}/src/run/package.lisp ${SRC}/src/run/hosts.lisp
    ${SRC}/tools/xcc/ebnf/package.lisp
    ${SRC}/tools/xcc/src/package.lisp ${SRC}/tools/xcc/src/text.lisp ${SRC}/tools/xcc/src/str.lisp
    ${GEN}/targets.lisp ${SRC}/tools/xcc/src/target.lisp
    ${GEN}/cpumodel.lisp ${SRC}/tools/xcc/src/cpu.lisp
    ${SRC}/tests/xcc/proccpu.lisp)

execute_process(COMMAND ${CTIL} --set xcc-no-cpuid=1 --emit ${OUT}/proccpu.c ${ctil_cache_args} --prefix proccpu ${srcs}
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "ctil --set xcc-no-cpuid=1 failed (${rc}):\n${o}${e}")
endif()

set(rt ${SRC}/tools/ctil/resolute)
execute_process(COMMAND ${CC} -std=c99 -O1 -w -DCTIL_PREFIX=proccpu -DCTIL_ENV_PREFIX=\"PROCCPU_\"
    -I${rt}/common -I${rt}/unix
    ${OUT}/proccpu.c ${rt}/unix/unix.c ${rt}/unix/media.c ${rt}/unix/oss.c
    -lm -lpthread -o ${OUT}/proccpu
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cc proccpu.c failed (${rc}):\n${o}${e}")
endif()

execute_process(COMMAND ${OUT}/proccpu OUTPUT_VARIABLE p_out ERROR_VARIABLE p_err RESULT_VARIABLE p_rc TIMEOUT 30)
if(NOT p_rc EQUAL 0)
    message(FATAL_ERROR "proccpu failed (${p_rc}):\n${p_out}${p_err}")
endif()

execute_process(COMMAND ${XCC} --host-cpu OUTPUT_VARIABLE x_out ERROR_VARIABLE x_err RESULT_VARIABLE x_rc TIMEOUT 30)
if(NOT x_rc EQUAL 0)
    message(FATAL_ERROR "xcc --host-cpu failed (${x_rc}):\n${x_out}${x_err}")
endif()

execute_process(COMMAND ${XCC} -march=native -Q --help=target OUTPUT_VARIABLE h_out ERROR_VARIABLE h_err RESULT_VARIABLE h_rc TIMEOUT 30)
if(NOT h_rc EQUAL 0 OR NOT h_out MATCHES "-march=[ \t]+([a-z0-9_.-]+)\n")
    message(FATAL_ERROR "xcc -march=native -Q --help=target failed (${h_rc}):\n${h_out}${h_err}")
endif()
set(x_march "${CMAKE_MATCH_1}")

set(want "${x_out}native ${x_march}\n")
if(NOT p_out STREQUAL want)
    message(FATAL_ERROR "/proc/cpuinfo fallback mismatch:\ngot:\n${p_out}\nwant:\n${want}")
endif()
