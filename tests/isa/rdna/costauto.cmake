# SPDX-License-Identifier: GPL-3.0-or-later
# Check that xspe_rdna_cost_for gives each RDNA model a price table that exists, and these models the right one; and
# that xspe_rdna_class_files finds the class prices that each table names.
cmake_minimum_required(VERSION 3.28)
include(${SRC}/cmake/rdnaplans.cmake)

set(failures)
file(GLOB models ${SRC}/src/isa/rdna/model/*.lisp)
foreach(mfile ${models})
    get_filename_component(model ${mfile} NAME_WE)
    file(STRINGS ${mfile} line REGEX ":opcodes :[a-z0-9]+")
    string(REGEX REPLACE ".*:opcodes :([a-z0-9]+).*" "\\1" opcodes "${line}")
    xspe_rdna_cost_for(tbl why ${model} ${opcodes})
    if(NOT EXISTS ${SRC}/src/isa/rdna/cost/${tbl}.lisp)
        list(APPEND failures "${model}: missing cost table ${tbl}.lisp")
    endif()
    xspe_rdna_class_files(cls ${SRC} ${tbl})
    list(LENGTH cls cls_len)
    if(NOT cls_len EQUAL 3)
        list(APPEND failures "${model}: xspe_rdna_class_files returned ${cls_len} files, expected 3")
    else()
        foreach(cf ${cls})
            if(NOT EXISTS ${cf})
                list(APPEND failures "${model}: class file does not exist: ${cf}")
            endif()
        endforeach()
    endif()
endforeach()

# model;opcodes;table;own
foreach(parts
    "gfx1031;rdna2;amd/rdna2/navi22;1"
    "gfx1033;rdna2;amd/rdna2/vangogh;1"
    "gfx1036;rdna2;amd/rdna2/navi22;0"
    "gfx1013;rdna1;amd/rdna2/navi22;0"
    "gfx1100;rdna3;amd/rdna3/phoenix;0"
    "gfx1103;rdna3;amd/rdna3/phoenix;1"
    "gfx1201;rdna4;amd/rdna3/phoenix;0"
    "gfx902;gfx9;amd/gfx9/picasso;1"
    "gfx90c;gfx9;amd/gfx9/barcelo;1")
    list(GET parts 0 emodel)
    list(GET parts 1 eopcodes)
    list(GET parts 2 etbl)
    list(GET parts 3 eown)
    xspe_rdna_cost_for(atbl away ${emodel} ${eopcodes})
    if(NOT atbl STREQUAL etbl)
        list(APPEND failures "${emodel}: expected table ${etbl}, got ${atbl}")
    endif()
    if(eown STREQUAL "1")
        if(NOT away STREQUAL "its own")
            list(APPEND failures "${emodel}: expected WHY 'its own', got '${away}'")
        endif()
    else()
        if(away STREQUAL "its own")
            list(APPEND failures "${emodel}: expected non-own WHY, got 'its own'")
        endif()
    endif()
endforeach()

if(failures)
    string(REPLACE ";" "\n  " failures_fmt "${failures}")
    message(FATAL_ERROR "rdna_cost_auto failures:\n  ${failures_fmt}")
else()
    list(LENGTH models nmodels)
    message(STATUS "rdna_cost_auto: ${nmodels} models")
endif()
