# SPDX-License-Identifier: GPL-3.0-or-later
# CDC 3300 (src/sys/cdc3300/README.md): the 24-bit central processor (src/isa/cdc48,
# model cdc3300), up to 262,144 24-bit words (128 x 2K pages, 18-bit physical addressing)
# of core storage, 16-entry Page Index File (PIF) relocation and write-protection,
# OB/IB bank registers, six concurrent buffered 18-bit data channels (XSPE_CDC48_IO OFF:
# src/sys/cdc48/io.lisp defines them), console typewriter (6-bit BCD 4 chars/word
# and 7-bit ASCII), paper tape reader/punch, card reader, and 24-bit octal core image loader.
# No GPU, no display: runs in the interpreter; lle is the only mode.
# the machine's short name, its maker and its kind, for the front ends (docs/machines.md, "The names")
set(XSPE_MACHINE_NAME "CDC 3300")
set(XSPE_MACHINE_MAKER "Control Data")
set(XSPE_MACHINE_KIND computer)
set(XSPE_GUESTS cdc48)
xspe_machine_models(cdc48 cdc3300 REQUIRE cdc3300)
set(XSPE_CDC48_IO OFF)
set(XSPE_MACHINE_MODES lle)
set(XSPE_MACHINE_CPU cdc3300)
set(XSPE_MACHINE_BASE sys/cdc48)
set(XSPE_CDC48_MACHINE ${CMAKE_CURRENT_LIST_DIR}/model.lisp)
set(XSPE_MACHINE_MAIN ${CMAKE_CURRENT_LIST_DIR}/../cdc48/main.lisp)
set(XSPE_MACHINE_ABI none)
