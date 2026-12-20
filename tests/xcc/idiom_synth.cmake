# SPDX-License-Identifier: GPL-3.0-or-later
# End-to-end test for declarative Lisp loop-idiom synthesis in cbcaot / cbcaot_a64:
# 1. Compiles plain byte-at-a-time C loops with PATH=/nonexistent xcc --standalone (baseline SSE2).
# 2. Verifies bit-exactness across lengths 0..4096, alignments 0..31, forward/backward overlaps,
#    and sentinel/bounded scans, plus verifies synthesized copy/fill beats scalar byte loops.
# 3. Verifies AArch64 NEON lowering compiles cleanly to an AArch64 ELF object when cbcaot_a64 exists.
# cmake -DXCC=... [-DCBCAOT_A64=...] -DSRC=... -DOUT=... -P idiom_synth.cmake
cmake_minimum_required(VERSION 3.28)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT})

set(ENV{PATH} "/nonexistent")

# 1. Baseline standalone executable (zero system C compiler)
execute_process(COMMAND ${XCC} --standalone ${SRC} -o ${OUT}/idiom_synth
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc --standalone idiom_synth.c failed (${rc}):\n${o}${e}")
endif()

execute_process(COMMAND ${OUT}/idiom_synth bench
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
if(NOT rc EQUAL 0 OR NOT o MATCHES "idiom_synth ok")
    message(FATAL_ERROR "idiom_synth baseline run failed (${rc}):\n${o}${e}")
endif()

# 2. Optional AArch64 cross-compile object check (verifies all A64 NEON DEFINSN encodings)
if(CBCAOT_A64 AND LIBC)
    set(a64_lib)
    foreach(f start.c stdio.c sys.c malloc.c string.c ctype.c stdlib.c)
        list(APPEND a64_lib ${LIBC}/${f})
    endforeach()
    execute_process(COMMAND ${XCC} -t aarch64-aapcs --native --exe ${OUT}/idiom_a64.cbc ${SRC} ${a64_lib}
        OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc -t aarch64-aapcs idiom_synth.c failed (${rc}):\n${o}${e}")
    endif()
    execute_process(COMMAND ${CBCAOT_A64} ${OUT}/idiom_a64.cbc
        OUTPUT_FILE ${OUT}/idiom_a64.o ERROR_VARIABLE e RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "cbcaot_a64 idiom_synth failed (${rc}):\n${e}")
    endif()
    file(SIZE ${OUT}/idiom_a64.o a64_sz)
    if(a64_sz LESS 1024)
        message(FATAL_ERROR "cbcaot_a64 emitted unexpectedly tiny object (${a64_sz} bytes)")
    endif()
endif()
