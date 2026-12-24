<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# `src/isa/rop`: the recompiler's own operations

The operations that a recompiler writes beside a guest's plans, described with DEFINSN so that the solver can cover
them on each host's own tiles and prove the cover. The registers are host registers that the emitter placed. No word
of this ISA is ever fetched: the encoding only names the operands and their widths.

| Operation | What it does |
|---|---|
| `br-ne` | branches when two 64-bit registers differ |
| `br-ne32` | branches when the low 32 bits of two registers differ |

`tests/isel/brne.lisp` proves both on x86-64's own compare and conditional jump, and lists what the proof assumes. No
emitter uses them yet.
