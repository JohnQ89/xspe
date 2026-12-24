<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# src/sys/cdc1604: CDC 1604 (1604-A, 1604-C)

`XSPE_MACHINE=cdc1604`: the Control Data 1604 48-bit central processor (`src/isa/cdc48`, model
`cdc1604`, one's-complement 48-bit words, two 24-bit instructions per word), 32,768 words of core
storage, six concurrent buffered I/O channels (`XSPE_CDC48_IO OFF`), console typewriter (6-bit CDC
BCD and 7-bit ASCII modes), and paper tape reader/punch. Runs in the interpreter; `lle` is the only
mode; no display.

    kit [options] IMAGE

`IMAGE` is a text core image of 16-digit octal 48-bit words (`0000000000000000`–`7777777777777777`)
separated by whitespace, with `*` to the end of the line as a comment.

## Layout

| File | Role |
|---|---|
| `machine.cmake` | Selects `cdc48` (`cdc1604`), `XSPE_CDC48_IO OFF`, `lle` mode and the family |
| `model.lisp` | The machine's row, `(define-cdc48-machine cdc1604 ...)` |

The rest is the family's, [src/sys/cdc48](../cdc48/README.md): core, typewriter, paper tape, channels, the image's
loader, the run and the options.

## What is described

- **Core storage:** 32,768 x 48-bit words (stored big-endian as 64-bit slots matching `src/isa/cdc48`).
- **Six concurrent buffered I/O channels (1–6):** `EXF 1..6, m` reads the buffer control word at `m`
  (FWA in bits 38..24, LWA in bits 14..0) and transfers one word per CPU step on odd (input) or even
  (output) channels while the CPU runs concurrently; `EXF 7, 000c0`/`000c1` senses active/inactive
  channel state and `EXF 7, 0020c` senses and clears channel completion.
- **Direct transfers (`INT`/`OUT`) & equipment select (`EXF 0`):**
  - `#o0010`: Console Typewriter in 6-bit CDC 1604 BCD mode (8 characters per 48-bit word).
  - `#o0011`: Console Typewriter in 7-bit ASCII mode (1 character per word).
  - `#o0020`: Paper Tape Reader (`--input` bytes; `EXF 7, #o0220` senses data ready).
  - `#o0030`: Paper Tape Punch.

## Options

The options of every machine are in
[docs/run.md](../../../docs/run.md#options-of-every-machine).

<!-- modes -->
Modes: `lle` (the only one: the program runs directly on the modelled CDC 1604 processor and I/O
channels).

The options are those of src/sys/cdc48 ([its README](../cdc48/README.md)), without `--bank` and `--cards`.

## Gaps

- Channel-end interrupt vectors (automatic jump to location 7 on buffer completion), 1607 magnetic
  tape units, and CDC 160 satellite processor link are not described yet.
- Floating-point arithmetic (`FAD`/`FSB`/`FMU`/`FDV`) follows `src/isa/cdc48` status.

## Inputs

- Octal core images and optional paper tape input files (local only for CO-OP monitor tapes). No OS
  image, deadstart tape, manual, or key goes into git ([docs/tests.md](../../../docs/tests.md)).

## Tests

In a `cdc1604` build (`tests/sys/cdc1604/tests.cmake`):

- `cdc1604_dev`: 48-bit core storage, 6-bit BCD conversion, `EXF 0` equipment select, `OUT` to
  Console Typewriter, `INT` from Paper Tape Reader + ready sense, and asynchronous Channel 2 buffer
  transfer with active/inactive channel sensing.
- `cdc1604_low` / `lower_cdc1604_low`: parses and runs an octal CDC 1604 core image that computes a
  one's-complement sum in `A`, selects Console Typewriter BCD mode, starts Channel 2 to print
  `"HELLO, CDC 1604!"`, polls `EXF 7, 00021` until Channel 2 completes, stores `A` to core, and
  halts on `SLS 0`.
- `cdc1604_kit`, `cdc1604_echo`, `cdc1604_dump`: run octal core images through the `cdc1604` binary
  and verify console output, `--input` paper tape echo, register output, and `--dump`.
