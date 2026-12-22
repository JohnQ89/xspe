# SPDX-License-Identifier: GPL-3.0-or-later
# Verify P1 (native Linux syscall lowering) + R3 (zero-runtime pure-Lisp static ELF)
# under PATH=/nonexistent (zero system compiler, linker, or cbcaot_exe runtime).
cmake_minimum_required(VERSION 3.28)

file(MAKE_DIRECTORY "${OUT}")
set(ENV{PATH} "/nonexistent")

# 1. Tiny freestanding zero-runtime static ELF (must be <= 32 KiB, zero PT_INTERP, zero CBCLINK1)
set(min_c "${OUT}/min.c")
set(min_exe "${OUT}/min")
file(WRITE "${min_c}"
"#include <xcc/sys.h>
void __xcc_start(void) {
    static const char msg[] = \"Hello zero-runtime!\\n\";
    __xcc_sys(XCC_SYS_WRITE, 1, (long long)(unsigned long)msg, sizeof(msg) - 1, 0, 0, 0);
    __xcc_sys(XCC_SYS_EXIT, 42, 0, 0, 0, 0, 0);
}
")
execute_process(COMMAND "${XCC}" -nostdlib --standalone --cbcaot "${CBCAOT}" -o "${min_exe}" "${min_c}"
    RESULT_VARIABLE st OUTPUT_VARIABLE out ERROR_VARIABLE err)
if(NOT st EQUAL 0)
    message(FATAL_ERROR "xcc -nostdlib --standalone failed (${st}):\n${out}\n${err}")
endif()
execute_process(COMMAND "${min_exe}" RESULT_VARIABLE rst OUTPUT_VARIABLE rout ERROR_VARIABLE rerr)
if(NOT rst EQUAL 42 OR NOT rout STREQUAL "Hello zero-runtime!\n")
    message(FATAL_ERROR "min standalone ELF: rc=${rst} out='${rout}' err='${rerr}'")
endif()

# 2. Full libc standalone static ELF (argc/argv/envp/auxv, TLS, malloc, file I/O, stat, clock, rdtsc, divwrap, socketpair)
set(full_exe "${OUT}/full")
set(probe_file "${OUT}/probe.txt")
execute_process(COMMAND "${XCC}" --standalone -march=x86-64 --cbcaot "${CBCAOT}" --libc-dir "${LIBC}"
    -o "${full_exe}" "${SRC}" RESULT_VARIABLE st OUTPUT_VARIABLE out ERROR_VARIABLE err)
if(NOT st EQUAL 0)
    message(FATAL_ERROR "xcc --standalone full libc failed (${st}):\n${out}\n${err}")
endif()
set(ENV{P1_R3_TEST_ENV} "hello_env_42")
unset(ENV{P1_R3_UNSET_VAR_XYZ})
execute_process(COMMAND "${full_exe}" alpha "${probe_file}" RESULT_VARIABLE rst OUTPUT_VARIABLE rout ERROR_VARIABLE rerr)
set(expected
"argc=3 arg1=alpha
env=hello_env_42 unset=1
tls=12345,0
tls2=12350,99
malloc=1
file=13:p1-r3-payload stat_sz=13
clk=1 pid_ok=1 aux_pg=4096 tsc_ok=1
divwrap=1,0 fp=3.75
sock=PING
")
if(NOT rst EQUAL 7 OR NOT rout STREQUAL "${expected}")
    message(FATAL_ERROR "full standalone ELF mismatch (rc=${rst}):\ngot:\n${rout}\nexpected:\n${expected}\nstderr:\n${rerr}")
endif()

# 3. Divide-by-zero trap in standalone mode exits with status 3
set(dz_c "${OUT}/dz.c")
set(dz_exe "${OUT}/dz")
file(WRITE "${dz_c}" "volatile long a = 10, b = 0; int main(void) { return (int)(a / b); }\n")
execute_process(COMMAND "${XCC}" --standalone --cbcaot "${CBCAOT}" --libc-dir "${LIBC}" -o "${dz_exe}" "${dz_c}"
    RESULT_VARIABLE st OUTPUT_VARIABLE out ERROR_VARIABLE err)
if(NOT st EQUAL 0)
    message(FATAL_ERROR "xcc --standalone dz failed (${st}):\n${out}\n${err}")
endif()
execute_process(COMMAND "${dz_exe}" RESULT_VARIABLE rst)
if(NOT rst EQUAL 3)
    message(FATAL_ERROR "div-by-zero standalone ELF expected rc=3, got rc=${rst}")
endif()

# 4. AArch64 standalone static ELF emission (when cbcaot_a64 is built)
set(a64_exe "")
if(CBCAOT_A64)
    set(a64_exe "${OUT}/min_a64")
    execute_process(COMMAND "${XCC}" -t aarch64-aapcs -nostdlib --standalone --cbcaot-a64 "${CBCAOT_A64}"
        -o "${a64_exe}" "${min_c}" RESULT_VARIABLE st OUTPUT_VARIABLE out ERROR_VARIABLE err)
    if(NOT st EQUAL 0)
        message(FATAL_ERROR "xcc -t aarch64-aapcs --standalone failed (${st}):\n${out}\n${err}")
    endif()
endif()

# 5. Inspect ELF headers & segments directly in Python (zero PT_INTERP, zero PT_DYNAMIC, zero CBCLINK1, tiny size)
execute_process(COMMAND "${PYTHON}" -c "
import os, struct, sys

def check_elf(path, expect_machine, max_size):
    data = open(path, 'rb').read()
    assert len(data) <= max_size, f'{path}: size {len(data)} > {max_size}'
    assert data[:4] == b'\\x7fELF' and data[4] == 2 and data[5] == 1, f'{path}: bad ELF64 LE magic'
    e_type, e_machine = struct.unpack_from('<HH', data, 16)
    e_entry, e_phoff = struct.unpack_from('<QQ', data, 24)
    e_phentsize, e_phnum = struct.unpack_from('<HH', data, 54)
    assert e_type == 2, f'{path}: e_type={e_type} != ET_EXEC'
    assert e_machine == expect_machine, f'{path}: e_machine={e_machine} != {expect_machine}'
    assert e_entry != 0 and e_phentsize == 56 and 3 <= e_phnum <= 4, f'{path}: bad phdr counts'
    assert b'CBCLINK1' not in data, f'{path}: must not contain CBCLINK1 runtime table'
    loads = 0
    for i in range(e_phnum):
        p_type = struct.unpack_from('<I', data, e_phoff + i * 56)[0]
        assert p_type not in (2, 3), f'{path}: unexpected PT_DYNAMIC/PT_INTERP ({p_type})'
        if p_type == 1:
            loads += 1
    assert loads >= 2, f'{path}: expected >=2 PT_LOAD segments, got {loads}'

check_elf(sys.argv[1], 62, 32768)
check_elf(sys.argv[2], 62, 2 * 1024 * 1024)
if len(sys.argv) > 3 and sys.argv[3]:
    check_elf(sys.argv[3], 183, 65536)
" "${min_exe}" "${full_exe}" "${a64_exe}"
    RESULT_VARIABLE st OUTPUT_VARIABLE out ERROR_VARIABLE err)
if(NOT st EQUAL 0)
    message(FATAL_ERROR "ELF structure check failed (${st}):\n${out}\n${err}")
endif()
