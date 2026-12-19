# SPDX-License-Identifier: GPL-3.0-or-later
# levels.cmake: the Android back ends built at the representative API levels, each by its band's NDK
# (cmake/androidapi.cmake, docs/android.md "Level bands"), in script mode. A back end is built at a level only where
# its host row allows it; a level whose NDK is not given is said and passed over. The static x86 probes (API 9 by
# r14b, API 19 by r23c) are also run: FreeBSD's linuxulator runs a static Android executable (no linker).
# cmake -DSRC=<source> -DNDKS=<dir holding ndk-r10e, ndk-r14b, ndk-r23c, ndk-r30> -DOUT=<scratch> [-DLDPATH=<dir>]
#   -P levels.cmake
cmake_minimum_required(VERSION 3.28)
include(${SRC}/cmake/hostrow.cmake)
include(${SRC}/cmake/androidapi.cmake)
set(R ${SRC}/tools/ctil/resolute)
file(MAKE_DIRECTORY ${OUT})
set(defs -DCTIL_PREFIX=kit "-DCTIL_ENV_PREFIX=\"KIT_\"" -I${R}/common -I${R}/android -I${R}/unix -I${R}/hid -I${R}/window -O2 -Wall -Werror)
# level|abi|rooted
set(cases "3|armeabi|ON" "9|x86|ON" "16|armeabi-v7a|ON" "19|x86|ON" "21|arm64-v8a|OFF" "21|arm64-v8a|ON"
    "26|arm64-v8a|OFF" "30|arm64-v8a|OFF" "30|arm64-v8a|ON")
# source|its row's platforms (switch.cmake)|its definitions
set(backends "unix/tinyalsa.c|android+root|" "unix/evdev.c|android+root|" "android/opensles.c|android+app|"
    "android/aaudio.c|android>=26+app|" "android/ainput.c|android+app|" "android/app.c|android+app|"
    "android/state.c|android+app|"
    "window/winand.c|android>=29+app|-DCTIL_WINDOW_ANDROID -DCTIL_WINDOW_ANDROID_SC"
    "window/winand.c|android+app|-DCTIL_WINDOW_ANDROID -DCTIL_WINDOW_ANDROID_NDK -DCTIL_WINDOW_NO_VULKAN"
    "window/winkms.c|android>=21+root|-DCTIL_WINDOW_ANDROID -DCTIL_WINDOW_ANDROID_KMS -DCTIL_WINDOW_NO_VULKAN"
    "window/winkms.c|android+root|-DCTIL_WINDOW_ANDROID -DCTIL_WINDOW_ANDROID_FBDEV -DCTIL_WINDOW_NO_VULKAN")
set(env "")
if(LDPATH)
    set(env ${CMAKE_COMMAND} -E env LD_LIBRARY_PATH=${LDPATH})
endif()
set(fails 0)
foreach(c IN LISTS cases)
    string(REPLACE "|" ";" c "${c}")
    list(GET c 0 api)
    list(GET c 1 abi)
    list(GET c 2 rooted)
    xspe_android_ndk_for(${api} ndk)
    if(NOT EXISTS ${NDKS}/ndk-${ndk})
        message(STATUS "levels: API ${api} ${abi}: no ${NDKS}/ndk-${ndk}, passed over")
        continue()
    endif()
    xspe_android_cc(${NDKS}/ndk-${ndk} ${api} ${abi} cc flags err)
    if(err)
        message(SEND_ERROR "levels: API ${api} ${abi}: ${err}")
        math(EXPR fails "${fails} + 1")
        continue()
    endif()
    set(built "")
    foreach(b IN LISTS backends)
        string(REPLACE "|" ";" b "${b}")
        list(GET b 0 file)
        list(GET b 1 toks)
        list(GET b 2 bdefs)
        separate_arguments(bdefs UNIX_COMMAND "${bdefs}")
        xspe_host_row_ok("${toks}" android Android ${api} ${rooted} ok why)
        if(NOT ok)
            continue()
        endif()
        get_filename_component(stem ${file} NAME_WE)
        if(bdefs)
            list(GET bdefs 1 last)
            string(REGEX REPLACE ".*_([A-Z]+)$" "\\1" kind "${last}")
            string(TOLOWER "${kind}" kind)
            set(stem ${stem}-${kind})
        endif()
        set(std c99)
        if(file MATCHES "android/|window/")
            set(std c11)
        endif()
        execute_process(COMMAND ${env} ${cc} ${flags} -std=${std} ${defs} ${bdefs} -c ${R}/${file}
                -o ${OUT}/${stem}-${api}-${abi}-${rooted}.o
            RESULT_VARIABLE rc ERROR_VARIABLE e OUTPUT_VARIABLE e)
        if(rc)
            message(SEND_ERROR "levels: API ${api} ${abi} rooted=${rooted}: ${file} does not build:\n${e}")
            math(EXPR fails "${fails} + 1")
        else()
            list(APPEND built ${stem})
        endif()
    endforeach()
    message(STATUS "levels: API ${api} ${abi} rooted=${rooted} (NDK ${ndk}): ${built}")
    # a rooted level's probe: a static (below 21) or PIE executable with the rooted back ends linked
    if(rooted)
        xspe_android_link(${api} ${rooted} link)
        set(lflags -static)
        if(link STREQUAL "pie")
            set(lflags -fPIE -pie)
        endif()
        set(exe ${OUT}/probe-${api}-${abi})
        execute_process(COMMAND ${env} ${cc} ${flags} -std=c99 ${defs} ${lflags} ${SRC}/tests/android/probe.c
                ${OUT}/tinyalsa-${api}-${abi}-${rooted}.o ${OUT}/evdev-${api}-${abi}-${rooted}.o -o ${exe}
            RESULT_VARIABLE rc ERROR_VARIABLE e OUTPUT_VARIABLE e)
        if(rc)
            message(SEND_ERROR "levels: API ${api} ${abi}: the probe does not link:\n${e}")
            math(EXPR fails "${fails} + 1")
        elseif(abi STREQUAL "x86" AND link STREQUAL "static" AND CMAKE_HOST_SYSTEM_NAME STREQUAL "FreeBSD")
            execute_process(COMMAND ${exe} TIMEOUT 30 RESULT_VARIABLE rc OUTPUT_VARIABLE o ERROR_VARIABLE o)
            if(o MATCHES "32 bit bionic libc only accepts pid")
                # bionic's 32-bit pthread_mutex_t holds a 16-bit pid (from API 19): the host's pid was larger
                message(STATUS "levels: API ${api} x86: not run, the host's pid is above 65535 (32-bit bionic)")
            elseif(NOT rc EQUAL 0 OR NOT o MATCHES "probe: ok")
                message(SEND_ERROR "levels: API ${api} x86: the probe ran with ${rc}:\n${o}")
                math(EXPR fails "${fails} + 1")
            else()
                message(STATUS "levels: API ${api} x86: the static probe ran (linuxulator): ${o}")
            endif()
        endif()
    endif()
endforeach()
if(fails)
    message(FATAL_ERROR "levels: ${fails} failures")
endif()
message(STATUS "levels: every level as expected")
