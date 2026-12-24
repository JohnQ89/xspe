# SPDX-License-Identifier: GPL-3.0-or-later
# An AMD card on Linux behind src/core/gfx/gpucard.lisp (src/hostisa/amdgpu), after the RDNA models of
# tests/isa/rdna/tests.cmake: a GFX9 and an RDNA 2 model, each on the reference kernel and on this machine's card
set(amdgpu_t ${CMAKE_CURRENT_LIST_DIR})
foreach(m GFX902 GFX1033)
    string(TOLOWER ${m} n)
    set(amdgpu_card ${XSPE_CORE} ${XSPE_RDNA_${m}} ${PROJECT_SOURCE_DIR}/src/core/gfx/gpucard.lisp ${XSPE_HOSTISA_AMDGPU} ${amdgpu_t}/steps.lisp)
    xspe_eval_test(amdgpu_card_${n} ${amdgpu_card} ${amdgpu_t}/refcp.lisp ${amdgpu_t}/card.lisp)
    add_test(NAME amdgpu_card_hw_${n}
        COMMAND ${CMAKE_COMMAND} -DCTIL=$<TARGET_FILE:ctil> ${xspe_test_caches} -DCTIL_OPTS=@${xspe_ctil_optdir}/amdgpu_card_hw_${n}.rsp ${XSPE_CC_ARG} -DPREFIX=${XSPE_PREFIX}
            -DRT=${PROJECT_SOURCE_DIR}/tools/ctil/resolute -DNAME=amdgpu_card_hw -DRES=amdgpu "-DINPUT=${amdgpu_card};${amdgpu_t}/card_hw.lisp"
            -DOUT=${CMAKE_CURRENT_BINARY_DIR}/amdgpu_card_hw_${n} -P ${PROJECT_SOURCE_DIR}/tests/hostisa/gpu/hw.cmake)
    set_tests_properties(amdgpu_card_hw_${n} PROPERTIES SKIP_REGULAR_EXPRESSION "SKIP: " RUN_SERIAL TRUE)
endforeach()
# an NVIDIA card and an AMD card of one machine at work at the same time in one program (a laptop with both)
add_test(NAME gpu_pair_hw
    COMMAND ${CMAKE_COMMAND} -DCTIL=$<TARGET_FILE:ctil> ${xspe_test_caches} -DCTIL_OPTS=@${xspe_ctil_optdir}/gpu_pair_hw.rsp ${XSPE_CC_ARG} -DPREFIX=${XSPE_PREFIX}
        -DRT=${PROJECT_SOURCE_DIR}/tools/ctil/resolute -DNAME=gpu_pair_hw "-DRES=nvrm;amdgpu"
        "-DINPUT=${XSPE_CORE};${XSPE_HOSTISA_NVRM};${XSPE_RDNA_GFX902};${PROJECT_SOURCE_DIR}/src/core/gfx/gpucard.lisp;${PROJECT_SOURCE_DIR}/src/hostisa/nvrm/card.lisp;${XSPE_HOSTISA_AMDGPU};${PROJECT_SOURCE_DIR}/tests/hostisa/gpu/pair_hw.lisp"
        -DOUT=${CMAKE_CURRENT_BINARY_DIR}/gpu_pair_hw -P ${PROJECT_SOURCE_DIR}/tests/hostisa/gpu/hw.cmake)
set_tests_properties(gpu_pair_hw PROPERTIES SKIP_REGULAR_EXPRESSION "SKIP: " RUN_SERIAL TRUE)
# random graphs through grvrdna.lisp (tests/isel/grvkfuzz.lisp) on this machine's RDNA 3 card: each kernel the
# simulator runs right is launched, and its results are grvrun.lisp's
if(rdna_grvplans)
    set(grvk_gen ${XSPE_CORE} ${XSPE_RDNA_GFX1103_COMPUTE} ${PROJECT_SOURCE_DIR}/src/isel/package.lisp ${XSPE_ISEL_GRV}
        ${PROJECT_SOURCE_DIR}/src/isel/rdnaforms.lisp ${PROJECT_SOURCE_DIR}/src/isel/grvrdna.lisp ${rdna_grvplans}
        ${PROJECT_SOURCE_DIR}/src/isel/grvrun.lisp ${PROJECT_SOURCE_DIR}/tests/isel/grvgen.lisp
        ${PROJECT_SOURCE_DIR}/tests/isa/rdna/grvkrun.lisp ${PROJECT_SOURCE_DIR}/tests/isel/grvkfuzz.lisp
        ${amdgpu_t}/grvk_gen.lisp)
    add_test(NAME amdgpu_grvk_hw
        COMMAND ${CMAKE_COMMAND} -DCTIL=$<TARGET_FILE:ctil> ${xspe_test_caches}
            -DCTIL_OPTS=@${xspe_ctil_optdir}/amdgpu_card_hw_gfx1033.rsp -DGEN_OPTS=@${xspe_ctil_optdir}/grvrdna_exec.rsp
            ${XSPE_CC_ARG} -DPREFIX=${XSPE_PREFIX} -DRT=${PROJECT_SOURCE_DIR}/tools/ctil/resolute -DNAME=amdgpu_grvk_hw -DRES=amdgpu
            "-DGEN_INPUT=${grvk_gen}"
            "-DINPUT=${XSPE_CORE};${XSPE_RDNA_GFX1103_COMPUTE};${PROJECT_SOURCE_DIR}/src/core/gfx/gpucard.lisp;${XSPE_HOSTISA_AMDGPU}"
            -DRUNNER=${amdgpu_t}/grvk_hw.lisp -DOUT=${CMAKE_CURRENT_BINARY_DIR}/amdgpu_grvk_hw
            -P ${PROJECT_SOURCE_DIR}/tests/hostisa/gpu/hw.cmake)
    set_tests_properties(amdgpu_grvk_hw PROPERTIES SKIP_REGULAR_EXPRESSION "SKIP: " RUN_SERIAL TRUE)
endif()
