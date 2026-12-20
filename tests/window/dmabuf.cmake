# SPDX-License-Identifier: GPL-3.0-or-later
# Vulkan on x11_raw / x11_raw_iouring with no WSI (dmabuf.c): compiled, run on an Xvfb of its own with lavapipe
# (LVP) only. "skipped" with what was missing (lavapipe exports no dma-buf; Xvfb has no DRI3): compiled only then.
# cmake -DCC=... -DRT=<resolute dir> -DT=<tests/window> -DOUT=dir [-DHOST=x11_raw|x11_raw_iouring]
#       -DVKINC=... -DVKLIB=... -DLVP=icd.json -P dmabuf.cmake
cmake_minimum_required(VERSION 3.28)
if(NOT HOST)
    set(HOST x11_raw)
endif()
set(tag dmabuf_${HOST})
set(hdef -DCTIL_WINDOW_X11_RAW)
if(HOST STREQUAL "x11_raw_iouring")
    set(hdef -DCTIL_WINDOW_X11_RAW_IOURING)
endif()
file(MAKE_DIRECTORY ${OUT}/${tag})
execute_process(COMMAND ${CC} -std=c99 -O1 -Wall -Wextra -Werror -DCTIL_PREFIX=t_ "-DCTIL_WINDOW_HOST=\"${HOST}\""
        -DCTIL_WINDOW_X11 ${hdef} -DKIT_MODEL_WINDOW_DYNAMIC=1 -I${RT}/common -I${RT}/window
        -I${RT}/vulkan -I${VKINC} -I/usr/local/include ${T}/dmabuf.c ${RT}/window/window.c ${RT}/window/winxraw.c
        ${VKLIB} -L/usr/local/lib -lxcb -o ${OUT}/${tag}/dmabuf
    ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "dmabuf.c (${HOST}): ${err}")
endif()
if(NOT EXISTS ${LVP})
    message("skipped: no lavapipe (${LVP})")
    return()
endif()
execute_process(COMMAND ${CMAKE_COMMAND} -E env VK_DRIVER_FILES=${LVP} VK_ICD_FILENAMES=${LVP}
        sh ${T}/xvfb.sh ${OUT}/${tag} ${OUT}/${tag}/dmabuf
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
message("${out}${err}")
if(rc EQUAL 77 OR "${out}" MATCHES "skipped")
    message("skipped (compiled only)")
elseif(NOT rc EQUAL 0)
    message(FATAL_ERROR "dma-buf on ${HOST}: exit ${rc}")
endif()
