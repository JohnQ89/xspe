# SPDX-License-Identifier: GPL-3.0-or-later
# A project with the CPU hosts' facts, the PS3's machine.cmake and cmake/switch.cmake alone, configured by
# threadshost.cmake
cmake_minimum_required(VERSION 3.28)
project(threadshost NONE)
set(XSPE_MACHINE ps3)
include(${XSPE_SRC}/cmake/hostdefault.cmake)
xspe_cpu_hosts(hosts)
include(${XSPE_SRC}/src/sys/ps3/machine.cmake)
include(${XSPE_SRC}/cmake/switch.cmake)
message(STATUS "threads-host ${XSPE_THREADS_HOST}, ppc-cas ${XSPE_PPC_CAS}, from ${XSPE_SWITCH_FROM_threads-host}")
