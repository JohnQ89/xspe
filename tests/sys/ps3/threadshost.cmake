# SPDX-License-Identifier: GPL-3.0-or-later
# The PS3's lle has its two PPU threads on host threads on x86-64 alone (src/sys/ps3/machine.cmake,
# XSPE_MACHINE_THREADS_ORDER): off on the other CPU hosts, and ON given there is refused with the reason, by its old
# name too. hle and mle have them on every host.
# cmake -DSRC=<source tree> -DOUT=<scratch dir> -P threadshost.cmake
cmake_minimum_required(VERSION 3.28)
set(failed "")
# CASE: name; -D arguments; the run ok (1) or refused (0); the output wanted
macro(check name args ok want)
    set(dir ${OUT}/${name})
    file(REMOVE_RECURSE ${dir})
    file(MAKE_DIRECTORY ${dir})
    execute_process(COMMAND ${CMAKE_COMMAND} -S ${SRC}/tests/sys/ps3/threadshost -B ${dir} -DXSPE_SRC=${SRC} ${args}
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
    set(all "${out}${err}")
    string(REGEX REPLACE "[ \t\n]+" " " flat "${all}")
    if(${ok} AND NOT rc EQUAL 0)
        string(APPEND failed "\n  ${name}: configure failed (${rc}): ${all}")
    elseif(NOT ${ok} AND rc EQUAL 0)
        string(APPEND failed "\n  ${name}: configured, and should be refused: ${all}")
    elseif(NOT flat MATCHES "${want}")
        string(APPEND failed "\n  ${name}: no \"${want}\" in: ${all}")
    endif()
    message(STATUS "${name}: done")
endmacro()

check(lle-x86 "-DXSPE_MODE=lle;-DXSPE_HOST=x86" 1 "threads-host ON, ppc-cas ON, from src/sys/ps3/machine.cmake")
check(lle-x86-off "-DXSPE_MODE=lle;-DXSPE_HOST=x86;-DXSPE_THREADS_HOST=OFF" 1
    "threads-host OFF, ppc-cas OFF, from -DXSPE_THREADS_HOST")
foreach(h a64 ppc rv64 i386)
    check(lle-${h} "-DXSPE_MODE=lle;-DXSPE_HOST=${h}" 1 "threads-host OFF, ppc-cas OFF, from src/sys/ps3/machine.cmake")
    check(lle-${h}-on "-DXSPE_MODE=lle;-DXSPE_HOST=${h};-DXSPE_THREADS_HOST=ON" 0
        "XSPE_THREADS_HOST=ON with XSPE_MACHINE=ps3, XSPE_MODE=lle and XSPE_HOST=${h}: this .* strong memory order")
endforeach()
check(lle-a64-old-name "-DXSPE_MODE=lle;-DXSPE_HOST=a64;-DXSPE_THREADS=host" 0
    "XSPE_THREADS_HOST=ON with XSPE_MACHINE=ps3, XSPE_MODE=lle and XSPE_HOST=a64")
check(hle-a64 "-DXSPE_MODE=hle;-DXSPE_HOST=a64" 1 "threads-host ON, ppc-cas ON, from src/sys/ps3/machine.cmake")
if(failed)
    message(FATAL_ERROR "the PS3's host threads:${failed}")
endif()
message(STATUS "the PS3's host threads: every case as wanted")
