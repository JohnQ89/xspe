# SPDX-License-Identifier: GPL-3.0-or-later
# AMD Zen RISC86 microcode ISA (src/isa/risc86, package ISA.RISC86):
# 64-bit little-endian micro-ops grouped into 4-op OpQuads + 32-bit sequence
# word, 32 x 64-bit micro-registers (r0..r15 env/temp, r16..r31 rax..r15),
# macro RFLAGS / emulated EFLAGS (.ss sync), segmented LdStOps (ls/ms/ps/vs),
# and RegOps/BrOps/SpecOps after [ZENTOOL] and [AOHPM].
file(GLOB xspe_risc86_models RELATIVE ${CMAKE_CURRENT_LIST_DIR}/model ${CMAKE_CURRENT_LIST_DIR}/model/*.lisp)
list(TRANSFORM xspe_risc86_models REPLACE "\\.lisp$" "")

set(XSPE_RISC86_MODEL zen2 CACHE STRING "AMD RISC86 model: src/isa/risc86/model/<model>.lisp")
set_property(CACHE XSPE_RISC86_MODEL PROPERTY STRINGS ${xspe_risc86_models})
if(NOT XSPE_RISC86_MODEL IN_LIST xspe_risc86_models)
    message(FATAL_ERROR "XSPE_RISC86_MODEL=${XSPE_RISC86_MODEL}: no such model (${xspe_risc86_models})")
endif()

function(xspe_risc86_files var model)
    set(d ${CMAKE_CURRENT_FUNCTION_LIST_DIR})
    set(${var}
        ${d}/package.lisp
        ${d}/model.lisp
        ${d}/model/${model}.lisp
        ${d}/state.lisp
        ${d}/defr86.lisp
        ${d}/regop.lisp
        ${d}/ldst.lisp
        ${d}/flow.lisp
        ${d}/exec.lisp
        ${d}/enc.lisp
        ${d}/dis.lisp
        ${d}/cost.lisp
        ${d}/decomp.lisp
        PARENT_SCOPE)
endfunction()

xspe_risc86_files(xspe_risc86_model_files ${XSPE_RISC86_MODEL})
list(APPEND XSPE_LISP ${xspe_risc86_model_files})
