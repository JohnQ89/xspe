# SPDX-License-Identifier: GPL-3.0-or-later
# x11_raw_iouring refusal check (xrawur.c): builds winxraw.c with CTIL_WINDOW_X11_RAW_IOURING and verifies that a
# kernel or seccomp filter refusing io_uring_setup is reported once without falling back.
# cmake -DCC=... -DRT=<resolute dir> -DT=<tests/window> -DOUT=dir -P xrawur.cmake
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY ${OUT}/xrawur)
execute_process(COMMAND ${CC} -std=c99 -O1 -Wall -Wextra -Werror -DCTIL_PREFIX=t_
        "-DCTIL_WINDOW_HOST=\"x11_raw_iouring\"" -DCTIL_WINDOW_X11 -DCTIL_WINDOW_X11_RAW_IOURING
        -DCTIL_WINDOW_NO_VULKAN -DKIT_MODEL_WINDOW_DYNAMIC=1
        -I${RT}/common -I${RT}/window
        ${T}/xrawur.c ${RT}/window/window.c ${RT}/window/winxraw.c
        -o ${OUT}/xrawur/xrawur
    ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xrawur.c: ${err}")
endif()
execute_process(COMMAND ${OUT}/xrawur/xrawur
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
message("${out}${err}")
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xrawur: exit ${rc}")
endif()
