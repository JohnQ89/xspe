# SPDX-License-Identifier: GPL-3.0-or-later
# hostmap.cmake: the header and the linker's options of a build whose guest memory is its machine's declared lines
# (XSPE_HOST_MEM=lines, cmake/i386host.cmake), from the plan that src/core/addrspace.lisp finds.
#
#   cmake -DCTIL=ctil "-DINPUT=files..." -DOUT=<hostmap.h> [-DLINK=<file of linker options>] -P hostmap.cmake
#
# INPUT is core, the build's model, the form, the spaces and src/hostisa/hostmap.lisp, which prints the header.
cmake_minimum_required(VERSION 3.28)
if(CTIL_OPTS)
    list(APPEND CTIL ${CTIL_OPTS})
endif()
execute_process(COMMAND ${CTIL} --eval ${INPUT} OUTPUT_VARIABLE text ERROR_VARIABLE err RESULT_VARIABLE res)
if(NOT res EQUAL 0 OR NOT text MATCHES "#define CTIL_HOST_IMAGE (0x[0-9A-F]+)u")
    message(FATAL_ERROR "hostmap.cmake: no map of the machine's address space (${res})\n${text}${err}")
endif()
file(WRITE ${OUT} "${text}")
if(LINK)
    file(WRITE ${LINK} "-Wl,--image-base=${CMAKE_MATCH_1}\n")
endif()
