;;;; model.lisp - the CDC 3600 as a row of src/sys/cdc48: 256K 48-bit words in 8 banks, a card reader.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cdc48)

(define-cdc48-machine cdc3600
  :usec 2       ; an instruction, nominal: a storage cycle is 1.5 us
  :cards t
  :shown-b 2)
