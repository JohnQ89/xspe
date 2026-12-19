# SPDX-License-Identifier: GPL-3.0-or-later
# Build-time generation of host native CRC-32, CRC-32C, and GHASH kernels from
# core:crc-plan / core:ghash-plan (src/core/crypto/crcplan.lisp + src/isa/<host>/crchw.lisp
# -> <build>/gen/crchwpl.lisp). Shared by cmake/kit.cmake and native lowered crypto tests.
include_guard(GLOBAL)

set(XSPE_CRCHW_PLANS "")
if((XSPE_HOST STREQUAL "x86" OR XSPE_HOST STREQUAL "a64") AND NOT XSPE_PLATFORM STREQUAL "dos")
    set(XSPE_CRCHW_PLANS ${XSPE_GEN_DIR}/crchwpl.lisp)
    if(XSPE_HOST STREQUAL "x86")
        if(DEFINED XSPE_X86_BUILD)
            set(_crchw_isa ${XSPE_X86_BUILD})
        else()
            set(_crchw_isa ${XSPE_X86})
        endif()
        set(_crchw_in ${XSPE_CORE} ${_crchw_isa} ${PROJECT_SOURCE_DIR}/src/isa/x86/crchw.lisp)
    else()
        set(_crchw_isa ${XSPE_A64})
        if(NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp" IN_LIST _crchw_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a57.lisp" IN_LIST _crchw_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/g4.lisp" IN_LIST _crchw_isa)
            list(APPEND _crchw_isa ${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp)
        endif()
        set(_crchw_in ${XSPE_CORE} ${_crchw_isa} ${PROJECT_SOURCE_DIR}/src/isa/a64/crchw.lisp)
    endif()
    add_custom_command(OUTPUT ${XSPE_CRCHW_PLANS}
        COMMAND ${CMAKE_COMMAND} -DCTIL=$<TARGET_FILE:ctil> "-DINPUT=${_crchw_in}"
            -DSCRIPT=${PROJECT_SOURCE_DIR}/cmake/crchw.lisp -DOUT=${XSPE_CRCHW_PLANS}
            ${xspe_isplans_cache} -P ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        DEPENDS ctil ${_crchw_in} ${PROJECT_SOURCE_DIR}/cmake/crchw.lisp ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        COMMENT "crypto: host native CRC-32 / CRC-32C / GHASH kernels (${XSPE_HOST})"
        VERBATIM)
    add_custom_target(crchw_plans ALL DEPENDS ${XSPE_CRCHW_PLANS})
endif()
