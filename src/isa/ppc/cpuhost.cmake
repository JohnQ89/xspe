# SPDX-License-Identifier: GPL-3.0-or-later
# PowerPC 64-bit (PPU) as the build's CPU host (src/files.cmake reads every ISA's cpuhost.cmake: an ISA with one
# is a CPU host):
#   PROCESSORS  the CMAKE_SYSTEM_PROCESSOR names (a regex) whose default host it is (cmake/hostdefault.cmake)
#   REC_FAMILY  the recompiler's host layer that writes its code (src/rec/emit<family>.lisp, gen<family>.lisp),
#               none when it has no layer yet (src/files.cmake then names what it lacks)
# Its calling convention is a fact of the ABI (src/core/abi.lisp, DEFABI's :host), and its register names one of
# the ISA (DEFABI-ISA).
# emitppc.lisp / genppc.lisp emit big-endian PPC64 ELFv1 (16-byte OPD) code only (PS3 GameOS LV2 and glibc
# ppc64 BE); little-endian ppc64le and big-endian ELFv2 targets (musl, FreeBSD BE) have no host layer yet
# and are refused by name in src/rec/files.cmake.
set(XSPE_CPU_HOST_PROCESSORS_ppc "^(ppc64|PPC64|powerpc64|POWERPC64|ppc64le|PPC64LE|powerpc64le|POWERPC64LE)$")
if(NOT CMAKE_SYSTEM_PROCESSOR MATCHES "^(ppc64le|PPC64LE|powerpc64le|POWERPC64LE)$"
        AND NOT CMAKE_SYSTEM_NAME STREQUAL "FreeBSD")
    set(XSPE_CPU_HOST_REC_FAMILY_ppc ppc)
endif()
