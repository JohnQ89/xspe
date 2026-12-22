# SPDX-License-Identifier: GPL-3.0-or-later
# Loops with a goto back to a test at their top (goto_loop.c): the same output at -O0, at -O2 and built by the host's
# compiler; and no loop of these functions jumps back to its test at -O2 (tools/xcc/src/opt.lisp, opt-pass-loop-tests).
# cmake -DXCC=... -DCC=... -DSRC=goto_loop.c -DOUT=<dir> -P goto_loop.cmake
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY "${OUT}")

function(run out)
    execute_process(COMMAND ${ARGN} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "${ARGN} failed (rc=${rc}):\n${o}${e}")
    endif()
    set(${out} "${o}" PARENT_SCOPE)
endfunction()

run(ignored "${CC}" -std=c11 -w "${SRC}" -o "${OUT}/goto_loop_cc")
run(want "${OUT}/goto_loop_cc")
foreach(opt -O0 -O2)
    run(ignored "${XCC}" ${opt} -o "${OUT}/goto_loop${opt}" "${SRC}")
    run(got "${OUT}/goto_loop${opt}")
    if(NOT got STREQUAL want)
        message(FATAL_ERROR "xcc ${opt} and the host's compiler differ:\n  xcc:\n${got}\n  cc:\n${want}")
    endif()
endforeach()

file(WRITE "${OUT}/stub.c" "int printf(const char *f, ...) { (void)f; return 0; }\n")
run(listing "${XCC}" -O2 --bitcode "${SRC}" "${OUT}/stub.c")
foreach(fn walk until_zero two_ways nested both)
    string(REGEX MATCH "\n${fn}:\n.*" body "\n${listing}")
    string(SUBSTRING "${body}" 1 -1 rest)
    string(REGEX MATCH "\n[A-Za-z_][A-Za-z_0-9]*:\n" next "${rest}")
    if(body STREQUAL "" OR next STREQUAL "")
        message(FATAL_ERROR "no listing of ${fn}():\n${listing}")
    endif()
    string(FIND "${rest}" "${next}" end)
    string(SUBSTRING "${rest}" 0 ${end} body)
    # a br whose offset is negative: "3000000000000000 br", the low 32 bits from 80000000 on
    if(body MATCHES "30000000[89a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]  br ")
        message(FATAL_ERROR "${fn}() jumps back to its loop's test:\n${body}")
    endif()
endforeach()
