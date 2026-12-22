# SPDX-License-Identifier: GPL-3.0-or-later
# Differential GPU test of AIR compute kernels: the INPUT's generator prints
# cases, metallibs and inputs as #xspe-file lines; airgpurun.m runs them on the
# Metal device and compares with the reference. Prints "SKIP: ..." without a
# device.
# cmake -DCTIL=... -DCC=... "-DINPUT=files;test.lisp" -DOUT=dir -DTESTSRC=airgpurun.m
#       [-DLIVE=ON] [-DCTIL_OPTS=@<file>] [-DRUN_CACHE=... -DRUN_CACHE_MAX=...] -P airgpu.cmake
# xspe_files_from_out writes the printed files, so ctil's run cache keeps the
# run (docs/tests.md). LIVE OFF checks the modules and cases offline.
cmake_minimum_required(VERSION 3.28)
if(NOT OUT)
    message(FATAL_ERROR "airgpu.cmake: OUT is not set")
endif()
if(CTIL_OPTS)
    list(APPEND CTIL ${CTIL_OPTS})
endif()
include(${CMAKE_CURRENT_LIST_DIR}/../caches.cmake)
list(LENGTH INPUT input_n)
if(input_n LESS 2)
    message(FATAL_ERROR "airgpu.cmake: INPUT must name the library files and the final generator file (got ${input_n} entries)")
endif()
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT})
list(POP_BACK INPUT test)
execute_process(COMMAND ${CTIL} --eval ${ctil_cache_args} ${INPUT}
        ${CMAKE_CURRENT_LIST_DIR}/fileout.lisp ${test}
    OUTPUT_FILE ${OUT}/ctil.out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    xspe_printed_text(${OUT}/ctil.out out)
    message(FATAL_ERROR "ctil failed (${rc}): ${out}${err}")
endif()
xspe_files_from_out(${OUT}/ctil.out ${OUT})
if(NOT EXISTS ${OUT}/cases)
    message(FATAL_ERROR "airgpu: the generator did not write cases")
endif()
file(STRINGS ${OUT}/cases case_lines)
set(case_count 0)
foreach(line IN LISTS case_lines)
    if(NOT line MATCHES "^([A-Za-z0-9_.-]+) +[0-9]+ +[0-9A-Fa-f]+ +-?[0-9.eE+-]+ +-?[0-9.eE+-]+$")
        message(FATAL_ERROR "airgpu: malformed case line: '${line}'")
    endif()
    math(EXPR case_count "${case_count} + 1")
    set(name "${CMAKE_MATCH_1}")
    foreach(suffix .metallib .in .want)
        set(f ${OUT}/${name}${suffix})
        if(NOT EXISTS "${f}")
            message(FATAL_ERROR "airgpu: case ${name} is missing ${name}${suffix}")
        endif()
        file(SIZE "${f}" fsize)
        if(fsize EQUAL 0)
            message(FATAL_ERROR "airgpu: case ${name} wrote an empty ${name}${suffix}")
        endif()
    endforeach()
    file(READ ${OUT}/${name}.metallib magic OFFSET 0 LIMIT 4 HEX)
    string(TOLOWER "${magic}" magic)
    if(NOT magic STREQUAL "4d544c42")
        message(FATAL_ERROR "airgpu: ${name}.metallib does not start with the MTLB magic")
    endif()
endforeach()
if(case_count EQUAL 0)
    message(FATAL_ERROR "airgpu: no cases were generated")
endif()
if(NOT LIVE)
    message(STATUS "airgpu: generated ${case_count} AIR cases offline (LIVE is not set)")
    return()
endif()
xspe_cc_build(${OUT}/airgpurun
    FLAGS -fno-objc-arc -O2 -Wall -Wextra -Werror
    SOURCES ${TESTSRC}
    LINK -framework Metal -framework Foundation)
execute_process(COMMAND ${CMAKE_COMMAND} -E env
        MTL_DEBUG_LAYER=1
        MTL_DEBUG_LAYER_ERROR_MODE=assert
        MTL_DEBUG_LAYER_WARNING_MODE=assert
        MTL_DEBUG_LAYER_VALIDATE_LOAD_ACTIONS=1
        MTL_DEBUG_LAYER_VALIDATE_STORE_ACTIONS=1
        MTL_SHADER_VALIDATION=1
        MTL_SHADER_VALIDATION_REPORT_TO_STDERR=1
        ${OUT}/airgpurun ${OUT}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
message("${out}${err}")
if(out MATCHES "SKIP: ")
    return()
endif()
if(rc EQUAL 77)
    return()
endif()
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "the AIR kernels and the references differ (${rc})")
endif()
if(err MATCHES "validation|MTLDebug|error:|warning:")
    message(FATAL_ERROR "Metal validation output on stderr: ${err}")
endif()
