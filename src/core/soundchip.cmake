# SPDX-License-Identifier: GPL-3.0-or-later
# What a sound chip says of itself (soundchip.lisp, DEFSOUNDCHIP): src/lib and each chip load it, once in one build.
set(XSPE_CORE_SOUNDCHIP ${CMAKE_CURRENT_LIST_DIR}/soundchip.lisp)
if(NOT "${XSPE_CORE_SOUNDCHIP}" IN_LIST XSPE_LISP)
    list(APPEND XSPE_LISP ${XSPE_CORE_SOUNDCHIP})
endif()
