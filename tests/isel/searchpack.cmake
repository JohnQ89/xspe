# SPDX-License-Identifier: GPL-3.0-or-later
# isel_searchpack: PAIR-SEARCH through the searches' pack (tools/btil/src/pack.c): searched once with the folder
# empty, read back after, no file of its own; an entry that is a single file is found, goes into the pack, and is
# found there when the file is gone; a pack of another kind is said and left alone, the search then kept as a file.
# cmake -DCTIL=<ctil> "-DINPUT=files..." -DOUT=<dir> -P searchpack.cmake
cmake_minimum_required(VERSION 3.28)
if(CTIL_OPTS)
    list(APPEND CTIL ${CTIL_OPTS})
endif()
file(REMOVE_RECURSE ${OUT})
file(MAKE_DIRECTORY ${OUT}/a ${OUT}/b ${OUT}/c/pack)
file(WRITE ${OUT}/names.lisp "(format t \"names ~{~A~^ ~}~%\" (%cache-names (%setting \"search-cache\")))\n")
# one run with the folder DIR and the options ARGN: it must search SEARCHED times and leave FILES single files and
# PACKED entries in the pack
function(run what dir searched files packed)
    execute_process(COMMAND ${CTIL} --set "search-cache=${dir}" ${ARGN} --eval ${INPUT}
        OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
    execute_process(COMMAND ${CTIL} --set "search-cache=${dir}" --eval ${OUT}/names.lisp OUTPUT_VARIABLE names ERROR_QUIET)
    string(REGEX MATCHALL "[0-9a-f]+\\.lisp" names "${names}")
    list(LENGTH names np)
    file(GLOB single ${dir}/*.lisp)
    list(LENGTH single nf)
    if(NOT rc EQUAL 0 OR NOT out MATCHES "toy: searched ${searched};" OR NOT nf EQUAL files OR NOT np EQUAL packed)
        message(FATAL_ERROR "isel_searchpack, ${what}: exit ${rc}, ${nf} single files (${files}), ${np} in the pack (${packed}), "
            "searched ${searched} wanted:\n${out}${err}")
    endif()
    message("${what}: searched ${searched}, ${nf} single files, ${np} in the pack")
    set(err "${err}" PARENT_SCOPE)
endfunction()
run("an empty folder" ${OUT}/a 1 0 1)
run("again" ${OUT}/a 0 0 1)
run("single files" ${OUT}/b 1 1 0 --set search-cache-files=1)
run("the pack finds the file" ${OUT}/b 0 1 1)
file(GLOB single ${OUT}/b/*.lisp)
file(REMOVE ${single})
run("the file is gone" ${OUT}/b 0 0 1)
file(WRITE ${OUT}/c/pack/lock "something else, longer than 32 bytes, is here\n")
run("a pack of another kind" ${OUT}/c 1 1 0)
if(NOT err MATCHES "of another version or another byte order")
    message(FATAL_ERROR "isel_searchpack: the other pack is not named:\n${err}")
endif()
# what ctil says of the pack depends on the folder, not on the test that runs: a golden test compares none of it
include(${CMAKE_CURRENT_LIST_DIR}/../caches.cmake)
xspe_runcache_quiet(err)
if(err MATCHES "the searches' pack")
    message(FATAL_ERROR "isel_searchpack: a golden test would compare what ctil says of its pack:\n${err}")
endif()
