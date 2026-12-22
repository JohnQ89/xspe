# SPDX-License-Identifier: GPL-3.0-or-later
# The dos resolute asks for no function that an MS-DOS kit does not have: dos.c, compiled as cmake/dosplat.cmake
# compiles it, leaves undefined only what dosrt.c defines, the kit's own names, the linker's and the compiler's
# run-time library's (a 64-bit division). A kit links with no C library, so any other name stops its link.
# cmake -DCC=<clang> -DNM=<nm> -DRT=<resolute dir> -DOUT=<dir> -P nolibc.cmake
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY ${OUT})
foreach(f dos dosrt)
    execute_process(COMMAND ${CC} -m32 -march=i486 -ffreestanding -fno-pic -fno-stack-protector -O2 -std=c99
            -DCTIL_PREFIX=kit "-DCTIL_ENV_PREFIX=\"KIT_\"" -DCTIL_MEM_WINDOW=67108864u -DCTIL_ONE_THREAD -DCTIL_AUDIO_NONE
            -DCTIL_INPUT_NONE -I${RT}/dos -I${RT}/unix -I${RT}/common -c ${RT}/dos/${f}.c -o ${OUT}/${f}.o
        RESULT_VARIABLE rc ERROR_VARIABLE err)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "${f}.c does not compile (${rc}): ${err}")
    endif()
endforeach()
execute_process(COMMAND ${NM} -g --defined-only ${OUT}/dosrt.o OUTPUT_VARIABLE defined COMMAND_ERROR_IS_FATAL ANY)
execute_process(COMMAND ${NM} -u ${OUT}/dos.o OUTPUT_VARIABLE wanted COMMAND_ERROR_IS_FATAL ANY)
string(REGEX MATCHALL "[A-Za-z_][A-Za-z_0-9]*\n" wanted "${wanted}")
set(left)
foreach(name IN LISTS wanted)
    string(STRIP "${name}" name)
    if(NOT name MATCHES "^(kit_.*|__init_array_(start|end)|__[a-z]*[dst]i[34])$" AND NOT defined MATCHES " ${name}\n")
        list(APPEND left ${name})
    endif()
endforeach()
if(left)
    list(JOIN left " " left)
    message(FATAL_ERROR "dos.c asks for functions that an MS-DOS kit does not have: ${left}")
endif()
