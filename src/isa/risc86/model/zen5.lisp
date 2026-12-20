;;;; zen5.lisp - AMD Zen 5 (Family 1Ah) RISC86 microcode model.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.risc86)

(defmodel zen5 :family risc86 :isa risc86
  :doc "AMD Zen 5 (Family 1Ah, Granite Ridge/Turin): 64-bit RISC86 uops, 8-wide dispatch, 6 ALU / 4 AGU pipes; patch header format pending verification"
  :features (:base :full-rflags :pure-store :zen5))
