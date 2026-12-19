# SPDX-License-Identifier: GPL-3.0-or-later
# Lower and run tests/xcc/a64veneer.lisp against tools/cbcaot/elfso.lisp (N3b):
# verifies pre-/post-.text PLT veneer islands at 136 MiB .text (>128 MiB) and clean refusal at 260 MiB midpoint.
# cmake -DCTIL=... -DPREFIX=... -DCC=... -DRT=... -DOUT=dir "-DINPUT=a.lisp;..." -P a64veneer.cmake
cmake_minimum_required(VERSION 3.28)
include(${CMAKE_CURRENT_LIST_DIR}/../caches.cmake)
include(${CMAKE_CURRENT_LIST_DIR}/../prefix.cmake)
file(MAKE_DIRECTORY "${OUT}")
execute_process(COMMAND "${CTIL}" --emit "${OUT}/a64veneer.c" ${ctil_cache_args} ${ctil_prefix} ${INPUT}
    ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "ctil --emit a64veneer.c failed (${rc}):\n${err}")
endif()
xspe_cc_build("${OUT}/a64veneer"
    FLAGS -std=c99 -O2 -w ${cc_prefix} "-I${RT}/common" "-I${RT}/unix"
    SOURCES "${OUT}/a64veneer.c" "${RT}/unix/unix.c" "${RT}/unix/media.c" "${RT}/unix/oss.c"
    LINK -lm -pthread)
execute_process(COMMAND "${OUT}/a64veneer" OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "a64veneer failed (${rc}):\nstdout:\n${out}\nstderr:\n${err}")
endif()
if(NOT "${out}" MATCHES "a64veneer: OK" OR NOT "${out}${err}" MATCHES "past 128 MiB")
    message(FATAL_ERROR "a64veneer unexpected output:\nstdout:\n${out}\nstderr:\n${err}")
endif()
