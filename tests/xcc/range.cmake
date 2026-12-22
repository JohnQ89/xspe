# SPDX-License-Identifier: GPL-3.0-or-later
# Branches decided by ranges (tools/xcc/src/opt.lisp): range.c prints the same at -O0, at -O2 and built by the
# host's compiler, so no check that can fail is gone; and proved(), masked() and carried() keep none.
cmake_minimum_required(VERSION 3.28)
file(MAKE_DIRECTORY "${OUT}")

function(run out)
    execute_process(COMMAND ${ARGN} OUTPUT_VARIABLE o ERROR_VARIABLE e RESULT_VARIABLE rc TIMEOUT 120)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "${ARGN} failed (rc=${rc}):\n${o}${e}")
    endif()
    set(${out} "${o}" PARENT_SCOPE)
endfunction()

run(ignored "${CC}" -std=c11 -w "${SRC}" -o "${OUT}/range_cc")
run(want "${OUT}/range_cc")
foreach(opt -O0 -O2)
    run(ignored "${XCC}" ${opt} -o "${OUT}/range${opt}" "${SRC}")
    run(got "${OUT}/range${opt}")
    if(NOT got STREQUAL want)
        message(FATAL_ERROR "xcc ${opt} and the host's compiler differ:\n  xcc:\n${got}\n  cc:\n${want}")
    endif()
endforeach()

file(WRITE "${OUT}/stub.c"
    "int printf(const char *f, ...) { (void)f; return 0; }\n"
    "int setjmp(void *b) { (void)b; return 0; }\nvoid longjmp(void *b, int v) { (void)b; (void)v; }\n"
    "__attribute__((noinline)) void miss(void) {}\n")
run(listing "${XCC}" -DLISTING --bitcode "${SRC}" "${OUT}/stub.c")
foreach(fn proved masked carried)
    string(REGEX MATCH "\n${fn}:\n.*" body "\n${listing}")
    string(FIND "${body}" "jr r254" end)
    if(end LESS 0)
        message(FATAL_ERROR "no listing of ${fn}():\n${listing}")
    endif()
    string(SUBSTRING "${body}" 0 ${end} body)
    # the index check's first compare, 0 <= i; and the way out of any check
    if(body MATCHES " les64 " OR body MATCHES " call ")
        message(FATAL_ERROR "${fn}() keeps a check that cannot fail:\n${body}")
    endif()
endforeach()

# a frame over 32752 bytes has pass 1 lower the function a second time: the range pass must do the same there
run(ignored "${XCC}" --bitcode "${FRAME}")
