# SPDX-License-Identifier: GPL-3.0-or-later
# The CDC 1604 machine (src/sys/cdc1604), in a build of it (XSPE_MACHINE=cdc1604):
# - cdc1604_dev: 48-bit core storage, 6-bit BCD table, EXF/INT/OUT equipment hooks,
#   paper tape reader, and concurrent buffered Channel 2 transfer with active/done sense;
# - cdc1604_low / lower_cdc1604_low: loads and executes an octal core image that computes a
#   one's-complement sum, prints "HELLO, CDC 1604!\n" via Channel 2 + OUT, and halts on SLS 0;
# - cdc1604_kit / cdc1604_echo / cdc1604_dump: runs octal core images through the cdc1604 binary.
if(XSPE_MACHINE STREQUAL "cdc1604")
    set(c1604_t ${CMAKE_CURRENT_LIST_DIR})
    set(c1604_lisp ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_CDC48} ${XSPE_SYS_CDC48})
    xspe_eval_test(cdc1604_dev ${c1604_lisp} ${c1604_t}/dev.lisp)
    xspe_eval_test(cdc1604_low ${c1604_lisp} ${c1604_t}/low.lisp ${c1604_t}/run.lisp)
    xspe_lower_test(cdc1604_low ${c1604_lisp} ${c1604_t}/low.lisp)
endif()
if(XSPE_MACHINE STREQUAL "cdc1604" AND TARGET ${XSPE_PREFIX} AND XSPE_KIT_RUNS)
    set(c1604_kit $<TARGET_FILE:${XSPE_PREFIX}> --no-gpu --deterministic --log 1)
    set(c1604_t ${CMAKE_CURRENT_LIST_DIR})
    add_test(NAME cdc1604_kit COMMAND ${c1604_kit} ${c1604_t}/hello.oct)
    set_tests_properties(cdc1604_kit PROPERTIES
        PASS_REGULAR_EXPRESSION "13 words loaded\nHELLO, CDC 1604!\nrun: the program ended\n.*A 0000000000000077")
    file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/cdc1604_tape.txt "CDC1604\n")
    add_test(NAME cdc1604_echo COMMAND ${c1604_kit} --input ${CMAKE_CURRENT_BINARY_DIR}/cdc1604_tape.txt ${c1604_t}/echo.oct)
    set_tests_properties(cdc1604_echo PROPERTIES
        PASS_REGULAR_EXPRESSION "6 words loaded\nCDC1604\nrun: the program ended\n")
    add_test(NAME cdc1604_dump COMMAND ${c1604_kit} --dump 8 ${c1604_t}/hello.oct)
    set_tests_properties(cdc1604_dump PROPERTIES
        PASS_REGULAR_EXPRESSION "words 0000000000000035 0000000000000077 3025434346736023 2423600106000452")
endif()
