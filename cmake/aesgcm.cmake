# SPDX-License-Identifier: GPL-3.0-or-later
# Build-time generation of host native stitched single-pass AES-128-GCM and
# AES-256-GCM kernels from core:aes-gcm-plan (src/core/crypto/gcmplan.lisp +
# src/isa/<host>/aesgcm.lisp -> <build>/gen/aesgcmpl.lisp). Shared by
# cmake/kit.cmake and native lowered crypto tests.
include_guard(GLOBAL)

set(XSPE_AESGCM_PLANS "")
if((XSPE_HOST STREQUAL "x86" OR XSPE_HOST STREQUAL "a64") AND NOT XSPE_PLATFORM STREQUAL "dos")
    set(XSPE_AESGCM_PLANS ${XSPE_GEN_DIR}/aesgcmpl.lisp)
    if(XSPE_HOST STREQUAL "x86")
        if(DEFINED XSPE_X86_BUILD)
            set(_aesgcm_isa ${XSPE_X86_BUILD})
        else()
            set(_aesgcm_isa ${XSPE_X86})
        endif()
        set(_aesgcm_in ${XSPE_CORE} ${_aesgcm_isa} ${PROJECT_SOURCE_DIR}/src/isa/x86/aesgcm.lisp)
    else()
        set(_aesgcm_isa ${XSPE_A64})
        if(NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp" IN_LIST _aesgcm_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a57.lisp" IN_LIST _aesgcm_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/g4.lisp" IN_LIST _aesgcm_isa)
            list(APPEND _aesgcm_isa ${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp)
        endif()
        set(_aesgcm_in ${XSPE_CORE} ${_aesgcm_isa} ${PROJECT_SOURCE_DIR}/src/isa/a64/aesgcm.lisp)
    endif()
    add_custom_command(OUTPUT ${XSPE_AESGCM_PLANS}
        COMMAND ${CMAKE_COMMAND} -DCTIL=$<TARGET_FILE:ctil> "-DINPUT=${_aesgcm_in}"
            -DSCRIPT=${PROJECT_SOURCE_DIR}/cmake/aesgcm.lisp -DOUT=${XSPE_AESGCM_PLANS}
            ${xspe_isplans_cache} -P ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        DEPENDS ctil ${_aesgcm_in} ${PROJECT_SOURCE_DIR}/cmake/aesgcm.lisp ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        COMMENT "crypto: host native stitched AES-GCM kernels (${XSPE_HOST})"
        VERBATIM)
    add_custom_target(aesgcm_plans ALL DEPENDS ${XSPE_AESGCM_PLANS})
endif()
