# SPDX-License-Identifier: GPL-3.0-or-later
# End-to-end test of cbcaot_a64 --shared (tools/cbcaot/elfso.lisp, N2c):
#   1. Compiles tests/xcc/exec.c + tools/xcc/libc/*.c for aarch64-aapcs with xcc --native --exe.
#   2. Runs cbcaot_a64 --shared to emit an AArch64 ET_DYN shared library (default DT_NEEDED libcbcaot_lib_a64.so)
#      and verifies every ELF header, PHDR, SHDR, .dynamic, .dynsym, SysV .hash, .gnu.hash, .rela.dyn,
#      CBCLINK1 table, cbc_aot_main stub, and .plt stub via a64shared.py.
#   3. Verifies --needed overrides DT_NEEDED, x86-64 cbcaot --shared is refused, and --exec + --shared is refused.
#   4. On native AArch64 hosts (when LIBRT is provided), compiles a dlopen runner, chmod 444s the .so, calls
#      cbc_aot_main(argc, argv, envp), and checks stdout and exit code 7.
# cmake -DXCC=... -DCBCAOT=... -DCBCAOT_A64=... -DPYTHON=... -DSRC=<source tree> -DOUT=<dir> [-DLIBRT=...] [-DCC=...] -P a64shared.cmake
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY "${OUT}")

file(GLOB libc_srcs "${SRC}/tools/xcc/libc/*.c")
list(SORT libc_srcs)
set(img "${OUT}/exec.img")
execute_process(COMMAND "${XCC}" -t aarch64-aapcs --native --exe "${img}" "${SRC}/tests/xcc/exec.c" ${libc_srcs}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -t aarch64-aapcs --native --exe exec.c failed (${rc}):\n${out}${err}")
endif()

# 1. Default DT_NEEDED (libcbcaot_lib_a64.so)
set(so_default "${OUT}/libexec.so")
execute_process(COMMAND "${CBCAOT_A64}" --shared "${so_default}" "${img}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot_a64 --shared failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${PYTHON}" "${SRC}/tests/xcc/a64shared.py" "${so_default}" "libcbcaot_lib_a64.so"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "a64shared.py default verification failed (${rc}):\n${out}${err}")
endif()

# 2. Custom --needed override
set(so_custom "${OUT}/libcustom.so")
execute_process(COMMAND "${CBCAOT_A64}" --needed libcustom_rt.so --shared "${so_custom}" "${img}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot_a64 --needed --shared failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${PYTHON}" "${SRC}/tests/xcc/a64shared.py" "${so_custom}" "libcustom_rt.so"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "a64shared.py --needed verification failed (${rc}):\n${out}${err}")
endif()

# 3. Negative checks: x86-64 cbcaot refuses --shared; --exec + --shared refused
if(CBCAOT)
    execute_process(COMMAND "${CBCAOT}" --shared "${OUT}/bad_x64.so" "${img}"
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
    if(rc EQUAL 0 OR NOT "${err}" MATCHES "AArch64")
        message(FATAL_ERROR "expected x86-64 cbcaot --shared to fail mentioning AArch64 (rc=${rc}):\n${out}${err}")
    endif()
endif()
execute_process(COMMAND "${CBCAOT_A64}" --exec "${OUT}/bad_both" --shared "${OUT}/bad_both.so" "${img}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(rc EQUAL 0 OR NOT "${err}" MATCHES "cannot be combined")
    message(FATAL_ERROR "expected --exec + --shared to be refused (rc=${rc}):\n${out}${err}")
endif()

# 4. Native AArch64 dlopen + cbc_aot_main execution check (when LIBRT is built natively)
if(LIBRT AND CC)
    get_filename_component(rt_dir "${LIBRT}" DIRECTORY)
    set(runner_c "${OUT}/runner.c")
    file(WRITE "${runner_c}" [=[
#include <dlfcn.h>
#include <stdio.h>
extern char **environ;
int main(int argc, char **argv)
{
    void *h = dlopen(argv[1], RTLD_NOW);
    if (!h) { fprintf(stderr, "dlopen: %s\n", dlerror()); return 10; }
    int (*entry)(int, char **, char **) = (int (*)(int, char **, char **))dlsym(h, "cbc_aot_main");
    if (!entry) { fprintf(stderr, "dlsym: %s\n", dlerror()); return 11; }
    return entry(argc - 1, argv + 1, environ);
}
]=])
    execute_process(COMMAND "${CC}" -O2 "${runner_c}" -o "${OUT}/runner" -ldl "-Wl,-rpath,${rt_dir}"
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "failed to build native dlopen runner (${rc}):\n${out}${err}")
    endif()
    file(CHMOD "${so_default}" PERMISSIONS OWNER_READ GROUP_READ WORLD_READ)
    execute_process(COMMAND "${OUT}/runner" "${so_default}" 9 12 15
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
    if(NOT rc EQUAL 7 OR NOT "${out}" STREQUAL "exec: 4 arguments, 9, sum/3 12, 1/argc 0.250\n")
        message(FATAL_ERROR "native dlopen cbc_aot_main mismatch (rc=${rc}):\nstdout: ${out}\nstderr: ${err}")
    endif()
endif()
