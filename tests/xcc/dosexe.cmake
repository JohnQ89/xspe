# SPDX-License-Identifier: GPL-3.0-or-later
# End-to-end test of cbcaot --dos (tools/cbcaot/dosexe.lisp, N7):
#   1. Compiles tests/xcc/exec.c + tools/xcc/libc/*.c with xcc --native --exe.
#   2. Runs cbcaot --dos to emit a standalone DJGPP 32-bit COFF executable and verifies headers, ZMAGIC AOUTHDR,
#      .text/.data/.bss sections, _start entry stub, CBCLINK1 table, DOSIMP01 import table + thunks, COFF symbols,
#      and llvm-readobj/llvm-objdump decoding via dosexe.py.
#   3. Runs cbcaot --runtime <mz_stub> --dos to emit a stubbed DOS .EXE and checks MZ header + embedded COFF payload.
#   4. Verifies negative cases: non-x86 cbcaot_a64 --dos refused, --exec + --dos refused, non-MZ stub refused.
# cmake -DXCC=... -DCBCAOT=... [-DCBCAOT_A64=...] -DPYTHON=... -DSRC=<source tree> -DOUT=<dir> -P dosexe.cmake
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY "${OUT}")

file(GLOB libc_srcs "${SRC}/tools/xcc/libc/*.c")
list(SORT libc_srcs)
set(img "${OUT}/exec.img")
execute_process(COMMAND "${XCC}" --native --exe "${img}" "${SRC}/tests/xcc/exec.c" ${libc_srcs}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc --native --exe exec.c failed (${rc}):\n${out}${err}")
endif()

# 1. Pure DJGPP 32-bit COFF executable (--dos OUT and --format=dos --exec OUT must match byte for byte)
set(dos_coff "${OUT}/exec.coff")
execute_process(COMMAND "${CBCAOT}" --dos "${dos_coff}" "${img}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot --dos failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${PYTHON}" "${SRC}/tests/xcc/dosexe.py" coff "${dos_coff}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "dosexe.py coff verification failed (${rc}):\n${out}${err}")
endif()
set(dos_coff_fmt "${OUT}/exec_fmt.coff")
execute_process(COMMAND "${CBCAOT}" --format=dos --exec "${dos_coff_fmt}" "${img}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot --format=dos --exec failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${CMAKE_COMMAND}" -E compare_files "${dos_coff}" "${dos_coff_fmt}" RESULT_VARIABLE same)
if(NOT same EQUAL 0)
    message(FATAL_ERROR "--format=dos --exec output differs from --dos output")
endif()

# 2. Stubbed MZ + DJGPP COFF .EXE via --runtime
set(mz_stub "${OUT}/stub.bin")
execute_process(COMMAND "${PYTHON}" -c "import sys; b = bytearray(64); b[0:2] = b'MZ'; open(sys.argv[1], 'wb').write(b)" "${mz_stub}"
    RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "failed to create synthetic MZ stub")
endif()
set(dos_exe "${OUT}/exec.exe")
execute_process(COMMAND "${CBCAOT}" --runtime "${mz_stub}" --dos "${dos_exe}" "${img}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "cbcaot --runtime stub --dos failed (${rc}):\n${out}${err}")
endif()
execute_process(COMMAND "${PYTHON}" "${SRC}/tests/xcc/dosexe.py" stubbed "${dos_coff}" "${dos_exe}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "dosexe.py stubbed EXE verification failed (${rc}):\n${out}${err}")
endif()

# 3. Negative checks
execute_process(COMMAND "${CBCAOT}" --exec "${OUT}/bad_both" --dos "${OUT}/bad_both.coff" "${img}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(rc EQUAL 0 OR NOT "${err}" MATCHES "cannot be combined")
    message(FATAL_ERROR "expected --exec + --dos to be refused (rc=${rc}):\n${out}${err}")
endif()

set(bad_stub "${OUT}/badstub.bin")
file(WRITE "${bad_stub}" "NOT_AN_MZ_HEADER_PADDING_01234567890123456789012345678901234567890123456789")
execute_process(COMMAND "${CBCAOT}" --runtime "${bad_stub}" --dos "${OUT}/bad_stub.exe" "${img}"
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
if(rc EQUAL 0 OR NOT "${err}" MATCHES "MZ header")
    message(FATAL_ERROR "expected non-MZ stub to be refused (rc=${rc}):\n${out}${err}")
endif()

if(CBCAOT_A64)
    set(img_a64 "${OUT}/exec_a64.img")
    execute_process(COMMAND "${XCC}" -t aarch64-aapcs --native --exe "${img_a64}" "${SRC}/tests/xcc/exec.c" ${libc_srcs}
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "xcc -t aarch64-aapcs --native --exe failed (${rc}):\n${out}${err}")
    endif()
    execute_process(COMMAND "${CBCAOT_A64}" --dos "${OUT}/bad_a64.coff" "${img_a64}"
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc TIMEOUT 60)
    if(rc EQUAL 0 OR NOT "${err}" MATCHES "x86")
        message(FATAL_ERROR "expected cbcaot_a64 --dos to fail mentioning x86 (rc=${rc}):\n${out}${err}")
    endif()
endif()
