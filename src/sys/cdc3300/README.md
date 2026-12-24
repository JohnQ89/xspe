<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# src/sys/cdc3300: CDC 3300

`XSPE_MACHINE=cdc3300`: the Control Data 3300 24-bit central processor (`src/isa/cdc48`, model
`cdc3300`, one's-complement 24-bit words, one 24-bit instruction per word, distinct lower-3000-series
opcode table), up to 262,144 words (128 pages of 2,048 words, 18-bit physical addressing) of core
storage, 16-entry Page Index File (`PIF`) relocation and write-protection (3311 Multiprogramming
Module), unpaged `OB`/`IB` bank registers and bounds protection, six concurrent 18-bit buffered data
channels (`XSPE_CDC48_IO OFF`), console typewriter (6-bit CDC BCD, 4 characters per word, and 7-bit
ASCII), paper tape reader/punch, and card reader. Runs in the interpreter; `lle` is the only mode;
no display.

    kit [options] IMAGE

`IMAGE` is a text core image of 8-digit octal 24-bit words (`00000000`–`77777777`) separated by
whitespace, with optional `@OOOOOO` 18-bit octal origin directives for multi-page/multi-bank
placement and `*` to the end of the line as a comment.

## Layout

| File | Role |
|---|---|
| `machine.cmake` | Selects `cdc48` (`cdc3300`), `XSPE_CDC48_IO OFF`, `lle` mode and the family |
| `model.lisp` | The machine's row, `(define-cdc48-machine cdc3300 ...)` |

The rest is the family's, [src/sys/cdc48](../cdc48/README.md): core, typewriter, paper tape, cards, channels, the image's
loader, the run and the options.

## What is described

- **24-bit lower-3000-series CPU (`src/isa/cdc48/model/cdc3300.lisp`, `sem24.lisp`):** 24-bit
  one's-complement `A` and `Q` accumulators, 15-bit index registers `B1`–`B3` (`B0` = 0), 15-bit
  word-addressed `P`, one 24-bit `f/b/m` instruction per word (bit 17 indirect, bits 16–15 index),
  distinct lower-3000 opcode table (jumps, return jump, conditional jumps, index skip/jump, 24/48-bit
  shifts, immediate enter/increase, 24-bit add/sub/replace/multiply/divide, logical, storage test and
  search, 6-bit character load/store `LCH`/`SCH`, `INP`/`OUT`/`EXF`/`SLS`).
- **262K 24-bit core & Page Index File (`src/sys/cdc48/io.lisp`, `state.lisp`):** 262,144 x 24-bit words
  (128 x 2,048-word physical frames, 18-bit physical address space stored big-endian in 32-bit slots).
  In paged mode (`EXF 0, #o0140`), the 4-bit logical page number selects one of 16 Page Index File
  entries (`EXF 0, #o0120`–`#o0137` loaded from `A`: bits 6..0 physical 2K frame, bit 7 write-protect,
  bit 8 valid/present). Invalid or write-protected accesses set `+fault-bounds+` and halt cleanly
  without corrupting core. Unpaged mode (`EXF 0, #o0141`) routes through `OB`/`IB` bank registers
  (`#o0050`–`#o0067`) and optional bounds checking (`#o0100`/`#o0101`).
- **Six concurrent 18-bit buffered data channels (1–6):** `EXF 1..6, m` reads the two-word buffer
  control block at logical `m` (18-bit `FWA`) and `m + 1` (18-bit `LWA`) and transfers one 24-bit
  word per CPU step across the full 262K core while the CPU runs concurrently; `EXF 7, #o00c0`/`#o00c1`
  senses active/inactive state and `EXF 7, #o020c` senses and clears completion.
- **Direct transfers (`INP`/`OUT`) & equipment select (`EXF 0`):**
  - `#o0010`: Console Typewriter in 6-bit CDC BCD mode (4 characters per 24-bit word).
  - `#o0011`: Console Typewriter in 7-bit ASCII mode (1 character per word).
  - `#o0020`: Paper Tape Reader (`--input` bytes; `EXF 7, #o0220` senses data ready).
  - `#o0030`: Paper Tape Punch.
  - `#o0034`: Card Reader (`--cards` bytes; `EXF 7, #o0234` senses data ready).

## Options

The options of every machine are in
[docs/run.md](../../../docs/run.md#options-of-every-machine).

<!-- modes -->
Modes: `lle` (the only one: programs run directly on the modelled CDC 3300 24-bit processor, Page
Index File and data channels).

The options are those of src/sys/cdc48 ([its README](../cdc48/README.md)).

## Gaps

- Optional 3300 Business Data Processing (BDP) variable-length decimal/edit instructions and 48-bit
  floating-point hardware unit are not described yet.
- 3200/3300 magnetic tape controllers, disk packs, and MASTER / SCOPE deadstart boot are not
  described yet.

## Inputs

- Multi-page octal 24-bit core images and optional paper tape / card deck files (MASTER or SCOPE
  tapes are local only). No OS image, deadstart tape, manual, or key goes into git
  ([docs/tests.md](../../../docs/tests.md)).

## Tests

In a `cdc3300` build (`tests/sys/cdc3300/tests.cmake`):

- `cdc3300_dev`: 24-bit one's-complement arithmetic and 6-bit character `LCH`/`SCH`, 262K 18-bit
  core across physical pages, 16x2K Page Index File relocation and write-protect fault enforcement,
  card reader `INP` + ready sense, and 18-bit buffered Channel 2 transfer.
- `cdc3300_low` / `lower_cdc3300_low`: executes a paged 24-bit CDC 3300 program that configures the
  PIF to map logical page 1 to physical frame 5 and logical page 2 to physical frame 9, performs
  24-bit one's-complement arithmetic across relocated pages, streams `"HELLO, CDC 3300!\n"` via
  18-bit Channel 2 to the console typewriter, polls completion, and halts on `SLS 0`.
- `cdc3300_kit`, `cdc3300_cards`, `cdc3300_dump`: run 24-bit octal core images through the `cdc3300`
  binary and verify console output, `--cards` card reader echo, register/PIF summary, and `--dump`.
