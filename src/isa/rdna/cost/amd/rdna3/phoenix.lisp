;;;; phoenix.lisp - RDNA 3 cost model phoenix-rdna, AMD Radeon 780M (GFX1103 / Phoenix APU).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Measured empirically on hardware (AMD Ryzen 7 7840U / Radeon 780M, Phoenix, PCI 1002:15bf,
;;;; AMDGPU_FAMILY_GC_11_0_1 = 148, GC 11.0, rev 9, 12 CUs / 6 WGPs, 4 SIMD32/WGP, wave32,
;;;; 4 compute rings, unified DDR5/LPDDR5, boost 2.67-2.73 GHz, RT clock 99.810 MHz) via direct
;;;; bare-metal RDNA 3 compute shaders and compute/gfx-ring PM4 probes (etaniv71 docs/01..09).
;;;;
;;;; Unit: relative issue cost normalized to full-rate 32-bit VALU (v_add_nc_u32 / v_fma_f32 = 1.00,
;;;; ~2.50 cyc/inst on 1 wave32 at 2.73 GHz; divide by 4 SIMDs/WGP for saturated multi-wave).
;;;; Latency column: empirical single-wave dependent-chain latency in shader cycles @ 2.73 GHz
;;;; (1 cyc = 0.366 ns); memory latencies measured at ~1.80 GHz.
;;;;
;;;; Key GFX1103 silicon discoveries captured in :rows and :props:
;;;;   - v_dual_* (VOPD): ~2.16x-2.24x speedup (~0.46x cost/op); X/Y dsts must have opposite parity.
;;;;   - v_mul_lo_u32: quarter-rate pipe (5.55 cyc 4-way, 8.25 cyc dep, cost 2.25) — same 1/4-rate
;;;;     saturation at 4w/WGP as SFU TRANS (v_rcp/sqrt/exp/sin_f32, 5.20 cyc, cost 2.10).
;;;;   - Emulation accelerators: v_perm_b32, v_bfe_u32, v_sad_u32, DPP16 are full-rate (2.51-2.60 cyc,
;;;;     cost 1.00; 14x faster than LDS); v_permlane16_b32 is 3.40 cyc (10.4x faster than LDS).
;;;;   - #1 hidden stallers: VALU->SALU (v_readfirstlane->s_add: 29.18 cyc, ~24 cyc drain) and
;;;;     VALU->VCC->SALU (v_cmp->s_and vcc: 27.10 cyc, ~22 cyc drain); scalar branches 11.26-11.43 cyc
;;;;     (4.5x slower than v_cndmask_b32 predication).
;;;;   - VALU RAW forwarding depth: 4-5 cyc (d=0: 5.11, d=1: 3.13, d=2: 2.68, d=3: 2.47 cyc/inst).
;;;;   - VGPR 4-bank conflict on 3-source FMA: +16% (2.52 -> 2.93 cyc); LDS 32-way conflict: +30.4 cyc.
;;;;   - MTYPE_DEFAULT (0x00) beats MTYPE_NC (0x20) by 33% on L0 V$ loads (110.4 vs 164.6 cyc).
;;;;   - VRAM carveout injects ~14.3 us periodic DCN scanout stalls; GTT + MTYPE_UC has 0 stalls >= 10 us
;;;;     and exposes exact DDR5/LPDDR5 tREFI = 3.90 us (measured 3.89 us) & FGR tREFI/2 = 1.95 us (1.96 us).
;;;;   - PM4 bubble-reducers cut 64x dispatch cost up to 18.4x (asymptote 119.7 ns/disp = 8.4M disp/s);
;;;;     PKT3_DMA_DATA reaches 114.8 GB/s L2 / 63.7 GB/s DRAM; PKT3_WAIT_REG_MEM doorbell achieves
;;;;     1.10 us shader RTT vs 40.0 us warm / 140.6 us cold GFXOFF AMDGPU_CS + WAIT_CS.

(in-package :isa.rdna)

