# SPDX-License-Identifier: GPL-3.0-or-later
# isel_keyplans: an auto pair's plans kept per instruction in the search cache (KEYED-PLANS, src/core/bits.lisp;
# ctil's %FORM-DIGEST): the kyg guest (tests/isel/keyguest.lisp) searched whole once; then with ADD's body
# edited, ADD alone is searched again; with the helper that ADD and ADDI read edited, every instruction is; with
# a solver file changed (an input that is no instruction's form), every instruction is; with an instruction
# SUB added, SUB alone is, and the plans kept are those of the first search. A run that stops with its plans found
# (STOP) has kept them: the next one searches none. A plan that does not read back ends the run, though it is in a
# worker that it is found out, and nothing is kept of it: no refusal in its place.
# cmake -DCTIL=<ctil> "-DHEAD=files..." -DGUEST=<keyguest.lisp> -DMAIN=<keyplans.lisp> -DSTOP=<keystop.lisp>
#       -DOUT=<dir> -P keyplans.cmake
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
execute_process(COMMAND ${CTIL} --set "search-cache=${OUT}/cache" --eval ${HEAD} ${OUT}/base.lisp ${STOP}
    OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(rc EQUAL 0 OR NOT err MATCHES "the run stops, with the plans of 3 instructions found")
    message(FATAL_ERROR "isel_keyplans: the run that stops: exit ${rc}\n${out}${err}")
endif()
set(KEYED ${MAIN})
set(MAIN ${STOP})
run(stopped ${OUT}/base.lisp)
# SAME-PLANS-P again, which says that no plan reads back (declaimed notinline before its first definition)
string(REGEX REPLACE "(/src/core/package\\.lisp;)" "\\1${OUT}/hook.lisp;" hooked "${HEAD}")
if(hooked STREQUAL HEAD)
    message(FATAL_ERROR "isel_keyplans: HEAD has no src/core/package.lisp: ${HEAD}")
endif()
file(WRITE ${OUT}/hook.lisp "(in-package :core)\n(declaim (notinline same-plans-p))\n")
file(WRITE ${OUT}/unread.lisp "(in-package :core)\n(defun same-plans-p (a b) (declare (ignore a b)) nil)\n")
file(MAKE_DIRECTORY ${OUT}/unread)
execute_process(COMMAND ${CTIL} --set "search-cache=${OUT}/unread" --eval ${hooked} ${OUT}/base.lisp ${OUT}/unread.lisp
    ${KEYED} OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
# what is kept: single files, and the entries of the searches' pack (tools/btil/src/pack.c)
file(GLOB left RELATIVE ${OUT}/unread ${OUT}/unread/*)
list(REMOVE_ITEM left pack)
file(WRITE ${OUT}/names.lisp "(format t \"names ~{~A~^ ~}~%\" (%cache-names (%setting \"search-cache\")))\n")
execute_process(COMMAND ${CTIL} --set "search-cache=${OUT}/unread" --eval ${OUT}/names.lisp OUTPUT_VARIABLE names ERROR_QUIET)
if(NOT names MATCHES "names ([^\n]*)")
    message(FATAL_ERROR "isel_keyplans: ctil does not name the pack's entries: '${names}'")
endif()
string(REPLACE " " ";" names "${CMAKE_MATCH_1}")
list(APPEND left ${names})
list(FILTER left EXCLUDE REGEX "^feg-rules-") # what an instruction's search reads, kept apart (CACHED-SEARCH-EVAL)
if(rc EQUAL 0 OR NOT err MATCHES "the plans of [^\n]* do not read back as they print" OR left)
    message(FATAL_ERROR "isel_keyplans: a plan that does not read back: exit ${rc}, kept: '${left}'\n${out}${err}")
endif()
set(want "base: searched: add addi xor; kept: 0
add: searched: add; kept: 2
helper: searched: add addi xor; kept: 0
solver: searched: add addi xor; kept: 0
sub: searched: sub; kept: 3
stopped: searched:; kept: 3
")
if(NOT report STREQUAL want)
    message(FATAL_ERROR "isel_keyplans:\n${report}\nnot:\n${want}")
endif()
# the plans kept read back as searched: the first search's, the solver's (searched again) and those SUB's run kept
list(FILTER plans_sub EXCLUDE REGEX "^(plan|refused) sub:")
if(NOT plans_base OR NOT plans_solver STREQUAL plans_base OR NOT plans_sub STREQUAL plans_base
        OR NOT plans_stopped STREQUAL plans_base)
    message(FATAL_ERROR "isel_keyplans: the plans differ:\nbase: ${plans_base}\nsolver: ${plans_solver}\nsub: ${plans_sub}\nstopped: ${plans_stopped}")
endif()
message("${report}")
