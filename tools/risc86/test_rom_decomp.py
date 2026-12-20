#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Unit tests for tools/risc86/rom_decomp.py using synthetic OpQuad encodings (no vendor ROMs)."""

import os
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rom_decomp as rd

NOP = 0x007F9C0000000000
SEQ_HALT = 0x000F0000
SEQ_REL1 = 0x00100001


def enc_regop(op: int, r2: int, r1: int, r0: int, sz: int = 3, ss: int = 0) -> int:
    szmsb = (sz >> 1) & 1
    cc = 0xF if ss else 0
    return ((7 << 59) | (op << 47) | (szmsb << 44) | (sz << 42)
            | (ss << 41) | (cc << 37) | (1 << 36) | (r2 << 31) | (r1 << 26) | (r0 << 21))


def enc_ld(r2: int, seg: int, r1: int, cls: int = 2) -> int:
    return ((cls << 59) | (6 << 52) | (0x3C << 46) | (1 << 45) | (1 << 44)
            | (3 << 42) | (1 << 37) | (1 << 36) | (r2 << 31) | (r1 << 26) | (1 << 15) | (seg << 10))


def test_single_and_multi_quad():
    # 1. ADD r64, r64 -> 1 alu uop, lat 1, rtp 0.25 on zen4, 0.167 on zen5
    add_q = [(enc_regop(0x5F, 16, 16, 17, ss=1), NOP, NOP, NOP, SEQ_HALT)]
    r4 = rd.analyze_quads(add_q, 4)
    assert r4["quads"] == 1 and r4["uops"] == 1 and r4["crit_lat"] == 1
    assert r4["rtp_mcyc"] == 250 and r4["ss_syncs"] == 1
    assert r4["ports"] == "ALU0 ALU1 ALU2 ALU3"
    r5 = rd.analyze_quads(add_q, 5)
    assert r5["rtp_mcyc"] == 167 and r5["ports"] == "ALU0 ALU1 ALU2 ALU3 ALU4 ALU5"

    # 2. MOVBE (load + bswap RAW chain): lat 4 + 1 = 5, 2 uops
    movbe_q = [(enc_ld(0, 6, 19), enc_regop(0xA9, 16, 0, 0), NOP, NOP, SEQ_HALT)]
    rm = rd.analyze_quads(movbe_q, 4)
    assert rm["uops"] == 2 and rm["crit_lat"] == 5 and rm["rtp_mcyc"] == 334
    assert rm["ports"] == "ALU0 ALU1 ALU2 ALU3 AGU0 AGU1 AGU2"

    # 3. Multi-quad MS read (2 quads, ms:0x262 -> lat 6 on zen4, 8 on zen2)
    ms_q = [
        (enc_ld(1, 5, 0), enc_regop(0xA0, 16, 1, 0, sz=2), NOP, NOP, SEQ_REL1),
        (enc_regop(0x48, 18, 1, 0), NOP, NOP, NOP, SEQ_HALT),
    ]
    rms4 = rd.analyze_quads(ms_q, 4)
    rms2 = rd.analyze_quads(ms_q, 2)
    assert rms4["quads"] == 2 and rms4["uops"] == 3 and rms4["crit_lat"] == 7 and rms4["rtp_mcyc"] == 6000
    assert rms2["crit_lat"] == 9 and rms2["rtp_mcyc"] == 8000

    # 4. End-to-end CLI parse + Lisp & Markdown emission
    sample = (
        "# synthetic test\n"
        "entry x86-add-rr :alu\n"
        f"quad {add_q[0][0]:016x} {NOP:016x} {NOP:016x} {NOP:016x} {SEQ_HALT:08x}\n"
    )
    with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False) as tf:
        tf.write(sample)
        in_path = tf.name
    try:
        entries = rd.parse_text_dump(open(in_path, encoding="utf-8").readlines())
        lisp_out = rd.emit_lisp(entries, 4)
        md_out = rd.emit_md(entries, 4)
        assert "(defx86decomp x86-add-rr (:xclass :alu :source :rom" in lisp_out
        assert "| `x86-add-rr` | `:alu` | 1 | 1 | 1 | 0.250 | 1 | `ALU0 ALU1 ALU2 ALU3` |" in md_out
    finally:
        os.unlink(in_path)


if __name__ == "__main__":
    test_single_and_multi_quad()
    print("risc86_rom_decomp: all checks passed")
