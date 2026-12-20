;;;; zen3.lisp - AMD Zen 3 (Family 19h, Format 8005) RISC86 microcode model.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.risc86)

(defmodel zen3 :family risc86 :isa risc86
  :doc "AMD Zen 3 / Zen 3+ (Family 19h, Milan/Cezanne/Rembrandt, patch format 0x8005; [ZENTOOL]): adds reliable post-Milan sub-width RFLAGS parity and pure store support"
  :features (:base :fmt-8005 :full-rflags :pure-store :zen3))
