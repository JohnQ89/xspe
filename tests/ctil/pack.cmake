# SPDX-License-Identifier: GPL-3.0-or-later
# ctil_pack: tests/ctil/pack_try.c in an empty folder; what it prints on a fault says which.
# cmake -DPROGRAM=<ctil_pack> -DOUT=<dir> -P pack.cmake
cmake_minimum_required(VERSION 3.28)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT})
execute_process(COMMAND ${PROGRAM} ${OUT} OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
message("${out}${err}")
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "ctil_pack: exit ${rc}")
endif()
file(REMOVE_RECURSE ${OUT}) # 60 MB
