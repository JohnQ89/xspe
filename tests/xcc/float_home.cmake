# SPDX-License-Identifier: GPL-3.0-or-later
# float_home.c as a native program, its answers checked by itself: at -O0 and -O2, for the build's processor and,
# with BASELINE, for that one (x86-64: SSE2, two-address float words).
# cmake -DXCC=... [-DBASELINE=...] -DSRC=... -DOUT=... -P float_home.cmake
cmake_minimum_required(VERSION 3.28)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT})
set(bad "")
set(opts "-O0" "-O2")
if(BASELINE)
    list(APPEND opts "-O2 -march=${BASELINE}")
endif()
foreach(opt ${opts})
    string(REPLACE " " ";" args "${opt}")
    string(REPLACE " " "" name "float_home${opt}")
    execute_process(COMMAND ${XCC} ${args} ${SRC} -o ${OUT}/${name}
        OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc ${opt} float_home.c failed (${rc}):\n${o}${e}")
    endif()
    execute_process(COMMAND ${OUT}/${name} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
    if(NOT rc EQUAL 0 OR NOT "${o}" STREQUAL "float_home ok\n")
        string(APPEND bad "${name} (${rc}):\n${o}${e}")
    endif()
endforeach()
if(bad)
    message(FATAL_ERROR "${bad}")
endif()
