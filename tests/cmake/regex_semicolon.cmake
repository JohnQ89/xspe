# SPDX-License-Identifier: GPL-3.0-or-later
# cmake -DROOT=<source> -P regex_semicolon.cmake: each PASS_REGULAR_EXPRESSION, FAIL_REGULAR_EXPRESSION and
# SKIP_REGULAR_EXPRESSION in tests/ is a CMake list, so CTest splits an unescaped ";" outside [...] into
# separate OR expressions (making a prefix before ";" pass the whole test alone; #4252). Write [;] for a
# literal semicolon in a CTest regular expression.
cmake_minimum_required(VERSION 3.28)
file(GLOB_RECURSE files LIST_DIRECTORIES false ${ROOT}/tests/*.cmake ${ROOT}/tests/CMakeLists.txt)
list(SORT files)
set(checked 0)
set(bad "")
foreach(f ${files})
    file(READ ${f} text)
    # Replace ; with a sentinel before any list operations so CMake never splits on ;
    string(REPLACE ";" "@XSPE_SEMI@" text "${text}")
    # Drop comment lines so prose mentioning PASS_REGULAR_EXPRESSION is ignored
    string(REGEX REPLACE "(^|\n)[ \t]*#[^\n]*" "\\1" text "${text}")
    file(RELATIVE_PATH rel ${ROOT} ${f})
    set(rest "${text}")
    while(rest MATCHES "((PASS|FAIL|SKIP)_REGULAR_EXPRESSION[ \t\r\n]+\"(([^\"\\\\]|\\\\.)*)\")")
        math(EXPR checked "${checked} + 1")
        set(full "${CMAKE_MATCH_1}")
        set(kind "${CMAKE_MATCH_2}_REGULAR_EXPRESSION")
        set(val "${CMAKE_MATCH_3}")
        string(FIND "${rest}" "${full}" pos)
        string(LENGTH "${full}" flen)
        math(EXPR next "${pos} + ${flen}")
        string(SUBSTRING "${rest}" ${next} -1 rest)
        # Remove bracket classes [...] (where CMake keeps ; intact) and backslash-escaped \; before checking
        set(stripped "${val}")
        string(REGEX REPLACE "\\[[^]]*\\]" "" stripped "${stripped}")
        string(REPLACE "\\@XSPE_SEMI@" "" stripped "${stripped}")
        if(stripped MATCHES "@XSPE_SEMI@")
            string(REPLACE "@XSPE_SEMI@" ";" shown "${val}")
            string(APPEND bad "${rel}: ${kind} has an unescaped ';' outside [...] (write [;]): \"${shown}\"\n")
        endif()
    endwhile()
endforeach()
if(checked LESS 50)
    message(FATAL_ERROR "only ${checked} CTest regular expressions found under tests/: the search is broken")
endif()
if(NOT bad STREQUAL "")
    message(FATAL_ERROR "${bad}")
endif()
message("ok: ${checked} CTest regular expressions have no bare ';'")
