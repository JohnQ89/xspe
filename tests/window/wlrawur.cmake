# SPDX-License-Identifier: GPL-3.0-or-later
# wayland_raw_iouring refusal check (wlrawur.c): builds winwlraw.c with CTIL_WINDOW_WAYLAND_RAW_IOURING and
# verifies that a kernel or seccomp filter refusing io_uring_setup is reported once without falling back.
# cmake -DCC=... -DRT=<resolute dir> -DT=<tests/window> -DOUT=dir -P wlrawur.cmake
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY ${OUT}/wlrawur)
execute_process(COMMAND ${CC} -std=c99 -O1 -Wall -Wextra -Werror -DCTIL_PREFIX=t_
        "-DCTIL_WINDOW_HOST=\"wayland_raw_iouring\"" -DCTIL_WINDOW_WAYLAND -DCTIL_WINDOW_WAYLAND_RAW_IOURING
        -DCTIL_WINDOW_NO_VULKAN
        -I${RT}/common -I${RT}/window
        ${T}/wlrawur.c ${RT}/window/window.c ${RT}/window/winwlraw.c
        -o ${OUT}/wlrawur/wlrawur
    ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "wlrawur.c: ${err}")
endif()
execute_process(COMMAND ${OUT}/wlrawur/wlrawur
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
message("${out}${err}")
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "wlrawur: exit ${rc}")
endif()
