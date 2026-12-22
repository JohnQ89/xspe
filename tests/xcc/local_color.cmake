# SPDX-License-Identifier: GPL-3.0-or-later
# Verify opt.lisp local register coloring, sequential-cut constant-init sinking, LVN load pinning,
# and Pass 1 == Pass 2 consistency (-O2, -O2 -g, -O0 parity + local register reduction check).
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY "${OUT}")

set(exe_o0 "${OUT}/local_color_o0")
set(exe_o2 "${OUT}/local_color_o2")
set(exe_g  "${OUT}/local_color_o2_g")

execute_process(COMMAND "${XCC}" -O0 -o "${exe_o0}" "${SRC}"
    RESULT_VARIABLE rc OUTPUT_VARIABLE out ERROR_VARIABLE err)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -O0 failed (${rc}):\n${out}\n${err}")
endif()

execute_process(COMMAND "${XCC}" -O2 -o "${exe_o2}" "${SRC}"
    RESULT_VARIABLE rc OUTPUT_VARIABLE out ERROR_VARIABLE err)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -O2 failed (${rc}):\n${out}\n${err}")
endif()

execute_process(COMMAND "${XCC}" -O2 -g -o "${exe_g}" "${SRC}"
    RESULT_VARIABLE rc OUTPUT_VARIABLE out ERROR_VARIABLE err)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -O2 -g failed (${rc}):\n${out}\n${err}")
endif()

execute_process(COMMAND "${exe_o0}" RESULT_VARIABLE rc OUTPUT_VARIABLE run_o0 ERROR_VARIABLE err)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "local_color_o0 failed (${rc}):\n${run_o0}\n${err}")
endif()

execute_process(COMMAND "${exe_o2}" RESULT_VARIABLE rc OUTPUT_VARIABLE run_o2 ERROR_VARIABLE err)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "local_color_o2 failed (${rc}):\n${run_o2}\n${err}")
endif()

execute_process(COMMAND "${exe_g}" RESULT_VARIABLE rc OUTPUT_VARIABLE run_g ERROR_VARIABLE err)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "local_color_o2_g failed (${rc}):\n${run_g}\n${err}")
endif()

if(NOT run_o0 STREQUAL run_o2)
    message(FATAL_ERROR "-O0 vs -O2 output mismatch:\nO0: ${run_o0}\nO2: ${run_o2}")
endif()
if(NOT run_o0 STREQUAL run_g)
    message(FATAL_ERROR "-O0 vs -O2 -g output mismatch:\nO0: ${run_o0}\nO2g: ${run_g}")
endif()

# Use a tiny stub for printf/fprintf so --bitcode emits full code listing
set(stub_c "${OUT}/stub.c")
file(WRITE "${stub_c}" "int printf(const char *f, ...) { (void)f; return 0; }\nint fprintf(void *s, const char *f, ...) { (void)s; (void)f; return 0; }\nvoid *stderr;\n")

execute_process(COMMAND "${XCC}" -O0 --bitcode "${SRC}" "${stub_c}"
    RESULT_VARIABLE rc OUTPUT_VARIABLE bc0 ERROR_VARIABLE err)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -O0 --bitcode failed (${rc}):\n${bc0}\n${err}")
endif()
execute_process(COMMAND "${XCC}" -O2 --bitcode "${SRC}" "${stub_c}"
    RESULT_VARIABLE rc OUTPUT_VARIABLE bc2 ERROR_VARIABLE err)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "xcc -O2 --bitcode failed (${rc}):\n${bc2}\n${err}")
endif()

string(REGEX MATCH "seq_loops:.*\nouter_loop_accum:" body0 "${bc0}")
string(REGEX MATCH "seq_loops:.*\nouter_loop_accum:" body2 "${bc2}")
if(NOT body0 OR NOT body2)
    message(FATAL_ERROR "could not locate seq_loops in --bitcode output")
endif()
string(REGEX MATCHALL "r(8[0-9]|9[0-9]|1[0-9][0-9]|2[0-4][0-9]|25[01])" regs0 "${body0}")
string(REGEX MATCHALL "r(8[0-9]|9[0-9]|1[0-9][0-9]|2[0-4][0-9]|25[01])" regs2 "${body2}")
list(REMOVE_DUPLICATES regs0)
list(REMOVE_DUPLICATES regs2)
list(LENGTH regs0 n0)
list(LENGTH regs2 n2)
if(NOT n2 LESS n0)
    message(FATAL_ERROR "expected -O2 local coloring to reduce r80+ regs in seq_loops: O0=${n0} (${regs0}), O2=${n2} (${regs2})")
endif()
message(STATUS "xcc_local_color: O0=${n0} locals (${regs0}) -> O2=${n2} locals (${regs2}), parity OK")
