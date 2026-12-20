;;;; navi32.lisp - SPIR-V cost model navi32, AMD Radeon RX 7800 XT (GFX1101 / RDNA 3).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Measured empirically on hardware: Vulkan commands measured on AMD Radeon RX 7800 XT
;;;; (NAVI32, GFX1101, PCI 1002:747e rev c8, RDNA 3, 60 CUs / 30 WGPs, wave32, RADV Mesa 26.3.1)
;;;; by tools/vkcost (tools/vkcost/results/amd/rdna3/navi32/747e-c8/radv/v2/reference/fits.csv,
;;;; report.md above it). Its shader rows, latencies included, are model phoenix's
;;;; (src/isa/spirv/cost/amd/rdna3/phoenix.lisp, the empirically measured GFX11 / RDNA 3
;;;; compute unit): no ucas or shader-latency run measured navi32 yet (so :fadd-fs is omitted,
;;;; matching navi22's reuse of vangogh's RDNA 2 shader rows).

(in-package :isa.spirv)

(defcostmodel navi32 :isa :spirv :role :gpu :unit :fadd
  :doc "AMD Radeon RX 7800 XT (NAVI32, GFX1101, PCI 1002:747e, RDNA 3, 60 CUs / 30 WGPs, wave32) through SPIR-V: the shader rows, latencies included, of phoenix, the RDNA 3 chip empirically measured (the same GFX11 compute unit), as no shader-latency run measured this card; the Vulkan commands measured on the card (RADV, Mesa 26.3.1) by tools/vkcost"
  :props (:parent "rdna3" :banks 32 :bank-bytes 4 :warp 32 :subtexel 8
          :cus 60 :wgps 30 :simds-per-wgp 4 :vgpr-banks 4 :valu-raw-depth 5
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

;; Vulkan commands, measured on the card: for each command and group, the fit
;; cost = A + B1*C1 + B2*C2 ... of tools/vkcost/fit.py in ns, for the GPU time (:gpu)
;; and the CPU time (:cpu: the recording, or the call itself for one that records
;; nothing). A term is (category value-ns stderr-ns), A's category :a; :resid is the
;; worst |fit - median| / median of the group's points (core's COST-COMMAND-PRICE).
(defvkcost navi32 "pair barrier+barrier" "copy 256KiB; barrier t->t; barrier color->fragment (two calls)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1318.73 1.36)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 691.84 3.5))))
(defvkcost navi32 "pair barrier+barrier" "copy 256KiB; one barrier with both (merged)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1318.34 0.202)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 613.04 4.69))))
(defvkcost navi32 "pair barrier+barrier" "copy 4KiB; barrier t->t; barrier color->fragment (two calls)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1074.87 3.83)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 690.57 4.05))))
(defvkcost navi32 "pair barrier+barrier" "copy 4KiB; one barrier with both (merged)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1074.94 2.76)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 613.07 3.8))))
(defvkcost navi32 "pair barrier+barrier" "copy 4MiB; barrier t->t; barrier color->fragment (two calls)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 7205.21 24.1)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 697.68 2.3))))
(defvkcost navi32 "pair barrier+barrier" "copy 4MiB; one barrier with both (merged)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 7187.73 25.8)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 615.98 3.27))))
(defvkcost navi32 "pair barrier+barrier" "copy 64B; barrier t->t; barrier color->fragment (two calls)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1074.94 2.94)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 691.6 3.27))))
(defvkcost navi32 "pair barrier+barrier" "copy 64B; one barrier with both (merged)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1075.96 3.35)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 612.67 5.19))))
(defvkcost navi32 "pair barrier+barrier" "idle: barrier t->t; barrier color->fragment (two calls)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.27 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 187.13 5.58))))
(defvkcost navi32 "pair barrier+barrier" "idle: one barrier with both (merged)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.27 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 116.26 1.82))))
(defvkcost navi32 "pair barrier+copy" "copy 256KiB; barrier transfer->transfer"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1313.14 8.9)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 594.01 4.84))))
(defvkcost navi32 "pair barrier+copy" "copy 4KiB; barrier transfer->transfer"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1073.53 7.82)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 595.11 4.71))))
(defvkcost navi32 "pair barrier+copy" "copy 4MiB; barrier transfer->transfer"
  :gpu (:points 1 :resid 0.000 :terms ((:a 7211.42 26.6)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 601.9 3.68))))
(defvkcost navi32 "pair barrier+copy" "copy 64B; barrier transfer->transfer"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1069.66 4.51)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 598.55 5.21))))
(defvkcost navi32 "pair clear+draw" "clear-image + barriers + pass(load) + draw [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 5325.58 1.96)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 3086.52 4.08))))
(defvkcost navi32 "pair clear+draw" "pass(dontcare) + draw [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1203.64 26.4)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 634.21 2.47))))
(defvkcost navi32 "pair clear+draw" "pass(load op clear) + draw [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 5177.98 13.6)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 2412.51 8.24))))
(defvkcost navi32 "pair clear+draw" "pass(load op clear), no draw [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 2051.77 1.49)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 1983.86 4.93))))
(defvkcost navi32 "pair clear+draw" "pass(load) + draw [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1247.41 24.5)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 636.3 4.56))))
(defvkcost navi32 "pair clear+draw" "pass(load) + vkCmdClearAttachments + draw [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 5151.61 17.2)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 2408.97 8.49))))
(defvkcost navi32 "pair copy+copy" "one call, two regions"
  :gpu (:points 4 :resid 0.413 :terms ((:a 196.401 61.6) (:bytes 0.000888911 0.000353)))
  :cpu (:points 4 :resid 0.252 :terms ((:a 620.353 103) (:bytes 2.22368e-05 2.9e-05))))
(defvkcost navi32 "pair copy+copy" "two calls, disjoint"
  :gpu (:points 4 :resid 0.468 :terms ((:a 266.646 83.9) (:bytes 0.000795033 0.000365)))
  :cpu (:points 4 :resid 0.274 :terms ((:a 656.693 124) (:bytes 2.80975e-05 3.58e-05))))
(defvkcost navi32 "pair dispatch+barrier" "dispatch 1 groups of 64; barrier compute->compute [medium]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 849.36 15.4)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 180.64 4.49))))
(defvkcost navi32 "pair dispatch+barrier" "dispatch 1024 groups of 64; barrier compute->compute [medium]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1134.74 25.5)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 181.61 3.93))))
(defvkcost navi32 "pair dispatch+barrier" "dispatch 16 groups of 64; barrier compute->compute [medium]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 643.43 18.8)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 178.83 2.95))))
(defvkcost navi32 "pair dispatch+barrier" "dispatch 64 groups of 64; barrier compute->compute [medium]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 670.42 44.9)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 179.36 3.43))))
(defvkcost navi32 "reorder copies" "copy A 256KiB; barrier; copy B 256KiB; barrier"
  :gpu (:points 1 :resid 0.000 :terms ((:a 2630.91 2.12)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 1239.02 8.74))))
(defvkcost navi32 "reorder copies" "copy A 256KiB; copy B 256KiB; barrier"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1931.83 1.58)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 1110 3.1))))
(defvkcost navi32 "reorder copies" "copy A 4KiB; barrier; copy B 4KiB; barrier"
  :gpu (:points 1 :resid 0.000 :terms ((:a 2178.03 14.9)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 1235.97 6.53))))
(defvkcost navi32 "reorder copies" "copy A 4KiB; copy B 4KiB; barrier"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1246.36 6.86)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 1104.11 3.3))))
(defvkcost navi32 "reorder copies" "copy A 4MiB; barrier; copy B 4MiB; barrier"
  :gpu (:points 1 :resid 0.000 :terms ((:a 14358.9 18.8)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 1248.98 9.42))))
