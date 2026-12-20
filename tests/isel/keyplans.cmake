# SPDX-License-Identifier: GPL-3.0-or-later
# isel_keyplans: an auto pair's plans kept per instruction in the search cache (KEYED-PLANS, src/core/bits.lisp;
# ctil's %FORM-DIGEST): the kyg guest (tests/isel/keyguest.lisp) searched whole once; then with ADD's body
# edited, ADD alone is searched again; with the helper that ADD and ADDI read edited, every instruction is; with
# a solver file changed (an input that is no instruction's form), every instruction is; with an instruction
# SUB added, SUB alone is, and the plans kept are those of the first search.
# cmake -DCTIL=<ctil> "-DHEAD=files..." -DGUEST=<keyguest.lisp> -DMAIN=<keyplans.lisp> -DOUT=<dir> -P keyplans.cmake
cmake_minimum_required(VERSION 3.28)
# ctil's options from the test (-DCTIL_OPTS=@<file>, tests/CMakeLists.txt): ctil reads no environment variable
if(CTIL_OPTS)
    list(APPEND CTIL ${CTIL_OPTS})
endif()
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT}/cache)
file(READ ${GUEST} base)
set(add_line "(set-reg gpr rd (kyg-sum (reg gpr ra) (reg gpr rb)))) ;; edit")
set(sum_line "`(wrap 32 (+ ,a ,b))) ;; edit")
string(REPLACE "${add_line}" "(set-reg gpr rd (kyg-sum (reg gpr rb) (reg gpr ra)))) ;; edit" add_edit "${base}")
string(REPLACE "${sum_line}" "`(wrap 32 (+ ,b ,a))) ;; edit" sum_edit "${base}")
if(add_edit STREQUAL base OR sum_edit STREQUAL base)
    message(FATAL_ERROR "isel_keyplans: ${GUEST} has not the lines this test edits")
endif()
file(WRITE ${OUT}/base.lisp "${base}")
file(WRITE ${OUT}/add.lisp "${add_edit}")
file(WRITE ${OUT}/sum.lisp "${sum_edit}")
file(WRITE ${OUT}/sub.lisp "${base}(definsn kyg sub \"000100 rd:3 ra:3 rb:3 .................\"
  (set-reg gpr rd (wrap 32 (- (reg gpr ra) (reg gpr rb)))))\n")
file(WRITE ${OUT}/solver.lisp "(in-package :isel)\n(defparameter *keyplans-solver* 2)\n")
set(report "")
# one evaluation: HEAD, ARGN (the guest, and a solver file before it), MAIN; its output and exit
function(run what)
    execute_process(COMMAND ${CTIL} --set "search-cache=${OUT}/cache" --eval ${HEAD} ${ARGN} ${MAIN}
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "isel_keyplans: ${what}: exit ${rc}\n${out}${err}")
    endif()
    string(REGEX MATCH "searched:[^\n]*" line "${out}")
    string(REGEX MATCHALL "(plan|refused) [^\n]*" plans "${out}")
    set(report "${report}${what}: ${line}\n" PARENT_SCOPE)
    set(plans_${what} "${plans}" PARENT_SCOPE)
endfunction()
run(base ${OUT}/base.lisp)
run(add ${OUT}/add.lisp)
run(helper ${OUT}/sum.lisp)
run(solver ${OUT}/solver.lisp ${OUT}/base.lisp)
run(sub ${OUT}/sub.lisp)
set(want "base: searched: add addi xor; kept: 0
add: searched: add; kept: 2
helper: searched: add addi xor; kept: 0
solver: searched: add addi xor; kept: 0
sub: searched: sub; kept: 3
")
if(NOT report STREQUAL want)
    message(FATAL_ERROR "isel_keyplans:\n${report}\nnot:\n${want}")
endif()
# the plans kept read back as searched: the first search's, the solver's (searched again) and those SUB's run kept
list(FILTER plans_sub EXCLUDE REGEX "^(plan|refused) sub:")
if(NOT plans_base OR NOT plans_solver STREQUAL plans_base OR NOT plans_sub STREQUAL plans_base)
    message(FATAL_ERROR "isel_keyplans: the plans differ:\nbase: ${plans_base}\nsolver: ${plans_solver}\nsub: ${plans_sub}")
endif()
message("${report}")
