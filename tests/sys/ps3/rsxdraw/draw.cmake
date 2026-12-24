# SPDX-License-Identifier: GPL-3.0-or-later
# ps3_rsxdraw: a PPU program of ours (draw.s) that draws triangles with the RSX, its command and program words
# assembled by name (words.lisp, ctil --eval), linked by ld.lld (draw.ld) and run headless with the CPU's
# rasterizer. What is compared with EXPECTED (tests/goldcmp.cmake): the run's count of flips, draws and clears,
# the program's exit, and the SHA-256 of the frame it flips. The frame is left in OUT/frames.
# -DCTIL= [-DCTIL_OPTS=] -DKIT= -DMC= -DLD= -DSRC= -DOUT= -DEXPECTED= "-DINPUT=<core and RSX files>"
cmake_minimum_required(VERSION 3.28)
if(CTIL_OPTS)
    list(APPEND CTIL ${CTIL_OPTS})
endif()
include(${CMAKE_CURRENT_LIST_DIR}/../../../caches.cmake)
include(${CMAKE_CURRENT_LIST_DIR}/../../../goldcmp.cmake)
function(run out_var)
    execute_process(COMMAND ${ARGN} RESULT_VARIABLE rc OUTPUT_VARIABLE out ERROR_VARIABLE err)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "${ARGN}: ${rc}\n${out}${err}")
    endif()
    set(${out_var} "${out}" PARENT_SCOPE)
endfunction()
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT}/fs ${OUT}/frames)
run(words ${CTIL} --eval ${ctil_cache_args} ${INPUT} ${SRC}/words.lisp)
file(WRITE ${OUT}/words.inc "${words}")
run(out ${MC} --triple=powerpc64-unknown-unknown -filetype=obj -I ${OUT} -o ${OUT}/draw.o ${SRC}/draw.s)
run(out ${LD} -m elf64ppc -static -T ${SRC}/draw.ld -o ${OUT}/draw.elf ${OUT}/draw.o)
run(out ${KIT} --headless --deterministic --input-dev none --frames 1 --insns 1G --dump-frames ${OUT}/frames
    --fs-root ${OUT}/fs ${OUT}/draw.elf)
file(WRITE ${OUT}/log.txt "${out}")
file(GLOB frames ${OUT}/frames/*)
list(LENGTH frames n)
if(NOT n EQUAL 1)
    message(FATAL_ERROR "${n} frames, not 1; see ${OUT}/log.txt\n${out}")
endif()
string(REGEX MATCH "flips [0-9]+, draws [0-9]+, clears [0-9]+" counts "${out}")
string(REGEX MATCH "process exit [0-9]+" exit "${out}")
file(SHA256 ${frames} sha)
golden_check("${counts}\n${exit}\nframe ${sha}\n" "${EXPECTED}")
