# SPDX-License-Identifier: GPL-3.0-or-later
# Xtensa (src/isa/xtensa/README.md, package ISA.XTENSA): one description,
# one configuration a build. XSPE_XTENSA_MODEL names it
# (model/<name>.lisp, a core defmodel with the configuration's options);
# de233 by default. The encodings of the three are in gen/opcodes.lisp
# (tools/isagen/xtensa.lisp). The guest role only (exec, asm).
file(GLOB xspe_xtensa_models RELATIVE ${CMAKE_CURRENT_LIST_DIR}/model ${CMAKE_CURRENT_LIST_DIR}/model/*.lisp)
list(TRANSFORM xspe_xtensa_models REPLACE "\\.lisp$" "")
set(XSPE_XTENSA_MODEL de233 CACHE STRING "Xtensa configuration: src/isa/xtensa/model/<model>.lisp")
set_property(CACHE XSPE_XTENSA_MODEL PROPERTY STRINGS ${xspe_xtensa_models})
if(NOT XSPE_XTENSA_MODEL IN_LIST xspe_xtensa_models)
    message(FATAL_ERROR "XSPE_XTENSA_MODEL=${XSPE_XTENSA_MODEL}: no such model (${xspe_xtensa_models})")
endif()
# xspe_xtensa_files(<var> <model>): the description's files for MODEL in
# load order. The tests of the other configurations call it for theirs
# (tests/isa/xtensa/tests.cmake).
function(xspe_xtensa_files var model)
    set(d ${CMAKE_CURRENT_FUNCTION_LIST_DIR})
    set(${var} ${d}/package.lisp ${d}/model/${model}.lisp ${d}/state.lisp ${d}/defxt.lisp
        ${d}/gen/opcodes.lisp ${d}/alu.lisp ${d}/ldst.lisp ${d}/flow.lisp ${d}/mac16.lisp ${d}/sys.lisp
        ${d}/fp.lisp ${d}/exec.lisp ${d}/asm.lisp PARENT_SCOPE)
endfunction()
xspe_xtensa_files(xspe_xtensa_model_files ${XSPE_XTENSA_MODEL})
list(APPEND XSPE_LISP ${xspe_xtensa_model_files})
