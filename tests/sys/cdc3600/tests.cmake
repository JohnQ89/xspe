# SPDX-License-Identifier: GPL-3.0-or-later
# The CDC 3600 machine (src/sys/cdc3600), in a build of it (XSPE_MACHINE=cdc3600):
# - cdc3600_dev: 262K 8-bank core storage, OB/IB bank registers, storage-protect bounds,
#   card reader INT + ready sense, and cross-bank 18-bit buffered Channel 2 transfer;
# - cdc3600_low / lower_cdc3600_low: executes a multi-bank program across Banks 0, 1 and 2
#   that computes a cross-bank sum, prints "HELLO, CDC 3600!\n" via 18-bit Channel 2, and halts;
# - cdc3600_kit / cdc3600_cards / cdc3600_dump: runs multi-bank octal core images through the cdc3600 binary.
if(XSPE_MACHINE STREQUAL "cdc3600")
    set(c3600_t ${CMAKE_CURRENT_LIST_DIR})
    set(c3600_lisp ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_CDC48} ${XSPE_SYS_CDC48})
    xspe_eval_test(cdc3600_dev ${c3600_lisp} ${c3600_t}/dev.lisp)
    xspe_eval_test(cdc3600_low ${c3600_lisp} ${c3600_t}/low.lisp ${c3600_t}/run.lisp)
    xspe_lower_test(cdc3600_low ${c3600_lisp} ${c3600_t}/low.lisp)
endif()
if(XSPE_MACHINE STREQUAL "cdc3600" AND TARGET ${XSPE_PREFIX} AND XSPE_KIT_RUNS)
    set(c3600_kit $<TARGET_FILE:${XSPE_PREFIX}> --no-gpu --deterministic --log 1)
    set(c3600_t ${CMAKE_CURRENT_LIST_DIR})
    add_test(NAME cdc3600_kit COMMAND ${c3600_kit} ${c3600_t}/hello.oct)
    set_tests_properties(cdc3600_kit PROPERTIES
        PASS_REGULAR_EXPRESSION "15 words loaded\nHELLO, CDC 3600!\nrun: the program ended\n.*IB 0 OB 0 P 00007 A 0000000000000357")
    file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/cdc3600_deck.txt "CDC3600\n")
    add_test(NAME cdc3600_cards COMMAND ${c3600_kit} --cards ${CMAKE_CURRENT_BINARY_DIR}/cdc3600_deck.txt ${c3600_t}/cards.oct)
    set_tests_properties(cdc3600_cards PROPERTIES
        PASS_REGULAR_EXPRESSION "6 words loaded\nCDC3600\nrun: the program ended\n")
    add_test(NAME cdc3600_dump COMMAND ${c3600_kit} --dump 32776 ${c3600_t}/hello.oct)
    set_tests_properties(cdc3600_dump PROPERTIES
        PASS_REGULAR_EXPRESSION "words 0000000000000123 0000000000000357")
endif()
