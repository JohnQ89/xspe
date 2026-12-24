<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# src/sys/cdc48: the CDC 1604 and the 3000 series

What the 1604 (`src/sys/cdc1604`), the 3300 (`src/sys/cdc3300`) and the 3600 (`src/sys/cdc3600`) share: core, the
console typewriter, the paper tape, the cards, six buffered channels, the octal core image, and the program's options,
run and report. A machine is a row, its `model.lisp`, which its `machine.cmake` names (`XSPE_CDC48_MACHINE`, with
`XSPE_MACHINE_BASE sys/cdc48`):

    (define-cdc48-machine cdc3600 :usec 2 :cards t :shown-b 2)

| Fact | From | It gives |
|---|---|---|
| words of core | the processor's `:mwords` (`src/isa/cdc48/model/`) | addresses, the options' ranges, `@` origins in an image (more than 15 bits) |
| a word's bits, 48 or 24 | `:word-bits` | its place in memory (8 or 4 bytes), octal digits, 8 or 4 characters, P as half words or words, two core addresses in one word or in two (control words, protect bounds) |
| bank registers | the features `:banked`, `:paged` | EXF 0050 to 0067, 0100, 0101, 0150, 0151, `--bank`, IB and OB in the report |
| pages | the feature `:paged` | EXF 0120 to 0141, a page's refusal of `INT` and `OUT`, RELOC in the report |
| `:usec` | the row | the virtual clock: microseconds of the nominal instruction |
| `:cards` | the row | the card reader: EXF 0034, 0234, `--cards` |
| `:shown-b` | the row | the index registers of the report |

## Layout

| File | Role |
|---|---|
| `package.lisp` | the package `:sys.cdc48`, `DEFINE-CDC48-MACHINE` and the facts that a row and its processor's model give |
| `io.lisp` | core, the typewriter, `*EQUIPMENT*` (a row for each: select code, way, coding, ready sense), the channels, the processor's four equipment hooks |
| `loader.lisp` | the octal core image |
| `loop.lisp` | reset, an instruction with the channels' words, a slice |
| `main.lisp` | the options, and the frame, files and report by the forms of `src/run` ([docs/run.md](../../../docs/run.md)) |

Another machine of the line (the 3200, the 3400) is a model in `src/isa/cdc48/model/`, a `model.lisp` and a
`machine.cmake`; another equipment is a row of `*EQUIPMENT*`.

## Options

<!-- modes -->
Modes: `hle` (the shared area: each machine on it sets its own in `machine.cmake`).

<!-- options -->
| Option | Default | |
|---|---|---|
| `--org ADDR` | 0 | word address of IMAGE's first word in decimal |
| `--start ADDR` | low 15 bits of `--org` | 15-bit word address, in `--bank`, where execution starts |
| `--bank N` | 0 | initial Instruction/Operand bank 0–7 (the 3300 and the 3600) |
| `--keys N` | 1 | console switches: bits 0–2 jump keys 1–3, bits 3–5 stop keys 1–3 |
| `--input FILE` | none | paper tape reader input bytes, at most 1024 |
| `--cards FILE` | none | card reader input deck bytes, at most 1024 (the 3300 and the 3600) |
| `--dump ADDR` | none | at the end: print 8 words from ADDR in octal |

## Tests

`tests/sys/cdc48`, in a build of any of the three, a golden each: `<machine>_equip`, the equipment, the channels and the
protection by the processor's hooks; `<machine>_program`, the program with its options, files, ends and report. The forms
of `src/run` alone are `run_frame` (`tests/run/frame.lisp`). Each machine's own programs are in `tests/sys/cdc1604`,
`tests/sys/cdc3300` and `tests/sys/cdc3600`.
