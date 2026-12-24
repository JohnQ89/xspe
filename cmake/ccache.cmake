# SPDX-License-Identifier: GPL-3.0-or-later
# XSPE_CCACHE: the C compiler through ccache, which keeps each compilation by its inputs and gives the
# object back to a build that compiles the same.
#   ON       through ccache (default when ccache is installed and no CMAKE_C_COMPILER_LAUNCHER is set);
#            an error when it is not installed, or when another launcher is set
#   (empty)  auto: through ccache when it is installed and no CMAKE_C_COMPILER_LAUNCHER is set (one that is set
#            stays as it is)
#   OFF      no launcher from here: the build as without ccache
# Another tree's object: ccache names a compilation by its command line and what it reads, and writes each path under
# its base directory from the folder it compiles in. The base is the source tree when the build folder is in it
# (<tree>/build): a new clone or worktree, built in the same place in its tree, then takes every object that a tree of
# the same bytes compiled, wherever the two are. With the build folder outside, the path from it to the sources names
# the tree, so the base is the build folder, and only a compilation whose paths are all in it is taken: kit.c's, the
# costliest (cmake/kit.cmake gives it the resolutes' headers by a link there). The configure says so.
# Debug information (RelWithDebInfo, the default) would name the build folder, and ccache then keeps an object for that
# folder alone (its hash_dir): -ffile-prefix-map names it "." instead. So the object is the same from every tree, and so
# is ctil, whose own cache of runs (XSPE_CTIL_CACHE) goes by its bytes. The price: the sources stand there from the
# build folder (../tools/...), as in a compiler's messages. gdb and objdump -S find them when they start in the build
# folder; from elsewhere gdb needs "set substitute-path . <build folder>". XSPE_CCACHE=OFF builds with whole paths.
# XSPE_CCACHE_DIR: ccache's folder for this build, as XSPE_SEARCH_CACHE and XSPE_CTIL_CACHE name theirs.
#   (empty)        the environment variable CCACHE_DIR at the first configure when it is set, else ccache's
#                  own (its configuration's, ~/.cache/ccache)
#   /an/abs/path   that folder; any other value stops the configure, named

include(CheckCCompilerFlag)

# xspe_ccache_env(<out> <flag out> <source tree> <build folder> <ccache's folder, or empty>): ccache's settings for that
# build, NAME=VALUE each, and the compiler's flag that names the build folder "." in debug information and __FILE__
function(xspe_ccache_env out flag source build dir)
    set(base "${build}")
    # is the build folder in the source tree? By words the menu's own reader of CMake knows (tools/gui/cmk.c)
    string(FIND "${build}/" "${source}/" at)
    if(at EQUAL 0)
        set(base "${source}")
    endif()
    set(env "CCACHE_BASEDIR=${base}")
    if(dir)
        list(APPEND env "CCACHE_DIR=${dir}")
    endif()
    set(${out} ${env} PARENT_SCOPE)
    set(${flag} "-ffile-prefix-map=${build}=." PARENT_SCOPE)
endfunction()

# xspe_ccache_setup(): XSPE_CCACHE, and the launcher when it is ours (xspe_ccache then holds ccache's path,
# xspe_ccache_settings its settings)
macro(xspe_ccache_setup)
    set(_xspe_ccache_default "")
    if(NOT DEFINED XSPE_CCACHE AND NOT CMAKE_C_COMPILER_LAUNCHER)
        find_program(XSPE_CCACHE_PROGRAM ccache)
        if(XSPE_CCACHE_PROGRAM)
            set(_xspe_ccache_default "ON")
        endif()
    endif()
    set(XSPE_CCACHE "${_xspe_ccache_default}" CACHE STRING
        "compile through ccache (ON when ccache is installed and no CMAKE_C_COMPILER_LAUNCHER is set; OFF; empty: auto)")
    set(XSPE_CCACHE_DIR "$ENV{CCACHE_DIR}" CACHE STRING
        "ccache's folder for this build (empty: the environment's CCACHE_DIR at the first configure, else ccache's own)")
    if(XSPE_CCACHE_DIR AND NOT IS_ABSOLUTE "${XSPE_CCACHE_DIR}")
        message(FATAL_ERROR "XSPE_CCACHE_DIR=${XSPE_CCACHE_DIR} is not an absolute path (empty takes the "
            "environment's CCACHE_DIR at the first configure, else ccache's own folder)")
    endif()
    set(xspe_ccache "")
    if(NOT XSPE_CCACHE STREQUAL "" AND NOT XSPE_CCACHE STREQUAL "ON" AND NOT XSPE_CCACHE STREQUAL "OFF")
        message(FATAL_ERROR "XSPE_CCACHE=${XSPE_CCACHE} is none of ON, OFF and empty (empty: through ccache when "
            "it is installed and no CMAKE_C_COMPILER_LAUNCHER is set)")
    endif()
    if(XSPE_CCACHE STREQUAL "OFF")
        message(STATUS "ccache: OFF (XSPE_CCACHE)")
    elseif(CMAKE_C_COMPILER_LAUNCHER)
        if(XSPE_CCACHE STREQUAL "ON")
            message(FATAL_ERROR "XSPE_CCACHE=ON with CMAKE_C_COMPILER_LAUNCHER=${CMAKE_C_COMPILER_LAUNCHER}: "
                "one launcher or the other")
        endif()
        message(STATUS "ccache: not set from here, CMAKE_C_COMPILER_LAUNCHER is ${CMAKE_C_COMPILER_LAUNCHER}")
    else()
        find_program(XSPE_CCACHE_PROGRAM ccache)
        if(XSPE_CCACHE_PROGRAM)
            set(xspe_ccache ${XSPE_CCACHE_PROGRAM})
            # not in the cache: a later configure sets it again, and one given on the command line stays the user's
            xspe_ccache_env(xspe_ccache_settings xspe_ccache_flag "${CMAKE_SOURCE_DIR}" "${CMAKE_BINARY_DIR}"
                "${XSPE_CCACHE_DIR}")
            set(CMAKE_C_COMPILER_LAUNCHER ${CMAKE_COMMAND} -E env ${xspe_ccache_settings} ${xspe_ccache})
            check_c_compiler_flag("${xspe_ccache_flag}" XSPE_FILE_PREFIX_MAP_OK)
            if(XSPE_FILE_PREFIX_MAP_OK)
                add_compile_options("${xspe_ccache_flag}")
            endif()
            list(JOIN CMAKE_C_COMPILER_LAUNCHER " " xspe_ccache_text)
            message(STATUS "ccache: ${xspe_ccache_text}")
            if(NOT "CCACHE_BASEDIR=${CMAKE_SOURCE_DIR}" IN_LIST xspe_ccache_settings)
                message(STATUS "ccache: the build folder ${CMAKE_BINARY_DIR} is outside the source tree "
                    "${CMAKE_SOURCE_DIR}: of what another tree compiled it takes kit.c's object alone "
                    "(one in the tree, as ${CMAKE_SOURCE_DIR}/build, takes all)")
            endif()
        elseif(XSPE_CCACHE STREQUAL "ON")
            message(FATAL_ERROR "XSPE_CCACHE=ON and no ccache on the PATH (XSPE_CCACHE_PROGRAM=${XSPE_CCACHE_PROGRAM})")
        else()
            message(STATUS "ccache: not installed, the build compiles without it")
        endif()
    endif()
endmacro()
