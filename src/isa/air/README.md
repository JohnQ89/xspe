# src/isa/air: Apple Metal IR (AIR 2.9) GPU Shader ISA

This directory describes binary Apple Metal IR (LLVM bitcode target
`air64_v29-apple-macosx27.2.0` wrapped in an `MTLB` v1.2.9 metallib
container) as a bidirectional GPU shader ISA (`ISA.AIR`), mirroring
`src/isa/spirv/` in `src/core/shade.lisp` and `src/core/float.lisp`.

## Architecture

- `package.lisp`, `files.cmake`: `ISA.AIR` package and build load order.
- `schema.lisp`: LLVM bitcode block IDs (`MODULE`, `TYPE`, `PARAMATTR`,
  `PARAMATTR_GROUP`, `CONSTANTS`, `FUNCTION`, `METADATA`, `STRTAB`,
  `IDENTIFICATION`), record codes, fast-math flags, `icmp`/`fcmp`
  predicates, address spaces (`0` thread, `1` device, `2` constant, `3`
  threadgroup), `MTLB` header and tag layout, and `air.*` metadata keys
  (`[AIRSPEC]`, `[LLVMBC]`).
- `sem.lisp`: `defair` specification macro, scalar and vector type
  normalization (`i1`, `i8`..`i64`, `u8`..`u64`, `f16`, `f32`, `f64`,
  `float4`/`v4f32`, `int4`/`v4i32`, `uint4`/`v4u32`, `bool4`/`v4bool`),
  `vmap`/`fmap` lane-0-MSB layout matching `src/core/shade.lisp`, and
  float environments (`*air-strict-fenv*`, `*air-fast-fenv*`).
- `int.lisp`, `flt.lisp`, `intr.lisp`: `defair` behavioral semantics for
  integer/bitwise arithmetic, IEEE 754 float ops and intrinsics, texture
  sampling (`sample`, `read`, `gather`, shadow compare, `lod`, `bias`,
  `gradient`), quad/SIMD derivatives (`air.dfdx`, `air.dfdy`), and
  barriers (`air.wg.barrier`, `air.simdgroup.barrier`).
- `emit.lisp`, `mtlb.lisp`: static-Lisp LLVM bitcode bitstream writer,
  `0x0B17C0DE` bitcode wrapper, SHA-256 over the wrapped module, and
  `MTLB` v1.2.9 container builder (with 16-byte module alignment required
  by Apple's `metal-readobj` and `MTLDevice.newLibraryWithData:error:`).
- `shade.lisp`: static-Lisp realisation of `src/core/shade.lisp`
  (`shade-stage`, `shade-iface`, vertex `air.invariant` position,
  fragment `[[color(n)]]` programmable blending via `air.render_target`
  and `air.compile.framebuffer_fetch_enable`, compute kernels, argument
  table bindings, and structured control flow).
- `cost/generic.lisp`, `cost/apple-m5.lisp`, `cost.lisp`: `:role :gpu`
  cost models (`air-generic-gpu`, `air-apple-m5`) and `air-op-cost`.

## Strict IEEE 754 Precision Contract

Strict mode (`*air-strict-fenv*`, default) matches Metal 4 compiled with
`-fno-fast-math -ffp-contract=off` (`[AIRSPEC]`, measured on Apple M5
`applegpu_g17g` under macOS `27.2.1`):

- Every floating-point instruction carries `FMF = 0` (no `nnan`, `ninf`,
  `nsz`, `arcp`, `contract`, `afn`, or `reassoc`).
- Function attributes set `"no-builtins"` and `"no-trapping-math"="true"`,
  and `!air.compile_options` emits `!"air.compile.fast_math_disable"` and
  `!"air.compile.denorms_disable"`.
- `f32` preserves NaNs, infinities, signed zeros (`-0.0`), and
  uncontracted `(a * b) + c`. Single-precision (`f32`) subnormals flush
  to zero (`:denorm :flush`) on Apple GPU hardware even if
  `air.compile.denorms_disable` is omitted, whereas half-precision
  (`f16`) subnormals are preserved (`:denorm-f16 :preserve`).
- `*air-fenv*` also supports `:denorm :preserve` (full IEEE 754 `f32`
  subnormals matching `src/core/float.lisp`) and `*air-fast-fenv*`
  (`:nan :fast`) for bidirectional matching.

## Direction

The AIR bitcode emitter (`emit.lisp`, `shade.lisp`) and its type and metadata
tables are written by hand today, as SPIR-V's builder is. Folding the encoding
into the AIR description and the solver is direction, not done: the builder is
a fold candidate.

## Validation (`tests/isa/air/`)

- `air_sem`: verifies every `defair` semantics definition on scalar and
  vector types against `src/core/float.lisp`.
- `air_cost`: verifies `air-op-class` and `air-op-cost` on
  `air-generic-gpu` and `air-apple-m5`.
- `air_emit`: emits reference vertex, fragment (with `[[color(0)]]`),
  and compute `.metallib` buffers and checks `MTLB` structure.
- `air_private`: emits a module with a private alloca, load and store and
  checks its type block and instructions.
- `air_sample`: emits a module with a 2D texture sample and checks the
  texture read ABI and its type block.
- `air_bidir`: proves bidirectional generic matching (`SPIR-V -> AIR`
  and `AIR -> SPIR-V`, 4-lane vector and scalar) via `src/isel/cover`
  with differential bit-for-bit evaluation.
- `air_val`: validates emitted `.metallib` libraries offline on every
  platform with `metal-readobj --all` or `metal-objdump -ml
  --disassemble` when found, and with `llvm-dis`. On macOS with
  `XSPE_WITH_METAL=ON` it also loads them via
  `MTLDevice.newLibraryWithData:error:` and builds Metal pipeline states
  under `MTL_DEBUG_LAYER=1`. Its `val.cmake` validator and `airlib.h`
  loader are shared with `isel_airval`. `isel_airgpu` uses the
  differential runner `tests/isel/airgpu.cmake` and `airgpurun.m`.
  `val.cmake` discovers the Metal tools in PATH and the mounted
  MetalToolchain bin. It finds `llvm-dis` on PATH, in Homebrew LLVM, or
  in `/usr/lib/llvm/bin`, and runs the bitcode checks only when both
  `llvm-dis` and `python3` or `python` for inner bitcode extraction are
  found.
- `air_math_strict` (macOS): executes emitted strict-IEEE AIR shaders
  on real Apple Silicon GPU hardware and asserts exact bit-for-bit
  results for NaN, Inf, signed zero, uncontracted `a * b + c`, `f32`
  subnormal FTZ, and `f16` subnormal preservation.
