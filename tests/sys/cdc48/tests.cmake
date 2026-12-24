# SPDX-License-Identifier: GPL-3.0-or-later
# The CDC 1604 and 3000 series' shared machine (src/sys/cdc48), in a build of one of them; a golden for each machine:
# - <machine>_equip: the equipment, the channels and the protection, by the processor's own hooks;
# - <machine>_program: the program with its options, files, ends and report, in the evaluator.
if(XSPE_MACHINE MATCHES "^(cdc1604|cdc3300|cdc3600)$")
    set(cdc48_t ${CMAKE_CURRENT_LIST_DIR})
    set(cdc48_lisp ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_CDC48} ${XSPE_SYS_CDC48})
    xspe_eval_test(${XSPE_MACHINE}_equip ${cdc48_lisp} ${cdc48_t}/equip.lisp)
    xspe_eval_test(${XSPE_MACHINE}_program ${XSPE_CORE} ${XSPE_BUILD_LISP} ${XSPE_LIB} ${XSPE_SPIRV} ${XSPE_VK} ${XSPE_PRESENT}
        ${XSPE_CDC48} ${XSPE_SYS_CDC48} ${XSPE_RUN} ${XSPE_MACHINE_MAIN} ${xspe_tests}/run/program.lisp ${cdc48_t}/program.lisp)
endif()
