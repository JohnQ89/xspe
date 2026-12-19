# SPDX-License-Identifier: GPL-3.0-or-later
# Build-time generation of host native SHA-256 and SHA-1 kernels from core:sha256-block-plan
# and core:sha1-block-plan (src/core/crypto/shaplan.lisp + src/isa/<host>/shahw.lisp ->
# <build>/gen/shahwpl.lisp). Shared by cmake/kit.cmake and native lowered crypto tests.
include_guard(GLOBAL)

set(XSPE_SHAHW_PLANS "")
if((XSPE_HOST STREQUAL "x86" OR XSPE_HOST STREQUAL "a64") AND NOT XSPE_PLATFORM STREQUAL "dos")
    set(XSPE_SHAHW_PLANS ${XSPE_GEN_DIR}/shahwpl.lisp)
    set(_shahw_bmodel "")
    if(DEFINED XSPE_BUILD_MODEL_LISP AND EXISTS "${XSPE_BUILD_MODEL_LISP}")
        set(_shahw_bmodel ${XSPE_BUILD_MODEL_LISP})
    endif()
    if(XSPE_HOST STREQUAL "x86")
        if(DEFINED XSPE_X86_BUILD)
            set(_shahw_isa ${XSPE_X86_BUILD})
        else()
            set(_shahw_isa ${XSPE_X86})
        endif()
        if(NOT "${PROJECT_SOURCE_DIR}/src/isa/x86/cost/znver4.lisp" IN_LIST _shahw_isa)
            list(APPEND _shahw_isa ${PROJECT_SOURCE_DIR}/src/isa/x86/cost/znver4.lisp)
        endif()
        set(_shahw_in ${XSPE_CORE} ${_shahw_bmodel} ${_shahw_isa} ${PROJECT_SOURCE_DIR}/src/isa/x86/shahw.lisp)
    else()
        set(_shahw_isa ${XSPE_A64})
        if(NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp" IN_LIST _shahw_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/a57.lisp" IN_LIST _shahw_isa
                AND NOT "${PROJECT_SOURCE_DIR}/src/isa/a64/model/g4.lisp" IN_LIST _shahw_isa)
            list(APPEND _shahw_isa ${PROJECT_SOURCE_DIR}/src/isa/a64/model/a78c.lisp)
        endif()
        set(_shahw_in ${XSPE_CORE} ${_shahw_bmodel} ${_shahw_isa} ${PROJECT_SOURCE_DIR}/src/isa/a64/shahw.lisp)
    endif()
    add_custom_command(OUTPUT ${XSPE_SHAHW_PLANS}
        COMMAND ${CMAKE_COMMAND} -DCTIL=$<TARGET_FILE:ctil> "-DINPUT=${_shahw_in}"
            -DSCRIPT=${PROJECT_SOURCE_DIR}/cmake/shahw.lisp -DOUT=${XSPE_SHAHW_PLANS}
            ${xspe_isplans_cache} -P ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        DEPENDS ctil ${_shahw_in} ${PROJECT_SOURCE_DIR}/cmake/shahw.lisp ${PROJECT_SOURCE_DIR}/cmake/isplans.cmake
        COMMENT "crypto: host native SHA-256/SHA-1 kernels (${XSPE_HOST})"
        VERBATIM)
    add_custom_target(shahw_plans ALL DEPENDS ${XSPE_SHAHW_PLANS})
endif()
