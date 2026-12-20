;;;; gfx1103.lisp - the RDNA model gfx1103: Phoenix / Hawk Point's integrated GPU (RDNA 3, GC 11.0.1).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The integrated GPU of AMD's Ryzen 7040/8040 mobile APUs (Phoenix / Hawk Point:
;;;; Radeon 780M, PCI 1002:15bf), an RDNA 3 (gfx11) unified-memory APU with 12 CUs
;;;; (6 WGPs, 4 SIMD32 units per WGP, wave32), 4 async compute rings (0xf), 32-byte
;;;; IB alignment, 99.810 MHz constant realtime clock (4-tick = 40.08 ns quantum via
;;;; s_sendmsg_rtn_b64 0x83), and 2.67-2.73 GHz boost shader clock.
;;;;
;;;; Linux's amdgpu calls it AMDGPU_FAMILY_GC_11_0_1 (148) with AMDGPU_IDS_FLAGS_FUSION=1;
;;;; LLVM's processor is gfx1103. Its ISA table is RDNA 3's (gen/fmt-rdna3.lisp,
;;;; gen/rdna3.lisp), where NULL is operand 124 and M0 is operand 125 (:gfx 11).
;;;; Paired empirical cost models: src/isa/rdna/cost/amd/rdna3/phoenix.lisp (phoenix-rdna)
;;;; and src/isa/spirv/cost/amd/rdna3/phoenix.lisp (phoenix).

(in-package :isa.rdna)

(defmodel gfx1103 :family rdna :isa rdna
  :doc "RDNA 3 (gfx1103, Phoenix / Hawk Point: Radeon 780M APU, 12 CUs / 6 WGPs, wave32)"
  :gfx 11
  :features (:bvh :dot :wmma :vopd)
  :opcodes :rdna3
  :vgpr-granule-wave64 8
  :amdgpu-family 148
  :processor "gfx1103")
