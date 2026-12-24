# SPDX-License-Identifier: GPL-3.0-or-later
# CDC Cyber 200 Model 205 machine (src/sys/cy205), in a build of it (XSPE_MACHINE=cy205):
# - cy205_dev: bit-addressed 64-bit word memory, 4 KiB page-table remapping, read-only
#   protection fault in job mode, unmapped page fault, and Station Processor Channel MMIO;
# - cy205_low / lower_cy205_low: executes a Cyber 205 scalar + control-vector memory-to-memory
#   vector program (VCMP, masked VADD, VCOMP, VSUM) and station console output;
# - cy205_program: the program with its options, files, ends and report, in the evaluator;
# - cy205_kit / cy205_dump: runs a hex image through the cy205 binary.
if(XSPE_MACHINE STREQUAL "cy205")
    set(cy205_t ${CMAKE_CURRENT_LIST_DIR})
    set(cy205_lisp ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_CY200} ${XSPE_CY205})
    xspe_eval_test(cy205_dev ${cy205_lisp} ${cy205_t}/dev.lisp)
    xspe_eval_test(cy205_low ${cy205_lisp} ${cy205_t}/low.lisp ${cy205_t}/run.lisp)
    xspe_lower_test(cy205_low ${cy205_lisp} ${cy205_t}/low.lisp)
    xspe_eval_test(cy205_program ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_SPIRV} ${XSPE_VK} ${XSPE_PRESENT}
        ${XSPE_CY200} ${XSPE_CY205} ${XSPE_RUN} ${XSPE_MACHINE_MAIN} ${xspe_tests}/run/program.lisp ${cy205_t}/program.lisp)
endif()
if(XSPE_MACHINE STREQUAL "cy205" AND TARGET ${XSPE_PREFIX} AND XSPE_KIT_RUNS)
    set(cy205_kit $<TARGET_FILE:${XSPE_PREFIX}> --no-gpu --deterministic --log 1)
    set(cy205_t ${CMAKE_CURRENT_LIST_DIR})
    add_test(NAME cy205_kit COMMAND ${cy205_kit} ${cy205_t}/hello.hex)
    set_tests_properties(cy205_kit PROPERTIES
        PASS_REGULAR_EXPRESSION "207 bytes loaded\nHELLO, CYBER 205!\nrun: the program ended\n.*R20 00000000000000A2")
    add_test(NAME cy205_dump COMMAND ${cy205_kit} --dump 1088 ${cy205_t}/hello.hex)
    set_tests_properties(cy205_dump PROPERTIES
        PASS_REGULAR_EXPRESSION "words 0000000000000001 000000000000003C 0000000000000001 0000000000000064")
endif()
