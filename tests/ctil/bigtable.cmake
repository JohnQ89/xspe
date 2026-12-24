# SPDX-License-Identifier: GPL-3.0-or-later
# ctil_bigtable: a global table of 1,100,000 floats is written to C, with room for 1 << 20 of them as objects
# (tests/ctil/bigtable.lisp): a packed table is printed from its bytes.
# cmake -DCTIL=<ctil> -DINPUT=<file> -DOUT=<dir> -P bigtable.cmake
cmake_minimum_required(VERSION 3.28)
include(${CMAKE_CURRENT_LIST_DIR}/../caches.cmake)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT})
execute_process(COMMAND ${CTIL} --emit ${OUT}/bigtable.c ${ctil_cache_args} ${INPUT} OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "ctil_bigtable: ctil ended with ${rc}:\n${out}${err}")
endif()
file(SIZE ${OUT}/bigtable.c n)
file(STRINGS ${OUT}/bigtable.c first LIMIT_COUNT 1 REGEX "0\\.5f, 1\\.5f, 2\\.5f, 3\\.5f")
if(n LESS 7000000 OR first STREQUAL "")
    message(FATAL_ERROR "ctil_bigtable: ${n} bytes of C, and the table's first line is not there: '${first}'")
endif()
file(REMOVE_RECURSE ${OUT})
