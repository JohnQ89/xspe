# SPDX-License-Identifier: GPL-3.0-or-later
# Verify xcc libc stdlib.c (qsort O(N log N) adversarial + stability + 0/1/3/4/8/24B + bsearch + strto*)
# and malloc.c (O(1) size classes, direct freelist, single-thread fast path, and 4-thread pthread stress)
# using PATH=/nonexistent xcc (zero system C compiler).
# cmake -DXCC=... -DSRC=... -DOUT=... -P qsort_malloc.cmake
cmake_minimum_required(VERSION 3.28)
file(REMOVE_RECURSE "${OUT}")
file(MAKE_DIRECTORY "${OUT}")

# 1. Build & run with default cbcaot_exe runtime (includes real pthread_create multi-threaded malloc stress)
set(bin "${OUT}/qsort_malloc")
execute_process(
    COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent "${XCC}" -o "${bin}" "${SRC}" -lpthread
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -o qsort_malloc failed (${rc}):\n${o}${e}")
endif()
execute_process(COMMAND "${bin}" OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0 OR NOT out MATCHES "qsort_malloc_ok")
    message(FATAL_ERROR "qsort_malloc failed (${rc}):\n${out}${err}")
endif()

# 2. Build & run zero-runtime --standalone binary (exercises native syscall 9/11 MMAP_EX/MUNMAP_EX in qsort)
set(sa "${OUT}/qsort_malloc_sa")
execute_process(
    COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent "${XCC}" --standalone -DQM_NO_THREADS -o "${sa}" "${SRC}"
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc --standalone qsort_malloc failed (${rc}):\n${o}${e}")
endif()
execute_process(COMMAND "${sa}" OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0 OR NOT out MATCHES "qsort_malloc_ok")
    message(FATAL_ERROR "qsort_malloc_sa failed (${rc}):\n${out}${err}")
endif()
