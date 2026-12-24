# SPDX-License-Identifier: GPL-3.0-or-later
# SDL 3 probe and runtime staging (cmake/sdl3.cmake, tools/gui/cmk.c cm_find on Windows):
#   1. -D overrides system and archive
#   2. system overrides archive (and stages <sys>/bin/SDL3.dll)
#   3. archive fallback when system has none (and stages <pkg>/SDL3.dll)
#   4. half-pair or mismatched prefixes in system are never mixed with each other or with archive
#   5. with -DBUILDER=<xmbtools>: cm_find on Windows prefers .dll.a over .a and searches X/include and X/lib for X/bin on PATH
# cmake -DSRC=<source tree> -DOUT=<scratch dir> [-DBUILDER=<xmbtools>] -P sdl3.cmake
cmake_minimum_required(VERSION 3.28)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT})

set(user_dir ${OUT}/user)
set(sys_dir  ${OUT}/sys)
set(pkg_dir  ${OUT}/pkg)
set(hdr_only ${OUT}/hdr_only)
set(lib_only ${OUT}/lib_only)

foreach(d ${user_dir} ${sys_dir})
    file(MAKE_DIRECTORY ${d}/bin ${d}/include/SDL3 ${d}/lib)
    file(WRITE ${d}/include/SDL3/SDL.h "")
    file(WRITE ${d}/lib/libSDL3.dll.a "")
    file(WRITE ${d}/lib/libSDL3.a "")
    file(WRITE ${d}/bin/SDL3.dll "${d}-dll")
endforeach()

file(MAKE_DIRECTORY ${pkg_dir}/sdl3/include/SDL3 ${pkg_dir}/sdl3/lib)
file(WRITE ${pkg_dir}/sdl3/include/SDL3/SDL.h "")
file(WRITE ${pkg_dir}/sdl3/lib/libSDL3.dll.a "")
file(WRITE ${pkg_dir}/SDL3.dll "pkg-dll")

file(MAKE_DIRECTORY ${hdr_only}/include/SDL3)
file(WRITE ${hdr_only}/include/SDL3/SDL.h "")

file(MAKE_DIRECTORY ${lib_only}/lib)
file(WRITE ${lib_only}/lib/libSDL3.dll.a "")

set(failed "")

