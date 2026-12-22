# SPDX-License-Identifier: GPL-3.0-or-later
# A call of LV2 with another number of arguments than src/os/lv2/svc.lisp declares does not compile, and the compiler names
# the call; with its own number it does (count.c). Needs no kit and no linker.
# cmake -DCTIL=<ctil> [-DCTIL_OPTS=@<file>] -DCC=<clang> -DSRC=<source> -DOUT=<dir> -P count.cmake
cmake_minimum_required(VERSION 3.28)
include(${SRC}/tools/lv2/lv2prog.cmake)
file(MAKE_DIRECTORY ${OUT})
xspe_lv2_nums(input kernel ${SRC})
xspe_lv2_generate(${OUT}/lv2nums.h "${CTIL}" "${CTIL_OPTS}" ${SRC} kernel "${kernel}" "${input}")
set(compile ${CC} ${XSPE_LV2_CFLAGS} -std=c99 -O2 -Wall -Wextra -Werror -I${SRC}/tools/ctil/resolute/lv2 -I${OUT}
    -c ${CMAKE_CURRENT_LIST_DIR}/count.c -o ${OUT}/count.o)
execute_process(COMMAND ${compile} RESULT_VARIABLE rc ERROR_VARIABLE err)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "the call with its own arguments does not compile (${rc}): ${err}")
endif()
execute_process(COMMAND ${compile} -DWRONG RESULT_VARIABLE rc ERROR_VARIABLE err)
if(rc EQUAL 0)
    message(FATAL_ERROR "a call of sys_fs_read with three arguments compiles, and it takes four")
elseif(NOT err MATCHES "sys_fs_read takes another number of arguments")
    message(FATAL_ERROR "the call with three arguments is refused for another reason: ${err}")
endif()
