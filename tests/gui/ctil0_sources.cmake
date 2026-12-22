# SPDX-License-Identifier: GPL-3.0-or-later
# The two builds of ctil compile the same sources: tools/ctil/CMakeLists.txt's ctil_objs, and BTILSRCS of
# tools/gui/Makefile, which builds the GUI's ctil0 with make alone (the release archives do). A source in one
# list and not in the other is an undefined reference in the build that no other test runs.
cmake_minimum_required(VERSION 3.28)

file(READ "${SRC}/tools/ctil/CMakeLists.txt" cm)
string(REGEX MATCH "add_library\\(ctil_objs OBJECT[^)]*\\)" cm "${cm}")
string(REGEX MATCHALL "[A-Za-z0-9_]+\\.c" cm "${cm}")
file(READ "${SRC}/tools/gui/Makefile" mk)
string(REPLACE "\\\n" " " mk "${mk}")
string(REGEX MATCH "\nBTILSRCS =[^\n]*" mk "${mk}")
string(REGEX MATCHALL "[A-Za-z0-9_]+\\.c" mk "${mk}")
if(NOT cm OR NOT mk)
    message(FATAL_ERROR "no list read: ctil_objs is \"${cm}\", BTILSRCS is \"${mk}\"")
endif()
# what the CMake build adds outside ctil_objs: the tree's paths, and the engines' library (none in ctil0)
list(REMOVE_ITEM mk paths.c engines0.c)

set(only_cm ${cm})
list(REMOVE_ITEM only_cm ${mk})
set(only_mk ${mk})
list(REMOVE_ITEM only_mk ${cm})
if(only_cm OR only_mk)
    message(FATAL_ERROR "ctil's sources differ:\n  only in tools/ctil/CMakeLists.txt (ctil_objs): ${only_cm}\n"
        "  only in tools/gui/Makefile (BTILSRCS): ${only_mk}")
endif()
