# SPDX-License-Identifier: GPL-3.0-or-later
# Build-time generation of host native AES-CTR kernels from core:aes-counter-plan
# (src/core/crypto/plan.lisp + src/isa/<host>/aesctr.lisp -> <build>/gen/aesctrpl.lisp).
# Shared by cmake/kit.cmake and native lowered crypto tests.
include_guard(GLOBAL)

set(XSPE_AESCTR_PLANS "")
set(XSPE_AESCTR_PLANS_DYN "")
if((XSPE_HOST STREQUAL "x86" OR XSPE_HOST STREQUAL "a64") AND NOT XSPE_PLATFORM STREQUAL "dos")
    set(XSPE_AESCTR_PLANS ${XSPE_GEN_DIR}/aesctrpl.lisp)
    set(XSPE_AESCTR_PLANS_DYN ${XSPE_GEN_DIR}/aesctrpl_dyn.lisp)
    if(XSPE_HOST STREQUAL "x86")
        if(DEFINED XSPE_X86_BUILD)
            set(_aesctr_isa ${XSPE_X86_BUILD})
        else()
            set(_aesctr_isa ${XSPE_X86})
        endif()
        set(_aesctr_in ${XSPE_CORE} ${_aesctr_isa} ${PROJECT_SOURCE_DIR}/src/isa/x86/aesctr.lisp)
    else()
        set(_aesctr_isa ${XSPE_A64})
        if(NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp" IN_LIST _aesctr_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a57.lisp" IN_LIST _aesctr_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/g4.lisp" IN_LIST _aesctr_isa)
            list(APPEND _aesctr_isa ${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp)
        endif()
        set(_aesctr_in ${XSPE_CORE} ${_aesctr_isa} ${PROJECT_SOURCE_DIR}/src/isa/a64/aesctr.lisp)
    endif()
    set(_aesctr_mode_in ${_aesctr_in})
    if(DEFINED XSPE_CPU_MODEL AND XSPE_CPU_MODEL STREQUAL "dynamic")
        list(APPEND _aesctr_mode_in ${PROJECT_SOURCE_DIR}/cmake/aesctr_dyn.lisp)
    endif()
    add_custom_command(OUTPUT ${XSPE_AESCTR_PLANS}
        COMMAND ${CMAKE_COMMAND} -DCTIL=$<TARGET_FILE:ctil> "-DINPUT=${_aesctr_mode_in}"
            -DSCRIPT=${PROJECT_SOURCE_DIR}/cmake/aesctr.lisp -DOUT=${XSPE_AESCTR_PLANS}
            ${xspe_isplans_cache} -P ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        DEPENDS ctil ${_aesctr_mode_in} ${PROJECT_SOURCE_DIR}/cmake/aesctr.lisp ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        COMMENT "crypto: host native AES-CTR kernels (${XSPE_HOST})"
        VERBATIM)
    set(_aesctr_dyn_in ${_aesctr_in} ${PROJECT_SOURCE_DIR}/cmake/aesctr_dyn.lisp)
    add_custom_command(OUTPUT ${XSPE_AESCTR_PLANS_DYN}
        COMMAND ${CMAKE_COMMAND} -DCTIL=$<TARGET_FILE:ctil> "-DINPUT=${_aesctr_dyn_in}"
            -DSCRIPT=${PROJECT_SOURCE_DIR}/cmake/aesctr.lisp -DOUT=${XSPE_AESCTR_PLANS_DYN}
            ${xspe_isplans_cache} -P ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        DEPENDS ctil ${_aesctr_dyn_in} ${PROJECT_SOURCE_DIR}/cmake/aesctr.lisp ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        COMMENT "crypto: host dynamic tiered AES-CTR kernels (${XSPE_HOST})"
        VERBATIM)
    add_custom_target(aesctr_plans ALL DEPENDS ${XSPE_AESCTR_PLANS} ${XSPE_AESCTR_PLANS_DYN})
endif()
