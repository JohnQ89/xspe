# SPDX-License-Identifier: GPL-3.0-or-later
# CDC Cyber 180 Virtual State machine (src/sys/cy180), in a build of it (XSPE_MACHINE=cy180):
# - cy180_dev: segmented 48-bit PVA translation, ring-bracket protection faults, unmapped segment
#   faults, Segment 15 console/maintenance channel MMIO, and console input streaming;
# - cy180_low / lower_cy180_low: executes a Cyber 180 virtual-state program across Segments 0, 1,
#   2 and 15 (64-bit arithmetic, branching, segmented store/load, console output via SYSC + MMIO);
# - cy180_program: the program with its options, files, ends and report, in the evaluator;
# - cy180_kit / cy180_dump: runs a segmented hex image through the cy180 binary.
if(XSPE_MACHINE STREQUAL "cy180")
    set(cy180_t ${CMAKE_CURRENT_LIST_DIR})
    set(cy180_lisp ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_CY180} ${XSPE_SYS_CY180})
    xspe_eval_test(cy180_dev ${cy180_lisp} ${cy180_t}/dev.lisp)
    xspe_eval_test(cy180_low ${cy180_lisp} ${cy180_t}/low.lisp ${cy180_t}/run.lisp)
    xspe_lower_test(cy180_low ${cy180_lisp} ${cy180_t}/low.lisp)
    xspe_eval_test(cy180_program ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_SPIRV} ${XSPE_VK} ${XSPE_PRESENT}
        ${XSPE_CY180} ${XSPE_SYS_CY180} ${XSPE_RUN} ${XSPE_MACHINE_MAIN} ${xspe_tests}/run/program.lisp ${cy180_t}/program.lisp)
endif()
if(XSPE_MACHINE STREQUAL "cy180" AND TARGET ${XSPE_PREFIX} AND XSPE_KIT_RUNS)
    set(cy180_kit $<TARGET_FILE:${XSPE_PREFIX}> --no-gpu --deterministic --log 1)
    set(cy180_t ${CMAKE_CURRENT_LIST_DIR})
    add_test(NAME cy180_kit COMMAND ${cy180_kit} ${cy180_t}/hello.hex)
    set_tests_properties(cy180_kit PROPERTIES
        PASS_REGULAR_EXPRESSION "59 bytes loaded\nHELLO, CYBER 180!\nrun: the program ended\n.*X1 0000000000000037 X2 0000000000000037")
    add_test(NAME cy180_dump COMMAND ${cy180_kit} --dump 65552 ${cy180_t}/hello.hex)
    set_tests_properties(cy180_dump PROPERTIES
        PASS_REGULAR_EXPRESSION "words 0000000000000037 ")
endif()