(defvkcost navi32 "reorder copies" "copy A 4MiB; copy B 4MiB; barrier"
  :gpu (:points 1 :resid 0.000 :terms ((:a 13256.4 11.5)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 1121.07 3.35))))
(defvkcost navi32 "reorder copies" "copy A 64B; barrier; copy B 64B; barrier"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1807.86 14.1)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 847.38 3.48))))
(defvkcost navi32 "reorder copies" "copy A 64B; copy B 64B; barrier"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1426.88 6.07)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 718.94 2.05))))
(defvkcost navi32 "vkCmdBeginRenderPass+End" "clear/dontcare"
  :gpu (:points 2 :resid 0.000 :terms ((:a 527.573 nil) (:color-attachments 1525.75 nil)))
  :cpu (:points 2 :resid 0.000 :terms ((:a 569.58 nil) (:color-attachments 1547.68 nil))))
(defvkcost navi32 "vkCmdBeginRenderPass+End" "clear/store"
  :gpu (:points 2 :resid 0.000 :terms ((:a 531.843 nil) (:color-attachments 1520.48 nil)))
  :cpu (:points 2 :resid 0.000 :terms ((:a 578.92 nil) (:color-attachments 1545.27 nil))))
(defvkcost navi32 "vkCmdBeginRenderPass+End" "dontcare/dontcare"
  :gpu (:points 2 :resid 0.000 :terms ((:a 52.7367 nil) (:color-attachments 56.8033 nil)))
  :cpu (:points 2 :resid 0.000 :terms ((:a 279.197 nil) (:color-attachments 112.763 nil))))
(defvkcost navi32 "vkCmdBeginRenderPass+End" "dontcare/store"
  :gpu (:points 2 :resid 0.000 :terms ((:a 52.9133 nil) (:color-attachments 56.7867 nil)))
  :cpu (:points 2 :resid 0.000 :terms ((:a 278.793 nil) (:color-attachments 113.077 nil))))
(defvkcost navi32 "vkCmdBeginRenderPass+End" "load/dontcare"
  :gpu (:points 2 :resid 0.000 :terms ((:a 53.2533 nil) (:color-attachments 56.5167 nil)))
  :cpu (:points 2 :resid 0.000 :terms ((:a 280.253 nil) (:color-attachments 112.327 nil))))
(defvkcost navi32 "vkCmdBeginRenderPass+End" "load/store"
  :gpu (:points 2 :resid 0.000 :terms ((:a 52.4 nil) (:color-attachments 56.86 nil)))
  :cpu (:points 2 :resid 0.000 :terms ((:a 275.84 nil) (:color-attachments 113.65 nil))))
(defvkcost navi32 "vkCmdBeginRendering+End" "1 color rgba8 + depth d32 1024, clear/store"
  :gpu (:points 1 :resid 0.000 :terms ((:a 2476.83 2.41)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 2569.47 7.79))))
(defvkcost navi32 "vkCmdBeginRendering+End" "1 color rgba8 + depth d32 1024, load/store"
  :gpu (:points 1 :resid 0.000 :terms ((:a 214.85 0.567)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 278.08 3.96))))
