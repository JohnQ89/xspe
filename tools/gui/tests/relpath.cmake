# SPDX-License-Identifier: GPL-3.0-or-later
# tools/gui/tests/relpath.cmake: file(RELATIVE_PATH) and file(SIZE) of the GUI's CMake reader (cmk.c) against CMake's, which
# cmake/vkdevice.cmake and cmake/cache_summary.cmake use. relpath.txt is what cmake 4.3.4 prints for this script, and
# but for the size, which it was not asked, cmake 4.5.1
# (`cmake -P relpath.cmake 2> relpath.txt`); `make check` runs it with the GUI.
foreach(pair
        "/a/b|/a/b/c/d.h" "/a/b|/a/b" "/a/b|/a" "/a/b|/" "/a/b/c|/a/x/y" "/a/bc|/a/b/c" "/a/b|/a/bc"
        "/src|/src/tools/ctil/resolute/vulkan/bans.h" "/src/x|/other/bans.h" "/|/a/b" "/a/b/|/a/b/c"
        "/a/b|/a/b/" "/a//b|/a/b/c")
    string(REPLACE "|" ";" p "${pair}")
    list(GET p 0 dir)
    list(GET p 1 file)
    file(RELATIVE_PATH r "${dir}" "${file}")
    message("[${dir}] [${file}] -> [${r}]")
endforeach()
file(READ "${CMAKE_CURRENT_LIST_FILE}" text)
string(LENGTH "${text}" length)
file(SIZE "${CMAKE_CURRENT_LIST_FILE}" size)
if(size EQUAL length)
    message("size: the length of the text")
else()
    message("size: ${size}, and the text has ${length}")
endif()
