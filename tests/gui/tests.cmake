# SPDX-License-Identifier: GPL-3.0-or-later
include(${PROJECT_SOURCE_DIR}/tools/gui/src/files.cmake)
set(gui_frames_in ${XSPE_CORE} ${XSPE_LIB} ${XSPE_GUI} ${CMAKE_CURRENT_LIST_DIR}/frames.lisp)
xspe_eval_test(gui_frames ${gui_frames_in} ${CMAKE_CURRENT_LIST_DIR}/run.lisp)
xspe_lower_test(gui_frames ${gui_frames_in})
set(gui_xmb_in ${XSPE_CORE} ${XSPE_LIB} ${XSPE_GUI} ${CMAKE_CURRENT_LIST_DIR}/xmb.lisp)
xspe_eval_test(gui_xmb ${gui_xmb_in} ${CMAKE_CURRENT_LIST_DIR}/run.lisp)
xspe_lower_test(gui_xmb ${gui_xmb_in})
