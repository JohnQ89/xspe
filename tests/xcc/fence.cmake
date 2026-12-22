# SPDX-License-Identifier: GPL-3.0-or-later
# The bitcode's full fence on x86-64 (src/rec/emitx86.lisp, rec-aot-emit-atomic): fence.c's two threads never both
# read the old value, and a fence is `lock or dword [rsp], 0`, not the mfence that takes eight times as long.
# cmake -DXCC=... -DCBCAOT=... -DSRC=<tests/xcc/fence.c> -DOUT=<dir> -P fence.cmake
cmake_minimum_required(VERSION 3.28)
file(REMOVE_RECURSE "${OUT}")
file(MAKE_DIRECTORY "${OUT}")
foreach(o -O0 -O2)
    execute_process(COMMAND "${XCC}" ${o} -o "${OUT}/fence${o}" "${SRC}"
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc ${o} fence.c failed (${rc}):\n${out}${err}")
    endif()
    execute_process(COMMAND "${OUT}/fence${o}" OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 240)
    if(NOT rc EQUAL 0 OR NOT out STREQUAL "both read the old value: 0\n")
        message(FATAL_ERROR "fence${o} ended with ${rc}:\n${out}${err}")
    endif()
endforeach()
# the bytes: a function that is a fence and no more, in an image without the C library
file(WRITE "${OUT}/one.c" "void _start(void) { __atomic_thread_fence(__ATOMIC_SEQ_CST); for (;;) ; }\n")
execute_process(COMMAND "${XCC}" -O2 --native --exe "${OUT}/one.cbc" "${OUT}/one.c"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc --native --exe one.c failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${CBCAOT}" "${OUT}/one.cbc" OUTPUT_FILE "${OUT}/one.o" ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot failed on one.cbc (${rc}):\n${err}")
endif()
file(READ "${OUT}/one.o" hex HEX)
string(REGEX REPLACE "(..)" "\\1 " bytes "${hex}")
if(NOT bytes MATCHES "f0 83 0c 24 00 ")
    message(FATAL_ERROR "no `lock or dword [rsp], 0` in one.o")
endif()
if(bytes MATCHES "0f ae f0 ")
    message(FATAL_ERROR "an mfence is left in one.o")
endif()
