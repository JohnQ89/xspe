# SPDX-License-Identifier: GPL-3.0-or-later
# R2 (tools/xcc/README.md): compile cbcaot_lib's C sources entirely with PATH=/nonexistent xcc (zero system C
# compiler, zero system headers, zero system ar), archive with xcc --ar, and link + run a host program against
# the xcc-built libcbcaot_lib.a verifying image load, ways_in dynamic cbc_aot_enter trampoline, integer + FP
# cbc_aot_call, shared cbc_aot_home memory view, and fork()/pthread_atfork isolation. Also verifies x86-64,
# AArch64, and RISC-V 64 cross-compile + archive for both static (cbcaot_lib) and CBCAOT_SHARED variants.
# cmake -DXCC=... -DCBCAOT_LIB_C=... -DCBCAOT_RT_C=... -DGEN=... -DSRC=... -DOUT=... -P r2_cbcaot_lib.cmake
cmake_minimum_required(VERSION 3.28)
file(REMOVE_RECURSE "${OUT}")
file(MAKE_DIRECTORY "${OUT}")

set(rt_dir "${SRC}/tools/ctil/resolute")
set(cbcaot_dir "${SRC}/tools/cbcaot")
set(common_flags
    -DCTIL_PREFIX=aot
    "-DCTIL_ENV_PREFIX=\"AOT_\""
    -DCTIL_WMEM_NATIVE=1
    "-I${rt_dir}/common"
    "-I${rt_dir}/unix"
    "-I${GEN}"
    "-I${cbcaot_dir}")

