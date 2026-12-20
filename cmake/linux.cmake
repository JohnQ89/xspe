# SPDX-License-Identifier: GPL-3.0-or-later
include_guard(DIRECTORY)
# Target kernel, independent of the build machine's installed UAPI headers.
function(xspe_linux_version requested)
    set(version "${requested}")
    if(version STREQUAL "auto")
        set(version 6.12)
        if(xspe_host_native AND XSPE_PLATFORM STREQUAL "unix" AND NOT CMAKE_CROSSCOMPILING
           AND CMAKE_SYSTEM_NAME STREQUAL "Linux" AND CMAKE_HOST_SYSTEM_NAME STREQUAL "Linux"
           AND XSPE_HOST STREQUAL xspe_default_cpu_host AND CMAKE_HOST_SYSTEM_VERSION MATCHES "^([0-9]+[.][0-9]+)")
            set(version "${CMAKE_MATCH_1}")
        endif()
    endif()
    if(NOT version MATCHES "^([1-9][0-9]*)[.](0|[1-9][0-9]*)$" OR CMAKE_MATCH_2 GREATER 255)
        message(FATAL_ERROR "XSPE_LINUX_VERSION must be auto or MAJOR.MINOR, got '${requested}'")
    endif()
    math(EXPR code "(${CMAKE_MATCH_1} << 16) | (${CMAKE_MATCH_2} << 8)")
    set(XSPE_LINUX_VERSION_IS "${version}" PARENT_SCOPE)
    set(XSPE_LINUX_VERSION_CODE "${code}" PARENT_SCOPE)
endfunction()

set(XSPE_LINUX_VERSION auto CACHE STRING "Target Linux kernel MAJOR.MINOR (auto: native host, otherwise 6.12)")
xspe_linux_version("${XSPE_LINUX_VERSION}")
