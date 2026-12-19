# SPDX-License-Identifier: GPL-3.0-or-later
# Load after XSPE_CORE and XSPE_LIB. The existing frontend keeps its own build.
block(PROPAGATE gui_catalog)
    include(${CMAKE_CURRENT_LIST_DIR}/catalog.cmake)
endblock()
set(XSPE_GUI
    ${CMAKE_CURRENT_LIST_DIR}/package.lisp
    ${CMAKE_CURRENT_LIST_DIR}/state.lisp
    ${gui_catalog}
    ${CMAKE_CURRENT_LIST_DIR}/browser.lisp
    ${CMAKE_CURRENT_LIST_DIR}/scan.lisp
    ${CMAKE_CURRENT_LIST_DIR}/launch.lisp
    ${CMAKE_CURRENT_LIST_DIR}/render.lisp
    ${CMAKE_CURRENT_LIST_DIR}/raster.lisp
    ${CMAKE_CURRENT_LIST_DIR}/touch.lisp
    ${CMAKE_CURRENT_LIST_DIR}/main.lisp)
