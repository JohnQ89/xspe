# Vulkan command prices on the RX 7800 XT with RADV (NAVI32, 2026-12-20)

Measured with `tools/vkcost` of xspe (`run.sh`; its README.md gives the method). These are the first vkcost numbers
for a discrete RDNA3 card. The cost model `navi32` (`src/isa/spirv/cost/amd/rdna3/navi32.lisp`) takes them alongside
the empirically measured RDNA3 shader rows of `phoenix`. `fits.csv` gives each command as `cost = A + B1*C1 + ...`
with standard errors, and `prices.csv` gives the price of each case.

## Machine

| | |
|---|---|
| GPU | AMD Radeon RX 7800 XT (RADV NAVI32, gfx1101, RDNA3, 60 CUs), vendorID 0x1002, deviceID 0x747e, revision 0xc8, discrete, PCI 0000:0d:00.0, Vulkan 1.4.363 |
| Driver | radv Mesa 26.3.1 (driverVersion 0x06803001), driver-id radv |
| OS | Linux 7.2.15-tkg-eevdf-gentoo-llvm22-x86_64_v3 x86_64 (Gentoo) |
| vkcost | version 4, case set 2 (fingerprint 6ff8ed89c8539916) |
| Timestamps | timestampPeriod 10 ns |

## Which run is which

| folder | runs | conditions | used for |
|---|---|---|---|
| `reference/` | 5 (`--seed 1` to `5`), 02:28 to 03:01 UTC, about 390 s each | dedicated measurement runs, validation off | the `navi32` model |

No `clocks-seedN.csv` sampler files were bundled with this submission; run-to-run spreads (`p5..p95` in `summary.md`)
stay tight across all 5 seeds.

## Main results

GPU time per command at the largest N, the median of the 5 runs.

* **A submit and its wait take about 37 us of the CPU**: `vkWaitForFences` 36.6 us (36.3 to 40.7),
  `vkWaitSemaphores` 38.1 us, `vkQueueWaitIdle` 37.0 us. Empty `vkQueueSubmit` takes 11.6 us for 1 command buffer
  and 56.8 us for 64; `vkQueueSubmit2` takes 10.6 us for 1 and 56.2 us for 64.
* **RADV merges barriers that come one after another.** At N=4096, each `vkCmdPipelineBarrier` and
  `vkCmdPipelineBarrier2` costs 0.1 to 0.3 ns for images, buffers and memory (alone at N=1, 280 to 1120 ns). An
  undefined-to-color-attachment discard costs 728 to 729 ns.
* **Events cost what barriers do not.** A set+wait costs 1430 ns (sync2) and 1457 ns (sync1); set+wait+reset costs
  1558 ns; a set or reset alone costs 266 to 281 ns.
* **A draw of 3 vertices into 1 pixel costs 5.4 to 8.5 ns** on the GPU (baseline alone 5.9 ns, recorded in 23 ns). A
  dispatch of 1 group of 64 costs 11 ns (trivial/medium) to 13 ns (heavy); 16384 groups take 8.5 us (trivial/medium)
  and 119.9 us (heavy).
* **Copies show L2/Infinity Cache vs VRAM/PCIe tiers.** A 4 MiB device-local buffer copy takes 6.5 us (~645 GB/s,
  cache-resident), while 64 MiB device-local takes 244.2 us (~275 GB/s) and 64 MiB host-visible takes 2.88 ms
  (~23.3 GB/s over PCIe). A 64 MiB device-local buffer-to-image copy takes 392.2 us.
* **Clears and passes.** `vkCmdClearColorImage` of rgba8 1024x1024 takes 4.6 us (4096x4096: 72.0 us; rgba32f
  1024x1024: 17.5 us). A load/store dynamic render pass with 1 rgba8 1024x1024 attachment takes 110 ns (4 attachments:
  280 ns); clear/store takes 2.05 us (1 attachment) to 7.72 us (4 attachments).
