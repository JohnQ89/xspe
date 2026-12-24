# SPDX-License-Identifier: GPL-3.0-or-later
# The Vorbis I decoder ([VORBIS1], README.md), in load order, after src/lib/ogg.lisp (XSPE_OGG). Not in every build:
# src/files.cmake keeps the list in XSPE_VORBIS, for the machines and tests that use it.
list(APPEND XSPE_LISP
    ${CMAKE_CURRENT_LIST_DIR}/package.lisp
    ${CMAKE_CURRENT_LIST_DIR}/bits.lisp
    ${CMAKE_CURRENT_LIST_DIR}/book.lisp
    ${CMAKE_CURRENT_LIST_DIR}/floor.lisp
    ${CMAKE_CURRENT_LIST_DIR}/residue.lisp
    ${CMAKE_CURRENT_LIST_DIR}/imdct.lisp
    ${CMAKE_CURRENT_LIST_DIR}/setup.lisp
    ${CMAKE_CURRENT_LIST_DIR}/decode.lisp
    ${CMAKE_CURRENT_LIST_DIR}/stream.lisp)
