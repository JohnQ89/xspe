# SPDX-License-Identifier: GPL-3.0-or-later
# The GS (src/isa/gs): local memory layouts against the manual's tables,
# GIF packets, transfers, primitives through the reference rasterizer, the
# CLUT, the tests, the picture.
xspe_eval_test(gs_gs ${XSPE_CORE} ${XSPE_GS} ${CMAKE_CURRENT_LIST_DIR}/gs.lisp)
# what each command writes, against values worked out by hand, evaluated and lowered; evaluated, each DEFINSN's own
# function against the executor that takes the address and the value apart too (run.lisp)
xspe_eval_test(gs_insns ${XSPE_CORE} ${XSPE_GS} ${CMAKE_CURRENT_LIST_DIR}/insns.lisp ${CMAKE_CURRENT_LIST_DIR}/run.lisp)
xspe_lower_test(gs_insns ${XSPE_CORE} ${XSPE_GS} ${CMAKE_CURRENT_LIST_DIR}/insns.lisp)
