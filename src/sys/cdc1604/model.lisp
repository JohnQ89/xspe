;;;; model.lisp - the CDC 1604 as a row of src/sys/cdc48: 32K 48-bit words, no card reader.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cdc48)

(define-cdc48-machine cdc1604
  :usec 5       ; an instruction, nominal: a storage cycle is 4.8 us
  :cards nil
  :shown-b 2)
