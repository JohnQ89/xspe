# SPDX-License-Identifier: GPL-3.0-or-later
# ctil_bulkcache: a bulk plan run (cmake/isplans.cmake -DBULK=...) of a tree serves another tree of the same
# sources: with one run cache, the second takes the first's run; with none, both ask the search cache for the
# same names (%INPUT-DIGEST, printed here by each section). A changed file of any section is another run. A
# file two sections LOAD is loaded once, a RELOAD one again, and each section's output is its own. The run of one
# FORM (-DFORM=... -DOUT=...) serves the next one the same way, in the same tree and in another.
# cmake -DCTIL=<ctil> -DRUN_CACHE=OFF -DISPLANS=<cmake/isplans.cmake> -DOUT=<dir> -P bulkcache.cmake
# (RUN_CACHE=OFF: the test keeps its runs in a cache of its own, <dir>/cache, not in the tests')
cmake_minimum_required(VERSION 3.28)
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT}/cache)

# tree(NAME VALUE): a tree in its own folder, VALUE in the last file that its second section loads
function(tree name value)
    set(t ${OUT}/${name})
    file(WRITE ${t}/src/base.lisp "(defpackage :isel (:use :cl))\n(in-package :isel)\n(defvar *loads* 0)\n")
    file(WRITE ${t}/src/shared.lisp "(in-package :isel)\n(incf *loads*)\n")
    file(WRITE ${t}/src/value.lisp "(in-package :isel)\n(defvar *value* ${value})\n")
    file(WRITE ${t}/src/script.lisp "(in-package :isel)\n(format t \"script ~D ~D ~A~%\" *loads* *value* (%input-digest \"b\"))\n")
    file(WRITE ${t}/gen/plans.bulk "OUT|${t}/gen/a.lisp
LOAD|${t}/src/shared.lisp
FORM|(format t \"form ~D ~A~%\" *loads* (%input-digest \"a\"))
END
OUT|${t}/gen/b.lisp
LOAD|${t}/src/shared.lisp
RELOAD|${t}/src/shared.lisp
LOAD|${t}/src/value.lisp
SCRIPT|${t}/src/script.lisp
END
")
endfunction()

# bulk(NAME HOW [CACHE...]): NAME's bulk run, which must be TAKEN from the run cache, KEPT there or neither (RUN);
# <NAME>_a and <NAME>_b are what its two sections gave
function(bulk name how)
    set(t ${OUT}/${name})
    execute_process(COMMAND ${CMAKE_COMMAND} "-DCTIL=${CTIL}" -DBASE=${t}/src/base.lisp -DBULK=${t}/gen/plans.bulk
            ${ARGN} -P ${ISPLANS}
        OUTPUT_VARIABLE out ERROR_VARIABLE out RESULT_VARIABLE rc)
    if(NOT rc EQUAL 0)
        message(FATAL_ERROR "${name}: the bulk run failed (${rc}):\n${out}")
    endif()
    set(said RUN)
    if(out MATCHES "this run is kept in the run cache")
        set(said KEPT)
    elseif(out MATCHES "the run cache had this run")
        set(said TAKEN)
    endif()
    if(NOT said STREQUAL how)
        message(FATAL_ERROR "${name}: the bulk run is ${said}, not ${how}:\n${out}")
    endif()
    foreach(s a b)
        file(READ ${t}/gen/${s}.lisp text)
        set(${name}_${s} "${text}" PARENT_SCOPE)
    endforeach()
endfunction()

tree(one 7)
tree(two 7)
tree(changed 8)
set(cache -DCACHE=${OUT}/cache)

# without a run cache: the same output, the search cache's names in it
bulk(one RUN)
bulk(two RUN)
bulk(changed RUN)
if(NOT one_a MATCHES "^form 1 [0-9a-f]+\n$" OR NOT one_b MATCHES "^script 2 7 [0-9a-f]+\n$")
    message(FATAL_ERROR "one: the sections gave\n${one_a}${one_b}")
endif()
if(NOT one_a STREQUAL two_a OR NOT one_b STREQUAL two_b)
    message(FATAL_ERROR "two trees of the same sources name their searches apart:\n${one_a}${one_b}${two_a}${two_b}")
endif()
string(REPLACE "script 2 7 " "script 2 8 " unchanged "${one_b}")
if(NOT changed_a STREQUAL one_a OR changed_b STREQUAL unchanged OR NOT changed_b MATCHES "^script 2 8 ")
    message(FATAL_ERROR "the changed file is in the wrong searches' names:\n${one_a}${one_b}${changed_a}${changed_b}")
endif()

# with one: the second tree takes the first's run, the changed one runs its own
set(ran_a "${one_a}")
set(ran_b "${one_b}")
bulk(one KEPT ${cache})
file(REMOVE ${OUT}/two/gen/a.lisp ${OUT}/two/gen/b.lisp)
bulk(two TAKEN ${cache})
if(NOT two_a STREQUAL ran_a OR NOT two_b STREQUAL ran_b)
    message(FATAL_ERROR "the run taken gives\n${two_a}${two_b}and the run gave\n${ran_a}${ran_b}")
endif()
bulk(changed KEPT ${cache})

# one form's run: the first is kept, the same tree's next and another tree's are taken
function(form name how)
    set(t ${OUT}/${name})
    execute_process(COMMAND ${CMAKE_COMMAND} "-DCTIL=${CTIL}" "-DINPUT=${t}/src/base.lisp;${t}/src/value.lisp"
            "-DFORM=(format t \"one ~D~%\" *value*)" -DOUT=${t}/gen/form.lisp ${cache} -P ${ISPLANS}
        OUTPUT_VARIABLE out ERROR_VARIABLE out RESULT_VARIABLE rc)
    file(READ ${t}/gen/form.lisp text)
    if(NOT rc EQUAL 0 OR NOT out MATCHES "${how}" OR NOT text STREQUAL "${ARGN}")
        message(FATAL_ERROR "${name}: one form's run (exit ${rc}) gave '${text}' and does not say '${how}':\n${out}")
    endif()
    file(GLOB left ${t}/gen/form.lisp.*)
    if(left)
        message(FATAL_ERROR "${name}: one form's run left ${left}")
    endif()
endfunction()
form(one "this run is kept in the run cache" "one 7\n")
form(one "the run cache had this run" "one 7\n")
form(two "the run cache had this run" "one 7\n")
form(changed "this run is kept in the run cache" "one 8\n")
message(STATUS "ctil_bulkcache: PASS")
