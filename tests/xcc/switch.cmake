# SPDX-License-Identifier: GPL-3.0-or-later
# xcc's switch (tools/xcc/src/lstmt.lisp): switch.c prints the same at -O0, at -O2 and built by the host's
# compiler, a run of cases with one label costs one compare, and two cases of one value are refused.
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY "${OUT}")

function(run out)
    execute_process(COMMAND ${ARGN} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "${ARGN} failed (rc=${rc}):\n${o}${e}")
    endif()
    set(${out} "${o}" PARENT_SCOPE)
endfunction()

run(ignored "${CC}" -std=c11 -w "${SRC}" -o "${OUT}/switch_cc")
run(want "${OUT}/switch_cc")
foreach(opt -O0 -O2)
    run(ignored "${XCC}" ${opt} -o "${OUT}/switch${opt}" "${SRC}")
    run(got "${OUT}/switch${opt}")
    if(NOT got STREQUAL want)
        message(FATAL_ERROR "xcc ${opt} and the host's compiler differ:\n  xcc:\n${got}\n  cc:\n${want}")
    endif()
endforeach()

# runs() has 32 values in two ranges
file(WRITE "${OUT}/stub.c" "int printf(const char *f, ...) { (void)f; return 0; }\n")
run(listing "${XCC}" --bitcode "${SRC}" "${OUT}/stub.c")
string(REGEX MATCH "\nruns:\n.*jr r254" body "\n${listing}")
string(FIND "${body}" "jr r254" end)
string(SUBSTRING "${body}" 0 ${end} body)
string(REGEX MATCHALL " (eq|ltu|leu|lts|les)(8|16|32|64) " compares "${body}")
list(LENGTH compares n)
if(n EQUAL 0 OR n GREATER 2)
    message(FATAL_ERROR "runs(): ${n} compares, expected 1 or 2 (two ranges of 16 cases):\n${body}")
endif()

file(WRITE "${OUT}/dup.c" "int f(unsigned x) { switch (x) { case -1: return 1; case 0xFFFFFFFFu: return 2; } return 0; }\n")
execute_process(COMMAND "${XCC}" --bitcode "${OUT}/dup.c" OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc
    TIMEOUT 30)
if(rc EQUAL 0 OR NOT "${o}${e}" MATCHES "two cases of one switch with the value 4294967295")
    message(FATAL_ERROR "two cases of one value were not refused (rc=${rc}):\n${o}${e}")
endif()

# an unsigned 64-bit value is named unsigned
file(WRITE "${OUT}/dup64.c" "int f(unsigned long long x) { switch (x) { case -1: return 1; case 0xFFFFFFFFFFFFFFFFull: return 2; } return 0; }\n")
# and a switch on a type with no width in a register is refused, not a trap
file(WRITE "${OUT}/agg.c" "struct s { int a, b; };\nint f(struct s x) { switch (x) { case 1: return 1; } return 0; }\n")
file(WRITE "${OUT}/bits.c" "int f(int y) { switch ((_BitInt(12))y) { case 1: return 1; } return 0; }\n")
foreach(c "dup64|with the value 18446744073709551615" "agg|a switch" "bits|a switch")
    string(REPLACE "|" ";" c "${c}")
    list(GET c 0 name)
    list(GET c 1 says)
    execute_process(COMMAND "${XCC}" --bitcode "${OUT}/${name}.c" OUTPUT_VARIABLE o ERROR_VARIABLE e
        RESULT_VARIABLE rc TIMEOUT 30)
    # a refusal exits with 1; a trap dies by a signal
    if(NOT rc EQUAL 1 OR NOT "${o}${e}" MATCHES "${says}")
        message(FATAL_ERROR "${name}.c was not refused as expected (rc=${rc}):\n${o}${e}")
    endif()
endforeach()
