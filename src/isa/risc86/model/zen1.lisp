;;;; zen1.lisp - AMD Zen / Zen+ (Family 17h, Format 8004) RISC86 microcode model.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.risc86)

(defmodel zen1 :family risc86 :isa risc86
  :doc "AMD Zen / Zen+ (Family 17h, Naples/Picasso, patch format 0x8004; [ZENTOOL]): 64-bit RISC86 uops in 4-op OpQuads + 32-bit sequence word"
  :features (:base :fmt-8004 :zen1))
