;; SPU -> IA-32 (i686): a 128-bit register as four words of 32 bits, each covered by the i686's tiles
;; through the generic wide splitter and zero-file auto pair (XSPE_AUTO_PAIR_spui386); every word's
;; plan proved against the guest's semantics
(in-package :isel)
(print-auto-pair-tilings 'isa.spu::spu :i386)
(print-auto-pair-proofs "spu -> i386" 'isa.spu::spu :i386)
