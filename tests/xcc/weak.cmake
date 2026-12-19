# SPDX-License-Identifier: GPL-3.0-or-later
# Verify __attribute__((weak)) (undefined weak symbol == NULL, weak def, strong override) and getifaddrs under xcc -o.
# cmake -DXCC=... -DSRC=... -DOUT=... -P weak.cmake
cmake_minimum_required(VERSION 3.28)
execute_process(COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent
    ${XCC} -o ${OUT} ${SRC}/weak.c ${SRC}/weak_override.c
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -o ${OUT} weak.c weak_override.c failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND ${OUT}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "${OUT} failed (${rc}):\n${out}${err}")
endif()
if(NOT out MATCHES "^weak ok lo=[01]\n$")
    message(FATAL_ERROR "unexpected output from ${OUT}: '${out}'")
endif()
