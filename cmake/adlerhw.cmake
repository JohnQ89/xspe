# SPDX-License-Identifier: GPL-3.0-or-later
# Build-time generation of host native SIMD Adler-32 kernel from core:adler-plan
# (src/core/crypto/adlerplan.lisp + src/isa/<host>/adlerhw.lisp -> <build>/gen/adlerhwpl.lisp).
# Shared by cmake/kit.cmake and native lowered Adler-32 tests.
include_guard(GLOBAL)

set(XSPE_ADLERHW_PLANS "")
if((XSPE_HOST STREQUAL "x86" OR XSPE_HOST STREQUAL "a64") AND NOT XSPE_PLATFORM STREQUAL "dos")
    set(XSPE_ADLERHW_PLANS ${XSPE_GEN_DIR}/adlerhwpl.lisp)
    if(XSPE_HOST STREQUAL "x86")
        if(DEFINED XSPE_X86_BUILD)
            set(_adlerhw_isa ${XSPE_X86_BUILD})
        else()
            set(_adlerhw_isa ${XSPE_X86})
        endif()
        set(_adlerhw_in ${XSPE_CORE} ${_adlerhw_isa} ${PROJECT_SOURCE_DIR}/src/isa/x86/adlerhw.lisp)
    else()
        set(_adlerhw_isa ${XSPE_A64})
        if(NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp" IN_LIST _adlerhw_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a57.lisp" IN_LIST _adlerhw_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/g4.lisp" IN_LIST _adlerhw_isa)
            list(APPEND _adlerhw_isa ${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp)
        endif()
        set(_adlerhw_in ${XSPE_CORE} ${_adlerhw_isa} ${PROJECT_SOURCE_DIR}/src/isa/a64/adlerhw.lisp)
    endif()
    add_custom_command(OUTPUT ${XSPE_ADLERHW_PLANS}
        COMMAND ${CMAKE_COMMAND} -DCTIL=$<TARGET_FILE:ctil> "-DINPUT=${_adlerhw_in}"
            -DSCRIPT=${PROJECT_SOURCE_DIR}/cmake/adlerhw.lisp -DOUT=${XSPE_ADLERHW_PLANS}
            ${xspe_isplans_cache} -P ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        DEPENDS ctil ${_adlerhw_in} ${PROJECT_SOURCE_DIR}/cmake/adlerhw.lisp ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        COMMENT "lib: host native SIMD Adler-32 kernel (${XSPE_HOST})"
        VERBATIM)
    add_custom_target(adlerhw_plans ALL DEPENDS ${XSPE_ADLERHW_PLANS})
endif()
