# SPDX-License-Identifier: GPL-3.0-or-later
# Verify that tests/isa/vk/layout.lisp leaves out what the headers do not declare while still
# failing on a real struct size mismatch and when zero checks run.
cmake_minimum_required(VERSION 3.28)
# ctil's options from the test (-DCTIL_OPTS=@<file>, tests/CMakeLists.txt): ctil reads no environment variable
if(CTIL_OPTS)
    list(APPEND CTIL ${CTIL_OPTS})
endif()
include(${CMAKE_CURRENT_LIST_DIR}/../../caches.cmake)
include(${CMAKE_CURRENT_LIST_DIR}/layouthas.cmake)
file(MAKE_DIRECTORY ${OUT})
execute_process(COMMAND ${CTIL} --eval ${ctil_cache_args} ${INPUT}
    OUTPUT_FILE ${OUT}/layout.c ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "ctil failed (${rc}): ${err}")
endif()
file(READ ${OUT}/layout.c src)
if(NOT src MATCHES "#ifdef HAS_VkOffset2D" OR NOT src MATCHES "n == 0 \\|\\| bad != 0")
    message(FATAL_ERROR "layout.c is missing expected type guard or empty-check failure")
endif()
string(REPLACE "SIZE(VkOffset2D, 8, 4);" "SIZE(VkOffset2D, 999, 4);" bad_src "${src}")
if(bad_src STREQUAL src)
    message(FATAL_ERROR "VkOffset2D SIZE check not found in layout.c")
endif()
file(WRITE ${OUT}/layout_bad.c "${bad_src}")
# headers without a struct: it is skipped, and named
xspe_vk_layout_has(${VKINC} ${OUT}/has.h)
file(READ ${OUT}/has.h has)
string(REPLACE "#define HAS_VkExtent3D 1\n" "" fewer "${has}")
if(fewer STREQUAL has)
    message(FATAL_ERROR "VkExtent3D not found in has.h")
endif()
file(WRITE ${OUT}/has.h "${fewer}")
xspe_cc_build(${OUT}/layout_bad
    FLAGS -std=c11 -Wall -Wextra -Werror -I${VKINC} -I${OUT}
    SOURCES ${OUT}/layout_bad.c)
execute_process(COMMAND ${OUT}/layout_bad OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(rc EQUAL 0 OR NOT out MATCHES "VkOffset2D: size 8 align 4, Lisp 999 4")
    message(FATAL_ERROR "expected layout mismatch failure, got rc=${rc}: ${out} ${err}")
endif()
if(NOT out MATCHES "skip VkExtent3D \\(not in these headers\\)")
    message(FATAL_ERROR "a struct the headers do not declare is not named: ${out}")
endif()