if(NOT BUILDER)
    set(proj ${OUT}/proj)
    file(MAKE_DIRECTORY ${proj})
    file(WRITE ${proj}/CMakeLists.txt "cmake_minimum_required(VERSION 3.28)
project(sdl3probe NONE)
set(CMAKE_SYSTEM_NAME Windows)
set(WIN32 TRUE)
set(CMAKE_IGNORE_PATH
    /usr/include /usr/local/include /opt/homebrew/include
    /usr/lib /usr/lib64 /usr/local/lib /usr/lib/x86_64-linux-gnu /usr/lib/aarch64-linux-gnu /opt/homebrew/lib)
include(\"\${XSPE_SRC}/cmake/sdl3.cmake\")
if(xspe_have_sdl3)
    xspe_sdl3_stage_runtime(\"\${CMAKE_BINARY_DIR}\")
endif()
message(STATUS \"RESULT: have=\${xspe_have_sdl3} src=\${XSPE_SDL3_SOURCE} inc=\${XSPE_SDL3_INCLUDE} lib=\${XSPE_SDL3_LIBRARY}\")
")

    function(run_case name args want_res want_dll)
        set(dir ${OUT}/${name})
        file(REMOVE_RECURSE ${dir})
        file(MAKE_DIRECTORY ${dir})
        execute_process(COMMAND ${CMAKE_COMMAND} -S ${proj} -B ${dir} -DXSPE_SRC=${SRC} ${args}
            OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
        set(all "${out}${err}")
        if(NOT rc EQUAL 0)
            string(APPEND failed "\n  ${name}: configure failed (${rc}): ${all}")
        elseif(NOT all MATCHES "${want_res}")
            string(APPEND failed "\n  ${name}: missing \"${want_res}\" in:\n${all}")
        elseif(NOT want_dll STREQUAL "")
            if(NOT EXISTS "${dir}/SDL3.dll")
                string(APPEND failed "\n  ${name}: ${dir}/SDL3.dll was not copied")
            else()
                file(READ "${dir}/SDL3.dll" got_dll)
                if(NOT got_dll STREQUAL "${want_dll}")
                    string(APPEND failed "\n  ${name}: SDL3.dll has \"${got_dll}\", want \"${want_dll}\"")
                endif()
            endif()
        endif()
        set(failed "${failed}" PARENT_SCOPE)
        message(STATUS "${name}: ok")
    endfunction()

    run_case(user-overrides-all
        "-DXSPE_SDL3_INCLUDE=${user_dir}/include;-DXSPE_SDL3_LIBRARY=${user_dir}/lib/libSDL3.dll.a;-DCMAKE_PREFIX_PATH=${sys_dir};-DXSPE_SDL3_BUNDLE=${pkg_dir}/sdl3"
        "RESULT: have=ON src=user inc=${user_dir}/include lib=${user_dir}/lib/libSDL3.dll.a"
        "${user_dir}-dll")

    run_case(system-overrides-archive
        "-DCMAKE_PREFIX_PATH=${sys_dir};-DXSPE_SDL3_BUNDLE=${pkg_dir}/sdl3"
        "RESULT: have=ON src=system inc=${sys_dir}/include lib=${sys_dir}/lib/libSDL3.dll.a"
        "${sys_dir}-dll")

    run_case(archive-fallback
        "-DXSPE_SDL3_BUNDLE=${pkg_dir}/sdl3"
        "RESULT: have=ON src=archive inc=${pkg_dir}/sdl3/include lib=${pkg_dir}/sdl3/lib/libSDL3.dll.a"
        "pkg-dll")

    run_case(no-half-pair-mix
        "-DCMAKE_PREFIX_PATH=${hdr_only};-DXSPE_SDL3_BUNDLE=${pkg_dir}/sdl3"
        "RESULT: have=ON src=archive inc=${pkg_dir}/sdl3/include lib=${pkg_dir}/sdl3/lib/libSDL3.dll.a"
        "pkg-dll")

    run_case(no-cross-prefix-mix
        "-DCMAKE_PREFIX_PATH=${hdr_only}\;${lib_only};-DXSPE_SDL3_BUNDLE=${pkg_dir}/sdl3"
        "RESULT: have=ON src=archive inc=${pkg_dir}/sdl3/include lib=${pkg_dir}/sdl3/lib/libSDL3.dll.a"
        "pkg-dll")

    if(failed)
        message(FATAL_ERROR "cmake_sdl3:${failed}")
    endif()
    message(STATUS "cmake_sdl3: all 5 priority, prefix-match and DLL staging cases passed")
else()
    # Test tools/gui/cmk.c cm_find on Windows: .dll.a before .a and X/bin on PATH -> X/include and X/lib.
    set(script ${OUT}/winfind.cmake)
    file(WRITE ${script} "
set(WIN32 1)
include(\"${SRC}/cmake/sdl3.cmake\")
if(xspe_have_sdl3)
    xspe_sdl3_stage_runtime(\"${OUT}/stage\")
endif()
message(STATUS \"RESULT: have=\${xspe_have_sdl3} src=\${XSPE_SDL3_SOURCE} inc=\${XSPE_SDL3_INCLUDE} lib=\${XSPE_SDL3_LIBRARY}\")
")
    file(MAKE_DIRECTORY ${OUT}/stage)
    execute_process(COMMAND ${CMAKE_COMMAND} -E env "PATH=${sys_dir}/bin"
            ${BUILDER} -P ${script}
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
    set(all "${out}${err}")
    set(want "RESULT: have=ON src=system inc=${sys_dir}/include lib=${sys_dir}/lib/libSDL3.dll.a")
    if(NOT rc EQUAL 0 OR NOT all MATCHES "${want}")
        message(FATAL_ERROR "gui_builder_sdl3 (PATH X/bin -> X/include, X/lib + .dll.a before .a): rc=${rc}\n${all}")
    endif()
    if(NOT EXISTS "${OUT}/stage/SDL3.dll")
        message(FATAL_ERROR "gui_builder_sdl3: ${OUT}/stage/SDL3.dll was not copied")
    endif()
    file(READ "${OUT}/stage/SDL3.dll" got_dll)
    if(NOT got_dll STREQUAL "${sys_dir}-dll")
        message(FATAL_ERROR "gui_builder_sdl3: SDL3.dll has \"${got_dll}\", want \"${sys_dir}-dll\"")
    endif()
    message(STATUS "gui_builder_sdl3: cm_find Windows PATH and .dll.a priority passed")
endif()
