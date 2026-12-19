# SPDX-License-Identifier: GPL-3.0-or-later
# End-to-end test of cbcaot/cbcaot_a64 --macho (tools/cbcaot/machoexe.lisp, N5):
#   1. Compiles tests/xcc/exec.c + tools/xcc/libc/*.c for x86_64-sysv and aarch64-aapcs, plus
#      tests/xcc/aotlib.c (host objects + external calls + exported thunks).
#   2. Emits Mach-O 64 executables for BOTH CPU_TYPE_X86_64 and CPU_TYPE_ARM64 via --macho OUT
#      and verifies --format=macho --exec OUT produces byte-for-byte identical output.
#   3. Verifies headers, 4 KiB / 16 KiB segment alignment, W^X protections, LC_DYLD_INFO_ONLY
#      rebase/bind opcodes, LC_SYMTAB, LC_DYSYMTAB, LC_LOAD_DYLINKER, LC_LOAD_DYLIB,
#      LC_BUILD_VERSION, LC_MAIN prologue + stubs, and SHA-256 LC_CODE_SIGNATURE page hashes
#      with macho.py + llvm-objdump / llvm-readobj.
#   4. Verifies negative cases (--exec + --macho, --shared + --macho, cbcaot_rv64 --macho).
# cmake -DXCC=... -DCBCAOT=... -DCBCAOT_A64=... [-DCBCAOT_RV64=...] [-DOBJDUMP=...] [-DREADOBJ=...] -DPYTHON=... -DSRC=... -DOUT=... -P macho.cmake
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY "${OUT}")

file(GLOB libc_srcs "${SRC}/tools/xcc/libc/*.c")
list(SORT libc_srcs)

set(verify_extra)
if(OBJDUMP)
    list(APPEND verify_extra "--objdump" "${OBJDUMP}")
endif()
if(READOBJ)
    list(APPEND verify_extra "--readobj" "${READOBJ}")
endif()

