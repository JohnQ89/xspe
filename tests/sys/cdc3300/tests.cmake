# SPDX-License-Identifier: GPL-3.0-or-later
# The CDC 3300 machine (src/sys/cdc3300), in a build of it (XSPE_MACHINE=cdc3300):
# - cdc3300_dev: 24-bit one's-complement arithmetic, 6-bit character LCH/SCH, 262K 18-bit core,
#   16x2K Page Index File relocation & write-protect fault enforcement, card reader INP + ready
#   sense, and 18-bit buffered Channel 2 transfer;
# - cdc3300_low / lower_cdc3300_low: executes a paged 24-bit program that configures the PIF,
#   adds words across relocated 2K frames, prints "HELLO, CDC 3300!\n" via Channel 2, and halts;
# - cdc3300_kit / cdc3300_cards / cdc3300_dump: runs 24-bit octal core images through the cdc3300 binary.
if(XSPE_MACHINE STREQUAL "cdc3300")
    set(c3300_t ${CMAKE_CURRENT_LIST_DIR})
    set(c3300_lisp ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_CDC48} ${XSPE_SYS_CDC48})
    xspe_eval_test(cdc3300_dev ${c3300_lisp} ${c3300_t}/dev.lisp)
    xspe_eval_test(cdc3300_low ${c3300_lisp} ${c3300_t}/low.lisp ${c3300_t}/run.lisp)
    xspe_lower_test(cdc3300_low ${c3300_lisp} ${c3300_t}/low.lisp)
endif()
if(XSPE_MACHINE STREQUAL "cdc3300" AND TARGET ${XSPE_PREFIX} AND XSPE_KIT_RUNS)
    set(c3300_kit $<TARGET_FILE:${XSPE_PREFIX}> --no-gpu --deterministic --log 1)
    set(c3300_t ${CMAKE_CURRENT_LIST_DIR})
    add_test(NAME cdc3300_kit COMMAND ${c3300_kit} ${c3300_t}/hello.oct)
    set_tests_properties(cdc3300_kit PROPERTIES
        PASS_REGULAR_EXPRESSION "26 words loaded\nHELLO, CDC 3300!\nrun: the program ended\n.*RELOC 1 IB 0 OB 0 P 00017 A 00000357")
    file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/cdc3300_deck.txt "CDC3300\n")
    add_test(NAME cdc3300_cards COMMAND ${c3300_kit} --cards ${CMAKE_CURRENT_BINARY_DIR}/cdc3300_deck.txt ${c3300_t}/cards.oct)
    set_tests_properties(cdc3300_cards PROPERTIES
        PASS_REGULAR_EXPRESSION "8 words loaded\nCDC3300\nrun: the program ended\n")
    add_test(NAME cdc3300_dump COMMAND ${c3300_kit} --dump 10248 ${c3300_t}/hello.oct)
    set_tests_properties(cdc3300_dump PROPERTIES
        PASS_REGULAR_EXPRESSION "words 00000123 00000357")
endif()
