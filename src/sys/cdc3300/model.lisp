;;;; model.lisp - the CDC 3300 as a row of src/sys/cdc48: 256K 24-bit words in 2K pages, a card reader.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cdc48)

(define-cdc48-machine cdc3300
  :usec 2       ; an instruction, nominal: a core cycle is 1.25 us
  :cards t
  :shown-b 3)
