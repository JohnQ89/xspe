# SPDX-License-Identifier: GPL-3.0-or-later
# --input-dev none while somebody uses the host (hand.lisp, with the unix and vulkan resolutes, no GPU used). The input
# back end is handdev.c: a hand on the keyboard, the gamepads and the pointer that is another one at every read. With
# the option each deterministic run must end on the same instructions and state, those of the same machine built with
# no input device (the back end none), alone and under a pad script, which still reaches the guest; a run that is not
# deterministic reads no device either. Without it the hand must reach a deterministic run, which may be played, and
# the run says so and names the option. A device path is refused by name, as this back end takes none; the evdev back
# end (a third binary, EVDEV_INPUT's: handev.lisp's build model) takes one, and none.
# cmake -DCTIL=... -DCC=... -DRT=<resolute dir> -DVKINC=... -DVKLIB=... -DINPUT="files" -DEVDEV_INPUT="files"
#       -DOUT=dir -P hand.cmake
cmake_minimum_required(VERSION 3.28)
# ctil's options from the test (-DCTIL_OPTS=@<file>, tests/CMakeLists.txt): ctil reads no environment variable
if(CTIL_OPTS)
    list(APPEND CTIL ${CTIL_OPTS})
endif()
include(${CMAKE_CURRENT_LIST_DIR}/../caches.cmake)
include(${CMAKE_CURRENT_LIST_DIR}/../prefix.cmake)
file(MAKE_DIRECTORY ${OUT})
execute_process(COMMAND ${CTIL} --emit ${OUT}/hand.c ${ctil_cache_args} -R unix,vulkan ${ctil_prefix} ${INPUT}
    ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "ctil --emit failed: ${err}")
endif()
set(flags -std=c99 -ffp-contract=off -O2 -Wall -Wextra -Werror -Wno-unused-variable -Wno-unused-label -Wno-unused-parameter
    -Wno-unused-function -Wno-unused-but-set-variable ${cc_prefix})
set(rt_srcs ${RT}/unix/unix.c ${RT}/unix/media.c ${RT}/unix/oss.c ${RT}/vulkan/vulkan.c ${RT}/vulkan/present.c)
xspe_cc_build(${OUT}/hand
    FLAGS ${flags} -DCTIL_INPUT_EXTERN -I${RT}/common -I${RT}/unix -I${RT}/vulkan -I${VKINC}
    SOURCES ${OUT}/hand.c ${rt_srcs} ${CMAKE_CURRENT_LIST_DIR}/handdev.c
    LINK ${VKLIB} -lm -pthread)
xspe_cc_build(${OUT}/nohand
    FLAGS ${flags} -I${RT}/common -I${RT}/unix -I${RT}/vulkan -I${VKINC}
    SOURCES ${OUT}/hand.c ${rt_srcs}
    LINK ${VKLIB} -lm -pthread)

# the summary line of BIN's run with ARGS, into VAR
function(end_of var bin)
    execute_process(COMMAND ${OUT}/${bin} --no-gpu --frames 200 ${ARGN} image
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0 OR NOT out MATCHES "run: instructions [^\n]*")
        message(FATAL_ERROR "${bin} ${ARGN}: exit ${rc}\n${out}${err}")
    endif()
    set(${var} "${CMAKE_MATCH_0}" PARENT_SCOPE)
    set(${var}_out "${out}" PARENT_SCOPE)
endfunction()

file(WRITE ${OUT}/script.pad "20 press up\n25 release up\n50 stick L 1 0\n60 neutral\n70 key a\n")
set(failed "")
foreach(case "alone|" "scripted|--pad-script;${OUT}/script.pad")
    string(FIND "${case}" "|" at)
    string(SUBSTRING "${case}" 0 ${at} name)
    math(EXPR at "${at} + 1")
    string(SUBSTRING "${case}" ${at} -1 args)
    end_of(want nohand --deterministic ${args})
    message("${name}, no device: ${want}")
    foreach(i RANGE 1 5)
        end_of(got hand --deterministic --input-dev none ${args})
        message("${name}, a hand on the devices, --input-dev none, run ${i}: ${got}")
        if(NOT got STREQUAL want)
            string(APPEND failed "\n  ${name}, run ${i}: [${got}], not [${want}]")
        endif()
    endforeach()
    if(NOT got_out MATCHES "\nrun: the host's keyboard, pads and pointer are not read \\(--input-dev none\\)")
        string(APPEND failed "\n  ${name}: the run does not say that it reads no device:\n${got_out}")
    endif()
    set(end_${name} "${want}")