(defvkcost navi32 "vkCmdBeginRendering+End" "1 color rgba8 + depth, clear/store, +draw(3, half the target)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 6589.25 7.91)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 2993.25 8.93))))
(defvkcost navi32 "vkCmdBeginRendering+End" "1 color rgba8 + depth, dontcare/store, +draw(3, half the target)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1210.58 29.2)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 630.89 4.93))))
(defvkcost navi32 "vkCmdBeginRendering+End" "1 color rgba8 + depth, load/store, +draw(3, half the target)"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1250.35 30.8)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 626.16 0.593))))
(defvkcost navi32 "vkCmdBeginRendering+End" "clear/dontcare"
  :gpu (:points 4 :resid 0.092 :terms ((:a 433.059 264) (:color-attachments 1553.05 145)))
  :cpu (:points 4 :resid 0.003 :terms ((:a 440.626 8.6) (:color-attachments 1494.62 4.76))))
(defvkcost navi32 "vkCmdBeginRendering+End" "clear/store"
  :gpu (:points 4 :resid 0.127 :terms ((:a 152.498 379) (:color-attachments 1809.14 219)))
  :cpu (:points 4 :resid 0.002 :terms ((:a 448.667 5.25) (:color-attachments 1490.2 2.9))))
(defvkcost navi32 "vkCmdBeginRendering+End" "dontcare/dontcare"
  :gpu (:points 4 :resid 0.001 :terms ((:a 53.1116 0.0897) (:color-attachments 56.6586 0.0447)))
  :cpu (:points 4 :resid 0.034 :terms ((:a 180.072 12) (:color-attachments 52.9053 5.16))))
(defvkcost navi32 "vkCmdBeginRendering+End" "dontcare/store"
  :gpu (:points 4 :resid 0.001 :terms ((:a 52.7795 0.189) (:color-attachments 56.7844 0.094)))
  :cpu (:points 4 :resid 0.034 :terms ((:a 175.195 11.6) (:color-attachments 54.6121 5.01))))
(defvkcost navi32 "vkCmdBeginRendering+End" "load/dontcare"
  :gpu (:points 4 :resid 0.001 :terms ((:a 53.0494 0.136) (:color-attachments 56.6942 0.0679)))
  :cpu (:points 4 :resid 0.036 :terms ((:a 179.178 12.7) (:color-attachments 53.2719 5.46))))
(defvkcost navi32 "vkCmdBeginRendering+End" "load/store"
  :gpu (:points 4 :resid 0.000 :terms ((:a 53.1291 0.00671) (:color-attachments 56.6403 0.00334)))
  :cpu (:points 4 :resid 0.033 :terms ((:a 180.321 10.3) (:color-attachments 53.3332 4.44))))
(defvkcost navi32 "vkCmdBeginRendering+End" "only depth d32 1024, clear/store"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1766.77 0.507)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 882.51 7.38))))
(defvkcost navi32 "vkCmdBeginRendering+End" "only depth d32 1024, load/store"
  :gpu (:points 1 :resid 0.000 :terms ((:a 169.58 0.254)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 203.56 2.61))))