# 1. Build x86_64 and arm64 native bitcode images
set(img_x64 "${OUT}/exec_x64.img")
execute_process(COMMAND "${XCC}" -t x86_64-sysv --native --exe "${img_x64}" "${SRC}/tests/xcc/exec.c" ${libc_srcs}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -t x86_64-sysv --native --exe exec.c failed (${rc}):\n${out}${err}")
endif()

set(img_a64 "${OUT}/exec_a64.img")
execute_process(COMMAND "${XCC}" -t aarch64-aapcs --native --exe "${img_a64}" "${SRC}/tests/xcc/exec.c" ${libc_srcs}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -t aarch64-aapcs --native --exe exec.c failed (${rc}):\n${out}${err}")
endif()

set(img_lib "${OUT}/aotlib.img")
execute_process(COMMAND "${XCC}" --native --exe "${img_lib}" "${SRC}/tests/xcc/aotlib.c"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc --native --exe aotlib.c failed (${rc}):\n${out}${err}")
endif()

# 2. x86_64 Mach-O executable (--macho and --format=macho --exec parity)
set(bin_x64 "${OUT}/exec_x64.macho")
execute_process(COMMAND "${CBCAOT}" --macho "${bin_x64}" "${img_x64}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot --macho failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${PYTHON}" "${SRC}/tests/xcc/macho.py" "${bin_x64}" x86_64 ${verify_extra}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "macho.py x86_64 exec verification failed (${rc}):\n${out}${err}")
endif()

set(bin_x64_alt "${OUT}/exec_x64_alt.macho")
execute_process(COMMAND "${CBCAOT}" --format=macho --exec "${bin_x64_alt}" "${img_x64}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot --format=macho --exec failed (${rc}):\n${out}${err}")
endif()
file(SHA256 "${bin_x64}" h1)
file(SHA256 "${bin_x64_alt}" h2)
if(NOT h1 STREQUAL h2)
    message(FATAL_ERROR "cbcaot --macho and --format=macho --exec outputs differ (${h1} != ${h2})")
endif()

# 3. arm64 (Apple Silicon) Mach-O executable (--macho and --format=macho --exec parity)
set(bin_a64 "${OUT}/exec_a64.macho")
execute_process(COMMAND "${CBCAOT_A64}" --macho "${bin_a64}" "${img_a64}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot_a64 --macho failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${PYTHON}" "${SRC}/tests/xcc/macho.py" "${bin_a64}" arm64 ${verify_extra}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "macho.py arm64 exec verification failed (${rc}):\n${out}${err}")
endif()

set(bin_a64_alt "${OUT}/exec_a64_alt.macho")
execute_process(COMMAND "${CBCAOT_A64}" --format=macho --exec "${bin_a64_alt}" "${img_a64}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot_a64 --format=macho --exec failed (${rc}):\n${out}${err}")
endif()
file(SHA256 "${bin_a64}" ha1)
file(SHA256 "${bin_a64_alt}" ha2)
if(NOT ha1 STREQUAL ha2)
    message(FATAL_ERROR "cbcaot_a64 --macho and --format=macho --exec outputs differ (${ha1} != ${ha2})")
endif()

# 4. Host objects + external data binds (aotlib.c) on both x86_64 and arm64
set(lib_x64 "${OUT}/aotlib_x64.macho")
execute_process(COMMAND "${CBCAOT}" --macho "${lib_x64}" "${img_lib}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot --macho aotlib failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${PYTHON}" "${SRC}/tests/xcc/macho.py" "${lib_x64}" x86_64 ${verify_extra}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "macho.py x86_64 aotlib verification failed (${rc}):\n${out}${err}")
endif()

set(lib_a64 "${OUT}/aotlib_a64.macho")
execute_process(COMMAND "${CBCAOT_A64}" --macho "${lib_a64}" "${img_lib}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot_a64 --macho aotlib failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${PYTHON}" "${SRC}/tests/xcc/macho.py" "${lib_a64}" arm64 ${verify_extra}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "macho.py arm64 aotlib verification failed (${rc}):\n${out}${err}")
endif()

# 5. Negative checks
execute_process(COMMAND "${CBCAOT}" --exec "${OUT}/bad1" --macho "${OUT}/bad1.macho" "${img_x64}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(rc EQUAL 0 OR NOT "${err}" MATCHES "cannot be combined")
    message(FATAL_ERROR "expected --exec + --macho to be refused (rc=${rc}):\n${out}${err}")
endif()

execute_process(COMMAND "${CBCAOT_A64}" --shared "${OUT}/bad2.so" --macho "${OUT}/bad2.macho" "${img_a64}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(rc EQUAL 0 OR NOT "${err}" MATCHES "cannot be combined")
    message(FATAL_ERROR "expected --shared + --macho to be refused (rc=${rc}):\n${out}${err}")
endif()

if(CBCAOT_RV64)
    execute_process(COMMAND "${CBCAOT_RV64}" --macho "${OUT}/bad_rv64.macho" "${img_x64}"
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
    if(rc EQUAL 0 OR NOT "${err}" MATCHES "x86_64 and arm64")
        message(FATAL_ERROR "expected cbcaot_rv64 --macho to be refused (rc=${rc}):\n${out}${err}")
    endif()
endif()

# 6. xcc -t x86_64-darwin / aarch64-darwin link driver forwarding (--format=macho) via stub
if(STUB)
    execute_process(COMMAND "${XCC}" -t x86_64-darwin --cbcaot "${STUB}" --libc-dir "${SRC}/tools/xcc/libc"
        "${SRC}/tests/xcc/hello.c" -o "${OUT}/drv_stub_x64"
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc -t x86_64-darwin link via stub failed (${rc}):\n${out}${err}")
    endif()
    file(READ "${OUT}/drv_stub_x64.cpu" drv_x64_args)
    if(NOT drv_x64_args MATCHES "--format=macho")
        message(FATAL_ERROR "xcc -t x86_64-darwin did not forward --format=macho (got: ${drv_x64_args})")
    endif()

    execute_process(COMMAND "${XCC}" -t aarch64-darwin --cbcaot-a64 "${STUB}" --libc-dir "${SRC}/tools/xcc/libc"
        "${SRC}/tests/xcc/hello.c" -o "${OUT}/drv_stub_a64"
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc -t aarch64-darwin link via stub failed (${rc}):\n${out}${err}")
    endif()
    file(READ "${OUT}/drv_stub_a64.cpu" drv_a64_args)
    if(NOT drv_a64_args MATCHES "--format=macho")
        message(FATAL_ERROR "xcc -t aarch64-darwin did not forward --format=macho (got: ${drv_a64_args})")
    endif()
endif()

# 7. End-to-end xcc -t x86_64-darwin / aarch64-darwin -o OUT exec.c (real cbcaot / cbcaot_a64)
set(drv_bin_x64 "${OUT}/drv_exec_x64.macho")
execute_process(COMMAND "${XCC}" -t x86_64-darwin --cbcaot "${CBCAOT}" --libc-dir "${SRC}/tools/xcc/libc"
    "${SRC}/tests/xcc/exec.c" -o "${drv_bin_x64}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -t x86_64-darwin -o exec.c failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${PYTHON}" "${SRC}/tests/xcc/macho.py" "${drv_bin_x64}" x86_64 ${verify_extra}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "macho.py xcc -t x86_64-darwin verification failed (${rc}):\n${out}${err}")
endif()

set(drv_bin_a64 "${OUT}/drv_exec_a64.macho")
execute_process(COMMAND "${XCC}" -t aarch64-darwin --cbcaot-a64 "${CBCAOT_A64}" --libc-dir "${SRC}/tools/xcc/libc"
    "${SRC}/tests/xcc/exec.c" -o "${drv_bin_a64}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -t aarch64-darwin -o exec.c failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${PYTHON}" "${SRC}/tests/xcc/macho.py" "${drv_bin_a64}" arm64 ${verify_extra}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "macho.py xcc -t aarch64-darwin verification failed (${rc}):\n${out}${err}")
endif()