function(r2_xcc_compile tgt out_obj src)
    execute_process(
        COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent
            "${XCC}" -t "${tgt}" ${common_flags} ${ARGN} -c "${src}" -o "${out_obj}"
        OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc -t ${tgt} -c ${src} failed (${rc}):\n${o}${e}")
    endif()
endfunction()

function(r2_xcc_archive archive)
    file(REMOVE "${archive}")
    execute_process(
        COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent
            "${XCC}" --ar rcs "${archive}" ${ARGN}
        OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc --ar rcs ${archive} failed (${rc}):\n${o}${e}")
    endif()
    execute_process(
        COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent
            "${XCC}" --ar t "${archive}"
        OUTPUT_VARIABLE toc ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc --ar t ${archive} failed (${rc}):\n${toc}${e}")
    endif()
    foreach(obj ${ARGN})
        get_filename_component(member "${obj}" NAME)
        if(NOT toc MATCHES "(^|\n)${member}(\r?\n|$)")
            message(FATAL_ERROR "${archive} missing member ${member}:\n${toc}")
        endif()
    endforeach()
endfunction()

# 1. Cross-compile and archive static cbcaot_lib across x86-64, AArch64, and RISC-V 64 with PATH=/nonexistent
foreach(tgt x86_64-sysv aarch64-aapcs riscv64-lp64d)
    set(tdir "${OUT}/${tgt}")
    file(MAKE_DIRECTORY "${tdir}")
    r2_xcc_compile(${tgt} "${tdir}/cbcaot_lib.o" "${CBCAOT_LIB_C}" -DCTIL_NO_MAIN -include "${cbcaot_dir}/runtime.h")
    r2_xcc_compile(${tgt} "${tdir}/runtime.o" "${cbcaot_dir}/runtime.c" -DCTIL_NO_MAIN)
    r2_xcc_compile(${tgt} "${tdir}/unix.o" "${rt_dir}/unix/unix.c" -DCTIL_NO_MAIN)
    r2_xcc_compile(${tgt} "${tdir}/media.o" "${rt_dir}/unix/media.c" -DCTIL_NO_MAIN)
    r2_xcc_compile(${tgt} "${tdir}/oss.o" "${rt_dir}/unix/oss.c" -DCTIL_NO_MAIN)
    r2_xcc_archive("${tdir}/libcbcaot_lib.a"
        "${tdir}/cbcaot_lib.o" "${tdir}/runtime.o" "${tdir}/unix.o" "${tdir}/media.o" "${tdir}/oss.o")

    # Also verify CBCAOT_SHARED runtime sources (used by libcbcaot_lib_a64.so / libcbcaot_lib.dylib)
    r2_xcc_compile(${tgt} "${tdir}/cbcaot_rt_sh.o" "${CBCAOT_RT_C}"
        -DCTIL_NO_STOP_GRACE -DCBCAOT_SHARED -include "${cbcaot_dir}/runtime.h")
    r2_xcc_compile(${tgt} "${tdir}/runtime_sh.o" "${cbcaot_dir}/runtime.c" -DCTIL_NO_STOP_GRACE -DCBCAOT_SHARED)
    r2_xcc_compile(${tgt} "${tdir}/unix_sh.o" "${cbcaot_dir}/unix-shared.c" -DCTIL_NO_STOP_GRACE -DCBCAOT_SHARED)
    r2_xcc_archive("${tdir}/libcbcaot_shared.a"
        "${tdir}/cbcaot_rt_sh.o" "${tdir}/runtime_sh.o" "${tdir}/unix_sh.o" "${tdir}/media.o" "${tdir}/oss.o")
endforeach()

# 2. End-to-end host link & runtime execution against the xcc-built libcbcaot_lib.a (zero system cc/ar)
if(CMAKE_HOST_SYSTEM_PROCESSOR MATCHES "^(aarch64|arm64|ARM64)$")
    set(host_tgt aarch64-aapcs)
elseif(CMAKE_HOST_SYSTEM_PROCESSOR STREQUAL "riscv64")
    set(host_tgt riscv64-lp64d)
else()
    set(host_tgt x86_64-sysv)
endif()

set(guest_c "${OUT}/guest.c")
file(WRITE "${guest_c}" [=[
int g_bias = 5;
int add_mul(int a, int b) { return a * 3 + b + g_bias; }
double mix_fp(double a, float b) { return a * b + 1.5; }
]=])

set(guest_img "${OUT}/guest.img")
execute_process(
    COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent
        "${XCC}" -t "${host_tgt}" --base 0x20000000 --native --exe "${guest_img}" "${guest_c}"
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc --base 0x20000000 --native --exe failed (${rc}):\n${o}${e}")
endif()

# Parse CBCEXE04 header (14 little-endian u64 words), image bytes, and symbol table in pure CMake
file(READ "${guest_img}" hex_all HEX)

function(read_le64 hex_str byte_off out_var)
    math(EXPR c0 "${byte_off} * 2")
    set(be "")
    foreach(k 7 6 5 4 3 2 1 0)
        math(EXPR pos "${c0} + ${k} * 2")
        string(SUBSTRING "${hex_str}" ${pos} 2 b)
        string(APPEND be "${b}")
    endforeach()
    math(EXPR val "0x${be}")
    set(${out_var} "${val}" PARENT_SCOPE)
endfunction()

function(hex_to_ascii hex_str byte_off byte_len out_var)
    set(res "")
    math(EXPR end "${byte_len} - 1")
    foreach(k RANGE 0 ${end})
        math(EXPR pos "(${byte_off} + ${k}) * 2")
        string(SUBSTRING "${hex_str}" ${pos} 2 b)
        math(EXPR ch "0x${b}")
        string(ASCII ${ch} c)
        string(APPEND res "${c}")
    endforeach()
    set(${out_var} "${res}" PARENT_SCOPE)
endfunction()

read_le64("${hex_all}" 8 g_base)
read_le64("${hex_all}" 16 g_entry)
read_le64("${hex_all}" 24 g_words)
read_le64("${hex_all}" 40 g_tls_sz)
read_le64("${hex_all}" 48 g_tls_init)
read_le64("${hex_all}" 56 g_tls_init_sz)
read_le64("${hex_all}" 64 g_bss)
read_le64("${hex_all}" 88 g_ncode)
read_le64("${hex_all}" 104 g_nsyms)

math(EXPR img_bytes "${g_words} * 8")
math(EXPR img_hex_len "${img_bytes} * 2")
string(SUBSTRING "${hex_all}" 224 ${img_hex_len} img_hex)
string(REGEX REPLACE "([0-9a-f][0-9a-f])" "0x\\1," img_c_bytes "${img_hex}")

math(EXPR sym_off "112 + ${img_bytes}")
set(add_mul_pc 0)
set(add_mul_sig "")
set(mix_fp_pc 0)
set(mix_fp_sig "")
set(g_bias_addr 0)

math(EXPR last_sym "${g_nsyms} - 1")
foreach(i RANGE 0 ${last_sym})
    read_le64("${hex_all}" ${sym_off} s_val)
    math(EXPR o_fl "${sym_off} + 8")
    read_le64("${hex_all}" ${o_fl} s_fl)
    math(EXPR o_nl "${sym_off} + 16")
    read_le64("${hex_all}" ${o_nl} s_nlen)
    math(EXPR o_sl "${sym_off} + 24")
    read_le64("${hex_all}" ${o_sl} s_slen)
    math(EXPR o_name "${sym_off} + 32")
    hex_to_ascii("${hex_all}" ${o_name} ${s_nlen} s_name)
    math(EXPR npad "((${s_nlen} + 7) / 8) * 8")
    math(EXPR o_sig "${o_name} + ${npad}")
    set(s_sig "")
    if(s_slen GREATER 0)
        hex_to_ascii("${hex_all}" ${o_sig} ${s_slen} s_sig)
    endif()
    math(EXPR spad "((${s_slen} + 7) / 8) * 8")
    math(EXPR sym_off "${o_sig} + ${spad}")
    if(s_name STREQUAL "add_mul")
        set(add_mul_pc ${s_val})
        set(add_mul_sig "${s_sig}")
    elseif(s_name STREQUAL "mix_fp")
        set(mix_fp_pc ${s_val})
        set(mix_fp_sig "${s_sig}")
    elseif(s_name STREQUAL "g_bias")
        set(g_bias_addr ${s_val})
    endif()
endforeach()

if(add_mul_pc EQUAL 0 OR mix_fp_pc EQUAL 0 OR g_bias_addr EQUAL 0)
    message(FATAL_ERROR "missing symbols in guest.img: add_mul=${add_mul_pc} mix_fp=${mix_fp_pc} g_bias=${g_bias_addr}")
endif()
math(EXPR bias_off "${g_bias_addr} - ${g_base}")
math(EXPR home_sz "((${img_bytes} + ${g_bss} + 4095) / 4096) * 4096")

set(harness_c "${OUT}/harness.c")
file(WRITE "${harness_c}" "#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

#define PACK8(a,b,c,d,e,f,g,h) ( \\
    ((uint64_t)(uint8_t)(a))       | ((uint64_t)(uint8_t)(b) << 8)  | \\
    ((uint64_t)(uint8_t)(c) << 16) | ((uint64_t)(uint8_t)(d) << 24) | \\
    ((uint64_t)(uint8_t)(e) << 32) | ((uint64_t)(uint8_t)(f) << 40) | \\
    ((uint64_t)(uint8_t)(g) << 48) | ((uint64_t)(uint8_t)(h) << 56))

const uint8_t cbc_aot_image[] = { ${img_c_bytes} };
const uint64_t cbc_aot_desc[8] = {
    ${g_base}ull, ${g_entry}ull, ${g_words}ull, ${g_ncode}ull,
    ${g_bss}ull, ${g_tls_sz}ull, ${g_tls_init}ull, ${g_tls_init_sz}ull
};
const uint32_t cbc_aot_table[${g_ncode}] = {0};
const uint8_t cbc_aot_text[16] = {0};
_Alignas(4096) uint8_t cbc_aot_home[${home_sz}] = {1};

/* count=2; desc0: pc + \"w:ii\\0add_mul\\0\" (13B -> 16B); desc1: pc + \"d:df\\0mix_fp\\0\" (12B -> 16B) */
const uint64_t cbc_aot_fns[7] = {
    2ull,
    ${add_mul_pc}ull,
    PACK8('w',':','i','i',0,'a','d','d'),
    PACK8('_','m','u','l',0,0,0,0),
    ${mix_fp_pc}ull,
    PACK8('d',':','d','f',0,'m','i','x'),
    PACK8('_','f','p',0,0,0,0,0)
};

extern int32_t aot_host_aot_load(void);
extern uint64_t aot_host_aot_desc(uint32_t i);
extern uint32_t aot_host_aot_slot(void);
extern uint64_t aot_host_aot_map(uint64_t n);
extern uint64_t cbc_aot_call(const uint8_t *desc, const uint64_t *regs);

int main(void)
{
    uint64_t regs[14];
    uint64_t r1, r3u, r4, r5, m;
    double a = 3.0, r3 = 0.0;
    float b = 2.5f;
    uint64_t ua = 0;
    uint32_t ub = 0;
    pid_t pid;
    int st = 0;

    setvbuf(stdout, NULL, _IONBF, 0);
    if (aot_host_aot_load() != 0) { fprintf(stderr, \"load failed\\n\"); return 1; }
    if (aot_host_aot_desc(0) != cbc_aot_desc[0]) { fprintf(stderr, \"desc mismatch\\n\"); return 2; }
    if (aot_host_aot_slot() != 0) { fprintf(stderr, \"slot mismatch\\n\"); return 3; }
    m = aot_host_aot_map(4096);
    if (!m) { fprintf(stderr, \"map failed\\n\"); return 4; }
    *(volatile uint64_t *)(uintptr_t)m = 0x123456789abcdef0ull;
    if (*(volatile uint64_t *)(uintptr_t)m != 0x123456789abcdef0ull) return 5;

    /* 1. Integer cbc_aot_call: add_mul(14, 5) = 14*3 + 5 + 5 = 52 */
    memset(regs, 0, sizeof regs);
    regs[0] = 14;
    regs[1] = 5;
    r1 = cbc_aot_call((const uint8_t *)&cbc_aot_fns[1], regs);
    printf(\"add_mul=%llu\\n\", (unsigned long long)r1);
    if ((int)r1 != 52) return 6;

    /* 2. Verify ways_in patched guest entry and emitted dynamic cbc_aot_enter trampoline */
#if defined(__x86_64__)
    {
        const uint8_t *patched = (const uint8_t *)(uintptr_t)${add_mul_pc}ull;
        int32_t disp = 0;
        const uint64_t *slot;
        const uint8_t *enter;

        if (patched[0] != 0xFF || patched[1] != 0x15) { fprintf(stderr, \"ways_in x86 patch missing\\n\"); return 7; }
        memcpy(&disp, patched + 2, 4);
        slot = (const uint64_t *)(uintptr_t)(${add_mul_pc}ull + 6 + (int64_t)disp);
        enter = (const uint8_t *)(uintptr_t)slot[0];
        if (enter[0] != 0x41 || enter[1] != 0x5B || enter[0x78] != 0xC3) {
            fprintf(stderr, \"dynamic x86 cbc_aot_enter mismatch\\n\"); return 7;
        }
        if (slot[1] != (uint64_t)(uintptr_t)&cbc_aot_fns[1]) return 7;
    }
#elif defined(__aarch64__)
    {
        uint32_t insn = 0;
        int32_t imm26;
        const uint64_t *slot;
        const uint32_t *enter;

        memcpy(&insn, (const void *)(uintptr_t)${add_mul_pc}ull, 4);
        if ((insn & 0xFC000000u) != 0x14000000u) { fprintf(stderr, \"ways_in a64 b patch missing\\n\"); return 7; }
        imm26 = (int32_t)(insn << 6) >> 6;
        slot = (const uint64_t *)(uintptr_t)(${add_mul_pc}ull + (int64_t)imm26 * 4);
        enter = (const uint32_t *)(uintptr_t)slot[2];
        if (enter[0] != 0xA9B87BFDu || enter[15] != 0xD65F03C0u) {
            fprintf(stderr, \"dynamic a64 cbc_aot_enter mismatch\\n\"); return 7;
        }
        if (slot[3] != (uint64_t)(uintptr_t)&cbc_aot_fns[1]) return 7;
    }
#endif

    /* 3. Floating-point cbc_aot_call: mix_fp(3.0, 2.5f) = 9.0 */
    memset(regs, 0, sizeof regs);
    memcpy(&ua, &a, 8);
    memcpy(&ub, &b, 4);
    regs[6] = ua;
    regs[7] = (uint64_t)ub;
    r3u = cbc_aot_call((const uint8_t *)&cbc_aot_fns[4], regs);
    memcpy(&r3, &r3u, 8);
    printf(\"mix_fp_x10=%ld\\n\", (long)(r3 * 10.0));
    if ((long)(r3 * 10.0) != 90) return 8;

    /* 4. Shared cbc_aot_home write updates g_bias at base+${bias_off} */
    *(int *)(cbc_aot_home + ${bias_off}) = 100;
    memset(regs, 0, sizeof regs);
    regs[0] = 10;
    regs[1] = 2;
    r4 = cbc_aot_call((const uint8_t *)&cbc_aot_fns[1], regs);
    printf(\"home_mut=%llu\\n\", (unsigned long long)r4);
    if ((int)r4 != 132) return 9;

    /* 5. fork() + pthread_atfork isolates child image copy from parent */
    pid = fork();
    if (pid < 0) { fprintf(stderr, \"fork failed\\n\"); return 10; }
    if (pid == 0) {
        uint64_t cr;
        *(int *)(cbc_aot_home + ${bias_off}) = 7;
        cr = cbc_aot_call((const uint8_t *)&cbc_aot_fns[1], regs);
        _exit((int)cr == 39 ? 0 : 42);
    }
    if (waitpid(pid, &st, 0) != pid || !WIFEXITED(st) || WEXITSTATUS(st) != 0) {
        fprintf(stderr, \"fork child failed st=0x%x\\n\", st);
        return 11;
    }
    r5 = cbc_aot_call((const uint8_t *)&cbc_aot_fns[1], regs);
    printf(\"post_fork=%llu\\n\", (unsigned long long)r5);
    if ((int)r5 != 132) return 12;

    printf(\"R2_OK\\n\");
    return 0;
}
")

set(harness_o "${OUT}/harness.o")
execute_process(
    COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent
        "${XCC}" -t "${host_tgt}" -c "${harness_c}" -o "${harness_o}"
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -c harness.c failed (${rc}):\n${o}${e}")
endif()

set(runner "${OUT}/runner")
execute_process(
    COMMAND ${CMAKE_COMMAND} -E env PATH=/nonexistent
        "${XCC}" -o "${runner}" "${harness_o}" "${OUT}/${host_tgt}/libcbcaot_lib.a" -static -lm -lpthread
    OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 180)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -o runner with xcc-built libcbcaot_lib.a failed (${rc}):\n${o}${e}")
endif()

execute_process(COMMAND "${runner}" OUTPUT_VARIABLE run_out ERROR_VARIABLE run_err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "runner failed (${rc}):\n${run_out}${run_err}")
endif()
foreach(expect "add_mul=52" "mix_fp_x10=90" "home_mut=132" "post_fork=132" "R2_OK")
    if(NOT run_out MATCHES "${expect}")
        message(FATAL_ERROR "runner missing '${expect}':\n${run_out}${run_err}")
    endif()
endforeach()
