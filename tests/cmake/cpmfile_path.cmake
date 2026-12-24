# SPDX-License-Identifier: GPL-3.0-or-later
# xspe_cpm_file with a cache named with backslashes, as a Windows CPM_SOURCE_CACHE is: the path has slashes. The file
# is one in the cache already, so nothing is downloaded. Elsewhere than on Windows, a cache with a colon is found too.
# cmake -DPROJECT_SOURCE_DIR=<xspe> -DOUT=<dir> -P cpmfile_path.cmake
cmake_minimum_required(VERSION 3.28)
include(${PROJECT_SOURCE_DIR}/cmake/cpmfile.cmake)
file(REMOVE_RECURSE "${OUT}")
file(WRITE "${OUT}/pkg/1/a.raw" "x")
file(SHA512 "${OUT}/pkg/1/a.raw" hash)
string(REPLACE "/" "\\" CPM_SOURCE_CACHE "${OUT}")
set(json "{\"k\": {\"url\": \"https://example.invalid/a.raw\", \"version\": \"1\", \"package\": \"pkg\", \"hash\": \"${hash}\"}}")
xspe_cpm_file("${json}" k got "no file")
if(NOT got STREQUAL "${OUT}/pkg/1/a.raw")
    message(FATAL_ERROR "xspe_cpm_file gave '${got}', not '${OUT}/pkg/1/a.raw'")
endif()
if(NOT CMAKE_HOST_WIN32)
    set(CPM_SOURCE_CACHE "${OUT}/a:b")
    file(WRITE "${CPM_SOURCE_CACHE}/pkg/1/a.raw" "x")
    xspe_cpm_file("${json}" k got "no file")
    if(NOT got STREQUAL "${OUT}/a:b/pkg/1/a.raw")
        message(FATAL_ERROR "xspe_cpm_file gave '${got}', not '${OUT}/a:b/pkg/1/a.raw'")
    endif()
endif()
