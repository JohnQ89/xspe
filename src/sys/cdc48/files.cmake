# SPDX-License-Identifier: GPL-3.0-or-later
# The CDC 1604 and the 3000 series after it (src/sys/cdc48/README.md), shared by the machines cdc1604, cdc3300 and
# cdc3600 (XSPE_MACHINE_BASE sys/cdc48): the package and the form DEFINE-CDC48-MACHINE (package.lisp), the machine's row
# (XSPE_CDC48_MACHINE, its model.lisp), then the text that the rows are read by: core, console, equipment and channels
# (io.lisp), the octal core image's loader (loader.lisp), and reset, step and slice (loop.lisp).
list(APPEND XSPE_LISP
    ${CMAKE_CURRENT_LIST_DIR}/package.lisp
    ${XSPE_CDC48_MACHINE}
    ${CMAKE_CURRENT_LIST_DIR}/io.lisp
    ${CMAKE_CURRENT_LIST_DIR}/loader.lisp
    ${CMAKE_CURRENT_LIST_DIR}/loop.lisp)
