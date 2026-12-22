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
# the lle's two PPU threads on host threads: on x86-64 alone, refused by name elsewhere (threadshost.cmake)
add_test(NAME ps3_threads_host COMMAND ${CMAKE_COMMAND} -DSRC=${PROJECT_SOURCE_DIR}
    -DOUT=${CMAKE_CURRENT_BINARY_DIR}/ps3threads -P ${CMAKE_CURRENT_LIST_DIR}/threadshost.cmake)
if(XSPE_MACHINE STREQUAL "ps3" AND XSPE_MODE STREQUAL "lle")
    # the lle's hardware on hand-made cases, no firmware (hw.lisp): syscon's packets, the NOR flash's commands
    # and its image built from a made ROS payload, the Cell's own registers, the SPEs' proxy DMA, mailboxes,
    # MFC_CNTL and the isolation boundary's handshake, the threads' CTRL and resume. It loads the machine's own
    # PPU list (XSPE_PPC_MACHINE: cellhv with the bus that cpu.lisp answers), as the lle's kit does
    # the shared devices it carries (the machine's dev/ areas, machine.cmake), as the kit loads them
    set(xspe_ps3_saved ${XSPE_LISP})
    set(XSPE_LISP)
    foreach(area dev/dev dev/storage/blk dev/storage/ata dev/usb/ohci)
        include(${PROJECT_SOURCE_DIR}/src/${area}/files.cmake)
    endforeach()
    set(xspe_ps3_dev ${XSPE_LISP})
    set(XSPE_LISP ${xspe_ps3_saved})
    xspe_eval_test(ps3_hw ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_PPC_MACHINE} ${xspe_ps3_dev} ${XSPE_HW}
        ${CMAKE_CURRENT_LIST_DIR}/hw.lisp)
    # the PPU's blocks on that hardware against the interpreter, to the instruction: interrupts, faults, pages, code
    # written over (hwrec.lisp). With no plan and no machine code run, so no search: hwrecplans.lisp
    if(XSPE_REC AND CMAKE_SYSTEM_PROCESSOR MATCHES "^(amd64|AMD64|x86_64)$")
        xspe_eval_test(ps3_hwrec ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_PPC_MACHINE} ${XSPE_X86_BUILD}
            ${XSPE_ISEL_CORE} ${XSPE_ISEL_X86} ${PROJECT_SOURCE_DIR}/src/isel/guest-ppc.lisp
            ${CMAKE_CURRENT_LIST_DIR}/hwrecplans.lisp ${xspe_ps3_dev} ${XSPE_HW} ${XSPE_REC}
            ${CMAKE_CURRENT_LIST_DIR}/hwrec.lisp)
        # and its inline loads and stores as the machine code they are (hwmem.lisp)
        xspe_lower_run(ps3_hwmem ps3_hwmem NO_ECL ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_PPC_MACHINE}
            ${XSPE_X86_BUILD} ${XSPE_ISEL_CORE} ${XSPE_ISEL_X86} ${PROJECT_SOURCE_DIR}/src/isel/guest-ppc.lisp
            ${CMAKE_CURRENT_LIST_DIR}/hwrecplans.lisp ${xspe_ps3_dev} ${XSPE_HW} ${XSPE_REC}
            ${CMAKE_CURRENT_LIST_DIR}/hwmem.lisp)
        if(XSPE_THREADS_HOST)
            # and both threads on two host threads (hwsmp.lisp). With the kit's plans where the build has them made:
            # what sync orders shows only between native instructions
            if(kit_plans_ppcx86)
                set(ps3_hwsmp_plans ${XSPE_ISEL_PPCX86} ${kit_plans_ppcx86})
            else()
                set(ps3_hwsmp_plans ${PROJECT_SOURCE_DIR}/src/isel/guest-ppc.lisp
                    ${CMAKE_CURRENT_LIST_DIR}/hwrecplans.lisp)
            endif()
            xspe_lower_run(ps3_hwsmp ps3_hwsmp NO_ECL ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_PPC_MACHINE}
                ${XSPE_X86_BUILD} ${XSPE_ISEL_CORE} ${XSPE_ISEL_X86} ${ps3_hwsmp_plans} ${xspe_ps3_dev} ${XSPE_HW}
                ${XSPE_REC} ${CMAKE_CURRENT_LIST_DIR}/hwsmp.lisp)
        endif()
    endif()
endif()
if(XSPE_MACHINE STREQUAL "ps3" AND NOT XSPE_MODE STREQUAL "lle")
    # the pad's solve onto the abstract HID state, its transform proved (hidpad.lisp); it loads LV2's libraries,
    # which an lle build does not have (src/sys/ps3/machine.cmake)
    xspe_eval_test(ps3_hidpad ${XSPE_CORE} ${XSPE_LIB} ${XSPE_PPC} ${XSPE_SPU} ${XSPE_RSX} ${XSPE_LV2}
        ${XSPE_HID_PROVE} ${CMAKE_CURRENT_LIST_DIR}/hidpad.lisp)
endif()
