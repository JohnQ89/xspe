# SPDX-License-Identifier: GPL-3.0-or-later
# Build tls_align.c with xcc -o (cbcaot --exec) and verify TLS alignment & init at run time.
# cmake -DXCC=... -DSRC=... -DOUT=... -P tls_align.cmake
cmake_minimum_required(VERSION 3.28)
execute_process(COMMAND ${XCC} -o ${OUT} ${SRC}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -o ${OUT} ${SRC} failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND ${OUT}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "${OUT} failed (${rc}):\n${out}${err}")
endif()
string(STRIP "${out}" stripped)
if(NOT stripped STREQUAL "tls_align ok")
    message(FATAL_ERROR "unexpected output from ${OUT}: '${stripped}'")
endif()
