#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Verify a Mach-O 64-bit executable written by cbcaot/cbcaot_a64 --macho (tools/cbcaot/machoexe.lisp)."""

import argparse
import hashlib
import math
import struct
import subprocess
import sys

MH_MAGIC_64 = 0xFEEDFACF
CPU_TYPE_X86_64 = 0x01000007
CPU_TYPE_ARM64 = 0x0100000C
CPU_SUBTYPE_X86_64_ALL = 3
CPU_SUBTYPE_ARM64_ALL = 0
MH_EXECUTE = 2
MH_FLAGS_EXPECTED = 0x00200085  # MH_NOUNDEFS | MH_DYLDLINK | MH_TWOLEVEL | MH_PIE

LC_SYMTAB = 0x2
LC_DYSYMTAB = 0xB
LC_LOAD_DYLIB = 0xC
LC_LOAD_DYLINKER = 0xE
LC_SEGMENT_64 = 0x19
LC_CODE_SIGNATURE = 0x1D
LC_BUILD_VERSION = 0x32
LC_DYLD_INFO_ONLY = 0x80000022
LC_MAIN = 0x80000028

CSMAGIC_EMBEDDED_SIGNATURE = 0xFADE0CC0
CSMAGIC_CODEDIRECTORY = 0xFADE0C02
CBCLINK1_MAGIC = 0x314B4E494C434243


def cstr(buf, off):
    end = buf.index(b"\x00", off)
    return buf[off:end].decode("ascii")


def read_uleb128(buf, pos):
    val = 0
    shift = 0
    while True:
        b = buf[pos]
        pos += 1
        val |= (b & 0x7F) << shift
        if (b & 0x80) == 0:
            return val, pos
        shift += 7


def read_sleb128(buf, pos):
    val = 0
    shift = 0
    while True:
        b = buf[pos]
        pos += 1
        val |= (b & 0x7F) << shift
        shift += 7
        if (b & 0x80) == 0:
            if b & 0x40:
                val -= 1 << shift
            return val, pos


def decode_adrp_target(insn, pc):
    assert (insn & 0x9F000000) == 0x90000000, f"expected ADRP at {pc:#x}, got {insn:#x}"
    immlo = (insn >> 29) & 3
    immhi = (insn >> 5) & 0x7FFFF
    imm = (immhi << 2) | immlo
    if imm & (1 << 20):
        imm -= 1 << 21
    return (pc & ~0xFFF) + (imm << 12)


def parse_rebase(buf):
    pos = 0
    seg_idx = 0
    seg_off = 0
    rtype = 0
    entries = []
    while pos < len(buf):
        b = buf[pos]
        pos += 1
        op = b & 0xF0
        imm = b & 0x0F
        if op == 0x00:
            break
        elif op == 0x10:
            rtype = imm
        elif op == 0x20:
            seg_idx = imm
            seg_off, pos = read_uleb128(buf, pos)
        elif op == 0x50:
            for _ in range(imm):
                entries.append((seg_idx, seg_off, rtype))
                seg_off += 8
        else:
            raise AssertionError(f"unexpected rebase opcode {b:#x}")
    return entries


def parse_bind(buf):
    pos = 0
    dylib = 0
    seg_idx = 0
    seg_off = 0
    btype = 0
    addend = 0
    sym = ""
    entries = []
    while pos < len(buf):
        b = buf[pos]
        pos += 1
        op = b & 0xF0
        imm = b & 0x0F
        if op == 0x00:
            break
        elif op == 0x10:
            dylib = imm
        elif op == 0x40:
            end = buf.index(b"\x00", pos)
            sym = buf[pos:end].decode("ascii")
            pos = end + 1
        elif op == 0x50:
            btype = imm
        elif op == 0x60:
            addend, pos = read_sleb128(buf, pos)
        elif op == 0x70:
            seg_idx = imm
            seg_off, pos = read_uleb128(buf, pos)
        elif op == 0x90:
            entries.append((dylib, seg_idx, seg_off, btype, sym, addend))
            seg_off += 8
        else:
            raise AssertionError(f"unexpected bind opcode {b:#x}")
    return entries


