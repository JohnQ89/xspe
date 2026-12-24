# SPDX-License-Identifier: GPL-3.0-or-later
# An executable of xcc -o whose image cannot be loaded says why, with its status 2 (tools/cbcaot/linux_rt.c, ways_in):
# SRC, whose functions a host may be given the address of, started where no memory may become executable (Linux's
# PR_SET_MDWE, as systemd's MemoryDenyWriteExecute=). A kernel older than 6.3 has no such call: skipped.
# cmake -DXCC=... -DSRC=tests/xcc/datapage.c -DPYTHON=... -DOUT=... -P execsaid.cmake
cmake_minimum_required(VERSION 3.28)
execute_process(COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent ${XCC} -o ${OUT} ${SRC}
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -o ended with ${rc}:\n${o}${e}")
endif()
execute_process(COMMAND ${PYTHON} -c "import ctypes, os, sys
if ctypes.CDLL(None).prctl(65, 1, 0, 0, 0) != 0:  # PR_SET_MDWE, PR_MDWE_REFUSE_EXEC_GAIN
    sys.exit(77)
os.execv(sys.argv[1], sys.argv[1:])" ${OUT} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(rc EQUAL 77)
    message(STATUS "skipped: this kernel has no PR_SET_MDWE (Linux 6.3)")
    return()
endif()
if(NOT rc EQUAL 2 OR NOT o STREQUAL "" OR NOT e MATCHES "^cbcaot: the [^\n]*0x[0-9a-f]+ bytes, do(es)? not become [^\n]*: error 13\n$")
    message(FATAL_ERROR "${OUT} ended with ${rc} (want 2 and the reason), and printed:\n${o}${e}")
endif()
