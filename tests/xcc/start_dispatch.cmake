# SPDX-License-Identifier: GPL-3.0-or-later
# Build start_dispatch.c with xcc -o (cbcaot --exec) and verify _start load-time CBCDISP1 dispatch
# across native CPUID/HWCAP probing, --cbcaot-cpu-mask=0 SW fallback, and forced feature tiers.
# cmake -DXCC=... -DSRC=... -DINC=... -DOUT=... -P start_dispatch.cmake
cmake_minimum_required(VERSION 3.28)
execute_process(COMMAND ${XCC} -I ${INC} -o ${OUT} ${SRC}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -I ${INC} -o ${OUT} ${SRC} failed (${rc}):\n${out}${err}")
endif()

function(run_case label expect_re)
    execute_process(COMMAND ${OUT} ${ARGN}
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "start_dispatch [${label}] failed (${rc}):\n${out}${err}")
    endif()
    string(STRIP "${out}" stripped)
    if(NOT stripped MATCHES "${expect_re}")
        message(FATAL_ERROR "start_dispatch [${label}] unexpected output: '${stripped}' (want /${expect_re}/)")
    endif()
endfunction()

run_case("native" "^ok tier=(sw|sse42|avx2|avx512) resolver_calls=1 iters=100000 feat=0x[0-9a-f]+$"
    native)
run_case("mask-zero-sw" "^ok tier=sw resolver_calls=1 iters=100000 feat=0x0$"
    --cbcaot-cpu-mask=0 sw)
run_case("force-sse42" "^ok tier=sse42 resolver_calls=1 iters=100000 feat=0x10$"
    --cbcaot-cpu-force=0x10 sse42)
run_case("force-avx2" "^ok tier=avx2 resolver_calls=1 iters=100000 feat=0x200$"
    --cbcaot-cpu-force=0x200 avx2)
run_case("force-avx512" "^ok tier=avx512 resolver_calls=1 iters=100000 feat=0x4000$"
    --cbcaot-cpu-force=0x4000 avx512)
