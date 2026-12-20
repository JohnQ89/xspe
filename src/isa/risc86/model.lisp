;;;; model.lisp - AMD Zen RISC86 microcode model family registry.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.risc86)

(define-model-family risc86)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun risc86-models ()
    "Return the registered AMD RISC86 model names in load order."
    (family-models 'risc86)))