endforeach()
if("${end_alone}" STREQUAL "${end_scripted}")
    string(APPEND failed "\n  the pad script did not reach the guest: ${end_alone}")
endif()
if(NOT end_alone MATCHES "reads of a hand 0$")
    string(APPEND failed "\n  the machine with no device read a hand: ${end_alone}")
endif()
end_of(got hand --unpaced --input-dev none)
if(NOT got STREQUAL end_alone)
    string(APPEND failed "\n  --input-dev none, not deterministic: [${got}], not [${end_alone}]")
endif()
# without the option the hand reaches the guest, deterministic or not; a deterministic run says that it may
foreach(time deterministic unpaced)
    end_of(live hand --${time})
    message("--${time}, the devices read: ${live}")
    if(live MATCHES "reads of a hand 0$")
        string(APPEND failed "\n  --${time}: the hand did not reach the guest: ${live}")
    endif()
    string(REGEX MATCH "\nrun: the host's keyboard, pads and pointer are read: [^\n]*--input-dev none" says "${live_out}")
    if((time STREQUAL "deterministic" AND says STREQUAL "") OR (time STREQUAL "unpaced" AND NOT says STREQUAL ""))
        string(APPEND failed "\n  --${time}: only a deterministic run says that it reads the devices, naming the option:\n${live_out}")
    endif()
endforeach()
execute_process(COMMAND ${OUT}/hand --no-gpu --deterministic --frames 1 --input-dev /dev/null image
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
message("--input-dev /dev/null: exit ${rc}: ${err}")
if(NOT rc EQUAL 2 OR NOT err MATCHES "--input-dev takes device paths from the evdev input back end alone, and this build's is none")
    string(APPEND failed "\n  --input-dev /dev/null on another back end: exit ${rc} (wanted 2), and it is not refused by name:\n${out}${err}")
endif()
# evdev: a path (/dev/null, a device that says nothing) and none, each a run that no hand touches
if(CMAKE_HOST_SYSTEM_NAME MATCHES "^(Linux|FreeBSD)$")
    execute_process(COMMAND ${CTIL} --emit ${OUT}/handev.c ${ctil_cache_args} -R unix,vulkan ${ctil_prefix} ${EVDEV_INPUT}
        ERROR_VARIABLE err RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "ctil --emit failed: ${err}")
    endif()
    xspe_cc_build(${OUT}/handev
        FLAGS ${flags} -DCTIL_INPUT_EXTERN -DCTIL_INPUT_EVDEV -I${RT}/common -I${RT}/unix -I${RT}/vulkan -I${VKINC}
        SOURCES ${OUT}/handev.c ${rt_srcs} ${RT}/unix/evdev.c
        LINK ${VKLIB} -lm -pthread)
    foreach(case "/dev/null|read" "none|not read")
        string(REPLACE "|" ";" parts "${case}")
        list(GET parts 0 dev)
        list(GET parts 1 says)
        end_of(got handev --deterministic --input-dev ${dev})
        message("evdev, --input-dev ${dev}: ${got}")
        if(NOT got STREQUAL end_alone OR NOT got_out MATCHES "\nrun: the host's keyboard, pads and pointer are ${says}[ :]")
            string(APPEND failed "\n  evdev, --input-dev ${dev}: wanted [${end_alone}] and a line with \"are ${says}\":\n${got_out}")
        endif()
    endforeach()
endif()
if(failed)
    message(FATAL_ERROR "--input-dev none:${failed}")
endif()
