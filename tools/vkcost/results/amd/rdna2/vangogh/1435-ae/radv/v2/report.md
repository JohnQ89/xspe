# AMD Custom GPU 0932 (RADV VANGOGH, Steam Deck) — `vkcost` v2

Five full runs of `tools/vkcost` (`--seed 1` to `5`, case set 2, fingerprint
`6ff8ed89c8539916`) joined by `aggregate.py` into `reference/`. The numbers of
`reference/` are the Vulkan command rows of the `vangogh` cost model
(`src/isa/spirv/cost/amd/rdna2/vangogh.lisp`, through `tools/costgen/costgen.c`).

## Machine

| | |
|---|---|
| GPU | AMD Custom GPU 0932 (RADV VANGOGH, gfx10.3 / RDNA2, integrated, 8 CUs, PCI `0000:04:00.0`, `1002:1435:ae`), Vulkan 1.4.350 |
| Driver | radv Mesa 26.2.0-devel (`git-71934456bd`, `driverVersion 0x06801063`, `VkDriverId 3`) |
| OS, CPU | Linux 7.3.9-valve1-1-neptune-73-gfffd8382c37b x86_64, AMD Custom APU 0932 (Zen 2, 4 cores / 8 threads) |
| Measured (UTC) | `2026-12-20T12:15:20Z` to `2026-12-20T13:51:08Z` (5 runs, ~825 s each) |
| Clocks during the runs (amdgpu sysfs sampler, 250 ms, 15713 samples with GPU >= 50% busy of 16523 total) | SCLK median 1600 MHz (p5 1040, mean 1479, max 1600; per-run means 1479, 1472, 1479, 1484, 1481 MHz); MCLK median 800 MHz (400 to 800 MHz) |
| Temperature, power | edge median 56 C (36 to 69 C); power median 9.8 W (p5 4.5 W, max 18.1 W) |
| Timestamps | `timestampPeriod` 10 ns, `timestampComputeAndGraphics` 1 |
| Extensions | `synchronization2`, `dynamicRendering`, `extendedDynamicState` 1 and 2 (core 1.3), `VK_EXT_extended_dynamic_state3`, `VK_EXT_descriptor_buffer` (UBO 16 B, alignment 4), `VK_KHR_push_descriptor`. `device.txt` lists all 239. |

## What stands out (`reference/`)

* **Case set 2 (`pair dispatch+barrier`, medium compute shader + compute-to-compute barrier, N=4096):**
  * 1 group of 64: 1114.8 ns GPU (301.5 ns CPU record)
  * 16 groups of 64: 1119.6 ns GPU (299.8 ns CPU record)
  * 64 groups of 64: 1423.0 ns GPU (306.4 ns CPU record)
  * 1024 groups of 64: 7813.1 ns GPU (321.7 ns CPU record)
* **Submit and round-trip waits (CPU):**
  * `vkQueueSubmit` empty: 22806.1 ns (1 command buffer), 45186.1 ns (8), 259893.8 ns (64).
  * Submit+wait round trips: 60.9 us (`vkWaitForFences`, 60926.8 ns), 69.6 us (`vkWaitSemaphores`, 69620.4 ns), 69.2 us (`vkQueueWaitIdle`, 69214.5 ns).
* **Draws and dispatches:**
  * `vkCmdDraw` 3 vertices, 1 px (trivial, alone, N=4096): 35.8 ns GPU (66.8 ns CPU record).
  * `vkCmdDispatch` trivial (N=4096): 31.5 ns GPU (64.4 ns CPU record) for 1 group of 64, 222.2 ns for 64 groups, 3010.9 ns for 1024 groups, 46454.7 ns for 16384 groups.
* **Copies and barriers (unified LPDDR5 APU):**
  * `vkCmdCopyBuffer` 4 MiB: 96.7 us GPU (96662.3 ns, `src device-local`, N=1024) vs 96.6 us GPU (96633.1 ns, `src host-visible`, N=1024) — unified memory makes host-visible and device-local copies identical.
  * `vkCmdCopyBuffer` 64 MiB: 1.55 ms GPU (1547510.3 ns, `src device-local`, N=64) vs 1.55 ms GPU (1547434.4 ns, `src host-visible`, N=64).
  * `image 1024 rgba8 undefined->color-attachment (discard)` costs 1750.2 ns (sync1) / 1749.6 ns (sync2); `image 1024 rgba8 color-attachment<->shader-read` merges to 0.3 ns (sync1 and sync2).
* `reference/` holds `device.txt`, `vkcost.csv` (6675 rows), `fits.csv` (508 coefficients in 384 groups), `fits.md`, `prices.csv` (403 cases), `summary.md`, and `clocks-seed1.csv` through `clocks-seed5.csv`.

## Companion host measurements

* **`tests/hostisa/platprobe.c`** (5 runs -> `src/hostisa/platform/unix-vangogh.lisp`): `helper-handoff` median 11240 ns (p99 42112 ns), `mux-wait` median 94216 ns (p99 114507 ns), `kernel-wait` median 4272 ns.
* **`tools/ctil/tests/poolbench.c`** (8 threads -> `src/core/cost/pool.lisp`, `"ZNVER2" :threads 8`): clock 2.529 cycles/ns, `make` 422505 ns (1068327 cyc), `start` 14843 ns (37531 cyc), `item` 14.10 ns (35.7 cyc), `call` 1.71 ns (4.3 cyc).
