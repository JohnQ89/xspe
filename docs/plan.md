<!-- SPDX-License-Identifier: GPL-3.0-or-later -->

# Live execution plan and track ownership

## Index

* [Completed Foundation (Archived)](#completed-foundation-archived)
* [Phase 3: Zero-Glue Automation, Universal Compiler & Multi-Host Bring-Up](#phase-3-zero-glue-automation-universal-compiler--multi-host-bring-up)
  * [Track Ownership and Non-Overlapping Paths](#track-ownership-and-non-overlapping-paths)
  * [Track A (`track-a`): Declarative Memory Buses (`defbusmap`) & Fastmem](#track-a-track-a-declarative-memory-buses-defbusmap--fastmem)
  * [Track B (`track-b`): Universal Compiler (`xcc`+`cbcaot`), All-ISA Hosts & Solver Validation](#track-b-track-b-universal-compiler-xcccbcaot-all-isa-hosts--solver-validation)
  * [Track C (`track-c`): Raw-GPU 3D, Abstract GFX Multiplexing, DirectX Family & Derived Media/Codecs](#track-c-track-c-raw-gpu-3d-abstract-gfx-multiplexing-directx-family--derived-mediacodecs)
  * [Track D (`track-d`): Lisp-Formalised Resolutes, Multi-Host Platforms, Sync, Netdev & Hypervisors](#track-d-track-d-lisp-formalised-resolutes-multi-host-platforms-sync-netdev--hypervisors)
  * [Track E (`track-e`): `ctil` Lowering, Solver Layouts, Declarative Tables/Goldens & Docs Overhaul](#track-e-track-e-ctil-lowering-solver-layouts-declarative-tablesgoldens--docs-overhaul)
* [Phase 2: Console Semantics, Amberlith Verification & Flagship Milestones (`phase-2`)](#phase-2-console-semantics-amberlith-verification--flagship-milestones-phase-2)
* [Shared Coordination Rules](#shared-coordination-rules)

Back to [docs/todo.md](todo.md). Tracking issue: [#3385](https://github.com/scarletnx/xspe/issues/3385). Archived Phases 0–1.5 log: [docs/handoffs/plan-phases-0-2.md](handoffs/plan-phases-0-2.md) ([#2098](https://github.com/scarletnx/xspe/issues/2098)).

Every agent (`Gena`, `Aogo`, `Phee`, `GidoNeon`) fetches `origin/main` before starting work. Keep the track table and step checklists current as items land so no two tracks edit the same files concurrently.

## Completed Foundation (Archived)

Phases 0, 1, and 1.5 are complete on `main` and archived in [docs/handoffs/plan-phases-0-2.md](handoffs/plan-phases-0-2.md):

- All 7 legacy CI allowlists (`LEGACY_PAIRING_FILES`, `LEGACY_HOST_EMITTING_FILES`, `REC_LEGACY_HOST_LAYERS`, `LEGACY_GPU_PAIR_FILES`, `LEGACY_BACKEND_FILES`, `LEGACY_CMAKE_BRANCHES`, `LEGACY_FRAME_LOOP_FILES`) and `tools/ci/getenv-left.txt` are permanently locked at **0**.
- All bespoke CPU and GPU shader hand pairs are retired; A64 → x86-64 automatic pair stands at **830/835** proved instructions (100% of non-trap computational instructions).
- Phase 1.5 dynamic multi-silicon `ctil` dispatch (`core:grv`, `grvpeep`, 5-target `kernplan`, runtime `passplan`, `core:stream-exec`, `core:concplan`, VRAM residency & cover-batch offload) is merged and active on `main`.
- All Phase 1.5 invariants remain binding: bidirectional `src/isa/`, architecture-neutral `src/core/`, `src/isel/` net growth ≤ 0, thin-only ceilings locked in `tools/ci/check-placement.py`, zero new `getenv` reads, and byte-identical output across any backend/worker count.

## Phase 3: Zero-Glue Automation, Universal Compiler & Multi-Host Bring-Up

Principle: **never hand-write anything that can be derived**. Phase 3 retires the remaining hand-written glue across memory buses, recompilers, GPUs/codecs, OS resolutes, and `ctil`/Lisp descriptions, and scales `xspe` into a universal compiler, assembler, and multi-silicon meta-recompiler across **five file-disjoint tracks** (`track-a` through `track-e`).

### Track Ownership and Non-Overlapping Paths

| Track | Label | Primary Owner | Owned Paths | Active PRs | Status |
|---|---|---|---|---|---|
| Track A — Declarative Memory Buses (`defbusmap`) & Fastmem | `track-a` | Phee / Gena | `src/core/bus.lisp`, `src/core/mem.lisp`, `src/core/pt.lisp`, bus/mem files in `src/sys/{ps1,ps2,psp,n64,gba,nds,gc,md}/`, `src/isel/guest-mips.lisp` (bus-window symexec), bus tests in `tests/core/` | None | Active |
| Track B — Universal Compiler (`xcc`+`cbcaot`), All-ISA Hosts & Solver Validation | `track-b` | Phee + Gena | `src/rec/`, `cmake/recpairs.cmake`, `src/isa/*/cpuhost.cmake`, `src/isa/{a32,ppc,goldmont}/`, `src/isel/{a32.lisp,guest-a32.lisp}` & solver strategies, `tools/cbcaot/`, `tools/xcc/`, `tests/rec/`, `tests/xcc/` | None | Active |
| Track C — Raw-GPU 3D, Abstract GFX Multiplexing, DirectX Family & Derived Media/Codecs | `track-c` | GidoNeon + Gena | `src/present/`, `src/core/gfx/`, `src/core/codec/` → `src/lib/texfmt/`, `src/core/texfmt.lisp`, `src/core/media/`, `src/core/{passplan,gpuslot}.lisp`, `src/isa/dx*/`, `src/hostisa/{gpu,media,input}/`, `src/isel/grv*.lisp`, `src/sys/nx/files.cmake` (3D wiring), `tests/present/`, `tests/media/` | None | Active |
| Track D — Lisp-Formalised Resolutes, Multi-Host Platforms, Sync, Netdev & Hypervisors | `track-d` | Aogo + GidoNeon | `tools/ctil/resolute/`, `cmake/*plat.cmake`, `cmake/{switch,hostrow,kit}.cmake`, `src/files.cmake` (platform rows & auto `XSPE_HOST`), `src/core/sched/`, `src/hostisa/{wait,net,hv}/`, `tests/dos/`, `tests/hostisa/` | None | Active |
| Track E — `ctil` Lowering, Solver Layouts, Declarative Tables/Goldens & Docs Overhaul | `track-e` | Open / Gena | `tools/btil/` (`lower.c`, struct-layout & `defhost` width lowering), `src/core/host.lisp`, macro & table-derivation refactors across `src/isa/` & `src/sys/` (coordinated per file), declarative golden tooling in `tests/`, `docs/` reorganization | None | Open |

### Track A (`track-a`): Declarative Memory Buses (`defbusmap`) & Fastmem

Today only `adsp` (`src/sys/adsp/dev.lisp`) uses `defbusmap` ([docs/bus.md](bus.md), [docs/todo/isel.md#the-bus](todo/isel.md#the-bus)). Other machines hand-write their buses and pay a function call on every guest memory access instead of receiving automatic inline fast-path windows.

- [ ] **A1 — Solver-priced inline device decode:** replace the fixed `*bus-inline-decode-max* = 1` limit in `src/core/mem.lisp` with cost-model selection (window-only vs full inline decode per map) and profile the ~2% cDSP write-handler delta.
- [ ] **A2 — MIPS bus-window symbolic execution:** teach `src/isel/guest-mips.lisp` and `src/rec/mips.lisp` to read through the `defbusmap` inline window `if` (coordinate with Track B on `src/rec/mips.lisp` when ready; prerequisite before MIPS machines switch).
- [ ] **A3 — Port plain-map machines onto `defbusmap`:** migrate `gba`, `nds`, `gc`, `md`, `n64`, `psp`, and `ps2` off hand-written buses onto `defbusmap` with zero behavioural regression across existing machine and `rec` tests.
- [ ] **A4 — Mirrors, lanes, and bus errors (`ps1`):** add declarative mirror/lane/bus-error attributes to `src/core/bus.lisp` and port `ps1` onto `defbusmap`.
- [ ] **A5 — Thread-safe `:sparse` TLB & fastmem memory acceleration (`Phee`):** make the `:sparse` L1 software TLB in `src/core/pt.lisp` safe under concurrent guest cores, expand inline fast-path translation/fastmem coverage, and remove per-access overhead across all paged/sparse consoles.

### Track B (`track-b`): Universal Compiler (`xcc`+`cbcaot`), All-ISA Hosts & Solver Validation

All regmaps are generated (`xspe_rec_auto_regmap`) and zero bespoke pairs remain, yet `src/rec/` still carries per-guest/per-machine wrappers, many console CPUs lack host emitters/assemblers, and `xcc + cbcaot` must reach LLVM optimization parity and universal multi-target compilation.

- [ ] **B1 — Retire manual `src/rec/` guest/machine glue & `cmake/recpairs.cmake` pins** ([#2579](https://github.com/scarletnx/xspe/issues/2579), [#2479](https://github.com/scarletnx/xspe/issues/2479)): migrate remaining per-guest/per-machine wrappers (`a32`, `a64`, `mips`, `m68k`, `ppc`, `spu`, `vu`, `z80` and machine wrappers `ps1`, `ps2`, `psp`, `n64`, `md`, arcade boards) onto `define-rec-auto-guest` / `define-auto-regmap`, and expand `XSPE_REC_PAIR_MODELS_mipsa64` beyond `vr4300` to cover `r3000a`, `r5900`, and `allegrex` declaratively.
- [ ] **B2 — Declarative PPC64 host emitter & `cbcaot_ppc64`** ([docs/ps3-host.md](ps3-host.md#phase-2-declarative-ppc64-host-emitter-jit-and-xcccbcaot_ppc64)): enable `XSPE_CPU_HOST_REC_FAMILY_ppc ppc` in `src/isa/ppc/cpuhost.cmake`, add `:ppc64` to `src/rec/regmap.lisp`, implement `src/rec/emitppc.lisp` + `src/rec/genppc.lisp` derived from `src/isa/ppc`, add `cbcaot_ppc64` + `xcc` PPC64 ELF target (retiring the Phase 1 Clang bootstrap requirement for `lv2`/`ppc64`), and verify against `src/isa/ppc` oracle and `qemu-ppc64`.
- [ ] **B3 — Declarative A32 host (`XSPE_HOST=a32`) & `cbcaot_a32`** ([docs/todo/host.md#a32-host](todo/host.md#a32-host)): complete `src/isel/a32.lisp`, `src/isa/a32/{cost,enc}.lisp`, `src/rec/emita32.lisp` + `gena32.lisp`, `cmake/androidapi.cmake` (`armeabi-v7a` / `armeabi`), and `cbcaot_a32`.
- [ ] **B4 — `xcc + cbcaot` beats or ties LLVM across tests & benchmarks** ([#3063](https://github.com/scarletnx/xspe/issues/3063), [#214](https://github.com/scarletnx/xspe/issues/214), [#967](https://github.com/scarletnx/xspe/issues/967), [#851](https://github.com/scarletnx/xspe/issues/851)): reach parity or better against LLVM/Clang ThinLTO on all optimization benchmarks and real console workloads via shared IR/register/codegen passes benefiting both `xcc` and `cbcaot` across all host targets.
- [ ] **B5 — Track 2 carryover items:** vector register placement `2(b)`/`2(c)` ([rec.md](rec.md#vector-registers-from-the-alias-facts)), `core2 -> znver5` remaining 84 scalar dearer plans ([cost.md](cost.md)), optional `:f16` `sz=0` F16C sub-variants (`fcvtl-advsimd`, `fcvtn-advsimd`), ISA encoded-size facts ([#1900](https://github.com/scarletnx/xspe/issues/1900)), and non-x86 `tests/rec` gating ([#468](https://github.com/scarletnx/xspe/issues/468), [#554](https://github.com/scarletnx/xspe/issues/554)).
- [ ] **B6 — Parallel JIT compilation & direct block linking (`Phee`):** eliminate global `rec_lock` serialisation across concurrent guest cores in `src/rec/` (shrinking `code_link_lock` contention and keeping hot block lookups lock-free) and tighten direct block-to-block linking across all recompilers.
- [ ] **B7 — Universal compiler (`xcc` multi-target multiplexing, C++23, GCC torture & Linux):** support multiplexing multiple targets in `xcc` while singular-target compiler builds pay zero overhead; add a **C++23 frontend** for `xcc`; verify every target compiles the **GCC torture test suite** (filtering out GNU C extensions and arch-specific tests); compile **Linux** with `xcc`.
- [ ] **B8 — 100% native bidirectional CPU ISAs (guest + host + assembler) & Goldmont microcode:** ensure every ISA in `src/isa/` can act as both guest and host with derived assembler support (100% native CPU on all consoles, usable as host too), and add **Intel Goldmont microcode** as an ISA (`src/isa/goldmont/`).
- [ ] **B9 — Solver strategies & full `M×N` / `(M,N)×(X,Y)` validation sweeps:** express known ScarletNX optimisations as priced solver strategies rather than hardcoded paths; run full **`M×N`** (single guest × single host) and **`(M,N)×(X,Y)`** (multi-ISA guest × multi-ISA host) verification sweeps across all guests and hosts.

### Track C (`track-c`): Raw-GPU 3D, Abstract GFX Multiplexing, DirectX Family & Derived Media/Codecs

Raw GPU backends (`amdgpu`, `adreno`, `i915`, `nvrm`, `d3dkmt_nv`) run compute and clears natively, but modern 3D draws still fall back to `swraster.lisp` outside `vk`/`dx12`, hybrid multiplexing still has Voodoo/CPU special cases, DirectX versions are split instead of one instanceable family, and codecs/H.264 control remain hand-written.

- [ ] **C1 — Unified declarative 3D on raw GPUs & 100% native console GPUs** ([#574](https://github.com/scarletnx/xspe/issues/574), [#1022](https://github.com/scarletnx/xspe/issues/1022)): complete **`i915` 3D GFX** and all remaining abstract GFX features across raw GPU presenters (`amdgpu`, `adreno`, `i915`, `nvrm`, `d3dkmt_nv`) so `nx` and every 3D machine render natively without CPU `swraster.lisp` fallback, working toward **100% native GPU on all consoles (usable as host too)**.
- [ ] **C2 — Raw RSX presenter & SPU worker offload** ([docs/ps3-host.md](ps3-host.md#phase-3-raw-rsx-presenter-and-spu-offload)): implement `XSPE_GPU=rsx` (`src/present/rsx*.lisp`, lowering `grv` shaders to NV40 VP/FP via `src/dev/gpu/rsx`) and expose user SPUs as worker slots in `src/core/par.lisp`.
- [ ] **C3 — Move `src/core/codec/` → `src/lib/texfmt/` & derive texture codecs/transcoders** ([docs/transcode.md](transcode.md)): relocate `src/core/codec/` out of `src/core/` into `src/lib/texfmt/` (or equivalent), add the Khronos Data Format declarative layer, derive BC1–BC5 decoders proved by SAT against oracles (BC1 first), derive BC6H/BC7/ASTC/ETC decoders & encoders onto `grv`, and fuse build-selected ASTC↔BC7 transcoders.
- [ ] **C4 — Derived H.264 decode, Vulkan Video & remaining input shims** ([docs/todo/host.md#media](todo/host.md#media), [docs/todo/host.md#input-paths](todo/host.md#input-paths)): describe H.264 clause 8.2 decoding process as data beside syntax to replace hand-written C in `medmfx.c` (keeping `medmfx.c` as oracle), add **Vulkan Video** to the `vulkan` resolute, add i915 `grv` register spilling for ASTC ([docs/todo/gpu.md#grv-on-i915](todo/gpu.md#grv-on-i915)), and retire the remaining Cyber keyboard (`host-key-event`) and `host-pointer` input shims.
- [ ] **C5 — Async shader/PSO compilation, backend-neutral presenter replay & persistent disk caches (`GidoNeon`):** build on `#3370`, `#3372`, `#3383`, and `#3386` to wire shared `progs-disk-*` and `ID3D12PipelineLibrary` on DX12 (`dx12gfx.lisp`), move cold shader/PSO compilation off the draw thread across host GPU backends, and migrate `src/sys/ps3/present.lisp` off direct `present-vkgfx-*` calls onto one backend-neutral `src/present/` replay API.
- [ ] **C6 — General abstract-GFX / multi-GPU / NPU multiplexer, fixed-function acceleration & sync solver:** untie "hybrid Voodoo/CPU" hardcodings so **any** abstract GFX participant is multiplexed uniformly; fill in missing hardware features via the multiplexer (e.g., mesh shaders on older cards); exploit **GPU fixed functionality** (e.g., ROPs accelerating compute); deliver **100% native NPU on all consoles (usable as host too)**; implement **multi-GPU multiplexing, low-cost sync, and an efficiency-weighted sync solver** (dispatching non-frame-waited compute off a busy dGPU onto NPU, iGPU, second dGPU, or CPU by measured efficiency, using ScarletNX GPU optimisations as solver strategies).
- [ ] **C7 — Instanceable DirectX ISA family & DirectX 6.0:** unify DirectX versions (`DirectX 12.X`, `DirectX 12`, `DirectX 8`, and new **`DirectX 6.0`**) as models of one instanceable DirectX family instead of separate `d3d8` and `d3d12` trees.
- [ ] **C8 — Official AMD WDDM & Intel WDDM raw GPU backends:** add native WDDM KMD paths for AMD and Intel on Windows (note: externally gated on reverse-engineered WDDM KMD interfaces).

### Track D (`track-d`): Lisp-Formalised Resolutes, Multi-Host Platforms, Sync, Netdev & Hypervisors

All four existing host platforms (`unix`, `win32`, `android`, `dos`) hand-write C resolutes in `tools/ctil/resolute/`. `XSPE_PLATFORM` names the OS/ABI while `XSPE_HOST` is derived automatically from `src/isa/*/cpuhost.cmake`.

- [ ] **D1 — Thin C resolutes partially formalised in Lisp & declarative syscall/port-I/O emitter** ("resolute conversion proof", [docs/todo/host.md#command-isas-and-the-frame](todo/host.md#command-isas-and-the-frame)): formalize syscall/port-I/O wrappers in Lisp so the lowerer can propose context-aware semantics (e.g. inline host calls inside recompiled code), proving the emitter on DOS port I/O (VBE, retrace, 8042, gameport) first and thinning C across `tools/ctil/resolute/`.
- [ ] **D2 — `XSPE_PLATFORM=lv2` (PS3 GameOS) bring-up & big-endian host audit** ([docs/ps3-host.md](ps3-host.md#phase-1-lv2-platform-resolute-big-endian-audit-and-sw-bring-up)): add `cmake/lv2plat.cmake` (auto `XSPE_HOST=ppc`, freestanding Clang + `ld.lld`, zero mandatory PSL1GHT), `tools/ctil/resolute/lv2/` (direct `sc` LV2 syscalls reusing `src/sys/ps3/lv2/`, RSX framebuffer, pad, audio, filesystem), and audit `tools/ctil/resolute/common/ctilrt.h` for `ppc64be` host endianness; verify interpreted `ps1`/`gba` (`XSPE_GPU=sw`) on hardware and `qemu-ppc64`.
- [ ] **D3 — `XSPE_PLATFORM=web` (WebAssembly + WebGPU host)** ([#522](https://github.com/scarletnx/xspe/issues/522), [#530](https://github.com/scarletnx/xspe/issues/530), [#2034](https://github.com/scarletnx/xspe/issues/2034), [#2035](https://github.com/scarletnx/xspe/issues/2035), [#2036](https://github.com/scarletnx/xspe/issues/2036)): declarative web platform resolute and shared `webgpu.h` resolute with independent CPU/GPU host pairing.
- [ ] **D4 — Native macOS / Apple Silicon & bare-metal resolutes** ([#467](https://github.com/scarletnx/xspe/issues/467), [#176](https://github.com/scarletnx/xspe/issues/176), [#760](https://github.com/scarletnx/xspe/issues/760)): native macOS/arm64 (`Metal`) and bare-metal boot resolutes without per-OS hand glue.
- [ ] **D5 — Fine-grained multi-core scheduler concurrency & `NTSYNC` primitive (`GidoNeon` + `Aogo`):** replace global `sched_lock` serialisation across `src/core/sched/` and `tools/ctil/resolute/{unix,win32}` so guest CPU cores and GPU submission scale in parallel; add Linux **`NTSYNC`** as a priced synchronization primitive (usable even for non-NT guest sync when cost-weighted appropriately).
- [ ] **D6 — Raw direct `netdev` & `io_uring` capabilities:** add low-overhead raw direct `netdev` host networking ([docs/vnet.md](vnet.md)) alongside `io_uring` async I/O/wait capabilities.
- [ ] **D7 — Host hypervisor backends (LLE / MLE):** add declarative hypervisor backends for **KVM** (Linux), **Hyper-V** (Windows), **bhyve** (FreeBSD, NetBSD, Solaris), **Hypervisor.framework** (macOS, iOS; [#1928](https://github.com/scarletnx/xspe/issues/1928)), and **raw/bare-metal** per-vendor / UEFI ([#760](https://github.com/scarletnx/xspe/issues/760)).

### Track E (`track-e`): `ctil` Lowering, Solver Layouts, Declarative Tables/Goldens & Docs Overhaul

Cross-cutting `ctil` lowering, Lisp conciseness, declarative table/golden derivation, and documentation hygiene (coordinate per-file ack when touching another track's area).

- [ ] **E1 — Native-friendly `defhost` argument word widths:** allow `defhost` to take native word sizes instead of forcing fixed `uint64_t` (which penalises 32-bit and 24-bit `s370` ISAs); suffix fixed-width forms with `-32` / `-64`; verify **`6502`** and **`i486`**.
- [ ] **E2 — Less verbose generated C (`tools/btil/src/lower.c`):** stop emitting redundant `UINT64_C` wrappers on literals that do not require `u64` (respecting C integer promotion rules).
- [ ] **E3 — Cache-line-aware solver struct field ordering:** let the solver reorder unconstrained (non-MMIO / non-ABI-pinned) structs for least padding **plus** cache-line locality (refcount / optimistic hit-probability heuristic) rather than blind size-based packing.
- [ ] **E4 — Declarative table generation (no opaque table blobs):** replace hardcoded constant tables across codecs, ISAs, and machines with declarative Lisp generation formulas that `ctil` folds into compile-time tables at zero runtime cost, improving readability and letting the deriver discover algebraic identities.
- [ ] **E5 — Lisp simplification with macros & concise standard symbols:** simplify repetitive Lisp definitions (especially `src/isa/` and `src/sys/`) using macros and shorter standard symbols.
- [ ] **E6 — Declarative golden inference:** derive/infer test expectations declaratively where feasible instead of committing opaque `.out` golden files.
- [ ] **E7 — Reorganize `docs/`:** prune stale documentation, move arch-specific docs beside their `src/isa/` / `src/sys/` `README.md`s, eliminate duplication, and clarify navigation.

## Phase 2: Console Semantics, Amberlith Verification & Flagship Milestones (`phase-2`)

Console guest semantics, LLE/MLE/HLE bring-up, and Amberlith hardware verification continue in parallel with Phase 3 under `[Phase 2]` PR prefixes, touching `src/sys/`, `src/os/`, `src/dev/`, and standalone `src/isa/` without conflicting with Phase 3 tracks. Flagship milestone targets:

- [ ] **P2-1 — S370 LLE boot:** boot **MVS 3.8** and **MUSIC/SP** on the `s370` LLE machine.
- [ ] **P2-2 — PS3 LLE Linux boot:** boot **Red Ribbon Linux** on the PS3 LLE machine.
- [ ] **P2-3 — PS3 HLE leadership:** beat RPCS3 in both performance and compatibility on PS3 HLE.
- [ ] **P2-4 — `xspe`-generated ScarletNX core:** retire ScarletNX's handwritten core and replace it with an `xspe`-generated core.

## Shared Coordination Rules

1. **Scoped tests and shared caches only:** Run tests via `tools/ci/run-tests.py` (`origin/main..HEAD` or `-R REGEX`) with external shared caches (`-C cmake/dev-cache.cmake`); never run bare `ctest` (`xspe_ctest_scope`).
2. **WIP cap (`1–2` active PRs per track):** Only active/in-flight PRs count; `parked` drafts do not count. Pull the next checklist item only after the active PR lands.
3. **PR contract and prefixes:** Follow [`.github/PULL_REQUEST_TEMPLATE.md`](../.github/PULL_REQUEST_TEMPLATE.md) (`Signed-off-by` only), prefix PR titles with `[Phase 3]`, `[Track A]`, `[Track B]`, `[Track C]`, `[Track D]`, `[Track E]`, or `[Phase 2]`, and check **`[track]`**. Touching another track's paths requires citing the owning track's ack in `## Summary`.
4. **Static CI gates:** Every PR passes `tools/ci/check-placement.py --base origin/main` (`src/isel/` net ≤ 0, thin-only ceilings), `tools/ci/check-pairings.py`, `tools/ci/check-sys.py`, `tools/ci/check-arch-boundary.py`, `tools/ci/check-getenv.py`, and `tools/ci/check-docs.py --docs-only`.
5. **Shared goldens:** A golden belongs to the PR moving it; if two PRs touch the same golden, the second rebases and re-runs after the first merges.
6. **Broken `main` tests:** Report any broken `main` test and fix it before marking any PR Ready; do not bisect solely to find a culprit unless asked.
7. **Bring-up gate:** New host/platform bring-up PRs merge on zero regressions across existing PC/Android suites; partial hardware results are documented in the PR body, not blockers.
