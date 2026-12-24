# SPDX-License-Identifier: GPL-3.0-or-later
# XSPE_MEDIA_IMG: the still picture decoders (docs/media.md, "Still pictures"), with the descriptions their header
# readers are derived from. A machine or a test that reads such files loads them after XSPE_LIB.
set(XSPE_MEDIA_IMG
    ${CMAKE_CURRENT_LIST_DIR}/../mediafmt/syntax.lisp
    ${CMAKE_CURRENT_LIST_DIR}/../mediafmt/bmp.lisp
    ${CMAKE_CURRENT_LIST_DIR}/../mediafmt/pnm.lisp
    ${CMAKE_CURRENT_LIST_DIR}/../mediafmt/xpm.lisp
    ${CMAKE_CURRENT_LIST_DIR}/imgrd.lisp
    ${CMAKE_CURRENT_LIST_DIR}/bmp.lisp
    ${CMAKE_CURRENT_LIST_DIR}/pnm.lisp
    ${CMAKE_CURRENT_LIST_DIR}/xpm.lisp)
