<!-- SPDX-License-Identifier: GPL-3.0-or-later -->

# Archived execution plan: Phases 0, 1, and 1.5

Back to [docs/plan.md](../plan.md) (active Phase 3 roadmap, [#3385](https://github.com/scarletnx/xspe/issues/3385)) and [docs/todo.md](../todo.md). Historical tracking issue: [#2098](https://github.com/scarletnx/xspe/issues/2098).

This document archives the completed Phases 0, 1, and 1.5 execution plan that landed on `main`. Remaining Track 2 carryover items and the four unautomated subsystems are now tracked in [docs/plan.md](../plan.md).

## Phase 0: Green `main` Gate and Wrap-Up (Complete)

Phase 0 completed (`#2266`, `#2300` restoring `nx` machine lowering, `#2305`, and `#2342` merged).

| Owner | Scope | Outcome |
|---|---|---|
| Aogo | `#2085`–`#2087`, `#2300`, `#2305`, `#2342` | Complete |
| GidoNeon | `#2090`, `#2092`–`#2094`, `#2266`, `#2274` merged; `#2095` closed | Complete |
| Phee | `#2009`, `#2019`, `#2020` closed; `#2291`, `2ffa2ce8b` merged; `#2238` replaced by `#2347` | Complete |
| Qwen 4 | `#2280`, `#2283`, `#2284`, `#2286`, `#2289`, `#2301`, `#2341`, `#2349`, `#2355`, `#2356` merged | Complete / Phase 2 |

## Phase 1: Core Goals 1, 2, and 3 (Complete on `main`)

| Track | Label | Owner | Landed Milestones | Status |
|---|---|---|---|---|
| Track 1 — Macro Solver Passes | `track-1` | Aogo | RTTI, pattern analysis, ABI/calling conventions, C/C++ reconstruction, proved macro rewrites (`#2302`, `#2307`, `#2311`, `#2313`, `#2314`, `#2330`, `#2346` merged) | Complete |
| Track 2 — Microarch Tiling & Solver | `track-2` | Phee / Aogo / GidoNeon | Dynamic vectors `2(a)`/`2(a')` (`#2295`, `#2327`), A64 → x86-64 auto-pair **830/835** proved (`99.4%` overall / `100.0%` computational, 2,016 variants, 0 trivial-only, 2 partial `:f16` sub-variants, 5 expected `(:EFFECT RAISE)` traps), zero-file `a64a64` auto pair (`#2768`), all 7 legacy CI allowlists (`LEGACY_PAIRING_FILES`, `LEGACY_HOST_EMITTING_FILES`, `REC_LEGACY_HOST_LAYERS`, `LEGACY_GPU_PAIR_FILES`, `LEGACY_BACKEND_FILES`, `LEGACY_CMAKE_BRANCHES`, `LEGACY_FRAME_LOOP_FILES`) + `getenv-left.txt` permanently locked at **0** (`#2481` `ppca64`, `#2586` `spua64`, `#2739` `vux86`, `#2781` `spvxl`+`spvxlf` closing `#2578`, `rdpvd`, `veca64`), `core2 -> znver5` vector 125/125 & 0 dearer (`#2713`, `#2724`) | Complete (carryover items moved to Track B in [docs/plan.md](../plan.md)) |
| Track 3 — Abstract GFX/Audio/Input & Path Solver | `track-3` | GidoNeon | Host graphics/audio/input/wait path derivation by latency/cost, Win32 `framewait`/DXGI wiring, `present_texbc_native` ([gpu.md](../todo/gpu.md#dynamic-builds)); `#2268`, `#2272`, `#2273`, `#2294`, `#2296`, `#2299`, `#2312`, `#2316`, `#2324`, `#2331` merged | Complete |

### A64 → x86-64 Automatic Pair Summary (830 / 835 Proved)

| # | Category | Landed on `main` | Remaining |
|---|---|---|---|
| 1 | Floating point: lane maps, class predicates, saturating `fcvt-to-int`, `fmin`/`fmax`, `:rna`, estimates, narrowing/widening `fcvt` | `#2339`, `#2340`, `#2334`, `7920424cc`, `#2733`, `16808fc42` | 2 partial `sz=0` `:f16` FPSR sub-variants (`fcvtl-advsimd`, `fcvtn-advsimd`) -> Track B5 |
| 2 | Small fields as lane index/loop bound, N ordered stores, SHA | `#2351`, `9084860fd`, `16808fc42` | 0 (done) |
| 3 | Saturating integer SIMD + FPSR.QC, exclusive monitor, vector shifts/narrowing/64-bit SIMD | `#2317`, `#2350`, `#2353`, `0f55e77c5`, `5ffbae61d` | 0 (done) |
| 4 | Shift by register, prover limits, bitfields/logical imms, crypto/CRC, GF(2), byte lookups | `#2332`/`#2335`, `#2333`, `#2338`, `#2352`, `#2323`, `#2278`, `16808fc42` | 5 expected `(:EFFECT RAISE)` traps (`brk`, `hlt`, `svc`, `sysl`, `udf-perm-undef`) |

## Phase 1.5: Dynamic Multi-Silicon `ctil` Dispatch and SAT/Kernel Offload (Complete on `main`)

Tracking issues: [#2381](https://github.com/scarletnx/xspe/issues/2381), [#2497](https://github.com/scarletnx/xspe/issues/2497). Architecture docs: [docs/ctil.md](../ctil.md) and [docs/multigpu.md](../multigpu.md).

| Stage / Stream | Scope | Outcome |
|---|---|---|
| Device discovery, calibration & Vulkan launch | Runtime discovery, calibration & pricing; dispatcher + Vulkan launch with parity & CPU rollback (`#2483`, `#2492`, `#2500`) | On `main` |
| PR 1A (CPU stream) | Per-instance `src/isel/satcore.lisp` handles (`#2384`) + Win32 `pool.c` thread pool parity (`#2396`) | On `main` |
| PR 1B | Packed AIG pre-SAT filter | Dropped (subsumed by `#2497`) |
| Automatic loop/reduction recognition & shared `core:grv` | `recog.inc` dependence/reduction recognition + auto-recognised `MTCG-RUN` (`#2622`), shared `src/core/grv*.lisp` (`#2613`), solver-derived `grvpeep.lisp` (`#2618`) | On `main` |
| Dynamic `passplan`, hybrid models & elastic STOKE | Runtime `ctil_passplan_pick`, hybrid `voodoo`/`tpu`+CPU models, effort-budgeted elastic STOKE (`#2605`, `#2625`, `fe98e3942`) | On `main` |
| VRAM residency, slice-N & cover-batch offload | `DEVICE_LOCAL` VRAM, persistent staging, slice-N transfers, epoch-resident RO VRAM pools, cover-batch frontier offload (`#2608`, `#2628`, `#2653`) | On `main` |
| Multi-backend raw GPU compute | Declarative 5-target `kernplan` (`vk`, `amdgpu`, `d3dkmt_nv`, `adreno`, `i915`), retiring interim `grvkern` (`#2497`, `#2653`, `#2668`, `#2671`, `#2675`) | On `main` |
| Live stream & concurrency planners | `core:stream-exec` on RSX FIFO (`#2779`) & nvgpu GPFIFO (`#2785`); `core:concplan` on `sched`, `hostisa`, `lv2`, `horizon` (`#2782`) | On `main` |
| PR 4 (Docs sync & CI allowlist hard-lock) | All 7 `LEGACY_*` allowlists + `getenv-left.txt` permanently locked at 0 (`#2683`) | On `main` |

Maintainer rulings established in Phase 1.5 remain permanently binding in Phase 3: solver-driven target selection (`src/isa/` bidirectional, `core:grv` in `src/core/`), automatic loop recognition without manual pragmas, unedited cost measurements, elastic STOKE chain budgeting (pinned to 8 only in golden tests via `isel_stokepin`), committed machine-independent generated files, zero new `getenv` reads, and byte-identical output across any backend/device/worker count.

## Phase 2: Console Semantics and Amberlith Verification (Ongoing)

Console guest semantics and Amberlith LLE/MLE/HLE verification continue in parallel with Phase 3 under `[Phase 2]` PR prefixes.
