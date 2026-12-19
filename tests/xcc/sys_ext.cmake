# SPDX-License-Identifier: GPL-3.0-or-later
# Build sys_ext.c with xcc -o (cbcaot --exec) and run B1/B2/B4/B5 sys 33..56 checks in a fresh temp dir.
# cmake -DXCC=... -DSRC=... -DOUT=... -P sys_ext.cmake
cmake_minimum_required(VERSION 3.28)
execute_process(COMMAND ${XCC} -o ${OUT} ${SRC}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -o ${OUT} ${SRC} failed (${rc}):\n${out}${err}")
endif()
set(wdir "${OUT}.dir")
file(REMOVE_RECURSE "${wdir}")
file(MAKE_DIRECTORY "${wdir}")
execute_process(COMMAND ${OUT} "${wdir}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
file(REMOVE_RECURSE "${wdir}")
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "${OUT} failed (${rc}):\n${out}${err}")
endif()
string(STRIP "${out}" stripped)
if(NOT stripped STREQUAL "sys_ext ok")
    message(FATAL_ERROR "unexpected output from ${OUT}: '${stripped}'")
endif()
