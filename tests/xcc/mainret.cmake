# SPDX-License-Identifier: GPL-3.0-or-later
# main that ends without a return exits with 0, at every level.
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY "${OUT}")
foreach(opt -O0 -O1 -O2)
    execute_process(COMMAND "${XCC}" ${opt} -o "${OUT}/mainret${opt}" "${SRC}" ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc ${opt} failed (rc=${rc}):\n${e}")
    endif()
    execute_process(COMMAND "${OUT}/mainret${opt}" RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc ${opt}: main without a return exited with ${rc}, not 0")
    endif()
endforeach()
