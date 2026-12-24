# SPDX-License-Identifier: GPL-3.0-or-later
# CDC 1604 (src/sys/cdc1604/README.md): the 48-bit central processor (src/isa/cdc48,
# model cdc1604), 32,768 words of core storage, six concurrent buffered I/O channels
# (XSPE_CDC48_IO OFF: src/sys/cdc48/io.lisp has them), console typewriter
# (6-bit BCD and ASCII modes), paper tape reader/punch, and octal core image loader.
# No GPU, no display: runs in the interpreter; lle is the only mode.
# the machine's short name, its maker and its kind, for the front ends (docs/machines.md, "The names")
set(XSPE_MACHINE_NAME "CDC 1604")
set(XSPE_MACHINE_MAKER "Control Data")
set(XSPE_MACHINE_KIND computer)
set(XSPE_GUESTS cdc48)
xspe_machine_models(cdc48 cdc1604 REQUIRE cdc1604)
set(XSPE_CDC48_IO OFF)
set(XSPE_MACHINE_MODES lle)
set(XSPE_MACHINE_CPU cdc1604)
set(XSPE_MACHINE_BASE sys/cdc48)
set(XSPE_CDC48_MACHINE ${CMAKE_CURRENT_LIST_DIR}/model.lisp)
set(XSPE_MACHINE_MAIN ${CMAKE_CURRENT_LIST_DIR}/../cdc48/main.lisp)
set(XSPE_MACHINE_ABI none)
