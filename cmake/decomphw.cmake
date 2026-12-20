# SPDX-License-Identifier: GPL-3.0-or-later
# Build-time generation of host native SIMD decompression kernels from core:decomp-plan
# (src/core/decompplan.lisp + src/isa/<host>/decomphw.lisp -> <build>/gen/decomphwpl.lisp).
# Shared by cmake/kit.cmake and native lowered decompression tests.
include_guard(GLOBAL)

set(XSPE_DECOMPHW_PLANS "")
if((XSPE_HOST STREQUAL "x86" OR XSPE_HOST STREQUAL "a64") AND NOT XSPE_PLATFORM STREQUAL "dos")
    set(XSPE_DECOMPHW_PLANS ${XSPE_GEN_DIR}/decomphwpl.lisp)
    if(XSPE_HOST STREQUAL "x86")
        if(DEFINED XSPE_X86_BUILD)
            set(_decomphw_isa ${XSPE_X86_BUILD})
        else()
            set(_decomphw_isa ${XSPE_X86})
        endif()
        set(_decomphw_in ${XSPE_CORE} ${_decomphw_isa}
            ${PROJECT_SOURCE_DIR}/src/isa/x86/decomphw.lisp
            ${PROJECT_SOURCE_DIR}/src/isa/x86/zstdhw.lisp)
    else()
        set(_decomphw_isa ${XSPE_A64})
        if(NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp" IN_LIST _decomphw_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a57.lisp" IN_LIST _decomphw_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/g4.lisp" IN_LIST _decomphw_isa)
            list(APPEND _decomphw_isa ${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp)
        endif()
        set(_decomphw_in ${XSPE_CORE} ${_decomphw_isa}
            ${PROJECT_SOURCE_DIR}/src/isa/a64/decomphw.lisp
            ${PROJECT_SOURCE_DIR}/src/isa/a64/zstdhw.lisp)
    endif()
    add_custom_command(OUTPUT ${XSPE_DECOMPHW_PLANS}
        COMMAND ${CMAKE_COMMAND} -DCTIL=$<TARGET_FILE:ctil> "-DINPUT=${_decomphw_in}"
            -DSCRIPT=${PROJECT_SOURCE_DIR}/cmake/decomphw.lisp -DOUT=${XSPE_DECOMPHW_PLANS}
            ${xspe_isplans_cache} -P ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        DEPENDS ctil ${_decomphw_in} ${PROJECT_SOURCE_DIR}/cmake/decomphw.lisp ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        COMMENT "lib: host native SIMD decompression kernels (${XSPE_HOST})"
        VERBATIM)
    add_custom_target(decomphw_plans ALL DEPENDS ${XSPE_DECOMPHW_PLANS})
endif()
