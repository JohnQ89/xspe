<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# src/sys/cdc3600: CDC 3600

`XSPE_MACHINE=cdc3600`: the Control Data 3600 48-bit central processor (`src/isa/cdc48`, model
`cdc3600`, one's-complement 48-bit words, two 24-bit instructions per word), up to 262,144 words
(8 modules of 32,768 words, 18-bit addressing) of bank-switched core storage, Operand and
Instruction Bank Registers (`OB`, `IB`), hardware storage-protection bounds, six concurrent 18-bit
buffered data channels (`XSPE_CDC48_IO OFF`), console typewriter (6-bit CDC BCD and 7-bit ASCII),
paper tape reader/punch, and card reader. Runs in the interpreter; `lle` is the only mode; no
display.

    kit [options] IMAGE

`IMAGE` is a text core image of 16-digit octal 48-bit words (`0000000000000000`–`7777777777777777`)
separated by whitespace, with optional `@OOOOOO` 18-bit octal origin directives for multi-bank
placement and `*` to the end of the line as a comment.

## Layout

| File | Role |
|---|---|
| `machine.cmake` | Selects `cdc48` (`cdc3600`), `XSPE_CDC48_IO OFF`, `lle` mode and the family |
| `model.lisp` | The machine's row, `(define-cdc48-machine cdc3600 ...)` |

The rest is the family's, [src/sys/cdc48](../cdc48/README.md): core, typewriter, paper tape, cards, channels, the image's
loader, the run and the options.

## What is described

- **Banked core storage (`src/isa/cdc48/model/cdc3600.lisp`, `src/sys/cdc48/io.lisp`):** 262,144 x 48-bit words
  in 8 banks of 32,768 words (18-bit physical address space, stored big-endian as 64-bit slots).
  Instruction fetches read through the 3-bit Instruction Bank Register (`IB`); data operands and
  indirect chains read/write through the 3-bit Operand Bank Register (`OB`).
- **Bank switching & storage protection (`EXF 0` / `EXF 7`):**
  - `#o0050`–`#o0057`: load Operand Bank Register `OB` (banks 0–7).
  - `#o0060`–`#o0067`: load Instruction Bank Register `IB` (banks 0–7).
  - `#o0100`: load 18-bit lower/upper storage-protect bounds from `A` (bits 35..18 = lower bound,
    bits 17..0 = upper bound) and enable write protection (out-of-bounds stores set `+fault-bounds+`
    and stop the processor without corrupting core).
  - `#o0101`: disable storage protection and clear `+fault-bounds+` (`EXF 7, #o0150`/`#o0151`
    senses bounds fault state).
- **Six concurrent 18-bit buffered data channels (1–6):** `EXF 1..6, m` reads the buffer control
  word at `(OB, m)` (18-bit FWA in bits 41..24, 18-bit LWA in bits 17..0) and transfers one word
  per CPU step across any of the 8 banks while the CPU runs concurrently; `EXF 7, 000c0`/`000c1`
  senses active/inactive channel state and `EXF 7, 0020c` senses and clears completion.
- **Direct transfers (`INT`/`OUT`) & equipment select (`EXF 0`):**
  - `#o0010`: Console Typewriter in 6-bit CDC BCD mode (8 characters per 48-bit word).
  - `#o0011`: Console Typewriter in 7-bit ASCII mode (1 character per word).
  - `#o0020`: Paper Tape Reader (`--input` bytes; `EXF 7, #o0220` senses data ready).
  - `#o0030`: Paper Tape Punch.
  - `#o0034`: Card Reader (`--cards` bytes; `EXF 7, #o0234` senses data ready).

## Options

The options of every machine are in
[docs/run.md](../../../docs/run.md#options-of-every-machine).

<!-- modes -->
Modes: `lle` (the only one: programs run directly on the modelled CDC 3600 banked processor and
data channels).

The options are those of src/sys/cdc48 ([its README](../cdc48/README.md)).

## Gaps

- CDC 3600 extended byte/character/field instructions and 48-bit double-precision floating-point
  forms outside the 1604-compatible opcode set are not described yet.
- 3606/3607 magnetic tape controllers, 3637 drum, and SCOPE / DRUM SCOPE deadstart boot are not
  described yet.

## Inputs

- Multi-bank octal core images and optional paper tape / card deck files (SCOPE or DRUM SCOPE
  tapes are local only). No OS image, deadstart tape, manual, or key goes into git
  ([docs/tests.md](../../../docs/tests.md)).

## Tests

In a `cdc3600` build (`tests/sys/cdc3600/tests.cmake`):

- `cdc3600_dev`: 262K banked core storage across banks 0–7, `OB`/`IB` bank switching, hardware
  storage-protect bounds enforcement, paper tape and card reader `INT` + ready sense, and
  cross-bank 18-bit Channel 2 buffered transfer.
- `cdc3600_low` / `lower_cdc3600_low`: executes a multi-bank CDC 3600 program from Bank 0 that
  switches `OB` to Banks 1 and 2 for arithmetic, streams `"HELLO, CDC 3600!\n"` from Bank 1 via
  18-bit Channel 2 to the console typewriter, polls completion, and halts on `SLS 0`.
- `cdc3600_kit`, `cdc3600_cards`, `cdc3600_dump`: run multi-bank octal core images through the
  `cdc3600` binary and verify console output, `--cards` card reader echo, bank/register dump, and
  cross-bank `--dump`.
