# SPDX-License-Identifier: GPL-3.0-or-later
# Windows/MinGW-w64 header readiness checks for xcc (#4410 PR 1):
# 1. Compile winhdr.c for x86_64-win64 --os=windows and x86_64-sysv (all _Static_assert checks).
# 2. Verify #pragma pack survives -c -> re-parse round-trip.
# 3. Verify #include_next, __has_include, __has_include_next, and #pragma once across two -isystem dirs.
# 4. Verify live unsupported inline asm refuses at lower time, while dead gnu_inline asm lowers cleanly,
#    and Windows-only __attribute__((stdcall)) is refused on x86_64-sysv.
# 5. Lower winhdr.c to CBC bitcode and execute check_winhdr() in the CBC interpreter.
cmake_minimum_required(VERSION 3.28)
include(${CMAKE_CURRENT_LIST_DIR}/../caches.cmake)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT})
set(t ${SRC}/tests/xcc)
set(bad)

# 1. Compile winhdr.c for x86_64-win64 --os=windows and x86_64-sysv
execute_process(COMMAND ${XCC} -t x86_64-win64 --os=windows -c ${t}/winhdr.c -o ${OUT}/winhdr_win64.o
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    string(APPEND bad "xcc x86_64-win64 -c winhdr.c failed (${rc}):\n${o}${e}\n")
endif()

execute_process(COMMAND ${XCC} -t x86_64-sysv -c ${t}/winhdr.c -o ${OUT}/winhdr_sysv.o
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    string(APPEND bad "xcc x86_64-sysv -c winhdr.c failed (${rc}):\n${o}${e}\n")
endif()

# 2. #pragma pack -c round-trip (re-parsing the .o from -c must keep Pack1 size == 7)
execute_process(COMMAND ${XCC} -t x86_64-win64 --os=windows --bitcode -o ${OUT}/winhdr_rt.bc ${OUT}/winhdr_win64.o
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    string(APPEND bad "xcc -c round-trip of winhdr_win64.o failed (${rc}):\n${o}${e}\n")
endif()

# 3. #include_next, __has_include, __has_include_next, and #pragma once across two -isystem dirs
file(MAKE_DIRECTORY ${OUT}/inc1 ${OUT}/inc2)
file(WRITE ${OUT}/inc1/chain.h
"#pragma once
#if !__has_include_next(<chain.h>)
#error missing next chain.h
#endif
#include_next <chain.h>
#define CHAIN_FIRST 10
typedef struct ChainOnce { int a; } ChainOnce;
")
file(WRITE ${OUT}/inc2/chain.h
"#define CHAIN_SECOND 32
")
file(WRITE ${OUT}/inc_test.c
"#if !__has_include(<chain.h>) || __has_include(<no_such_hdr_xyz.h>)
#error __has_include failed
#endif
#include <chain.h>
#include <chain.h>
_Static_assert(CHAIN_FIRST + CHAIN_SECOND == 42, \"include_next\");
ChainOnce co = { 1 };
")
execute_process(COMMAND ${XCC} -t x86_64-win64 --os=windows -isystem ${OUT}/inc1 -isystem ${OUT}/inc2
    -c ${OUT}/inc_test.c -o ${OUT}/inc_test.o
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    string(APPEND bad "xcc include_next/has_include/pragma once failed (${rc}):\n${o}${e}\n")
endif()

# 4a. Live unsupported inline asm must refuse at lower time
file(WRITE ${OUT}/asm_live.c
"void f(void) { __asm__ __volatile__(\"int $3\"); }
int main(void) { f(); return 0; }
")
execute_process(COMMAND ${XCC} -t x86_64-sysv --bitcode ${OUT}/asm_live.c
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
if(rc EQUAL 0)
    string(APPEND bad "live unsupported inline asm unexpectedly succeeded\n")
endif()

# 4b. Windows-only __attribute__((stdcall)) must refuse on x86_64-sysv
file(WRITE ${OUT}/stdcall_sysv.c
"int __attribute__((stdcall)) f(int x) { return x; }
")
execute_process(COMMAND ${XCC} -t x86_64-sysv -c ${OUT}/stdcall_sysv.c -o ${OUT}/stdcall_sysv.o
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
if(rc EQUAL 0)
    string(APPEND bad "__attribute__((stdcall)) unexpectedly accepted on x86_64-sysv\n")
endif()

# 4c. Two TUs with identical extern inline __attribute__((gnu_inline)) must not collide
file(WRITE ${OUT}/gi_a.c
"extern __inline__ __attribute__((__gnu_inline__)) int gi_f(void) { __asm__(\"int $3\"); return 1; }
int a_fn(void) { return 7; }
")
file(WRITE ${OUT}/gi_b.c
"extern __inline__ __attribute__((__gnu_inline__)) int gi_f(void) { __asm__(\"int $3\"); return 1; }
int a_fn(void);
int main(void) { return a_fn(); }
")
execute_process(COMMAND ${XCC} -t x86_64-sysv --bitcode -o ${OUT}/gi.bc ${OUT}/gi_a.c ${OUT}/gi_b.c
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    string(APPEND bad "two TUs with dead gnu_inline failed (${rc}):\n${o}${e}\n")
endif()

# 5. Lower winhdr.c to CBC bitcode and execute check_winhdr() in the CBC interpreter
execute_process(COMMAND ${XCC} --lisp -o ${OUT}/winhdr.lisp ${t}/winhdr.c
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    string(APPEND bad "xcc --lisp winhdr.c failed (${rc}):\n${o}${e}\n")
else()
    execute_process(COMMAND ${CTIL} --eval ${ctil_cache_args} ${CORE} ${CBC} ${OUT}/winhdr.lisp ${t}/winhdr_run.lisp
        OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0 OR NOT o STREQUAL "winhdr-ok\n")
        string(APPEND bad "cbc eval of winhdr.c (${rc}) gave:\n${o}${e}\n")
    endif()
endif()

if(bad)
    message(FATAL_ERROR "${bad}")
endif()
