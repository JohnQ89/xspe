# SPDX-License-Identifier: GPL-3.0-or-later
# Portfolio, the 3DO's operating system (README.md), in load order. svc.lisp is
# the table of calls; dispatch.lisp comes last, as it reads what was implemented.
list(APPEND XSPE_LISP
    ${CMAKE_CURRENT_LIST_DIR}/../svcdef.lisp
    ${CMAKE_CURRENT_LIST_DIR}/package.lisp
    ${CMAKE_CURRENT_LIST_DIR}/svc.lisp
    ${CMAKE_CURRENT_LIST_DIR}/hooks.lisp
    ${CMAKE_CURRENT_LIST_DIR}/mem.lisp
    ${CMAKE_CURRENT_LIST_DIR}/item.lisp
    ${CMAKE_CURRENT_LIST_DIR}/kernel.lisp
    ${CMAKE_CURRENT_LIST_DIR}/opera.lisp
    ${CMAKE_CURRENT_LIST_DIR}/file.lisp
    ${CMAKE_CURRENT_LIST_DIR}/aif.lisp
    ${CMAKE_CURRENT_LIST_DIR}/boot.lisp
    ${CMAKE_CURRENT_LIST_DIR}/dispatch.lisp)
