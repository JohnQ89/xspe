;;;; ppcdevirtfold.lisp - tests/rec/ppcdevirt.lisp's devirtualisation: an RTTI reader of guest memory and the PPU fold.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Loaded after src/rec/guest.lisp and src/rec/devirt.lisp, before src/rec/ppc.lisp, whose DEFINE-REC-GUEST
;;;; then gives the PPU translator the fold (guest.lisp, "the guarded call"): the reader of the ppc64-elf object
;;;; model (src/core/rtti.lisp) over guest memory, and the fold made from the PPU description
;;;; (src/rec/devirt.lisp), as src/sys/ps3/loader/rtti.lisp and src/rec/ppc.lisp declare them.

(in-package :core)

(defmacro dvt-read (n a)
  "the guest's N-byte big-endian value at A in guest memory"
  `(mem-read ,(* 8 n) ,a))

(define-rtti dvt :abi ppc64-elf :read dvt-read :classes 64 :vtables 64 :bases 64 :sites 16)

(in-package :rec)

(define-rec-devirt dvf :isa isa.ppc::ppu :decode isa.ppc:ppu-decode :rtti core::dvt :abi ppc64-elf)
(define-rec-guest-devirt :ppu dvf core::dvt)
