# SPDX-License-Identifier: GPL-3.0-or-later
# Load after XSPE_CORE and XSPE_LIB. The existing frontend keeps its own build.
set(XSPE_GUI
    ${CMAKE_CURRENT_LIST_DIR}/package.lisp
    ${CMAKE_CURRENT_LIST_DIR}/state.lisp
    ${CMAKE_CURRENT_LIST_DIR}/browser.lisp
    ${CMAKE_CURRENT_LIST_DIR}/render.lisp
    ${CMAKE_CURRENT_LIST_DIR}/main.lisp)
