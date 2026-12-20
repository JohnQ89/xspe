#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Offline AMD Zen RISC86 OpQuad / microcode ROM decomposition & cost analyzer.

Reads a dumped Zen microcode OpQuad listing (hex text or raw 36-byte OpQuad
records — never committed to git per docs/design.md), decodes each 64-bit
micro-op and 32-bit seqword_t bit-for-bit identically to src/isa/risc86,
runs the exact RAW critical-path + Zen 1..5 pipe-throughput model of
src/isa/risc86/cost.lisp, and emits declarative (defx86decomp ...) Lisp forms
or a Markdown cost report.

Usage:
  rom_decomp.py --in FILE [--arch zen1|zen2|zen3|zen4|zen5]
                [--format lisp|md] [--out FILE]

Input text format (lines starting with '#' or blank are ignored):
  # Optional section header:
  entry <name> <xclass>
  quad <uop0_hex> <uop1_hex> <uop2_hex> <uop3_hex> <seq_hex>
"""

import argparse
import sys

OPCLASS_SPEC = 0b000
OPCLASS_BR   = 0b001
OPCLASS_LD   = 0b010
OPCLASS_STN  = 0b100
OPCLASS_ST   = 0b101
OPCLASS_REGX = 0b110
OPCLASS_REG  = 0b111

OP_NOP = 0xFF
OP_MOV = 0xA0
OP_MOV2 = 0x93
OP_BSWAP = 0xA9
OP_POPCNT = 0x70
OP_VZU_32B = 0x7F
OP_VZU_64B = 0x6F
OP_SHIFTS = frozenset({0x40, 0x41, 0x42, 0x46, 0x48, 0x4A, 0x4F})
OP_CARRY  = frozenset({0x44, 0x47, 0x4C, 0x52, 0x5D})

SEG_MS = 0b0101
SEQ_RELATIVE = 0
SEQ_ABSOLUTE = 2
SEQ_HALT = 15

PIPE_NONE = 0
PIPE_ALU = 1
PIPE_ALU_RUX = 2
PIPE_SHIFT = 3
PIPE_ADC = 4
PIPE_BR = 5
PIPE_LD = 6
PIPE_ST = 7
PIPE_MS = 8

PMASK_ALU0 = 0x001
PMASK_ALU1 = 0x002
PMASK_ALU2 = 0x004
PMASK_ALU3 = 0x008
PMASK_AGU0 = 0x010
PMASK_AGU1 = 0x020
PMASK_AGU2 = 0x040
PMASK_MS   = 0x080
PMASK_ALU4 = 0x100
PMASK_ALU5 = 0x200
PMASK_AGU3 = 0x400

ARCH_GEN = {"zen1": 1, "zen2": 2, "zen3": 3, "zen4": 4, "zen5": 5}


def op_class(w: int) -> int:
    return (w >> 59) & 7


def reg_type(w: int) -> int:
    return (w >> 47) & 0xFF


def reg_r0(w: int) -> int:
    return (w >> 21) & 31


def reg_r1(w: int) -> int:
    return (w >> 26) & 31


def reg_r2(w: int) -> int:
    return (w >> 31) & 31


def reg_mode3(w: int) -> int:
    return (w >> 19) & 1


def reg_ss(w: int) -> int:
    return (w >> 41) & 1


def reg_size(w: int) -> int:
    return (w >> 42) & 3


def ldst_seg(w: int) -> int:
    return (w >> 10) & 0xF


def ldst_ldst(w: int) -> int:
    return (w >> 45) & 1


def ldst_op3(w: int) -> int:
    return (w >> 37) & 1


def uop_pipe(w: int) -> int:
    cls = op_class(w)
    if cls == OPCLASS_SPEC:
        return PIPE_NONE
    if cls == OPCLASS_BR:
        return PIPE_BR
    if cls in (OPCLASS_LD, OPCLASS_ST, OPCLASS_STN):
        if ldst_seg(w) == SEG_MS:
            return PIPE_MS
        return PIPE_LD if ldst_ldst(w) else PIPE_ST
    if cls in (OPCLASS_REG, OPCLASS_REGX):
        op = reg_type(w)
        if op in OP_CARRY:
            return PIPE_ADC
        if op in OP_SHIFTS:
            return PIPE_SHIFT
        if cls == OPCLASS_REGX:
            return PIPE_ALU_RUX
        return PIPE_ALU
    return PIPE_NONE


def uop_lat(w: int, gen: int) -> int:
    pipe = uop_pipe(w)
    op = reg_type(w)
    if pipe == PIPE_NONE:
        return 0
    if pipe == PIPE_LD:
        return 4
    if pipe == PIPE_ST:
        return 1
    if pipe == PIPE_MS:
        return 8 if gen <= 2 else 6
    if pipe == PIPE_BR:
        return 1
    if op in (0x44, 0x4C):
        return 2
    return 1


def pipe_port_mask(pipe: int, gen: int) -> int:
    z5 = gen >= 5
    if pipe == PIPE_ALU:
        m = PMASK_ALU0 | PMASK_ALU1 | PMASK_ALU2 | PMASK_ALU3
        return m | PMASK_ALU4 | PMASK_ALU5 if z5 else m
    if pipe == PIPE_ALU_RUX:
        return PMASK_ALU0 | PMASK_ALU1
    if pipe == PIPE_SHIFT:
        m = PMASK_ALU1 | PMASK_ALU2
        return m | PMASK_ALU4 if z5 else m
    if pipe == PIPE_ADC:
        m = PMASK_ALU0 | PMASK_ALU3
        return m | PMASK_ALU5 if z5 else m
    if pipe == PIPE_BR:
        return PMASK_ALU0 | PMASK_ALU3
    if pipe == PIPE_LD:
        m = PMASK_AGU0 | PMASK_AGU1 | PMASK_AGU2
        return m | PMASK_AGU3 if z5 else m
    if pipe == PIPE_ST:
        m = PMASK_AGU1 | PMASK_AGU2
        return m | PMASK_AGU3 if z5 else m
    if pipe == PIPE_MS:
        return PMASK_MS
    return 0


def port_mask_str(mask: int) -> str:
    names = []
    for bit, label in (
        (PMASK_ALU0, "ALU0"), (PMASK_ALU1, "ALU1"), (PMASK_ALU2, "ALU2"),
        (PMASK_ALU3, "ALU3"), (PMASK_ALU4, "ALU4"), (PMASK_ALU5, "ALU5"),
        (PMASK_AGU0, "AGU0"), (PMASK_AGU1, "AGU1"), (PMASK_AGU2, "AGU2"),
        (PMASK_AGU3, "AGU3"), (PMASK_MS, "MS"),
    ):
        if mask & bit:
            names.append(label)
    return " ".join(names)


def ceil_mcyc(count: int, width: int) -> int:
    if width <= 0:
        return 0
    return (count * 1000 + width - 1) // width


def analyze_quads(quads: list[tuple[int, int, int, int, int]], gen: int) -> dict:
    """Mirror src/isa/risc86/cost.lisp:risc86-analyze-quads bit-for-bit."""
    reg_ready = [0] * 32
    efl_ready = 0
    rfl_ready = 0
    ms_ready = 0
    pc = 0
    n_quads = 0
    uops = 0
    crit = 0
    ss_syncs = 0
    counts = {p: 0 for p in range(9)}
    pmask = 0
    max_q = max(1, len(quads))

    while n_quads < max_q and 0 <= pc < len(quads):
        q = quads[pc]
        br_hit = False
        br_tgt = 0
        for slot in range(4):
            w = q[slot]
            pipe = uop_pipe(w)
            if pipe == PIPE_NONE:
                continue
            uops += 1
            counts[pipe] += 1
            pmask |= pipe_port_mask(pipe, gen)
            cls = op_class(w)
            op = reg_type(w)
            r0, r1, r2 = reg_r0(w), reg_r1(w), reg_r2(w)
            ss = reg_ss(w) if cls in (OPCLASS_REG, OPCLASS_REGX) else 0
            dep = 0

            reads_r1 = (
                (cls in (OPCLASS_REG, OPCLASS_REGX)
                 and op not in (OP_VZU_32B, OP_VZU_64B)
                 and not (op in (OP_MOV, OP_MOV2) and reg_mode3(w) != 0))
                or cls in (OPCLASS_LD, OPCLASS_ST, OPCLASS_STN)
            )
            reads_r0 = (
                (cls in (OPCLASS_REG, OPCLASS_REGX)
                 and reg_mode3(w) == 0
                 and op not in (OP_MOV, OP_MOV2, OP_POPCNT, OP_BSWAP, OP_VZU_32B, OP_VZU_64B))
                or (cls in (OPCLASS_LD, OPCLASS_ST, OPCLASS_STN) and ldst_op3(w) == 0)
            )
            writes_r2 = (
                (cls in (OPCLASS_REG, OPCLASS_REGX) and op not in (OP_VZU_32B, OP_VZU_64B))
                or (cls in (OPCLASS_LD, OPCLASS_ST, OPCLASS_STN) and ldst_ldst(w) != 0)
            )
            reads_r2 = (
                (cls in (OPCLASS_LD, OPCLASS_ST, OPCLASS_STN) and ldst_ldst(w) == 0)
                or (cls in (OPCLASS_REG, OPCLASS_REGX) and writes_r2 and reg_size(w) < 2)
            )
            reads_cf = cls in (OPCLASS_REG, OPCLASS_REGX) and op in OP_CARRY
            writes_fl = (
                cls in (OPCLASS_REG, OPCLASS_REGX)
                and op not in (OP_MOV, OP_MOV2, OP_BSWAP, OP_VZU_32B, OP_VZU_64B)
            )

            if reads_r1:
                dep = max(dep, reg_ready[r1])
            if reads_r0:
                dep = max(dep, reg_ready[r0])
            if reads_r2:
                dep = max(dep, reg_ready[r2])
            if reads_cf:
                dep = max(dep, rfl_ready if ss else efl_ready)
            if pipe == PIPE_MS:
                dep = max(dep, ms_ready)
            if ss:
                ss_syncs += 1

            done = dep + uop_lat(w, gen)
            crit = max(crit, done)
            if writes_r2:
                reg_ready[r2] = done
            if writes_fl:
                efl_ready = done
                if ss:
                    rfl_ready = done
            if pipe == PIPE_MS:
                ms_ready = done
            if pipe == PIPE_BR:
                br_hit = True
                br_tgt = w & 0x1FFF

        n_quads += 1
        if br_hit:
            pc = br_tgt
        else:
            seq = q[4]
            target = seq & 0x1FFF
            action = (seq >> 16) & 0xF
            if seq == 0 or action == SEQ_HALT:
                break
            elif action == SEQ_RELATIVE:
                pc += target if target else 1
            elif action == SEQ_ABSOLUTE:
                pc = target
            else:
                break

    disp_w = 4 if gen <= 2 else (6 if gen <= 4 else 8)
    alu_w = 6 if gen >= 5 else 4
    sh_w = 3 if gen >= 5 else 2
    adc_w = 3 if gen >= 5 else 2
    ld_w = 4 if gen >= 5 else (2 if gen <= 1 else 3)
    st_w = 3 if gen >= 5 else (1 if gen <= 1 else 2)
    agu_w = 4 if gen >= 5 else 3

    tot_alu = counts[PIPE_ALU] + counts[PIPE_ALU_RUX] + counts[PIPE_SHIFT] + counts[PIPE_ADC] + counts[PIPE_BR]
    tot_agu = counts[PIPE_LD] + counts[PIPE_ST]
    rtp = ceil_mcyc(uops, disp_w)
    rtp = max(rtp, ceil_mcyc(tot_alu, alu_w))
    rtp = max(rtp, ceil_mcyc(counts[PIPE_ALU_RUX], 2))
    rtp = max(rtp, ceil_mcyc(counts[PIPE_SHIFT], sh_w))
    rtp = max(rtp, ceil_mcyc(counts[PIPE_ADC] + counts[PIPE_BR], adc_w))
    rtp = max(rtp, ceil_mcyc(counts[PIPE_LD], ld_w))
    rtp = max(rtp, ceil_mcyc(counts[PIPE_ST], st_w))
    rtp = max(rtp, ceil_mcyc(tot_agu, agu_w))
    if counts[PIPE_MS] > 0:
        rtp = max(rtp, counts[PIPE_MS] * (8000 if gen <= 2 else 6000))
    if n_quads > 1:
        rtp = max(rtp, n_quads * 1000)

    return {
        "quads": n_quads,
        "uops": uops,
        "crit_lat": crit,
        "rtp_mcyc": rtp,
        "ss_syncs": ss_syncs,
        "ports": port_mask_str(pmask),
        "counts": counts,
    }


def parse_text_dump(lines: list[str]) -> list[dict]:
    entries = []
    cur = None
    for raw in lines:
        line = raw.split("#", 1)[0].strip()
        if not line:
            continue
        toks = line.split()
        if toks[0] == "entry" and len(toks) >= 3:
            cur = {"name": toks[1], "xclass": toks[2], "quads": []}
            entries.append(cur)
        elif toks[0] == "quad" and len(toks) == 6:
            if cur is None:
                cur = {"name": "rom-entry-0", "xclass": ":alu", "quads": []}
                entries.append(cur)
            q = tuple(int(t, 16) for t in toks[1:6])
            cur["quads"].append(q)
        else:
            raise ValueError(f"unrecognized line: {raw.rstrip()}")
    return entries


def emit_lisp(entries: list[dict], gen: int) -> str:
    out = [
        f";;;; Derived x86-64 -> RISC86 OpQuad decompositions (zen{gen}, offline rom_decomp.py).",
        ";;;; SPDX-License-Identifier: GPL-3.0-or-later",
        "(in-package :isa.risc86)",
        "",
    ]
    for e in entries:
        rep = analyze_quads(e["quads"], gen)
        xcls = e["xclass"] if e["xclass"].startswith(":") else f":{e['xclass']}"
        out.append(
            f"(defx86decomp {e['name']} (:xclass {xcls} :source :rom"
            f" :doc \"ROM-derived zen{gen}: {rep['quads']}q/{rep['uops']}u,"
            f" lat {rep['crit_lat']}, rtp {rep['rtp_mcyc']/1000:.3f}, ports '{rep['ports']}'\")"
        )
        for q in e["quads"]:
            out.append(
                f"  (list #x{q[0]:016X} #x{q[1]:016X} #x{q[2]:016X} #x{q[3]:016X} #x{q[4]:08X})"
            )
        out.append(")")
        out.append("")
    return "\n".join(out)


def emit_md(entries: list[dict], gen: int) -> str:
    out = [
        f"# AMD Zen {gen} RISC86 OpQuad Cost Report",
        "",
        "| Entry | Class | Quads | Uops | Crit Lat | Recip Tput | `.ss` | Ports |",
        "|---|---|---:|---:|---:|---:|---:|---|",
    ]
    for e in entries:
        rep = analyze_quads(e["quads"], gen)
        out.append(
            f"| `{e['name']}` | `{e['xclass']}` | {rep['quads']} | {rep['uops']} | "
            f"{rep['crit_lat']} | {rep['rtp_mcyc']/1000:.3f} | {rep['ss_syncs']} | `{rep['ports']}` |"
        )
    return "\n".join(out) + "\n"


def main(argv: list[str]) -> int:
    p = argparse.ArgumentParser(description="Analyze dumped AMD Zen RISC86 OpQuads into xspe cost/decomp forms.")
    p.add_argument("--in", dest="inp", required=True, help="Input OpQuad hex listing file")
    p.add_argument("--arch", choices=sorted(ARCH_GEN.keys()), default="zen4", help="Target Zen generation")
    p.add_argument("--format", choices=("lisp", "md"), default="lisp", help="Output format")
    p.add_argument("--out", default="-", help="Output file path ('-' for stdout)")
    a = p.parse_args(argv)
    gen = ARCH_GEN[a.arch]
    with open(a.inp, "r", encoding="utf-8") as f:
        entries = parse_text_dump(f.readlines())
    rendered = emit_lisp(entries, gen) if a.format == "lisp" else emit_md(entries, gen)
    if a.out == "-":
        sys.stdout.write(rendered)
    else:
        with open(a.out, "w", encoding="utf-8") as f:
            f.write(rendered)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
