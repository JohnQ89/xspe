# SPDX-License-Identifier: GPL-3.0-or-later
# x86-64 (x86) and IA-32 (i386) as the build's CPU host, both from src/isa/x86 (src/files.cmake reads every
# ISA's cpuhost.cmake: an ISA with one is a CPU host):
#   HOST_NAMES  the CPU host names this ISA provides (default: its directory name)
#   PROCESSORS  the CMAKE_SYSTEM_PROCESSOR names (a regex) whose default host it is (cmake/hostdefault.cmake)
#   REC_FAMILY  the recompiler's host layer that writes its code (src/rec/emit<family>.lisp, gen<family>.lisp),
#               none when it has no layer yet (src/files.cmake then names what it lacks)
#   MEMORY_ORDER  strong: what a thread stores the others see in its order, its loads keep theirs, and a 64-bit access
#               is one access, so that a guest's threads on host threads need a host barrier only between a store and a
#               later load. Not declared, they need the others written too (cmake/switch.cmake, threads-host). IA-32
#               has the order, but a 64-bit access is two
# Their calling conventions are facts of the ABI (src/core/abi.lisp, DEFABI's :host), and their register names
# ones of the ISA (DEFABI-ISA).
set(XSPE_CPU_HOST_NAMES x86 i386)
set(XSPE_CPU_HOST_PROCESSORS_x86 "^(amd64|AMD64|x86_64)$")
set(XSPE_CPU_HOST_REC_FAMILY_x86 x86)
set(XSPE_CPU_HOST_MEMORY_ORDER_x86 strong)
set(XSPE_CPU_HOST_PROCESSORS_i386 "^(i[3-6]86|x86)$")
set(XSPE_CPU_HOST_REC_FAMILY_i386 x86)