def verify(path, arch, objdump=None, readobj=None):
    data = open(path, "rb").read()
    assert len(data) >= 32, "Mach-O truncated"
    magic, cputype, cpusubtype, filetype, ncmds, sizeofcmds, flags, reserved = struct.unpack_from("<IIIIIIII", data, 0)
    assert magic == MH_MAGIC_64, f"bad magic {magic:#x}"
    if arch == "arm64":
        exp_cpu, exp_sub, page_align = CPU_TYPE_ARM64, CPU_SUBTYPE_ARM64_ALL, 0x4000
    elif arch == "x86_64":
        exp_cpu, exp_sub, page_align = CPU_TYPE_X86_64, CPU_SUBTYPE_X86_64_ALL, 0x1000
    else:
        raise ValueError(f"unknown arch {arch}")

    assert cputype == exp_cpu, f"cputype {cputype:#x} != {exp_cpu:#x}"
    assert cpusubtype == exp_sub, f"cpusubtype {cpusubtype:#x} != {exp_sub:#x}"
    assert filetype == MH_EXECUTE, f"filetype {filetype} != MH_EXECUTE(2)"
    assert ncmds == 12, f"ncmds {ncmds} != 12"
    assert sizeofcmds % 8 == 0 and 32 + sizeofcmds <= len(data), "bad sizeofcmds"
    assert flags == MH_FLAGS_EXPECTED, f"flags {flags:#x} != {MH_FLAGS_EXPECTED:#x}"
    assert reserved == 0

    segs = {}
    secs = {}
    cmds = {}
    pos = 32
    for _ in range(ncmds):
        cmd, cmdsize = struct.unpack_from("<II", data, pos)
        assert cmdsize >= 8 and cmdsize % 8 == 0 and pos + cmdsize <= 32 + sizeofcmds
        if cmd == LC_SEGMENT_64:
            segname = data[pos + 8 : pos + 24].split(b"\x00", 1)[0].decode("ascii")
            vmaddr, vmsize, fileoff, filesize, maxprot, initprot, nsects, segflags = struct.unpack_from(
                "<QQQQIIII", data, pos + 24
            )
            segs[segname] = (vmaddr, vmsize, fileoff, filesize, maxprot, initprot, nsects, segflags)
            spos = pos + 72
            for _s in range(nsects):
                sectname = data[spos : spos + 16].split(b"\x00", 1)[0].decode("ascii")
                ssegname = data[spos + 16 : spos + 32].split(b"\x00", 1)[0].decode("ascii")
                assert ssegname == segname
                saddr, ssize, soff, salign, reloff, nreloc, sflags, r1, r2, r3 = struct.unpack_from(
                    "<QQIIIIIIII", data, spos + 32
                )
                secs[(segname, sectname)] = (saddr, ssize, soff, salign, sflags, r1, r2)
                spos += 80
        else:
            cmds[cmd] = data[pos : pos + cmdsize]
        pos += cmdsize
    assert pos == 32 + sizeofcmds

    # 1. Segments and W^X + page alignment
    assert set(segs.keys()) == {"__PAGEZERO", "__TEXT", "__DATA", "__LINKEDIT"}
    pz = segs["__PAGEZERO"]
    assert pz[:6] == (0, 0x100000000, 0, 0, 0, 0), f"bad __PAGEZERO: {pz}"

    tx = segs["__TEXT"]
    assert tx[0] == 0x100000000 and tx[2] == 0, f"bad __TEXT base/off: {tx}"
    assert tx[1] % page_align == 0 and tx[3] % page_align == 0 and tx[1] == tx[3], f"__TEXT not {page_align:#x}-aligned: {tx}"
    assert tx[4] == 5 and tx[5] == 5, f"__TEXT W^X violation (maxprot={tx[4]}, initprot={tx[5]})"

    da = segs["__DATA"]
    assert da[0] == tx[0] + tx[1] and da[2] == tx[3], f"__DATA not contiguous after __TEXT: {da}"
    assert da[0] % page_align == 0 and da[1] % page_align == 0 and da[2] % page_align == 0 and da[3] % page_align == 0
    assert da[1] >= da[3]
    assert da[4] == 3 and da[5] == 3, f"__DATA W^X violation (maxprot={da[4]}, initprot={da[5]})"

    le = segs["__LINKEDIT"]
    assert le[0] == da[0] + da[1] and le[2] == da[2] + da[3]
    assert le[0] % page_align == 0 and le[1] % page_align == 0 and le[2] % page_align == 0
    assert le[2] + le[3] == len(data), f"__LINKEDIT end {le[2] + le[3]} != EOF {len(data)}"
    assert le[4] == 1 and le[5] == 1, f"__LINKEDIT W^X violation (maxprot={le[4]}, initprot={le[5]})"

    # Sections
    for key in (
        ("__TEXT", "__text"),
        ("__TEXT", "__stubs"),
        ("__TEXT", "__const"),
        ("__DATA", "__got"),
        ("__DATA", "__data"),
        ("__DATA", "__bss"),
    ):
        assert key in secs, f"missing section {key}"
    bss = secs[("__DATA", "__bss")]
    assert bss[2] == 0 and (bss[4] & 0xFF) == 1, f"__bss must be S_ZEROFILL with offset=0: {bss}"

    # 2. Dylinker, Dylib, Build Version, Main
    dylinker_cmd = cmds[LC_LOAD_DYLINKER]
    dyl_off = struct.unpack_from("<I", dylinker_cmd, 8)[0]
    assert cstr(dylinker_cmd, dyl_off) == "/usr/lib/dyld"

    dylib_cmd = cmds[LC_LOAD_DYLIB]
    dlb_off = struct.unpack_from("<I", dylib_cmd, 8)[0]
    assert cstr(dylib_cmd, dlb_off) == "/usr/lib/libSystem.B.dylib"

    bv_cmd = cmds[LC_BUILD_VERSION]
    platform, minos, sdk, ntools = struct.unpack_from("<IIII", bv_cmd, 8)
    assert platform == 1, f"expected PLATFORM_MACOS(1), got {platform}"
    assert minos >= 0x000B0000 and sdk >= minos

    main_cmd = cmds[LC_MAIN]
    entryoff, stacksize = struct.unpack_from("<QQ", main_cmd, 8)
    text_sec = secs[("__TEXT", "__text")]
    assert text_sec[2] <= entryoff < text_sec[2] + text_sec[1], f"LC_MAIN entryoff {entryoff:#x} outside __text"
    main_va = tx[0] + entryoff

    # 3. LC_SYMTAB and LC_DYSYMTAB
    symoff, nsyms, stroff, strsize = struct.unpack_from("<IIII", cmds[LC_SYMTAB], 8)
    iloc, nloc, iext, nextdef, iund, nund = struct.unpack_from("<IIIIII", cmds[LC_DYSYMTAB], 8)
    indoff, nind = struct.unpack_from("<II", cmds[LC_DYSYMTAB], 56)
    assert iloc == 0 and iext == nloc and iund == nloc + nextdef and iund + nund == nsyms
    strtab = data[stroff : stroff + strsize]
    syms = []
    for i in range(nsyms):
        n_strx, n_type, n_sect, n_desc, n_val = struct.unpack_from("<IBBHQ", data, symoff + i * 16)
        name = cstr(strtab, n_strx)
        assert name.startswith("_"), f"Mach-O symbol lacks leading '_': {name}"
        syms.append((name, n_type, n_sect, n_desc, n_val))
    sym_by_name = {s[0]: (i, s) for i, s in enumerate(syms)}
    assert "_main" in sym_by_name and sym_by_name["_main"][1][4] == main_va
    for req in ("_cbc_aot_link", "_cbc_aot_image", "_cbc_aot_desc", "_cbc_aot_table", "_cbc_aot_text", "_cbc_aot_home", "_cbc_aot_fns"):
        assert req in sym_by_name and sym_by_name[req][1][1] == 0x0F, f"missing external defined symbol {req}"
    assert "_cbc_aot_shared_main" in sym_by_name and sym_by_name["_cbc_aot_shared_main"][1][1] == 0x01

    # Indirect symbols match __stubs and __got
    stubs_sec = secs[("__TEXT", "__stubs")]
    got_sec = secs[("__DATA", "__got")]
    stub_sz = 12 if arch == "arm64" else 6
    n_stubs = stubs_sec[1] // stub_sz
    n_got = got_sec[1] // 8
    assert n_got == n_stubs + 1 and nind == n_stubs + n_got
    ind_syms = struct.unpack_from(f"<{nind}I", data, indoff)
    assert syms[ind_syms[n_stubs]][0] == "_cbc_aot_shared_main"
    for p in range(n_stubs):
        assert ind_syms[p] == ind_syms[n_stubs + 1 + p], f"stub[{p}] and got[{p+1}] indirect symbol mismatch"

    # 4. LC_DYLD_INFO_ONLY: rebase & bind opcodes
    rebase_off, rebase_sz, bind_off, bind_sz = struct.unpack_from("<IIII", cmds[LC_DYLD_INFO_ONLY], 8)
    rebases = parse_rebase(data[rebase_off : rebase_off + rebase_sz])
    binds = parse_bind(data[bind_off : bind_off + bind_sz])
    assert len(rebases) >= 6, f"expected >= 6 rebases (CBCLINK1), got {len(rebases)}"
    assert all(seg == 2 and rt == 1 for seg, _off, rt in rebases)
    bind_by_off = {off: (dylib, seg, sym, addend) for dylib, seg, off, _bt, sym, addend in binds}
    assert 0 in bind_by_off and bind_by_off[0][2] == "_cbc_aot_shared_main"
    for p in range(n_stubs):
        exp_sym = syms[ind_syms[p]][0]
        assert 8 * (p + 1) in bind_by_off and bind_by_off[8 * (p + 1)][2] == exp_sym

    # 5. Verify _main prologue + CBCLINK1 + GOT[0] + __stubs disassembly
    link_va = sym_by_name["_cbc_aot_link"][1][4]
    link_file_off = da[2] + (link_va - da[0])
    assert struct.unpack_from("<Q", data, link_file_off)[0] == CBCLINK1_MAGIC
    got_va = got_sec[0]

    if arch == "arm64":
        insns = struct.unpack_from("<9I", data, entryoff)
        assert insns[0] == 0xA9BF7BFD and insns[1] == 0x910003FD, f"bad arm64 _main prologue: {insns[:2]}"
        got_link = decode_adrp_target(insns[2], main_va + 8) + ((insns[3] >> 10) & 0xFFF)
        assert got_link == link_va, f"arm64 _main link addr {got_link:#x} != {link_va:#x}"
        got_g0 = decode_adrp_target(insns[4], main_va + 16) + (((insns[5] >> 10) & 0xFFF) << 3)
        assert got_g0 == got_va, f"arm64 _main GOT[0] {got_g0:#x} != {got_va:#x}"
        assert insns[6] == 0xD63F0200 and insns[7] == 0xA8C17BFD and insns[8] == 0xD65F03C0
        for p in range(n_stubs):
            poff = stubs_sec[2] + 12 * p
            pva = stubs_sec[0] + 12 * p
            pi = struct.unpack_from("<3I", data, poff)
            target = decode_adrp_target(pi[0], pva) + (((pi[1] >> 10) & 0xFFF) << 3)
            assert target == got_va + 8 * (p + 1), f"arm64 stub[{p}] targets {target:#x} != {got_va + 8*(p+1):#x}"
            assert pi[2] == 0xD61F0200
    else:
        b = data[entryoff : entryoff + 19]
        assert b[:4] == b"\x55\x48\x89\xe5", f"bad x86_64 _main prologue: {b[:4].hex()}"
        assert b[4:7] == b"\x48\x8d\x0d", "expected lea rcx, [rip+disp32]"
        d_link = struct.unpack_from("<i", b, 7)[0]
        assert main_va + 11 + d_link == link_va, f"x86_64 _main link target mismatch"
        assert b[11:13] == b"\xff\x15", "expected call [rip+disp32]"
        d_got = struct.unpack_from("<i", b, 13)[0]
        assert main_va + 17 + d_got == got_va, f"x86_64 _main GOT[0] target mismatch"
        assert b[17:19] == b"\x5d\xc3", "expected pop rbp; ret"
        for p in range(n_stubs):
            poff = stubs_sec[2] + 6 * p
            pva = stubs_sec[0] + 6 * p
            sb = data[poff : poff + 6]
            assert sb[:2] == b"\xff\x25", f"x86_64 stub[{p}] bad opcode {sb[:2].hex()}"
            disp = struct.unpack_from("<i", sb, 2)[0]
            assert pva + 6 + disp == got_va + 8 * (p + 1), f"x86_64 stub[{p}] GOT target mismatch"

    # 6. LC_CODE_SIGNATURE: full SuperBlob + CodeDirectory + SHA-256 verification of EVERY page
    cs_off, cs_size = struct.unpack_from("<II", cmds[LC_CODE_SIGNATURE], 8)
    assert cs_off % 16 == 0 and cs_off + cs_size == len(data), f"bad LC_CODE_SIGNATURE bounds ({cs_off:#x}+{cs_size:#x} != {len(data):#x})"
    sb_magic, sb_len, sb_cnt, bi_type, bi_off = struct.unpack_from(">IIIII", data, cs_off)
    assert sb_magic == CSMAGIC_EMBEDDED_SIGNATURE and sb_len == cs_size and sb_cnt == 1
    assert bi_type == 0 and bi_off == 20

    cd_pos = cs_off + bi_off
    (
        cd_magic,
        cd_len,
        cd_ver,
        cd_flags,
        hash_off,
        ident_off,
        n_special,
        n_code,
        code_limit,
        hash_sz,
        hash_type,
        cs_plat,
        cs_page_shift,
        _sp2,
        scatter_off,
        team_off,
        _sp3,
        code_limit64,
        exec_base,
        exec_limit,
        exec_flags,
    ) = struct.unpack_from(">IIIIIIIIIbbbbIIIIQQQQ", data, cd_pos)
    assert cd_magic == CSMAGIC_CODEDIRECTORY and cd_len == cs_size - 20
    assert cd_ver == 0x00020400 and cd_flags == 0x00020002
    assert n_special == 0 and hash_sz == 32 and hash_type == 2 and cs_page_shift == 12
    assert code_limit == cs_off and code_limit64 == 0
    assert exec_base == 0 and exec_limit == tx[3] and exec_flags == 1
    assert cstr(data, cd_pos + ident_off) == "cbc-aot"
    exp_slots = math.ceil(cs_off / 4096)
    assert n_code == exp_slots, f"nCodeSlots {n_code} != {exp_slots}"
    for p in range(n_code):
        chunk = data[p * 4096 : min((p + 1) * 4096, cs_off)]
        exp_digest = hashlib.sha256(chunk).digest()
        got_digest = data[cd_pos + hash_off + 32 * p : cd_pos + hash_off + 32 * (p + 1)]
        assert got_digest == exp_digest, f"CodeDirectory SHA-256 mismatch on page {p}"

    # 7. External LLVM toolchain cross-check (llvm-objdump / llvm-readobj)
    if objdump:
        od = subprocess.run(
            [
                objdump,
                "--macho",
                "--private-headers",
                "--rebase",
                "--bind",
                "--indirect-symbols",
                "--syms",
                "--disassemble-symbols=_main",
                path,
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        assert od.returncode == 0, f"llvm-objdump failed ({od.returncode}):\n{od.stderr}\n{od.stdout}"
        out = od.stdout
        assert "MH_MAGIC_64" in out and "EXECUTE" in out and "PIE" in out
        assert "LC_CODE_SIGNATURE" in out and "LC_MAIN" in out and "LC_BUILD_VERSION" in out
        assert "/usr/lib/dyld" in out and "/usr/lib/libSystem.B.dylib" in out
        assert "_cbc_aot_shared_main" in out and "_main:" in out
        if arch == "arm64":
            assert "stp\tx29, x30" in out and "blr\tx16" in out
        else:
            assert "pushq\t%rbp" in out and "movq\t%rsp, %rbp" in out

    if readobj:
        ro = subprocess.run([readobj, "--file-headers", "--sections", path], capture_output=True, text=True, check=False)
        assert ro.returncode == 0, f"llvm-readobj failed ({ro.returncode}):\n{ro.stderr}\n{ro.stdout}"

    print(
        f"OK: {path} (Mach-O 64 {arch}, align={page_align:#x}, rebases={len(rebases)}, "
        f"binds={len(binds)}, stubs={n_stubs}, syms={nsyms}, cs_pages={n_code}, entry={main_va:#x})"
    )


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("path")
    ap.add_argument("arch", choices=["x86_64", "arm64"])
    ap.add_argument("--objdump", default="")
    ap.add_argument("--readobj", default="")
    args = ap.parse_args()
    verify(args.path, args.arch, args.objdump or None, args.readobj or None)


if __name__ == "__main__":
    main()
