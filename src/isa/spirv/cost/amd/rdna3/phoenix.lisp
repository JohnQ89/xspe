;;;; phoenix.lisp - SPIR-V cost model phoenix, AMD Radeon 780M (GFX1103 / Phoenix APU).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Measured empirically on hardware (AMD Ryzen 7 7840U / Radeon 780M, Phoenix, PCI 1002:15bf,
;;;; AMDGPU_FAMILY_GC_11_0_1 = 148, GC 11.0, RDNA 3 APU, 12 CUs / 6 WGPs, wave32, boost 2.73 GHz)
;;;; by etaniv71 (docs/01..06), transcribed into SPIR-V operation classes relative to full-rate
;;;; 32-bit FP32/VALU (fadd = 1.00, ~2.50 cyc on 1 wave32; raw RDNA 3 opcode, hazard, occupancy,
;;;; PM4 bubble, and Linux amdgpu KMD submit details live in src/isa/rdna/cost/amd/rdna3/phoenix.lisp).
;;;;
;;;; Note: fadd-fs reflects single-WGP 12-CU 2.73 GHz wave32 issue rate (~152 fs/wave-op across 24 SIMDs).

(in-package :isa.spirv)

(defcostmodel phoenix :isa :spirv :role :gpu :unit :fadd
  :doc "AMD Radeon 780M (Phoenix, GFX1103, PCI 1002:15bf, RDNA 3 APU, 12 CUs / 6 WGPs, wave32) through SPIR-V: empirically measured GFX1103 class latencies and issue costs relative to full-rate 32-bit fadd/VALU (etaniv71 docs/01..06)"
  :props (:parent "rdna3" :fadd-fs 152 :banks 32 :bank-bytes 4 :warp 32 :subtexel 8
          :cus 12 :wgps 6 :simds-per-wgp 4 :vgpr-banks 4 :valu-raw-depth 5
          :folds ()
          :fuse ("lop3 = lut 3 : logic"
                 "imad(a: int, b: int, c: int) = a * b + c : imul"
                 "shl_add(a: int, k: const, b: int) = (a << k) + b : shift"
                 "shr_add(a: int, k: const, b: int) = (a >> k) + b : shift"
                 "ffma(a: float, b: float, c: float) = a * b + c : fmul contract"
                 "ffms(a: float, b: float, c: float) = a * b - c : fmul contract"
                 "ffmr(a: float, b: float, c: float) = c - a * b : fmul contract"
                 "fneg(a: float) = -a : 0 in fadd fmul"
                 "fabs(a: float) = abs(a) : 0 in fadd fmul"
                 "dpp_xor(v: any, lane: lane, k: const u4) = sg_shuffle(v, lane xor k) : 0 in fadd fmul iadd"
                 "dpp_quad(v: any, lane: lane, i: const u2) = sg_shuffle(v, (lane & 4294967292) | i) : 0 in fadd fmul iadd"))
  :rows
  ((:iadd (:x 5.11 1.00 nil nil :measured))
   (:logic (:x 5.11 1.00 nil nil :measured))
   (:shift (:x 5.11 1.00 nil nil :measured))
   (:imul (:x 8.25 2.25 nil nil :measured))
   (:idiv (:x nil 28.00 nil nil :derived))
   (:idivk (:x nil 6.50 nil nil :derived))
   (:cmp (:x 5.11 1.00 nil nil :measured))
   (:select (:x 5.11 1.00 nil nil :measured))
   (:minmax (:x 5.11 1.00 nil nil :measured))
   (:bitcnt (:x 5.11 1.00 nil nil :measured))
   (:conv (:x 5.11 1.00 nil nil :measured))
   (:bitcast (:x nil 0 nil nil :measured))
   (:fadd (:x 5.35 1.00 nil nil :measured))
   (:fmul (:x 5.35 1.00 nil nil :measured))
   (:fdiv (:x 10.07 3.10 nil nil :derived))
   (:fsqrt (:x 10.07 2.10 nil nil :measured))
   (:ftrans (:x 10.07 2.10 nil nil :measured))
   (:fpow (:x 15.42 4.20 nil nil :derived))
   (:f64 (:x 38.02 13.10 nil nil :measured))
   (:load (:x 110.40 44.00 nil nil :measured))
   (:store (:x 110.40 44.00 nil nil :measured))
   (:branch (:x 11.43 4.50 nil nil :measured))
   (:diverge (:x 9.45 3.80 nil nil :measured))
   (:barrier (:x 35.21 14.10 nil nil :measured))
   (:load-shared (:x 35.21 14.10 nil nil :measured))
   (:store-shared (:x 35.21 14.10 nil nil :measured))
   (:load-ubo (:x 49.20 20.00 nil nil :measured))
   (:load-stream (:x 627.00 200.00 nil nil :measured))
   (:store-stream (:x 627.00 200.00 nil nil :measured))
   (:bank-conflict (:x 30.40 12.10 nil nil :measured))
   (:sdiv (:x nil 28.00 nil nil :derived))
   (:sdivk (:x nil 6.50 nil nil :derived))
   (:irem (:x nil 28.00 nil nil :derived))
   (:iremk (:x nil 6.50 nil nil :derived))
   (:srem (:x nil 28.00 nil nil :derived))
   (:sremk (:x nil 6.50 nil nil :derived))
   (:udot4x8 (:x 5.35 1.00 nil nil :measured))
   (:sdot4x8 (:x 5.35 1.00 nil nil :measured))
   (:udot8x4 (:x 5.35 1.00 nil nil :measured))
   (:sdot8x4 (:x 5.35 1.00 nil nil :measured))
   (:udot4x8sat (:x 5.35 1.00 nil nil :measured))
   (:sdot4x8sat (:x 5.35 1.00 nil nil :measured))
   (:udot8x4sat (:x 5.35 1.00 nil nil :measured))
   (:sdot8x4sat (:x 5.35 1.00 nil nil :measured))
   (:sg-ballot (:x 27.10 11.20 nil nil :measured))
   (:sg-vote (:x 5.11 1.00 nil nil :measured))
   (:sg-shuffle (:x 3.40 1.35 nil nil :measured))
   (:sg-shuffle-xor (:x 2.51 1.00 nil nil :measured))
   (:sg-quad (:x 2.51 1.00 nil nil :measured))
   (:fdot2 (:x 5.35 0.52 nil nil :measured))))
