<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# src/isa/risc86: AMD Zen RISC86 microcode ISA

Package `ISA.RISC86`. Declarative description of AMD's internal Zen RISC86
microcode ISA (64-bit little-endian micro-ops packed into 4-op OpQuads plus a
32-bit sequence word) after Google Security Research's EntrySign `zentool`
([ZENTOOL]), Shriver & Smith's *The Anatomy of a High-Performance
Microprocessor* ([AOHPM]), the Ruhr-University Bochum microcode analysis
([BOCHUM-UCODE]), and AMD's segment encoding patent ([US6336178B1]).

Each Zen generation is a `defmodel` (`model/<name>.lisp`) sharing the `risc86`
64-bit `defisa` and `risc86-cpu` state (`XSPE_RISC86_MODEL`, default `zen2`).

| Model | Generation | Patch Format | Notes |
| --- | --- | --- | --- |
| `zen1` | AMD Zen / Zen+ (Family 17h, Naples/Picasso) | `0x8004` | Baseline RISC86 OpQuad ISA |
| `zen2` | AMD Zen 2 (Family 17h, Rome/Renoir/Lucienne) | `0x8004` | Primary `[ZENTOOL]` reference |
| `zen3` | AMD Zen 3 / 3+ (Family 19h, Milan/Cezanne/Rembrandt) | `0x8005` | Full post-Milan sub-width RFLAGS parity & pure stores |
| `zen4` | AMD Zen 4 (Family 19h, Genoa/Phoenix/Hawk Point) | `0x8005` | Post-Milan RFLAGS parity & pure stores |
| `zen5` | AMD Zen 5 (Family 1Ah, Granite Ridge/Turin) | pending | 8-wide dispatch, 6 ALU / 4 AGU pipes |

## Architecture Summary

- **Instruction word:** 64-bit little-endian micro-op (`union BaseOp` in
  `[ZENTOOL]` `ucode.h`), classified by `bits [61:59]` (`[AOHPM]` Table 3.4):
  - `000` (`OPCLASS_SPEC`): SpecOp (`nop`, `type=#xFF`, canonical `0x007F9C0000000000`).
  - `001` (`OPCLASS_BR`): BrOp (`jmp`, `type=#x05`, branches sequencer `npc` to `imm16 & #x1FFF`).
  - `010` (`OPCLASS_LD`): Load-unit segmented LdStOp.
  - `100` (`OPCLASS_STN`): Non-faulting (`.p`) Store-unit segmented LdStOp.
  - `101` (`OPCLASS_ST`): Store-unit segmented LdStOp (may fault).
  - `110` (`OPCLASS_REGX`): RUX-only RegOp (`.x` suffix).
  - `111` (`OPCLASS_REG`): RUX/RUY RegOp.
- **OpQuads & sequence word:** 4 consecutive 64-bit micro-ops plus a 32-bit
  `seqword_t` (`target` bits `[12:0]`, `action` bits `[19:16]`: `SEQ_RELATIVE=0`,
  `SEQ_ABSOLUTE=2`, `nodelay` bit `20`).
- **Registers:** 32 x 64-bit micro-registers (`reg0..reg15` environment /
  temporary substitutions; `reg16..reg31` architectural `rax..r15`). Byte (`.b`)
  and word (`.w`) RegOps preserve upper bits of the destination register; 32-bit
  loads (`ld.d`) zero-extend to 64 bits (`[ZENTOOL]` `test/regop.sh`, `test/stop.sh`).
- **Flags:** Separate architectural `RFLAGS` and microcode emulated `EFLAGS`
  (`ECF`), synchronised when RegOp `.ss` (bit 41) is set (`[ZENTOOL]` `docs/status.md`).
- **Segments:** `ls` (`6`, linear virtual), `ms` (`5`, internal MSR / machine
  state, e.g. `ms:0x262` = `MSR_AMD64_PATCH_LEVEL`), `ps` (`9`, physical RAM),
  `vs` (`0`, virtual/auxiliary).

## Files

| File | Contents |
| --- | --- |
| `package.lisp`, `model.lisp`, `model/*.lisp` | Package `ISA.RISC86`, model family and `zen1`/`zen2`/`zen3`/`zen4` models |
| `state.lisp` | `defisa risc86`, `risc86-cpu` state, `defregs`, `defexceptions`, `defcontrol`, `defmem`, width/flag/segment/MSR helpers |
| `defr86.lisp` | `*risc86-opcodes*` metadata registry (`defrisc86`) and 64-bit `defr86-regop` `definsn` builder |
| `regop.lisp` | All 28 RegOp `definsn` forms (verified arithmetic/logic/shift/rotate/popcnt/bswap/mov plus unverified variants) |
| `ldst.lisp` | Segmented `ldop`/`stop`/`stnop` `definsn` forms across `ls`/`ms`/`ps`/`vs` |
| `flow.lisp` | `nop` (SpecOp) and `jmp` (BrOp) `definsn` forms |
| `exec.lisp` | `define-decoder` (`risc86-decode`), `define-executor` (`risc86-exec-uop`), OpQuad + `seqword_t` sequencer (`risc86-step-quad`, `risc86-run`) |
| `enc.lisp` | 64-bit uop encoders (`risc86-enc-*`), 32-bit `seqword_t` packer, bitfield unpackers, `risc86-emit-quad` |
| `dis.lisp` | Symbolic register, segment, size-suffix and mnemonic name tables matching `[ZENTOOL]` `risc86.c` |
| `cost.lisp` | True µop-level pipe/latency/throughput analyzer (`risc86-analyze-quads`) and `risc86-zen1`..`risc86-zen5` `defcostmodel`s |
| `decomp.lisp` | Declarative x86-64 → RISC86 OpQuad decomposition registry (`defx86decomp`) and `znver*` cost-model cross-check |

## Verification Status

Hardware-verified opcodes (`add`, `adc`, `sub`, `sbb`, `nadd`, `nsub`, `and`,
`or`, `xor`, `shl`, `shr`, `rol`, `ror`, `popcnt`, `bswap`, `mov`, `ld`/`st`
loads & stores, `nop`, `jmp`) are checked against the bit patterns and execution
vectors in `[ZENTOOL]` (`test/expected_output.txt`, `test/regop.sh`,
`test/stop.sh`). Partially documented opcodes (`add2`, `add3`, `bll`, `rlc`,
`rrd`, `src`, `rrc`, `srd`, `sbit`, `mov2`, `vzeroupper_32b`, `vzeroupper_64b`)
are marked `nil` (unverified) in `*risc86-opcodes*`. Undescribed opclasses,
opcodes, segments and sequence actions explicitly raise `:illegal` or
`:unimplemented`.
