# SPDX-License-Identifier: GPL-3.0-or-later
# ctil built by xcc (#967) lowers this tree's machine (ARGS, the kit.c command's own, with --set search-cache=SEARCH and
# --workers WORKERS) to OUT/kit.c, which must be KITC, the build's kit.c that the build's ctil wrote, byte for byte;
# on a difference the sizes and the first lines that differ are said. It runs twice with a run cache of its own
# (OUT/cache, emptied first): the first run lowers and keeps the run, the second gives it back from the cache, and
# both must be KITC.
# cmake -DCTIL=... -DKITC=... -DOUT=dir -DSEARCH=dir -DWORKERS=n "-DARGS=..." -P ctilkit.cmake
cmake_minimum_required(VERSION 3.28)
# ctil's options from the test (-DCTIL_OPTS=@<file>, tests/CMakeLists.txt): ctil reads no environment variable
if(CTIL_OPTS)
    list(APPEND CTIL ${CTIL_OPTS})
endif()
file(REMOVE_RECURSE ${OUT}/cache)
file(MAKE_DIRECTORY ${OUT}/cache)
set(opts --workers ${WORKERS})
if(SEARCH)
    list(APPEND opts --set search-cache=${SEARCH})
endif()
foreach(run lowered cached)
    file(REMOVE ${OUT}/kit.c)
    execute_process(COMMAND ${CTIL} ${opts} --emit ${OUT}/kit.c --cache ${OUT}/cache ${ARGS}
        RESULT_VARIABLE rc OUTPUT_VARIABLE out ERROR_VARIABLE err)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "ctil by xcc (${run} run) ended with ${rc}:\n${out}${err}")
    endif()
    # the run cache's own words (tools/btil/src/runcache.c): kept by the first run, given back to the second
    if(run STREQUAL "lowered" AND NOT "${out}${err}" MATCHES "this run is kept in the run cache")
        message(FATAL_ERROR "ctil by xcc's first run kept nothing in the run cache ${OUT}/cache:\n${out}${err}")
    elseif(run STREQUAL "cached" AND NOT "${out}${err}" MATCHES "the run cache had this run")
        message(FATAL_ERROR "ctil by xcc's second run did not come from the run cache ${OUT}/cache:\n${out}${err}")
    endif()
    file(SIZE ${KITC} want)
    file(SIZE ${OUT}/kit.c got)
    execute_process(COMMAND ${CMAKE_COMMAND} -E compare_files ${KITC} ${OUT}/kit.c RESULT_VARIABLE same)
    if(NOT same EQUAL 0)
        message(STATUS "ctil by xcc, ${run}: ${OUT}/kit.c (${got} bytes) DIFFERS from ${KITC} (${want} bytes); the first line that does:")
        file(STRINGS ${KITC} a)
        file(STRINGS ${OUT}/kit.c b)
        # a list's element does not end inside [ ]: lines with a bracket left open would be one
        string(ASCII 1 open)
        string(ASCII 2 close)
        foreach(v a b)
            string(REPLACE "[" "${open}" ${v} "${${v}}")
            string(REPLACE "]" "${close}" ${v} "${${v}}")
        endforeach()
        set(n 0)
        set(where "")
        # both lists in one walk: list(GET) starts at the first line each time, which took hours for a kit's millions
        foreach(l IN ZIP_LISTS a b)
            math(EXPR n "${n} + 1")
            if(NOT l_0 STREQUAL l_1)
                foreach(v l_0 l_1)
                    string(REPLACE "${open}" "[" ${v} "${${v}}")
                    string(REPLACE "${close}" "]" ${v} "${${v}}")
                endforeach()
                set(where "first difference at line ${n}:\n  build's: ${l_0}\n  xcc's:   ${l_1}")
                break()
            endif()
        endforeach()
        message(FATAL_ERROR "the ${run} run's ${OUT}/kit.c (${got} bytes) differs from ${KITC} (${want} bytes); ${where}")
    endif()
    message(STATUS "ctil by xcc, ${run}: ${got} bytes of kit C, the build's own")
endforeach()
