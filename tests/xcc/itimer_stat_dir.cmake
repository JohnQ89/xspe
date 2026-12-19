# SPDX-License-Identifier: GPL-3.0-or-later
# Build itimer_stat_dir.c with xcc -o (cbcaot --exec) and run B10 (sys 83 setitimer)
# and B11 (sys 26/27 stat nanoseconds + readdir d_ino/d_type) checks.
# cmake -DXCC=... -DSRC=... -DOUT=... -P itimer_stat_dir.cmake
cmake_minimum_required(VERSION 3.28)
execute_process(COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent ${XCC} -o ${OUT} ${SRC}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -o ${OUT} ${SRC} failed (${rc}):\n${out}${err}")
endif()
set(tdir "${OUT}.d")
file(REMOVE_RECURSE "${tdir}")
file(MAKE_DIRECTORY "${tdir}/sub")
file(WRITE "${tdir}/reg.txt" "hello b11\n")
file(CREATE_LINK "reg.txt" "${tdir}/lnk" SYMBOLIC)
execute_process(COMMAND ${OUT} "${tdir}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 30)
file(REMOVE_RECURSE "${tdir}")
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "${OUT} failed (${rc}):\n${out}${err}")
endif()
string(STRIP "${out}" stripped)
if(NOT stripped STREQUAL "itimer_stat_dir ok")
    message(FATAL_ERROR "unexpected output from ${OUT}: '${stripped}'")
endif()