(defvkcost navi32 "vkCmdBindDescriptorBuffersEXT+Offsets" "bind buffers + set offsets [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 14.33 0.426))))
(defvkcost navi32 "vkCmdBindDescriptorBuffersEXT+Offsets" "bind buffers + set offsets, +draw(3, 1px) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 8.45 1.23)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 54.29 1.62))))
(defvkcost navi32 "vkCmdBindDescriptorSets" "+draw"
  :gpu (:points 4 :resid 0.083 :terms ((:a 6.65019 0.682) (:sets 0.537063 0.263)))
  :cpu (:points 4 :resid 0.005 :terms ((:a 47.3777 0.288) (:sets 6.58286 0.115))))
(defvkcost navi32 "vkCmdBindDescriptorSets" "1 set, one dynamic UBO offset, alternate offsets [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 25.85 0.563))))
(defvkcost navi32 "vkCmdBindDescriptorSets" "1 set, one dynamic UBO offset, alternate offsets, +draw(3, 1px) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 32.46 3.59)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 70.64 0.365))))
(defvkcost navi32 "vkCmdBindDescriptorSets" "alone"
  :gpu (:points 4 :resid 0.000 :terms ((:a 0 0) (:sets 0 0)))
  :cpu (:points 4 :resid 0.002 :terms ((:a 11.2248 0.0508) (:sets 6.60486 0.0236))))
(defvkcost navi32 "vkCmdBindDescriptorSets" "compute, 1 set, alternate [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 17.68 0.0387))))
(defvkcost navi32 "vkCmdBindDescriptorSets" "compute, 1 set, alternate, +dispatch(1) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 21.57 2.58)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 72.12 0.856))))
(defvkcost navi32 "vkCmdBindIndexBuffer" "uint32, alternate offsets [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 5.96 1.37))))
(defvkcost navi32 "vkCmdBindIndexBuffer" "uint32, alternate offsets, +draw(3, 1px) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 7.19 1.39)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 26.34 1.49))))
(defvkcost navi32 "vkCmdBindPipeline" "compute, same pipeline again [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 8.75 0.808))))
(defvkcost navi32 "vkCmdBindPipeline" "compute, same pipeline again, +dispatch(1) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 20.23 1.4)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 65.81 1.24))))
(defvkcost navi32 "vkCmdBindPipeline" "compute, switch trivial<->medium [trivial|medium]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 16.63 4.11))))
(defvkcost navi32 "vkCmdBindPipeline" "compute, switch trivial<->medium, +dispatch(1) [trivial|medium]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 137.43 22.2)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 101.66 0.649))))
(defvkcost navi32 "vkCmdBindPipeline" "graphics, same pipeline again [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 61.99 2.55))))
(defvkcost navi32 "vkCmdBindPipeline" "graphics, same pipeline again, +draw(3, 1px) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 8.45 0.0516)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 147.4 3.89))))
(defvkcost navi32 "vkCmdBindPipeline" "graphics, switch shaders trivial<->medium [trivial|medium]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 139.99 2.73))))
(defvkcost navi32 "vkCmdBindPipeline" "graphics, switch shaders trivial<->medium, +draw(3, 1px) [trivial|medium]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 475.5 0.258)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 454.57 3.8))))
(defvkcost navi32 "vkCmdBindPipeline" "graphics, switch state blend off<->on [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 138.91 2.23))))
(defvkcost navi32 "vkCmdBindPipeline" "graphics, switch state blend off<->on, +draw(3, 1px) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 477.75 0.0903)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 504.02 3.19))))
(defvkcost navi32 "vkCmdBindPipeline" "graphics, switch state depth off<->on [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 136.38 3.55))))
(defvkcost navi32 "vkCmdBindPipeline" "graphics, switch state depth off<->on, +draw(3, 1px) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 447.87 0.628)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 450.31 2.4))))
(defvkcost navi32 "vkCmdBindVertexBuffers" "1 binding, alternate buffers [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 19.52 0.804))))
(defvkcost navi32 "vkCmdBindVertexBuffers" "1 binding, alternate buffers, +draw(3, 1px) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 6.2 1.31)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 42.42 1.56))))
(defvkcost navi32 "vkCmdBlitImage" "rgba16f, linear"
  :gpu (:points 2 :resid 0.000 :terms ((:a 2716.52 nil) (:dst-pixels 0.00961188 nil)))
  :cpu (:points 2 :resid 0.000 :terms ((:a 1956.31 nil) (:dst-pixels 1.13805e-05 nil))))
(defvkcost navi32 "vkCmdBlitImage" "rgba32f, linear"
  :gpu (:points 2 :resid 0.000 :terms ((:a 6091.2 nil) (:dst-pixels 0.0182532 nil)))
  :cpu (:points 2 :resid 0.000 :terms ((:a 1962.17 nil) (:dst-pixels 1.6772e-05 nil))))
(defvkcost navi32 "vkCmdBlitImage" "rgba8, linear"
  :gpu (:points 2 :resid 0.000 :terms ((:a 1484.3 nil) (:dst-pixels 0.00456418 nil)))
  :cpu (:points 2 :resid 0.000 :terms ((:a 1963.08 nil) (:dst-pixels 1.32243e-06 nil))))
(defvkcost navi32 "vkCmdBlitImage" "rgba8, nearest"
  :gpu (:points 1 :resid 0.000 :terms ((:a 2677.08 7.18)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 1960.84 6.78))))
(defvkcost navi32 "vkCmdBlitImage" "rgba8->rgba16f, linear"
  :gpu (:points 1 :resid 0.000 :terms ((:a 9888.8 11.2)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 1962.2 8.01))))
(defvkcost navi32 "vkCmdClearAttachments" "color, in pass"
  :gpu (:points 2 :resid 0.000 :terms ((:a 230.68 nil) (:pixels 0.00173822 nil)))
  :cpu (:points 2 :resid 0.000 :terms ((:a 912.879 nil) (:pixels 0.000617973 nil))))
(defvkcost navi32 "vkCmdClearAttachments" "depth, in pass"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1673.7 1.77)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 784.63 2.54))))
(defvkcost navi32 "vkCmdClearColorImage" "color"
  :gpu (:points 5 :resid 0.046 :terms ((:a 66.3779 13.5) (:bytes 0.00104539 1.94e-05)))
  :cpu (:points 5 :resid 0.006 :terms ((:a 1791.91 5.43) (:bytes -2.23845e-07 1.73e-07))))
(defvkcost navi32 "vkCmdClearDepthStencilImage" "depth d32 1024x1024"
  :gpu (:points 1 :resid 0.000 :terms ((:a 218.75 0.486)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 859.44 5.92))))
(defvkcost navi32 "vkCmdCopyBuffer" "src device-local"
  :gpu (:points 6 :resid 0.741 :terms ((:a 131.18 41.1) (:bytes 0.000940467 0.00041)))
  :cpu (:points 6 :resid 0.004 :terms ((:a 419.106 0.699) (:bytes 1.95383e-07 2.61e-08))))
(defvkcost navi32 "vkCmdCopyBuffer" "src host-visible"
  :gpu (:points 6 :resid 0.988 :terms ((:a 144.635 61.5) (:bytes 0.000500131 0.000754)))
  :cpu (:points 6 :resid 0.017 :terms ((:a 420.652 1.88) (:bytes 3.91005e-07 7.17e-08))))
(defvkcost navi32 "vkCmdCopyBufferToImage" "rgba8, src device-local"
  :gpu (:points 6 :resid 0.767 :terms ((:a 339.677 84.6) (:bytes 0.00135399 0.000491)))
  :cpu (:points 6 :resid 0.004 :terms ((:a 1853.38 1.82) (:bytes 5.83157e-07 6.73e-08))))
(defvkcost navi32 "vkCmdCopyBufferToImage" "rgba8, src host-visible"
  :gpu (:points 6 :resid 0.977 :terms ((:a 352.708 149) (:bytes 0.00105295 0.00155)))
  :cpu (:points 6 :resid 0.004 :terms ((:a 1843.97 2.89) (:bytes 4.18765e-06 1.19e-07))))
(defvkcost navi32 "vkCmdDispatch" "1 group, alone (the +dispatch baseline) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 9.92 1.29)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 46.36 0.701))))
(defvkcost navi32 "vkCmdDispatch" "heavy"
  :gpu (:points 4 :resid 0.066 :terms ((:a 5.48181 0.765) (:groups-of-64 7.47874 0.243)))
  :cpu (:points 4 :resid 0.012 :terms ((:a 46.7669 0.305) (:groups-of-64 1.19973e-05 3.72e-05))))
(defvkcost navi32 "vkCmdDispatch" "medium"
  :gpu (:points 4 :resid 0.345 :terms ((:a 10.5593 2.73) (:groups-of-64 0.567487 0.0926)))
  :cpu (:points 4 :resid 0.010 :terms ((:a 45.7076 0.239) (:groups-of-64 3.9788e-05 2.94e-05))))
(defvkcost navi32 "vkCmdDispatch" "trivial"
  :gpu (:points 4 :resid 0.350 :terms ((:a 10.559 2.76) (:groups-of-64 0.553347 0.0916)))
  :cpu (:points 4 :resid 0.015 :terms ((:a 46.4678 0.396) (:groups-of-64 -1.08658e-05 4.81e-05))))
(defvkcost navi32 "vkCmdDispatchIndirect" "64 groups of 64 [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 70.78 11.6)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 34.85 0.705))))
(defvkcost navi32 "vkCmdDraw" "3 vertices, 1px, alone (the +draw baseline) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 6.32 1.42)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 21.42 0.512))))
(defvkcost navi32 "vkCmdDraw" "3 vertices, 1px, alone (the +draw baseline) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 5.93 1.31)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 22.71 1.16))))
(defvkcost navi32 "vkCmdDraw" "heavy, blend off, depth off"
  :gpu (:points 8 :resid 0.478 :terms ((:a 8.32996 2.25) (:vertices 0.0325325 0.00499) (:pixels 0.152964 0.0224)))
  :cpu (:points 8 :resid 0.077 :terms ((:a 21.439 0.725) (:vertices 2.69411e-06 1.17e-06) (:pixels 5.34563e-06 1.88e-06))))
(defvkcost navi32 "vkCmdDraw" "heavy, blend off, depth on"
  :gpu (:points 8 :resid 0.465 :terms ((:a 8.45938 2.51) (:vertices 0.0356188 0.00612) (:pixels 0.152274 0.025)))
  :cpu (:points 8 :resid 0.091 :terms ((:a 21.3426 0.724) (:vertices 2.59847e-06 1.16e-06) (:pixels 5.00084e-06 1.86e-06))))
(defvkcost navi32 "vkCmdDraw" "heavy, blend on, depth off"
  :gpu (:points 8 :resid 0.471 :terms ((:a 5.3349 1.41) (:vertices 0.0327816 0.00486) (:pixels 0.153054 0.0219)))
  :cpu (:points 8 :resid 0.077 :terms ((:a 22.2131 0.503) (:vertices 7.41998e-07 7.67e-07) (:pixels 3.23527e-06 1.28e-06))))
(defvkcost navi32 "vkCmdDraw" "heavy, blend on, depth on"
  :gpu (:points 8 :resid 0.462 :terms ((:a 8.46585 2.49) (:vertices 0.0359899 0.00612) (:pixels 0.150672 0.0245)))
  :cpu (:points 8 :resid 0.083 :terms ((:a 21.4483 0.822) (:vertices 2.55011e-06 1.32e-06) (:pixels 5.40265e-06 2.12e-06))))
(defvkcost navi32 "vkCmdDraw" "medium, blend off, depth off"
  :gpu (:points 8 :resid 0.241 :terms ((:a 8.4434 1.49) (:vertices 0.036886 0.00334) (:pixels 0.00845265 0.000986)))
  :cpu (:points 8 :resid 0.015 :terms ((:a 22.0894 0.127) (:vertices 5.62177e-07 1.88e-07) (:pixels 3.04837e-07 3.14e-07))))
(defvkcost navi32 "vkCmdDraw" "medium, blend off, depth on"
  :gpu (:points 8 :resid 0.325 :terms ((:a 8.24208 1.66) (:vertices 0.0341248 0.00344) (:pixels 0.0087491 0.00112)))
  :cpu (:points 8 :resid 0.011 :terms ((:a 21.8825 0.096) (:vertices 9.14969e-07 1.44e-07) (:pixels 3.30834e-07 2.37e-07))))
(defvkcost navi32 "vkCmdDraw" "medium, blend on, depth off"
  :gpu (:points 8 :resid 0.223 :terms ((:a 8.26408 1.11) (:vertices 0.0329076 0.00225) (:pixels 0.00940734 0.000806)))
  :cpu (:points 8 :resid 0.011 :terms ((:a 21.9198 0.0741) (:vertices 8.43462e-07 1.11e-07) (:pixels 1.31019e-07 1.83e-07))))
(defvkcost navi32 "vkCmdDraw" "medium, blend on, depth on"
  :gpu (:points 8 :resid 0.250 :terms ((:a 8.43817 1.51) (:vertices 0.036408 0.00336) (:pixels 0.00945838 0.00111)))
  :cpu (:points 8 :resid 0.025 :terms ((:a 21.8466 0.189) (:vertices 7.48471e-07 2.82e-07) (:pixels 5.08412e-07 4.67e-07))))
(defvkcost navi32 "vkCmdDraw" "trivial, blend off, depth off"
  :gpu (:points 8 :resid 0.660 :terms ((:a 8.25729 3.32) (:vertices 0.035034 0.00684) (:pixels 0.00287732 0.00084)))
  :cpu (:points 8 :resid 0.024 :terms ((:a 21.7082 0.175) (:vertices 1.00616e-06 2.64e-07) (:pixels 6.19526e-07 4.35e-07))))
(defvkcost navi32 "vkCmdDraw" "trivial, blend off, depth on"
  :gpu (:points 8 :resid 0.577 :terms ((:a 5.9734 2.01) (:vertices 0.0385383 0.00637) (:pixels 0.00439601 0.00102)))
  :cpu (:points 8 :resid 0.023 :terms ((:a 21.7562 0.157) (:vertices 9.98598e-07 2.37e-07) (:pixels 5.29558e-07 3.91e-07))))
(defvkcost navi32 "vkCmdDraw" "trivial, blend on, depth off"
  :gpu (:points 8 :resid 0.420 :terms ((:a 5.36667 1.25) (:vertices 0.034116 0.00395) (:pixels 0.0095605 0.00142)))
  :cpu (:points 8 :resid 0.024 :terms ((:a 21.6476 0.17) (:vertices 8.947e-07 2.56e-07) (:pixels 8.60101e-07 4.25e-07))))
(defvkcost navi32 "vkCmdDraw" "trivial, blend on, depth on"
  :gpu (:points 8 :resid 0.416 :terms ((:a 5.27179 1.23) (:vertices 0.0338863 0.00392) (:pixels 0.0097983 0.00144)))
  :cpu (:points 8 :resid 0.005 :terms ((:a 21.9408 0.0499) (:vertices 8.2797e-07 7.47e-08) (:pixels 4.42652e-07 1.24e-07))))
(defvkcost navi32 "vkCmdDrawIndexed" "3 vertices, 1px [trivial, blend off, depth off]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 12.39 1.32)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 23.42 0.903))))
(defvkcost navi32 "vkCmdDrawIndexed" "98304 vertices, half the target [trivial, blend off, depth off]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 14610.8 145)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 23.69 0.95))))
(defvkcost navi32 "vkCmdDrawIndexedIndirect" "1px"
  :gpu (:points 4 :resid 0.098 :terms ((:a 77.1907 7.1) (:draws 9.65942 0.89)))
  :cpu (:points 4 :resid 0.033 :terms ((:a 25.9701 0.532) (:draws 0.0151519 0.0164))))
(defvkcost navi32 "vkCmdDrawIndexedIndirect" "half the target"
  :gpu (:points 4 :resid 0.031 :terms ((:a 58.9712 39.9) (:draws 1197.19 20.1)))
  :cpu (:points 4 :resid 0.028 :terms ((:a 25.9987 0.465) (:draws 0.0631816 0.0154))))
(defvkcost navi32 "vkCmdDrawIndirect" "1px"
  :gpu (:points 4 :resid 0.215 :terms ((:a 186.22 30.5) (:draws 5.69753 1.92)))
  :cpu (:points 4 :resid 0.029 :terms ((:a 26.9831 0.481) (:draws 0.0153844 0.0148))))
(defvkcost navi32 "vkCmdDrawIndirect" "half the target"
  :gpu (:points 4 :resid 0.002 :terms ((:a 11.1847 2.42) (:draws 1189.41 1.24)))
  :cpu (:points 4 :resid 0.044 :terms ((:a 28.0554 0.793) (:draws 0.0682972 0.0262))))
(defvkcost navi32 "vkCmdPipelineBarrier" "buffer 256B transfer->transfer, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.27 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 128.36 6.57))))
(defvkcost navi32 "vkCmdPipelineBarrier" "buffer 64MiB transfer->compute, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.24 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 130.88 6.34))))
(defvkcost navi32 "vkCmdPipelineBarrier" "buffer 64MiB transfer->transfer, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.27 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 127.78 6.32))))
(defvkcost navi32 "vkCmdPipelineBarrier" "execution only all->all, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.16 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 128.79 5.55))))
(defvkcost navi32 "vkCmdPipelineBarrier" "image 1024 d32 depth-attachment<->shader-read, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.16 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 186.14 4.72))))
(defvkcost navi32 "vkCmdPipelineBarrier" "image 1024 rgba8 color-attachment<->shader-read, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.18 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 212.26 3.07))))
(defvkcost navi32 "vkCmdPipelineBarrier" "image 1024 rgba8 undefined->color-attachment (discard), sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 729.01 1.48)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 708.39 5.95))))
(defvkcost navi32 "vkCmdPipelineBarrier" "image 4096 rgba8 transfer-dst<->general, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.18 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 167.21 6.35))))
(defvkcost navi32 "vkCmdPipelineBarrier" "image 4096 rgba8 transfer-dst<->transfer-src, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.18 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 165.39 6.33))))
(defvkcost navi32 "vkCmdPipelineBarrier" "memory all->all, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.28 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 160.33 6.41))))
(defvkcost navi32 "vkCmdPipelineBarrier" "memory color-attachment->fragment, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.26 0.0086)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 132.99 5.71))))
(defvkcost navi32 "vkCmdPipelineBarrier" "memory compute->compute (same stage), sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.08 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 132.98 5.49))))
(defvkcost navi32 "vkCmdPipelineBarrier" "memory compute->indirect+vertex-input, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.11 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 130.41 5.31))))
(defvkcost navi32 "vkCmdPipelineBarrier" "memory transfer->fragment, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.25 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 132.16 5.2))))
(defvkcost navi32 "vkCmdPipelineBarrier" "memory transfer->transfer (same stage), sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.27 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 129.28 5.2))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "buffer 256B transfer->transfer, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.26 0.0172)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 94.84 1.57))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "buffer 64MiB transfer->compute, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.24 0.0172)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 94.35 3.16))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "buffer 64MiB transfer->transfer, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.27 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 95.25 1.8))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "buffer barriers"
  :gpu (:points 5 :resid 0.020 :terms ((:a 0.261906 0.003) (:buffer-barriers 0.000645788 0.000368)))
  :cpu (:points 5 :resid 0.031 :terms ((:a 68.4356 1.98) (:buffer-barriers 14.4132 0.469))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "execution only all->all, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.12 0.0215)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 89.67 2.23))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "image 1024 d32 depth-attachment<->shader-read, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.16 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 146.32 1.53))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "image 1024 rgba8 color-attachment<->shader-read, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.18 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 173.27 1.43))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "image 1024 rgba8 undefined->color-attachment (discard), sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 728.38 0.211)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 661.01 8.29))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "image 4096 rgba8 transfer-dst<->general, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.19 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 127.91 1.45))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "image 4096 rgba8 transfer-dst<->transfer-src, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.18 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 128.69 0.761))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "image barriers"
  :gpu (:points 3 :resid 0.000 :terms ((:a 0.18 1.18e-16) (:image-barriers 0 4.45e-17)))
  :cpu (:points 3 :resid 0.002 :terms ((:a 90.7137 0.445) (:image-barriers 65.9581 0.234))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "memory all->all, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.28 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 122.19 2.41))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "memory color-attachment->fragment, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.24 0.0172)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 91.39 4.24))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "memory compute->compute (same stage), sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.09 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 91.38 3.24))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "memory compute->indirect+vertex-input, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.11 0.0086)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 93.85 4.29))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "memory transfer->fragment, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.24 0.0086)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 92.62 2.07))))
(defvkcost navi32 "vkCmdPipelineBarrier2" "memory transfer->transfer (same stage), sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0.26 0.0172)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 90.89 2.76))))
(defvkcost navi32 "vkCmdPushConstants" "+draw"
  :gpu (:points 3 :resid 0.069 :terms ((:a 21.8946 1.74) (:bytes -0.04559 0.0186)))
  :cpu (:points 3 :resid 0.002 :terms ((:a 68.4772 0.136) (:bytes 0.000759611 0.00164))))
(defvkcost navi32 "vkCmdPushConstants" "alone"
  :gpu (:points 4 :resid 0.000 :terms ((:a 0 0) (:bytes 0 0)))
  :cpu (:points 4 :resid 0.126 :terms ((:a 10.7612 1.04) (:bytes 0.0491173 0.0186))))
(defvkcost navi32 "vkCmdPushDescriptorSetKHR" "1 UBO, alternate offsets [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 44.07 0.421))))
(defvkcost navi32 "vkCmdPushDescriptorSetKHR" "1 UBO, alternate offsets, +draw(3, 1px) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 8.45 0.752)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 79.7 1.71))))
(defvkcost navi32 "vkCmdSetBlendConstants" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 10.38 0))))
(defvkcost navi32 "vkCmdSetBlendConstants" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 144.94 23.3)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 61.03 1.96))))
(defvkcost navi32 "vkCmdSetColorBlendEnableEXT" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 7.43 0.0043))))
(defvkcost navi32 "vkCmdSetColorBlendEnableEXT" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 150.6 0.211)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 233.36 2.45))))
(defvkcost navi32 "vkCmdSetColorWriteMaskEXT" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 7.97 0.0129))))
(defvkcost navi32 "vkCmdSetColorWriteMaskEXT" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 147.09 2.88)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 273.48 2.88))))
(defvkcost navi32 "vkCmdSetCullMode" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 5.94 0.215))))
(defvkcost navi32 "vkCmdSetCullMode" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 144.59 21.8)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 80.28 2.37))))
(defvkcost navi32 "vkCmdSetDepthBias" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 12.1 0))))
(defvkcost navi32 "vkCmdSetDepthBias" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 145.01 24.2)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 65.78 0.907))))
(defvkcost navi32 "vkCmdSetDepthCompareOp" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 5.69 0.211))))
(defvkcost navi32 "vkCmdSetDepthCompareOp" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 8.46 0.0215)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 80.77 5.14))))
(defvkcost navi32 "vkCmdSetDepthTestEnable" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 5.94 0.215))))
(defvkcost navi32 "vkCmdSetDepthTestEnable" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 144.67 15.1)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 87.62 2.38))))
(defvkcost navi32 "vkCmdSetDepthWriteEnable" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 5.66 0.138))))
(defvkcost navi32 "vkCmdSetDepthWriteEnable" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 7.87 0.714)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 80.47 1.99))))
(defvkcost navi32 "vkCmdSetDescriptorBufferOffsetsEXT" "offsets only, alternate [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 9.47 0.181))))
(defvkcost navi32 "vkCmdSetDescriptorBufferOffsetsEXT" "offsets only, alternate, +draw(3, 1px) [trivial]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 8.44 1.31)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 44.89 3.57))))
(defvkcost navi32 "vkCmdSetEvent/vkCmdWaitEvents" "reset, transfer->transfer, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 268.27 10.7)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 26.96 1.17))))
(defvkcost navi32 "vkCmdSetEvent/vkCmdWaitEvents" "set+wait+reset, transfer->transfer, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1557.96 31.6)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 294.19 5.43))))
(defvkcost navi32 "vkCmdSetEvent/vkCmdWaitEvents" "set+wait, transfer->transfer, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1456.98 19)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 269.72 4.88))))
(defvkcost navi32 "vkCmdSetEvent/vkCmdWaitEvents" "set, transfer->transfer, sync1"
  :gpu (:points 1 :resid 0.000 :terms ((:a 266.04 11.1)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 35.31 0.976))))
(defvkcost navi32 "vkCmdSetEvent2/vkCmdWaitEvents2" "reset, transfer->transfer, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 281.47 10.8)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 29.89 1.74))))
(defvkcost navi32 "vkCmdSetEvent2/vkCmdWaitEvents2" "set+wait+reset, transfer->transfer, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1558.35 31.6)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 180.66 0.929))))
(defvkcost navi32 "vkCmdSetEvent2/vkCmdWaitEvents2" "set+wait, transfer->transfer, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 1429.65 19)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 156.36 1.38))))
(defvkcost navi32 "vkCmdSetEvent2/vkCmdWaitEvents2" "set, transfer->transfer, sync2"
  :gpu (:points 1 :resid 0.000 :terms ((:a 276.49 10.6)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 34.34 1.46))))
(defvkcost navi32 "vkCmdSetFrontFace" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 5.6 1.96))))
(defvkcost navi32 "vkCmdSetFrontFace" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 144.12 21.2)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 78.1 2.03))))
(defvkcost navi32 "vkCmdSetScissor" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0.0043)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 11.12 0.426))))
(defvkcost navi32 "vkCmdSetScissor" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 144.77 0.103)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 73.25 2.64))))
(defvkcost navi32 "vkCmdSetStencilReference" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 5.76 0.0774))))
(defvkcost navi32 "vkCmdSetStencilReference" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 8.45 1.43)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 24.64 0.942))))
(defvkcost navi32 "vkCmdSetViewport" "alternate values [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 0 0)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 18.28 1.38))))
(defvkcost navi32 "vkCmdSetViewport" "alternate values, +draw(3, 1px) [trivial dynamic]"
  :gpu (:points 1 :resid 0.000 :terms ((:a 152.23 14.2)))
  :cpu (:points 1 :resid 0.000 :terms ((:a 107.44 1))))
(defvkcost navi32 "vkGetFenceStatus" "signaled fence"
  :gpu nil
  :cpu (:points 1 :resid 0.000 :terms ((:a 1176.53 8.4))))
(defvkcost navi32 "vkGetSemaphoreCounterValue" "timeline"
  :gpu nil
  :cpu (:points 1 :resid 0.000 :terms ((:a 1027.87 7.24))))
(defvkcost navi32 "vkQueueSubmit" "empty"
  :gpu nil
  :cpu (:points 7 :resid 0.058 :terms ((:a 10504.1 327) (:command-buffers 672.159 30.1))))
(defvkcost navi32 "vkQueueSubmit" "fill64"
  :gpu nil
  :cpu (:points 7 :resid 0.039 :terms ((:a 10812.8 231) (:command-buffers 684.567 21.1))))
(defvkcost navi32 "vkQueueSubmit2" "1 command buffer empty, timeline signal"
  :gpu nil
  :cpu (:points 1 :resid 0.000 :terms ((:a 11952.6 631))))
(defvkcost navi32 "vkQueueSubmit2" "empty"
  :gpu nil
  :cpu (:points 7 :resid 0.045 :terms ((:a 10038.5 224) (:command-buffers 695.103 21.3))))
(defvkcost navi32 "vkQueueSubmit2" "fill64"
  :gpu nil
  :cpu (:points 7 :resid 0.029 :terms ((:a 11359.7 149) (:command-buffers 693.208 13.4))))
(defvkcost navi32 "vkQueueWaitIdle" "submit+wait round trip"
  :gpu nil
  :cpu (:points 1 :resid 0.000 :terms ((:a 36982.5 2.18e+03))))
(defvkcost navi32 "vkResetFences" "unsignaled fence"
  :gpu nil
  :cpu (:points 1 :resid 0.000 :terms ((:a 951.17 3.4))))
(defvkcost navi32 "vkSignalSemaphore" "host signal"
  :gpu nil
  :cpu (:points 1 :resid 0.000 :terms ((:a 1532.85 16.2))))
(defvkcost navi32 "vkWaitForFences" "signaled fence"
  :gpu nil
  :cpu (:points 1 :resid 0.000 :terms ((:a 1242.67 6.46))))
(defvkcost navi32 "vkWaitForFences" "submit+wait round trip"
  :gpu nil
  :cpu (:points 1 :resid 0.000 :terms ((:a 36601.6 2.38e+03))))
(defvkcost navi32 "vkWaitSemaphores" "submit+wait round trip"
  :gpu nil
  :cpu (:points 1 :resid 0.000 :terms ((:a 38143.1 2.29e+03))))
(defvkcost navi32 "vkWaitSemaphores" "value reached"
  :gpu nil
  :cpu (:points 1 :resid 0.000 :terms ((:a 1314.05 8.7))))
