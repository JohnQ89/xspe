;;;; zen4.lisp - AMD Zen 4 (Family 19h, Format 8005) RISC86 microcode model.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.risc86)

(defmodel zen4 :family risc86 :isa risc86
  :doc "AMD Zen 4 (Family 19h, Genoa/Phoenix/Hawk Point, patch format 0x8005; [ZENTOOL]): 64-bit RISC86 uops, post-Milan RFLAGS parity and pure stores"
  :features (:base :fmt-8005 :full-rflags :pure-store :zen4))
