# Vulkan command prices on the RX 6700 XT (NAVI22, case set 2, 2026-12-20)

Measured with `tools/vkcost` (version 4, case set 2, fingerprint `6ff8ed89c8539916`) on
the AMD Radeon RX 6700 XT (`RADV NAVI22`, gfx10.3 / RDNA2, PCI `0000:03:00.0`,
`1002:73df:c5`), five shuffled runs (`--seed 1` to `--seed 5`) joined by `aggregate.py`
into `reference/`. The numbers of `reference/` are now the Vulkan rows of the `navi22`
cost model (`src/isa/spirv/cost/amd/rdna2/navi22.lisp`, through `tools/costgen/costgen.c`).

## Machine

| | |
|---|---|
| GPU | AMD Radeon RX 6700 XT (RADV NAVI22, gfx10.3 / RDNA2, discrete, PCI `0000:03:00.0`, `1002:73df:c5`), Vulkan 1.4.354 |
| Driver | radv Mesa 26.2.6 (`driverVersion 0x06802006`, `VkDriverId 3`) |
| OS, CPU | Linux 6.18.60-gentoo-dist-bin x86_64, AMD Ryzen 5 7500F 6-Core Processor |
| Measured (UTC) | `2026-12-20T12:45:27Z` to `2026-12-20T13:20:57Z` (first and fifth run start; durations 548, 541, 512, 528, 524 s; finished `13:29:41Z`) |
| Clocks during the runs (amdgpu sysfs sampler, 250 ms, 9348 samples with GPU >= 50% busy of 9897 valid samples; 3 idle-boundary samples split on `pp_dpm_sclk` reporting two `*` lines at 0 MHz) | SCLK median 2620 MHz (p5 1725, mean 2518, max 2620; per-run means 2487, 2507, 2544, 2522, 2530 MHz); MCLK 96 MHz (46.0%), 1000 MHz (36.5%), 456 MHz (12.3%), 675 MHz (5.1%) |
| Temperature, power (GPU >= 50% busy) | edge median 55 C (39 to 64 C, max 64 C overall); power median 100 W (p5 45 W, max 187 W overall) |
| Timestamps | `timestampPeriod` 10 ns, `timestampComputeAndGraphics` 1 |
| Extensions | `synchronization2`, `dynamicRendering`, `extendedDynamicState` 1 and 2 (core 1.3), `VK_EXT_extended_dynamic_state3`, `VK_EXT_descriptor_buffer` (UBO 16 B, alignment 4), `VK_KHR_push_descriptor`. `device.txt` lists all 245. |

The clocks were not locked. Each run held the GPU exclusively through the machine lock;
no game, emulator, build, or other GPU workload ran alongside the measurements.

## What stands out (`reference/`)

* **Case set 2 (`pair dispatch+barrier`, medium compute shader + compute-to-compute barrier, N=4096):**
  * 1 group of 64: 669.2 ns GPU (91.5 ns CPU record)
  * 16 groups of 64: 701.1 ns GPU (91.6 ns CPU record)
  * 64 groups of 64: 643.6 ns GPU (91.6 ns CPU record)
  * 1024 groups of 64: 1434.2 ns GPU (91.7 ns CPU record)
* **Submit and round-trip waits (CPU):**
  * `vkQueueSubmit` empty: 13523.1 ns (1 command buffer), 16152.2 ns (8), 82743.5 ns (64).
  * Submit+wait round trips: 62.4 us (`vkWaitForFences`, 62419.5 ns), 65.3 us (`vkWaitSemaphores`, 65258.8 ns), 62.9 us (`vkQueueWaitIdle`, 62937.3 ns).
* **Draws and dispatches:**
  * `vkCmdDraw` 3 vertices, 1 px (trivial, blend off, depth off, N=4096): 22.9 ns GPU (32.1 ns CPU record).
  * `vkCmdDraw` 1048575 vertices, half the 1024x1024 target: 201.6 us GPU (201604.9 ns, trivial, N=1024) and 435.1 us GPU (435061.3 ns, heavy, N=256).
  * `vkCmdDispatch` trivial (N=4096): 14.8 ns GPU (27.5 ns CPU record) for 1 group of 64, 156.6 ns for 64 groups, 603.4 ns for 1024 groups, 9501.7 ns for 16384 groups.
* **Copies and barriers:**
  * `vkCmdCopyBuffer` 4 MiB: 8.5 us GPU (8543.0 ns, `src device-local`, N=4096) vs 145.2 us GPU (145162.0 ns, `src host-visible`, N=1024).
  * `vkCmdCopyBuffer` 64 MiB: 405.9 us GPU (405870.5 ns, `src device-local`, N=256) vs 2.29 ms GPU (2294147.8 ns, `src host-visible`, N=64).
  * `image 1024 rgba8 undefined->color-attachment (discard)` costs 1125.3 ns (sync1) / 1223.4 ns (sync2); `image 1024 rgba8 color-attachment<->shader-read` merges to 0.8 ns (sync1) / 0.3 ns (sync2).
* `reference/` holds `device.txt`, `vkcost.csv` (6950 rows), `fits.csv` (508
  coefficients in 384 groups), `fits.md`, `prices.csv` (403 cases), `summary.md`, and
  `clocks-seed1.csv` through `clocks-seed5.csv`.

## Earlier partial study (`dispatch-barrier/`)

`dispatch-barrier/`: five runs of `tools/vkcost --only ispatch` (`--seed 1` to `5`), 2026-12-05 08:56 to 08:57
(UTC-3), the GPU alone, built from #261's branch: case set 1 and its case "pair dispatch+barrier", which is case set
2 once #261 records it (fingerprint 6ff8ed89c8539916). The machine is `../v1/report.md`'s.

A dispatch of the medium compute shader followed by a
compute-to-compute barrier, against the same dispatch left to overlap the next:

| groups of 64 | dispatch alone | dispatch + barrier |
|---|---|---|
| 1 | 8.6 ns | 482 ns |
| 16 | (no case) | 544 ns |
| 64 | 50 ns | 562 ns |
| 1024 | 611 ns | 1.41 us |

Kept alongside `reference/` for comparison; the `navi22` model now takes `reference/`.
