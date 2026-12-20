# SPDX-License-Identifier: GPL-3.0-or-later
# AMD Zen RISC86 microcode ISA (src/isa/risc86): 64-bit uop encoding
# round-trips, OpQuad/seqword semantics against [ZENTOOL] vectors, and C99 lowering.

set(risc86_t ${CMAKE_CURRENT_LIST_DIR})
xspe_eval_test(risc86_enc ${XSPE_CORE} ${XSPE_RISC86} ${risc86_t}/run.lisp ${risc86_t}/enc.lisp)
xspe_eval_test(risc86_sem ${XSPE_CORE} ${XSPE_RISC86} ${risc86_t}/run.lisp ${risc86_t}/sem.lisp)
xspe_eval_test(risc86_prog ${XSPE_CORE} ${XSPE_RISC86} ${risc86_t}/prog.lisp ${risc86_t}/main.lisp)
xspe_lower_test(risc86 ${XSPE_CORE} ${XSPE_RISC86} ${risc86_t}/prog.lisp)
