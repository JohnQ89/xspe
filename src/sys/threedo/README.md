<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# src/sys/threedo: Panasonic 3DO Interactive Multiplayer

ARM60 at 12.5 MHz (`src/isa/a32`, model `arm7di` with `XSPE_A32_BUS`), 2 MiB DRAM, 1 MiB VRAM,
32 KiB word-strided NVRAM, optional 1 MiB BIOS ROM (`$03000000`, overlaid at `$00000000`),
MADAM ASIC (with SPORT 2 KiB page fill/copy), CLIO ASIC (16 hardware timers, INT0/INT1 IRQ and FIQ
routing, scanline counter `VCNT`), VDL RGB555 display scan-out (linear and `LRFORM`, with CLUT
overrides), and an AIF / Opera / raw ARM60 binary loader. The ARM60 and the bus are big-endian ([3DOKIT]). With `--portfolio`,
[src/os/portfolio](../../os/portfolio/README.md) answers the program's calls.

## Layout

| File | Role |
|---|---|
| `machine.cmake` | Selects `a32` (`arm7di`), `XSPE_A32_BUS`, `vk`/`sw` presenter, and binary entry |
| `files.cmake` | Load order for the machine's description |
| `package.lisp` | `:sys.threedo` package and exports |
| `sched.lisp` | 12.5 MHz NTSC timing (792 cycles/line, 263 lines/frame) and guest memory layout |
| `madam.lisp` | MADAM ASIC (`$03300000`): revision/config, DMA control, SPORT 2 KiB VRAM fill/copy |
| `clio.lisp` | CLIO ASIC (`$03400000`): `VCNT`, `VDLPTR`, `DISPCTL`, INT0/INT1 IRQ/FIQ, 16 timers |
| `vdl.lisp` | Video Display List (VDL) chain parser, 32-entry CLUT, and 320x240 linear/`LRFORM` RGB555 renderer |
| `mem.lisp` | 32-bit 3DO memory map, cycle clock, and `arm-bus` callbacks |
| `loader.lisp` | ARM Image Format (AIF), Opera volume header detector, raw ARM60 binary, and `--bios` loader |
| `portfolio.lisp` | Portfolio's hooks on this machine, and the boot of a program or a disc under it |
| `present.lisp`, `show.lisp` | 320x240 picture hashing and presenter hook |
| `loop.lisp`, `main.lisp` | Power-on reset, frame loop, and CLI options |

## What is described

- **Memory map:** 2 MiB DRAM (`$00000000`), 1 MiB VRAM (`$00200000`), 1 MiB BIOS ROM (`$03000000`,
  overlaid at `$00000000` until MADAM `MSYSBITS` clears bit 0), 32 KiB NVRAM (`$03140000`, byte on
  4-byte word stride), MADAM (`$03300000`), and CLIO (`$03400000`).
- **MADAM & SPORT:** Hardware revision/memory configuration, DMA control, and 2 KiB VRAM page colour
  fill and VRAM-to-VRAM page copy with 32-bit write mask.
- **CLIO timers & interrupts:** 16 x 16-bit timers with auto-reload and odd-timer INT0 interrupt
  generation, VBlank `V0`/`V1` interrupts, and INT0/INT1 routing to ARM60 `IRQ` and `FIQ`.
- **VDL display scan-out:** Direct linear 320x240 16-bit RGB555 framebuffer or chained VDL nodes
  supporting per-segment framebuffer pointers, `LRFORM` two-row interleaving, 32-entry RGB CLUT
  loads, and solid background fills.

## Options

The options of every machine are in
[docs/run.md](../../../docs/run.md#options-of-every-machine). This page has
the machine's own.

<!-- modes -->
Modes: `hle` (the default; `-DXSPE_MODE`). Programs run directly from a loaded AIF or raw ARM60
binary, or from an optional local BIOS ROM via `--bios`. With `--portfolio` the input is an AIF program or an Opera
disc image, whose `LaunchMe` is started. A refused call gives exit status 3; a program's exit gives its status.

<!-- options -->
| Option | Default | |
|---|---|---|
| `--frame-hash N` | 0: never | print a hash of the screen every N frames |
| `--entry ADDR` | 0: from AIF or `$010000` | override start address in decimal |
| `--bios FILE` | none | optional 1 MiB 3DO BIOS ROM image |
| `--portfolio` | off | answer the program's calls as Portfolio does; not with `--bios` |

## Gaps

- MADAM CEL quad rasteriser, hardware matrix/divider co-processor, CLIO audio DSP, CD-ROM drive
  protocol, and most of Portfolio ([src/os/portfolio](../../os/portfolio/README.md), "Refused") are not described yet.
- Without `--portfolio` and without a BIOS, an Opera image is not booted: the loader copies its first sector and
  enters it.

## Inputs

- AIF / raw ARM60 binaries, Opera disc images, and optional 3DO BIOS ROMs (all local only). No ROM,
  BIOS, firmware, or disc image goes into git ([docs/tests.md](../../../docs/tests.md)).

## Tests

In a `threedo` build (`tests/sys/threedo/tests.cmake`):

- `threedo_dev`: DRAM/VRAM/NVRAM byte-strided map, MADAM SPORT fill/copy with write mask, CLIO timer
  underflow & INT0/IRQ/FIQ routing, VDL chain with CLUT override and `LRFORM` rendering, and AIF /
  Opera header detection.
- `threedo_low` / `lower_threedo_low`: boots a real ARM60 (`arm7di`) AIF binary that fills two VRAM
  regions via SPORT, constructs a 2-node VDL split screen in DRAM, enables CLIO VBlank (`V0`) and
  Timer 1 IRQs with a custom ARM IRQ handler at `$00000018`, and checks deterministic pixels,
  sentinel/counters, and frame hash over 2 frames.
- `threedo_pf` / `lower_threedo_pf`: Portfolio's calls, each behaviour and refusal (`pf.lisp`).
- `threedo_pfkit`: `--portfolio` on our own programs and Opera volumes (`pfprog.s`, `pfgen.py`).
- `threedo_kit`: runs a generated `.aif` binary through the `threedo` kit binary and checks `--peek`
  and `--frame-hash 1`.
