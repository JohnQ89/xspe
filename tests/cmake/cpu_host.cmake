# SPDX-License-Identifier: GPL-3.0-or-later
# An ISA with no cpuhost.cmake is no CPU host: an interpreter-only build for it configures, for its description and
# tests, and leaves the kit out, saying why (src/files.cmake, XSPE_HOST_MISSING).
# cmake -DSRC=<source tree> -DOUT=<scratch dir> -DGENERATOR=<generator> -DCC=<C compiler> -P cpu_host.cmake
cmake_minimum_required(VERSION 3.28)
file(REMOVE_RECURSE ${OUT})
execute_process(COMMAND ${CMAKE_COMMAND} -S ${SRC} -B ${OUT} -G ${GENERATOR} -DCMAKE_C_COMPILER=${CC}
        -DXSPE_HOST=m68k -DXSPE_MACHINE_INTERP=ON
    OUTPUT_VARIABLE out ERROR_VARIABLE out RESULT_VARIABLE rc)
string(REGEX REPLACE "[ \n]+" " " said "${out}")
if(NOT rc EQUAL 0 OR NOT said MATCHES "a CPU host declaration .src/isa/m68k/cpuhost.cmake"
        OR NOT said MATCHES "XSPE_HOST=m68k is incomplete: the emulator binary is not built")
    message(FATAL_ERROR "cpu_host: exit ${rc}, the kit of XSPE_HOST=m68k is not left out:\n${out}")
endif()
file(REMOVE_RECURSE ${OUT})
message(STATUS "cpu_host: PASS")
