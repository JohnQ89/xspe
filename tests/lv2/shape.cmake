# SPDX-License-Identifier: GPL-3.0-or-later
# The least program for LV2 and the first one (least.c, first.c), linked as a kit is, have a console's shape (shape.py).
# cmake -DCTIL=<ctil> [-DCTIL_OPTS=@<file>] -DCC=<clang> -DLLD=<ld.lld> -DPYTHON=<python3> -DSRC=<source> -DOUT=<dir>
#       -P shape.cmake
cmake_minimum_required(VERSION 3.28)
include(${SRC}/tools/lv2/lv2prog.cmake)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT})
foreach(p least first)
    xspe_lv2_program(${OUT}/${p}.elf ${CTIL} "${CTIL_OPTS}" ${CC} ${LLD} ${SRC} -Wno-main
        -- ${CMAKE_CURRENT_LIST_DIR}/${p}.c)
endforeach()
execute_process(COMMAND ${PYTHON} ${CMAKE_CURRENT_LIST_DIR}/shape.py ${SRC}/tools/lv2 ${OUT}/least.elf ${OUT}/first.elf
    COMMAND_ERROR_IS_FATAL ANY)
