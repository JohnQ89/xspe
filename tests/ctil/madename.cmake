# SPDX-License-Identifier: GPL-3.0-or-later
# ctil_madename: the C is the same text whatever GENSYM's counter stood at (tests/ctil/madename.lisp): it goes on in
# a search and after a collection, and a kit's C would be new to the compiler's cache with nothing changed.
# cmake -DCTIL=<ctil> "-DINPUT=files..." -DOUT=<dir> -P madename.cmake
cmake_minimum_required(VERSION 3.28)
include(${CMAKE_CURRENT_LIST_DIR}/../caches.cmake)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT})
foreach(made 0 12345)
    execute_process(COMMAND ${CTIL} --set made=${made} --emit ${OUT}/${made}.c ${ctil_cache_args} ${INPUT} OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "ctil_madename: ctil ended with ${rc}:\n${out}${err}")
    endif()
endforeach()
file(STRINGS ${OUT}/0.c there REGEX "made__flet")
file(SHA256 ${OUT}/0.c a)
file(SHA256 ${OUT}/12345.c b)
if(there STREQUAL "" OR NOT a STREQUAL b)
    file(STRINGS ${OUT}/12345.c other REGEX "made[0-9]*__flet")
    message(FATAL_ERROR "ctil_madename: the C is another one after 12345 made names:\n${there}\n${other}")
endif()
