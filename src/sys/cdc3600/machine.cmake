# SPDX-License-Identifier: GPL-3.0-or-later
# CDC 3600 (src/sys/cdc3600/README.md): the 48-bit central processor (src/isa/cdc48,
# model cdc3600), up to 262,144 words (8 x 32K banks, 18-bit addressing) of core storage,
# Operand/Instruction bank registers (OB, IB), hardware storage-protect bounds, six concurrent
# buffered 18-bit data channels (XSPE_CDC48_IO OFF: src/sys/cdc48/io.lisp has them),
# console typewriter (6-bit BCD and 7-bit ASCII), paper tape reader/punch, card reader, and
# multi-bank octal core image loader.
# No GPU, no display: runs in the interpreter; lle is the only mode.
# the machine's short name, its maker and its kind, for the front ends (docs/machines.md, "The names")
set(XSPE_MACHINE_NAME "CDC 3600")
set(XSPE_MACHINE_MAKER "Control Data")
set(XSPE_MACHINE_KIND computer)
set(XSPE_GUESTS cdc48)
xspe_machine_models(cdc48 cdc3600 REQUIRE cdc3600)
set(XSPE_CDC48_IO OFF)
set(XSPE_MACHINE_MODES lle)
set(XSPE_MACHINE_CPU cdc3600)
set(XSPE_MACHINE_BASE sys/cdc48)
set(XSPE_CDC48_MACHINE ${CMAKE_CURRENT_LIST_DIR}/model.lisp)
set(XSPE_MACHINE_MAIN ${CMAKE_CURRENT_LIST_DIR}/../cdc48/main.lisp)
set(XSPE_MACHINE_ABI none)