(defrdnacost phoenix-rdna :unit :fadd
  :doc "AMD Radeon 780M (Phoenix, GFX1103, PCI 1002:15bf, RDNA 3 APU, 12 CUs / 6 WGPs, wave32): empirically measured GFX1103 opcode, pipeline hazard, multi-wave occupancy, MTYPE memory hierarchy, PM4 packet/bubble, Linux amdgpu KMD submit, ring-trap/MES-reset, IB cached scatter/gather, and cache, media contention and completion cost model (etaniv71 docs/01..14)"
  :props
  (:spirv "phoenix"
   :pci-id (#x1002 #x15bf)
   :amdgpu-family 148
   :gc-major 11 :gc-minor 0 :fusion t
   :cus 12 :wgps 6 :simds-per-wgp 4 :warp 32 :compute-rings 4 :ib-align-bytes 32
   :banks 32 :bank-bytes 4 :vgpr-banks 4
   :boost-mhz 2730 :rt-clock-khz 99810 :rt-quantum-ticks 4
   :rlc-eop-offset-ticks 5291703863
   :vram-carveout-mib 512 :gtt-mib 15693
   :valu-raw-depth 5 :valu-hide-indep 3
   :vgpr-bank-conflict-pct 16 :lds-bank-conflict-cyc 30.4
   ;; Cross-unit & register-file hazard latencies (1 wave32 @ 2.73 GHz, cycles/step)
   :hazards
   (:valu-to-salu 29.18
    :valu-to-salu-stall 24.0
    :valu-vcc-to-salu 27.10
    :valu-vcc-to-salu-stall 22.0
    :trans-to-valu 15.20
    :trans-to-valu-stall 10.0
    :salu-branch-untaken 11.43
    :salu-branch-taken 11.26
    :salu-to-valu 10.44
    :salu-to-valu-stall 5.0
    :exec-to-valu 9.45
    :exec-to-valu-stall 7.0
    :vgpr-4bank-conflict 2.93
    :vgpr-4bank-clean 2.52
    :valu-raw-d0 5.11
    :valu-raw-d1 3.13
    :valu-raw-d2 2.68
    :valu-raw-d3 2.47
    :s-delay-alu-1w-boost-overhead 1.26
    :s-delay-alu-midclk-before 14.30
    :s-delay-alu-midclk-after 8.37)
   ;; Multi-wave occupancy stall hiding (1..16 wave32 per WGP = 4 SIMDs, cycles/op per wave)
   :occupancy
   ((:valu  :waves (1 2 4 8 16) :cyc (4.1 4.0 3.8 3.5 5.6) :best-waves 8 :sat-waves 8)
    (:mul32 :waves (1 2 4 8 16) :cyc (7.0 6.9 6.7 9.7 17.0) :best-waves 4 :sat-waves 4)
    (:trans :waves (1 2 4 8 16) :cyc (6.6 6.6 6.3 9.2 16.6) :best-waves 4 :sat-waves 4)
    (:fp64  :waves (1 2 4 8 16) :cyc (32.5 32.5 32.5 64.0 127.6) :best-waves 4 :sat-waves 4))
   ;; Memory hierarchy, MTYPE & APU DRAM refresh characterization (1 wave32 @ ~1.80 GHz)
   :memory
   (:smem-kcache-cyc 49.2 :smem-kcache-ns 27.9
    :smem-l2-cyc 204.0 :smem-l2-ns 114.4
    :vmem-l0-default-cyc 110.4 :vmem-l0-default-ns 61.1
    :vmem-l0-nc-cyc 164.6 :vmem-l0-nc-ns 91.2
    :vmem-l0-cc-cyc 163.1 :vmem-l0-cc-ns 90.4
    :vmem-gl2-cyc 304.1 :vmem-gl2-ns 170.7
    :vmem-dram-vram-cyc 444.9 :vmem-dram-vram-ns 247.9
    :vmem-dram-gtt-cyc 627.0 :vmem-dram-gtt-ns 351.5
    :vmem-4x-l0-cyc 32.7 :vmem-4x-l0-ns 18.3
    :vmem-4x-dram-uc-cyc 172.0 :vmem-4x-dram-uc-ns 96.4
    :lds-clean-cyc 35.21 :lds-conflict-cyc 65.60
    :vram-dcn-stall-ns 14300 :vram-dcn-period-us 180.7
    :dram-trefi-ns 3900 :dram-trefi-measured-ns 3890
    :dram-trefi-fgr-ns 1950 :dram-trefi-fgr-measured-ns 1960
    :preferred-mtype :default)
   ;; Compute-ring PM4 packet, bubble-reducer, PKT3_DMA_DATA & doorbell latencies (ns / GB/s)
   :pm4
   (:nop-1dw-ns 16
    :cs-partial-flush-ns 100
    :acquire-gl0-gl1-ns 136
    :acquire-icache-gl0-gl1-ns 142
    :write-data-1dw-ns 234
    :acquire-gl2-clean-ns 251
    :acquire-gl2-dirty-ns 1270
    :acquire-all-ns 298
    :release-mem-eop-ts-ns 808
    :dispatch-naive-clean-ns 694
    :dispatch-naive-dirty-ns 3891
    :dispatch-shadow-gl0-ns 464
    :dispatch-shadow-csflush-ns 336
    :dispatch-shadow-nosync-ns 157
    :dispatch-mec-floor-ns 120
    :dma-copy-4k-ns 880
    :dma-fill-4k-ns 2180
    :dma-copy-64k-ns 1760
    :dma-copy-256k-gbps 114.8
    :dma-copy-1m-gbps 62.3
    :dma-fill-1m-gbps 63.7
    :doorbell-ack-ns 750
    :doorbell-shader-ack-ns 1100
    :doorbell-release-mem-hazard-ns 85000)
   ;; Linux amdgpu KMD submission decomposition & stride scaling (microseconds)
   :kmd
   (:syscall-seccomp-us 0.54
    :drm-ioctl-us 1.01
    :info-timestamp-us 3.65
    :cs-ioctl-0bo-us 5.55
    :cs-bo-chunk-setup-us 1.30
    :cs-per-bo-us 0.68
    :drm-sched-to-ib-us 12.63
    :gpu-ib-noop-us 3.29
    :eop-irq-wait-cs-us 18.43
    :gtt-spin-vis-us 0.40
    :warm-cs-wait-rtt-us 39.98
    :warm-cs-spin-rtt-us 20.90
    :cold-cs-ioctl-us 10.97
    :cold-gfxoff-wake-us 101.0
    :cold-cs-wait-rtt-us 140.60
    :gfx-ring-wait-rtt-us 31.94
    :compute-ring-wait-rtt-us 33.04
    :ib-batch-sweet-lo 256
    :ib-batch-sweet-hi 4096
    :ib-batch-l2-kib 82
    :ring1-credit-knee 32
    :ring1-credit-stall-us 114.6
    :ring4-stall-free-depth 256
    :prefer-vm-always-valid t)
   ;; GFX1103 hardware ISA & undocumented decoder audit facts
   :isa-facts
   (:null-src 124 :m0-src 125
    :hwreg-id-bits 5
    :hwreg-pc-lo 8 :hwreg-ib-sts 7 :hwreg-wave-id1 23 :hwreg-wave-id2 24
    :hwreg-fixed-id (28 #x603) :hwreg-shader-cycles 29 :hwreg-shader-cycles-bits 20
    :sendmsg-doorbell #x80 :sendmsg-realtime #x83 :sendmsg-noop-ids (#x86 #x88 #x89 #x8a #x8b #x8c #x8d #x8e #x8f)
    :vopd-opposite-parity-dst t
    :vopd-unlisted-opy-zeros t
    :vopd-unlisted-opx-noop t
    :single-issue-unlisted-traps t)
   ;; Ring scheduling, userspace ring traps, s_trap & MES per-queue ring reset (etaniv71 doc 07)
   :ring-trap
   (:ctx-alloc-free-us 2.38
    :ctx-switch-same-ring-us 0.0
    :ctx-switch-cross-ring-us 7.0
    :multi-ib-1-us 36.54
    :multi-ib-2-us 41.79
    :multi-ib-4-us 52.34
    :multi-ib-8-us 73.59
    :multi-ib-16-us 119.85
    :multi-ib-amortized-16-us 7.49
    :multi-ib-per-chunk-ioctl-us 0.60
    :multi-ib-per-chunk-gpu-us 5.20
    :gfx-ib2-write-us 3.34
    :gfx-ib2-shader-us 3.40
    :compute-chain1-shader-us 4.93
    :cond-exec-rearm-us 63.17
    :dual-ring-pingpong-us 1.93
    :compute-supports-ib2-chain0 nil
    :compute-supports-chain1 t
    :gfx-supports-ib2-chain0 t
    :gfx-ring-trapping-blocks-gfx t
    :compute-ring-trapping-isolated t
    :preempt-breaks-wait-reg-mem nil
    :s-trap-no-tba-cyc 9
    :tdr-watchdog-ms 2000
    :compute-reset-ms 68.5
    :gfx-reset-ms 47.1
    :vram-intact-on-reset t
    :compute-recovery-us 116.26
    :gfx-recovery-us 159.21)
   ;; IB-packet cached GL2 scatter/gather vs RDNA 3 gather shader (etaniv71 doc 08)
   :ib-scatter-gather
   (:compute-dma-sync1-us 274.56
    :compute-dma-sync0-us 274.72
    :compute-dma-per-pkt-floor-us 4.28
    :compute-dma-always-syncs t
    :gfx-dma-mem-sync1-us 86.44
    :gfx-dma-mem-sync0-us 23.24
    :gfx-dma-l2-lru-us 12.90
    :gfx-dma-l2-stream-us 13.71
    :gfx-dma-l2-noa-us 26.21
    :gfx-dma-l2-bypass-us 27.57
    :gfx-dma-l2-cold-us 18.11
    :compute-copy-wrc1-us 52.86
    :compute-copy-l2-wrc0-us 44.36
    :gfx-me-copy-l2-wrc0-us 17.03
    :gfx-pfp-copy-l2-synced-us 18.31
    :gfx-pfp-copy-l2-overlap-us 1.88
    :compute-write-wrc1-ns 350.7
    :compute-write-wrc0-ns 231.7
    :gfx-write-l2-wrc0-ns 52.0
    :gfx-ib2-lru-ns 949.9
    :gfx-ib2-bypass-ns 1103.0
    :copy-data-max-count 4
    :copy-data-max-bytes 16
    :copy-data-pfp-overlap-max-count 64
    :gfx-dma-l2-max-count 4
    :gfx-dma-l2-max-bytes 4096
    :shader-min-count 16)
   ;; Dynamic cache/uncached status switching & GL2 shielding for big-wave kernels (etaniv71 doc 09)
   :big-wave-cache
   (:l0-kib-per-cu 32
    :gl1-kib 256
    :gl2-kib 2048
    :va-op-replace-4k-us 5.8
    :va-op-replace-256k-us 7.3
    :va-op-replace-4m-us 16.1
    :va-op-replace-16m-us 16.6
    :va-op-replace-split-cs-penalty-us 140.0
    :dual-va-alias-supported t
    :dual-va-switch-ns 0
    :pte-default-glc0-cyc 92.0
    :pte-default-glc1-cyc 232.0
    :pte-uc-glc0-cyc 92.0
    :pte-uc-glc1-cyc 351.0
    :pte-noalloc-glc1-cyc 244.0
    :pte-wc-glc1-cyc 234.0
    :uc-bypasses-gl2-keeps-l0 t
    :noalloc-protects-gl2 nil
    :stream-fill-gbps 62.6
    :stream-copy-gbps 74.2
    :mixed-all-cached-us 1711.01
    :mixed-all-uncached-us 2854.34
    :mixed-glc1-us 1707.24
    :mixed-noalloc-us 1722.19
    :mixed-slc1-us 1081.82
    :mixed-dualva-uc-us 975.21
    :mixed-dualva-uc-speedup 1.75
    :mixed-slc1-speedup 1.58
    :prod-cons-1m-default-us 55.27
    :prod-cons-1m-dualva-us 80.11
    :prod-cons-1m-dualva-host-us 131.93
    :prod-cons-1m-vareplace-host-us 271.68)

   ;; etaniv71 f023744, doc 10. Each ranked row names the remedy and its
   ;; measurement. Ranges are endpoints, not interpolated samples.
   :must-avoid
   ((:mec-hang :chain-or-flush-write :tdr-ms 2050 :idle-eop-us 86
     :triggers (:unlisted-single-issue :mec-chain-zero :release-wait) :clock-src 9)
    (:cpu-wc-read :stage-wb-gtt :slowdown (214 429))
    (:tiny-submit :batch :dispatches (256 4096) :submit-us (36.5 140.6)
     :batched-us (0.12 3.4) :trap-us (1.1 4.9))
    (:sparse-store :coalesce :stride-us-gbps ((4 7.09 147.82) (16 87.33 12.01)
                                             (64 447.65 2.34) (128 473.42 2.21)))
    (:wave-underfill :multiple-of-32 :items 32768
     :local-us ((1 4490.29) (2 1886.62) (4 880.23) (8 427.89) (16 215.45) ((32 64 128 256) (105.5 108.3)))
     :groups-us (((1 13) 97.9) (24 165.6) (192 598.9) (193 657.7)))
    (:dirty-gl2 :gl0-gl1-inv :local-us (1.00 1.16)
     :kib-wb-inv-us ((0 1.28) (64 2.08) (256 5.89) (512 11.26) (1024 21.88) (2048 31.86) (4096 44.28)))
    (:atomic-hotspot :reduce-wave :atomics 262144 :one-us 209.64 :spread-us (53.2 58.5) :reduced-us (8.14 8.42))
    (:mec-scatter :gfx-or-shader :gfx-ratio 21.3 :shader-ratio (30 120))
    (:single-wave-lds :pack-waves :waves (4 8)
     :kib-us (((0 2) (20.4 20.6)) (4 28.3) (8 46.9) (16 85.6) (32 163.1) ((48 64) (317.2 319.2))))
    (:gfx-ring-trap :compute-ring :block-ms-min 15 :preempt nil)
    (:fp64 :prefer-fp32 :cycles (32.6 38.0) :base 2.5)
    (:lane-stride :coalesce :vram-above-mib 8
     :bytes-vram-gtt-us (((4 16) 20.2 20.2) (64 28.6) (128 48.2) (1024 111.8)
                         (4096 129.3 154.9) (65536 160.7 174.6))
     :pages4k-vram-gtt-us (((16 256) (11.9 22.8) (11.9 22.8)) (512 107.1 126.4) (8192 1161.2 2320.4)))
    (:valu-salu :keep-vector :cycles (27.1 29.2) :base 2.5)
    (:divergence :cndmask :split-us 728.90 :uniform-us 373.75 :select-us 202.18)
    (:serialized-load :batch-loads :mlp-us ((1 8.86) (2 5.17) (4 3.33) (8 2.52)))
    (:vgpr-pressure :limit-live :vgprs-waves-us
     (((16 64) 16 (20.5 20.8)) (80 12 22.64) (96 10 24.97) (128 8 28.29) (192 5 39.19) ((200 256) 4 (46.41 46.49))))
    (:lds-conflict :pad-row :pad-bytes 4 :cycles (35.2 65.6) :mul32-cycles 5.55 :shift-add-cycles 2.5)
    (:stream-thrash :dual-va :cached-us 1719 :uc-us 969 :slc-speedup 1.59)
    (:tcc-alias :pad-stride :pad-bytes 256 :kib-us-padded-us ((16 60.4 40.8) (64 56.1 37.8)))
    (:vcn-contention :separate-dram :copy-penalty-pct (19 24 52))
    (:submit-churn :reuse-mappings :per-bo-us 0.68 :nc-l0-pct 33 :unaligned-pct 27 :replace-us 150 :fence-us (3.5 4.9)))
   ;; 4 MiB: mapping, write/read GB/s, read us. 16 MiB: load/store offsets, us, GB/s.
   :cpu-transfer ((:gtt-wb (4.36 9.01) (15.77 31.33) (134 266))
                  (:gtt-uswc (6.10 8.29) (0.073 0.074) (56800 57300))
                  (:vram-bar (7.58 7.60) 0.073 (57500 57600)))
   :copy-b128 ((0 0 424.85 77.13) (4 0 444.60 73.70) (0 4 505.24 64.86)
               ((4 12) (4 12) (538.8 540.4) (60.6 60.8)))

   ;; Doc 11. Solo and simultaneous streams share one video ring. Invalid
   ;; early-abort decode (wrong PPS) is excluded from throughput.
   :vcn (:ip ((:gfx 11 1) (:compute 11 4) (:dma 6 1) (:unified 4 1) (:jpeg 4 1))
         :decode ((:h264 4096 4096) (:hevc 8192 4352) (:jpeg 16384 16384) (:vp9 8192 4352) (:av1 8192 4352))
         :encode ((:h264 4096 4096) (:hevc 8192 4352) (:av1 8192 4352))
         :h264 (:width 1920 :height 1080 :coded-height 1088 :qp 26 :pps-offset 0 :idr-bytes 38496
                :psnr-db 42.39 :solo-mhz 800 :encode-ms 2.52 :decode-ms 1.15 :encode-mbps 126.3
                :encode-kb 38 :boost-fps 499 :encode-w 14.8 :decode-w 14.9)
         :solo-fps (:encode 396.5 :decode 867.5) :shared-fps (:encode 409.2 :decode 410.2))
   ;; 2048 waves: MHz, W, enc/dec FPS, sustained/burst ALU us, 32 MiB copy us,
   ;; GB/s, LUT + stream us, one-wave submit p50/p99 us.
   :vcn-waves
   ((:idle   2588 14.0   0   0 6083.7 635.9 435.0 77.13  945.6 37.46 41.58)
    (:decode 2530 14.6   0 526 6256.3 646.0 538.1 62.36 1441.9 32.10 40.30)
    (:encode 2664 15.7 499   0 6024.0 620.5 519.6 64.58 1092.8 35.49 91.07)
    (:both   2680 16.8 408 411 5979.3 620.1 660.4 50.81 1295.9 36.06 51.52))

   ;; Doc 12. The probe denied ring syscalls (ENOSYS). These are DRM and
   ;; epoll measurements, not timings of io_uring. Min/p50/p99/marginal us.
   :drm (:samples 256 :clock-mhz 99.810 :sched-depth 2 :uring-errno 38 :uring-cmd nil
         :binary-extra-us (0.6 1.4) :timeline-extra-us (0.9 3.5)
         :primitives ((:cs 4.90 5.37 8.63 0) (:binary 5.64 6.80 9.89 1.43)
                      (:timeline 8.64 8.87 10.09 3.50) (:create-destroy 2.40 2.58 5.70)
                      (:reset 1.39 1.41 1.46) (:sync-file 4.83 4.89 5.48) (:eventfd 2.10 2.17 7.72)))
   ;; Rings, depth, wait, submit/total us per IB, kIB/s, GPU p50/p99 us when reported.
   :drm-strides
   ((1 1 :wait-cs 8.19 40.64 24.6) (1 1 :binary 8.72 40.69 24.6) (1 1 :timeline 9.03 43.62 22.9)
    (1 1 :sync-file 8.91 45.41 22.0) (1 1 :eventfd 9.27 46.65 21.4) (1 1 :spin 8.16 20.90 47.8)
    (1 16 :wait-cs 5.31 10.77 92.8 7.17 20.79) (1 16 :sync-file 5.10 10.96 91.2 7.17 20.78)
    (1 16 :eventfd 5.53 11.04 90.6 7.17 20.78)
    (1 64 :wait-cs 4.93 9.46 105.7 7.33 20.67) (1 64 :eventfd 5.66 8.82 113.4 9.66 20.02)
    (1 64 :spin 4.71 8.92 112.2 9.66 20.02)
    (4 1 :wait-cs 5.39 32.10 31.2) (4 1 :spin 5.40 15.73 63.6)
    (4 4 :wait-cs 5.25 9.30 107.5 3.61 7.05) (4 4 :binary 5.63 9.94 100.6 5.45 7.37)
    (4 4 :timeline 5.89 10.92 91.6 5.45 7.37) (4 4 :sync-file 5.64 12.85 77.8 5.45 7.61)
    (4 4 :eventfd 6.16 12.59 79.4 5.45 7.61)
    (4 16 :wait-cs 5.26 6.33 158.0 5.37 9.50) (4 32 :wait-cs 5.29 5.82 171.9 4.97 9.50)
    (4 64 :wait-cs 5.34 5.65 176.9 5.21 10.82) (4 64 :binary 5.97 6.23 160.6 6.05 9.54)
    (4 64 :timeline 6.25 6.53 153.0 6.13 13.75) (4 64 :deadline 6.32 6.86 145.7 6.13 13.75)
    (4 64 :sync-file 5.88 6.28 159.3 5.85 13.31) (4 64 :eventfd 6.19 6.49 154.1 6.05 14.95)
    (4 64 :spin 5.35 5.46 183.3 5.49 12.94))

   ;; Doc 13. Solo compute: MiB, GB/s, us, MHz, W. Video: frames, MiB,
   ;; decode/encode/both FPS. Each co-run window lasts 600 ms.
   :coop-solo (:gl2 (1 393.59 85.25 964 12.7) :dram (32 73.97 453.64 2700 15.9)
               :vram (1 6 694.6 526.2 824.0) :gtt (16 105 652.2 509.7 705.7))
   ;; Compute placement, video placement, stream, GB/s, FPS, compute/video
   ;; percent of placement-specific solo, aggregate percent, MHz and W.
   :coop
   ((:gl2  :vram :decode 456.32 935.4 115.9 134.7 250.6 1535 16.0)
    (:gl2  :vram :encode 440.14 586.3 111.8 111.4 223.2 1535 17.2)
    (:gl2  :vram :both   438.79 827.6 111.5 100.4 211.9 1468 18.0)
    (:dram :gtt  :decode  55.97 636.8  75.7  97.6 173.3 2700 21.3)
    (:dram :gtt  :encode  61.78 484.6  83.5  95.1 178.6 2700 20.7)
    (:dram :gtt  :both    54.53 680.5  73.7  96.4 170.1 2700 23.0)
    (:dram :vram :decode  52.19 812.3  70.6 116.9 187.5 2700 24.2)
    (:dram :vram :encode  60.56 499.1  81.9  94.8 176.7 2700 23.4)
    (:dram :vram :both    51.51 779.4  69.6  94.6 164.2 2700 24.4)
    (:gl2  :gtt  :decode 556.11 690.8 141.3 105.9 247.2 2168 22.9)
    (:gl2  :gtt  :encode 529.76 577.9 134.6 113.4 248.0 2010 21.7)
    (:gl2  :gtt  :both   550.40 714.1 139.8 101.2 241.0 2136 21.5))
   :gl2-probe-us-gbps ((:same-ib 2.40 654.1) (:cross-cs 20.32 77.4) (:evicted 20.12 78.2)
                       (:encode8 25.09 62.7) (:decode8 25.09 62.7))

   ;; Doc 14. GCR control, clean/dirty barrier us, following 1.5 MiB read
   ;; us and GB/s, residency. Bare dirty INV is never a recommended plan.
   :gcr
   ((:nop 0 0.64 2.16 4.37 360 :hot)
    (:gli #x0001 0.64 0.92 3.89 405 :hot) (:glk #x0080 0.56 0.96 3.85 409 :hot)
    (:glv #x0100 0.52 0.96 3.81 413 :hot) (:gl1 #x0200 0.48 0.88 3.85 409 :hot)
    (:local #x0380 0.52 0.88 3.81 413 :hot) (:wb #x8000 0.64 16.67 3.73 422 :clean-hot)
    (:inv #x4000 0.64 1.36 38.83 41 :hazard)
    (:discard (#x2000 #x6000) 0.64 1.04 20.12 78 :dropped)
    (:wb-inv #xc380 (0.64 0.68) (16.67 16.91) (20.32 20.76) (76 77) :evicted))
   :invalidation
   (:cross-cs-flags-us-gbps ((0 20.72 75.9) (#x08 20.76 75.8) (#x40 20.64 76.2))
    :passes8-us (:none 24.41 :wb 26.65 :local 31.42 :wb-inv 144.92)
    :range 2 :unit-bytes 256 :visible-kib (4 64 256 512) :range-us (0.64 6.57)
    :untouched-us (3.29 3.37) :untouched-gbps (467 479) :all-us 19.16 :all-gbps 82
    ;; 2 MiB dead scratch, 16 MiB stream: barrier, read, reported total us.
    :stream ((:none 0.48 218.54 219.02) (:wb-inv 19.28 194.09 213.33)
             (:discard 0.76 194.17 194.89) (:range-discard 2.24 194.29 196.53))
    ;; Use, serial plan and optional independent cross-ring alternative.
    :plans ((:gpu (:local :serial))
            (:publish-reuse (:wb :serial) (:wb :parallel-alu))
            (:publish-evict (:wb-inv :serial) (:wb-inv :parallel-alu))
            (:disjoint (:range-wb-inv :serial) (:range-wb-inv :parallel-hot-reader))
            (:dead-range (:range-discard :serial))
            (:dead-all (:discard :serial)))
    :wait-ge #x15 :flush-us 18.80 :alu-us 527.72
    ;; Serial baseline followed by measured alternatives in us.
    :alu (:serial 546.68 :parallel-wb 519.99 :parallel-wb-inv 508.33)
    :double-buffer (:serial 1061.98 :serial-range 999.18 :parallel-range 893.22 :parallel-wb 844.28)
    :hot-reader (:serial 28.69 :parallel-all 43.20 :parallel-range 12.66)))
  :rows
  (;; ---- VOPD dual-issue VALU (2 ops/inst -> ~0.46x cost per op, 2.16x-2.24x speedup) ----
   (:v_dual_fmac_f32     (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_fmaak_f32    (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_fmamk_f32    (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_mul_f32      (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_add_f32      (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_sub_f32      (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_subrev_f32   (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_mul_dx9_zero_f32 (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_mov_b32      (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_cndmask_b32  (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_max_f32      (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_min_f32      (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_dot2acc_f32_f16 (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_add_nc_u32   (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_sub_nc_u32   (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_and_b32      (:x 1.15 0.46 nil nil :vopd))
   (:v_dual_lshlrev_b32  (:x 1.15 0.46 nil nil :vopd))
   ;; ---- Full-rate SALU (1.91 cyc 4-way, 3.33 cyc dep -> 0.76) ----
   (:s_add_u32           (:x 3.33 0.76 nil nil :salu))
   (:s_sub_u32           (:x 3.33 0.76 nil nil :salu))
   (:s_add_i32           (:x 3.33 0.76 nil nil :salu))
   (:s_sub_i32           (:x 3.33 0.76 nil nil :salu))
   (:s_addc_u32          (:x 3.33 0.76 nil nil :salu))
   (:s_subb_u32          (:x 3.33 0.76 nil nil :salu))
   (:s_min_i32           (:x 3.33 0.76 nil nil :salu))
   (:s_min_u32           (:x 3.33 0.76 nil nil :salu))
   (:s_max_i32           (:x 3.33 0.76 nil nil :salu))
   (:s_max_u32           (:x 3.33 0.76 nil nil :salu))
   (:s_cselect_b32       (:x 3.33 0.76 nil nil :salu))
   (:s_and_b32           (:x 3.33 0.76 nil nil :salu))
   (:s_or_b32            (:x 3.33 0.76 nil nil :salu))
   (:s_xor_b32           (:x 3.33 0.76 nil nil :salu))
   (:s_andn2_b32         (:x 3.33 0.76 nil nil :salu))
   (:s_orn2_b32          (:x 3.33 0.76 nil nil :salu))
   (:s_nand_b32          (:x 3.33 0.76 nil nil :salu))
   (:s_nor_b32           (:x 3.33 0.76 nil nil :salu))
   (:s_xnor_b32          (:x 3.33 0.76 nil nil :salu))
   (:s_lshl_b32          (:x 3.33 0.76 nil nil :salu))
   (:s_lshr_b32          (:x 3.33 0.76 nil nil :salu))
   (:s_ashr_i32          (:x 3.33 0.76 nil nil :salu))
   (:s_bfm_b32           (:x 3.33 0.76 nil nil :salu))
   (:s_bfe_u32           (:x 3.33 0.76 nil nil :salu))
   (:s_pack_ll_b32_b16   (:x 3.33 0.76 nil nil :salu))
   (:s_pack_lh_b32_b16   (:x 3.33 0.76 nil nil :salu))
   (:s_pack_hh_b32_b16   (:x 3.33 0.76 nil nil :salu))
   (:s_mov_b32           (:x 3.33 0.76 nil nil :salu))
   (:s_not_b32           (:x 3.33 0.76 nil nil :salu))
   (:s_sext_i32_i8       (:x 3.33 0.76 nil nil :salu))
   (:s_sext_i32_i16      (:x 3.33 0.76 nil nil :salu))
   (:s_abs_i32           (:x 3.33 0.76 nil nil :salu))
   (:s_getreg_b32        (:x 3.33 0.76 nil nil :salu))
   (:s_delay_alu         (:x 1.26 0.50 nil nil :salu))
   (:s_trap              (:x 9.00 3.60 nil nil :salu))
   ;; ---- Multi-cycle scalar multiply (3.53 cyc 4-way, 4.29 cyc dep -> 1.41) ----
   (:s_mul_i32           (:x 4.29 1.41 nil nil :smul))
   (:s_mul_hi_u32        (:x 4.29 1.41 nil nil :smul))
   (:s_mul_hi_i32        (:x 4.29 1.41 nil nil :smul))
   ;; ---- Scalar control flow (11.26-11.43 cyc -> 4.50; 4.5x slower than v_cndmask_b32) ----
   (:s_branch            (:x 11.26 4.50 nil nil :branch))
   (:s_cbranch_scc0      (:x 11.43 4.50 nil nil :branch))
   (:s_cbranch_scc1      (:x 11.43 4.50 nil nil :branch))
   (:s_cbranch_vccz      (:x 11.43 4.50 nil nil :branch))
   (:s_cbranch_vccnz     (:x 11.43 4.50 nil nil :branch))
   (:s_cbranch_execz     (:x 11.43 4.50 nil nil :branch))
   (:s_cbranch_execnz    (:x 11.43 4.50 nil nil :branch))
   ;; ---- Full-rate VALU baseline & emulation accelerators (2.42-2.61 cyc 4-way, 5.11-5.35 cyc dep -> 1.00) ----
   (:v_add_nc_u32        (:x 5.11 1.00 nil nil :iadd))
   (:v_sub_nc_u32        (:x 5.11 1.00 nil nil :iadd))
   (:v_subrev_nc_u32     (:x 5.11 1.00 nil nil :iadd))
   (:v_add_co_ci_u32     (:x 5.11 1.00 nil nil :iadd))
   (:v_sub_co_ci_u32     (:x 5.11 1.00 nil nil :iadd))
   (:v_subrev_co_ci_u32  (:x 5.11 1.00 nil nil :iadd))
   (:v_add_co_u32        (:x 5.11 1.00 nil nil :iadd))
   (:v_sub_co_u32        (:x 5.11 1.00 nil nil :iadd))
   (:v_lshl_add_u32      (:x 5.11 1.00 nil nil :shift))
   (:v_add_lshl_u32      (:x 5.11 1.00 nil nil :shift))
   (:v_lshlrev_b32       (:x 5.11 1.00 nil nil :shift))
   (:v_lshrrev_b32       (:x 5.11 1.00 nil nil :shift))
   (:v_ashrrev_i32       (:x 5.11 1.00 nil nil :shift))
   (:v_and_b32           (:x 5.11 1.00 nil nil :logic))
   (:v_or_b32            (:x 5.11 1.00 nil nil :logic))
   (:v_xor_b32           (:x 5.11 1.00 nil nil :logic))
   (:v_xnor_b32          (:x 5.11 1.00 nil nil :logic))
   (:v_and_or_b32        (:x 5.11 1.00 nil nil :logic))
   (:v_or3_b32           (:x 5.11 1.00 nil nil :logic))
   (:v_mov_b32           (:x 5.11 1.00 nil nil :logic))
   (:v_not_b32           (:x 5.11 1.00 nil nil :logic))
   (:v_min_i32           (:x 5.11 1.00 nil nil :minmax))
   (:v_max_i32           (:x 5.11 1.00 nil nil :minmax))
   (:v_min_u32           (:x 5.11 1.00 nil nil :minmax))
   (:v_max_u32           (:x 5.11 1.00 nil nil :minmax))
   (:v_cndmask_b32       (:x 5.11 1.00 nil nil :select))
   (:v_cmp_lt_u32        (:x 5.11 1.00 nil nil :cmp))
   (:v_cmp_eq_u32        (:x 5.11 1.00 nil nil :cmp))
   (:v_cmp_lt_i32        (:x 5.11 1.00 nil nil :cmp))
   (:v_cmp_eq_i32        (:x 5.11 1.00 nil nil :cmp))
   (:v_cmp_lt_f32        (:x 5.11 1.00 nil nil :cmp))
   (:v_cmp_eq_f32        (:x 5.11 1.00 nil nil :cmp))
   (:v_add_f32           (:x 5.35 1.00 nil nil :fadd))
   (:v_sub_f32           (:x 5.35 1.00 nil nil :fadd))
   (:v_mul_f32           (:x 5.35 1.00 nil nil :fmul))
   (:v_fma_f32           (:x 5.35 1.00 nil nil :fmul))
   (:v_fmac_f32          (:x 5.35 1.00 nil nil :fmul))
   (:v_mul_u32_u24       (:x 5.35 1.00 nil nil :fmul))
   (:v_mul_hi_u32_u24    (:x 5.35 1.00 nil nil :fmul))
   (:v_mul_i32_i24       (:x 5.35 1.00 nil nil :fmul))
   (:v_mul_hi_i32_i24    (:x 5.35 1.00 nil nil :fmul))
   (:v_mad_u32_u24       (:x 5.35 1.00 nil nil :fmul))
   (:v_mad_i32_i24       (:x 5.35 1.00 nil nil :fmul))
   (:v_perm_b32          (:x 5.11 1.00 nil nil :accel))
   (:v_bfe_u32           (:x 5.11 1.00 nil nil :accel))
   (:v_bfe_i32           (:x 5.11 1.00 nil nil :accel))
   (:v_sad_u32           (:x 5.11 1.00 nil nil :accel))
   (:v_add_nc_u32_dpp    (:x 5.11 1.00 nil nil :dpp))
   ;; ---- Packed 2x FP16 full-rate (2.63-2.64 cyc for 2 ops -> 0.52/op, 1.05/inst) ----
   (:v_pk_fma_f16        (:x 5.35 1.05 nil nil :f16pk))
   (:v_pk_add_f16        (:x 5.35 1.05 nil nil :f16pk))
   (:v_pk_mul_f16        (:x 5.35 1.05 nil nil :f16pk))
   (:v_dot2_f32_f16      (:x 5.35 1.05 nil nil :fdot2))
   ;; ---- Cross-lane wave shuffle (3.40 cyc -> 1.35; 10.4x faster than clean LDS) ----
   (:v_permlane16_b32    (:x 3.40 1.35 nil nil :shuffle))
   (:v_permlanex16_b32   (:x 3.40 1.35 nil nil :shuffle))
   ;; ---- Quarter-rate SFU / TRANS (5.20 cyc 4-way, 10.07 cyc dep -> 2.10; saturates at 4w/WGP) ----
   (:v_rcp_f32           (:x 10.07 2.10 nil nil :ftrans))
   (:v_rsq_f32           (:x 10.07 2.10 nil nil :ftrans))
   (:v_sqrt_f32          (:x 10.07 2.10 nil nil :fsqrt))
   (:v_exp_f32           (:x 10.07 2.10 nil nil :ftrans))
   (:v_log_f32           (:x 10.07 2.10 nil nil :ftrans))
   (:v_sin_f32           (:x 10.07 2.10 nil nil :ftrans))
   (:v_cos_f32           (:x 10.07 2.10 nil nil :ftrans))
   ;; ---- Quarter-rate INT32 multiply (5.55 cyc 4-way, 8.25 cyc dep -> 2.25; same 1/4-rate pipe as TRANS!) ----
   (:v_mul_lo_u32        (:x 8.25 2.25 nil nil :imul))
   (:v_mul_hi_u32        (:x 8.25 2.25 nil nil :imul))
   (:v_mul_hi_i32        (:x 8.25 2.25 nil nil :imul))
   (:v_mad_u64_u32       (:x 8.25 2.25 nil nil :imul))
   (:v_mad_i64_i32       (:x 8.25 2.25 nil nil :imul))
   ;; ---- Cross-pipe VALU->SALU drain (#1 hidden killer: 29.18 cyc -> 11.20) ----
   (:v_readfirstlane_b32 (:x 29.18 11.20 nil nil :crosspipe))
   (:v_readlane_b32      (:x 29.18 11.20 nil nil :crosspipe))
   ;; ---- 1/32-rate FP64 (32.6-38.0 cyc -> 13.10; linear contention past 4w/WGP) ----
   (:v_add_f64           (:x 38.02 13.10 nil nil :f64))
   (:v_mul_f64           (:x 38.02 13.10 nil nil :f64))
   (:v_fma_f64           (:x 38.02 13.10 nil nil :f64))
   ;; ---- WMMA matrix core (34.04 cyc for 4096 FMAs = 120.3 FMAs/cyc/wave -> 13.60/inst) ----
   (:v_wmma_f32_16x16x16_f16  (:x 34.04 13.60 nil nil :wmma))
   (:v_wmma_f16_16x16x16_f16  (:x 34.04 13.60 nil nil :wmma))
   (:v_wmma_bf16_16x16x16_bf16 (:x 34.04 13.60 nil nil :wmma))
   (:v_wmma_i32_16x16x16_iu8  (:x 34.04 13.60 nil nil :wmma))
   ;; ---- LDS shared memory (35.21 cyc clean -> 14.10; 65.60 cyc 32-way conflict -> 26.20) ----
   (:ds_load_b32         (:x 35.21 14.10 nil nil :lds))
   (:ds_store_b32        (:x 35.21 14.10 nil nil :lds))
   (:ds_load_b64         (:x 35.21 14.10 nil nil :lds))
   (:ds_store_b64        (:x 35.21 14.10 nil nil :lds))
   (:ds_bpermute_b32     (:x 35.21 14.10 nil nil :lds))
   ;; ---- SMEM scalar memory (49.2 cyc K$ hit -> 20.0; 204.0 cyc L2 -> 82.0) ----
   (:s_load_b32          (:x 49.20 20.00 nil nil :smem))
   (:s_load_b64          (:x 49.20 20.00 nil nil :smem))
   (:s_load_b128         (:x 49.20 20.00 nil nil :smem))
   (:s_load_b256         (:x 49.20 20.00 nil nil :smem))
   (:s_sendmsg_rtn_b64   (:x 49.20 20.00 nil nil :smem))
   ;; ---- VMEM global/flat memory (110.4 cyc L0 MTYPE_DEFAULT -> 44.0; GL2 304 cyc -> 122.0; DRAM 445-627 -> 200.0) ----
   (:global_load_b32     (:x 110.40 44.00 nil nil :vmem))
   (:global_load_b64     (:x 110.40 44.00 nil nil :vmem))
   (:global_load_b128    (:x 110.40 44.00 nil nil :vmem))
   (:global_store_b32    (:x 110.40 44.00 nil nil :vmem))
   (:global_store_b64    (:x 110.40 44.00 nil nil :vmem))
   (:global_store_b128   (:x 110.40 44.00 nil nil :vmem))
   (:flat_load_b32       (:x 110.40 44.00 nil nil :vmem))
   (:flat_store_b32      (:x 110.40 44.00 nil nil :vmem))))
