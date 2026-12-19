# SPDX-License-Identifier: GPL-3.0-or-later
# The PS3 (src/sys/ps3), in any build:
# - ps3_funcs_regen: the committed table src/sys/ps3/gen/funcs.lisp against a fresh run of its generator on the
#   RPCS3 tree XSPE_RPCS3_DIR names (XSPE_REGEN, tools/isagen/sources.cmake)
# Bidirectional Cell (PPU + 6x SPU + RSX) multi-domain passplan dispatch, real ISA lowering, and handwritten assembly benchmark
xspe_eval_test(ps3_cell_dispatch ${XSPE_CORE} ${XSPE_PPC} ${XSPE_SPU} ${XSPE_RSX}
    ${PROJECT_SOURCE_DIR}/src/sys/ps3/cellplan.lisp ${CMAKE_CURRENT_LIST_DIR}/cell_dispatch.lisp)
xspe_eval_test(ps3_cellbench_export ${XSPE_CORE} ${XSPE_PPC} ${XSPE_SPU} ${XSPE_RSX}
    ${PROJECT_SOURCE_DIR}/src/sys/ps3/cellplan.lisp ${CMAKE_CURRENT_LIST_DIR}/cellbench/export_payloads.lisp
    ${CMAKE_CURRENT_LIST_DIR}/cellbench_export.lisp)
if(XSPE_MACHINE STREQUAL "ps3" AND XSPE_MODE STREQUAL "lle")
    # the lle's hardware on hand-made cases, no firmware (hw.lisp): syscon's packets, the NOR flash's commands
    # and its image built from a made ROS payload, the Cell's own registers, the SPEs' proxy DMA, mailboxes,
    # MFC_CNTL and the isolation boundary's handshake, the threads' CTRL and resume. It loads the machine's own
    # PPU list (XSPE_PPC_MACHINE: cellhv with the bus that cpu.lisp answers), as the lle's kit does
    xspe_eval_test(ps3_hw ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_PPC_MACHINE} ${XSPE_HW}
        ${CMAKE_CURRENT_LIST_DIR}/hw.lisp)
endif()
if(XSPE_MACHINE STREQUAL "ps3" AND NOT XSPE_MODE STREQUAL "lle")
    # the pad's solve onto the abstract HID state, its transform proved (hidpad.lisp); it loads LV2's libraries,
    # which an lle build does not have (src/sys/ps3/machine.cmake)
    xspe_eval_test(ps3_hidpad ${XSPE_CORE} ${XSPE_LIB} ${XSPE_PPC} ${XSPE_SPU} ${XSPE_RSX} ${XSPE_LV2}
        ${XSPE_HID_PROVE} ${CMAKE_CURRENT_LIST_DIR}/hidpad.lisp)
endif()
