#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Verify an AArch64 ET_DYN shared library written by cbcaot_a64 --shared (tools/cbcaot/elfso.lisp)."""

import struct
import sys

EM_AARCH64 = 183
ET_DYN = 3
PT_LOAD = 1
PT_DYNAMIC = 2
PT_PHDR = 6
PT_GNU_STACK = 0x6474E551
DT_NULL = 0
DT_NEEDED = 1
DT_HASH = 4
DT_STRTAB = 5
DT_SYMTAB = 6
DT_RELA = 7
DT_RELASZ = 8
DT_RELAENT = 9
DT_STRSZ = 10
DT_SYMENT = 11
DT_TEXTREL = 22
DT_FLAGS = 30
DT_GNU_HASH = 0x6FFFFEF5
DT_RELACOUNT = 0x6FFFFFF9
DT_FLAGS_1 = 0x6FFFFFFB
R_AARCH64_GLOB_DAT = 1025
R_AARCH64_RELATIVE = 1027
CBCLINK1_MAGIC = 0x314B4E494C434243


def cstr(buf, off):
    end = buf.index(b"\x00", off)
    return buf[off:end].decode("ascii")


def elf_hash(name):
    h = 0
    for b in name.encode("ascii"):
        h = ((h << 4) + b) & 0xFFFFFFFF
        g = h & 0xF0000000
        if g:
            h ^= g >> 24
        h &= ~g & 0xFFFFFFFF
    return h


def gnu_hash(name):
    h = 5381
    for b in name.encode("ascii"):
        h = (h * 33 + b) & 0xFFFFFFFF
    return h


def decode_adrp_target(insn, pc):
    assert (insn & 0x9F000000) == 0x90000000, f"expected ADRP at {pc:#x}, got {insn:#x}"
    immlo = (insn >> 29) & 3
    immhi = (insn >> 5) & 0x7FFFF
    imm = (immhi << 2) | immlo
    if imm & (1 << 20):
        imm -= 1 << 21
    return (pc & ~0xFFF) + (imm << 12)


def verify(path, expected_needed):
    data = open(path, "rb").read()
    assert len(data) >= 64, "ELF truncated"
    assert data[:4] == b"\x7fELF", "bad ELF magic"
    assert data[4] == 2 and data[5] == 1 and data[6] == 1, "not ELF64 LE v1"

    e_type, e_machine, e_version, e_entry, e_phoff, e_shoff, e_flags, e_ehsize, e_phentsize, e_phnum, e_shentsize, e_shnum, e_shstrndx = struct.unpack_from(
        "<HHIQQQIHHHHHH", data, 16
    )
    assert e_type == ET_DYN, f"expected ET_DYN(3), got {e_type}"
    assert e_machine == EM_AARCH64, f"expected EM_AARCH64(183), got {e_machine}"
    assert e_entry == 0, f"expected e_entry=0, got {e_entry:#x}"
    assert e_phoff == 64 and e_phentsize == 56 and e_phnum == 6, "unexpected PHDR geometry"
    assert e_shentsize == 64 and e_shnum == 13 and e_shstrndx == 12, "unexpected SHDR geometry"
    assert e_shoff + e_shnum * 64 == len(data), "section headers do not end at EOF"

    phdrs = []
    for i in range(e_phnum):
        phdrs.append(struct.unpack_from("<IIQQQQQQ", data, e_phoff + i * 56))
    loads = [p for p in phdrs if p[0] == PT_LOAD]
    assert len(loads) == 3, f"expected 3 PT_LOAD segments, got {len(loads)}"
    for p_type, p_flags, p_off, p_va, p_pa, p_fsz, p_msz, p_align in loads:
        assert p_align == 0x4000, f"PT_LOAD align {p_align:#x} != 0x4000"
        assert (p_flags & 3) != 3, "W^X violation in PT_LOAD"
        assert p_off == p_va, f"expected p_off==p_va ({p_off:#x} != {p_va:#x})"
    assert [p[1] for p in loads] == [4, 5, 6], f"expected R/RX/RW PT_LOADs, got {[p[1] for p in loads]}"

    gnu_stacks = [p for p in phdrs if p[0] == PT_GNU_STACK]
    assert len(gnu_stacks) == 1 and gnu_stacks[0][1] == 6, "PT_GNU_STACK must be RW (non-executable)"

    shstr_hdr = struct.unpack_from("<IIQQQQIIQQ", data, e_shoff + e_shstrndx * 64)
    shstr = data[shstr_hdr[4] : shstr_hdr[4] + shstr_hdr[5]]
    secs = {}
    for i in range(e_shnum):
        sh = struct.unpack_from("<IIQQQQIIQQ", data, e_shoff + i * 64)
        name = cstr(shstr, sh[0])
        secs[name] = (i, sh)
    for req in (".hash", ".gnu.hash", ".dynsym", ".dynstr", ".rela.dyn", ".text", ".plt", ".dynamic", ".got", ".data", ".bss", ".shstrtab"):
        assert req in secs, f"missing section {req}"

    # Parse .dynamic
    dyn_sh = secs[".dynamic"][1]
    dyn = {}
    needed = []
    pos = dyn_sh[4]
    while pos < dyn_sh[4] + dyn_sh[5]:
        tag, val = struct.unpack_from("<QQ", data, pos)
        pos += 16
        if tag == DT_NULL:
            break
        if tag == DT_NEEDED:
            needed.append(val)
        else:
            dyn[tag] = val
    assert DT_TEXTREL not in dyn, "DT_TEXTREL is forbidden"
    assert dyn[DT_FLAGS] & 0x8, "DF_BIND_NOW missing"
    assert dyn[DT_FLAGS_1] & 0x1, "DF_1_NOW missing"

    dynstr_sh = secs[".dynstr"][1]
    dynstr = data[dynstr_sh[4] : dynstr_sh[4] + dynstr_sh[5]]
    needed_names = [cstr(dynstr, off) for off in needed]
    assert needed_names == [expected_needed], f"DT_NEEDED {needed_names} != [{expected_needed}]"

    # Parse .dynsym
    dynsym_sh = secs[".dynsym"][1]
    n_dynsym = dynsym_sh[5] // 24
    syms = []
    for i in range(n_dynsym):
        st_name, st_info, st_other, st_shndx, st_value, st_size = struct.unpack_from(
            "<IBBHQQ", data, dynsym_sh[4] + i * 24
        )
        syms.append((cstr(dynstr, st_name), st_info, st_shndx, st_value, st_size))
    sym_map = {s[0]: (i, s) for i, s in enumerate(syms)}
    assert "cbc_aot_main" in sym_map, "cbc_aot_main not exported"
    main_idx, main_sym = sym_map["cbc_aot_main"]
    assert main_sym[1] == 0x12 and main_sym[2] == secs[".text"][0] and main_sym[4] == 20, f"bad cbc_aot_main: {main_sym}"
    for imp in ("cbc_aot_shared_main", "aot_cbc_sys"):
        assert imp in sym_map and sym_map[imp][1][2] == 0, f"missing undefined import {imp}"

    # Simulate SysV .hash lookup
    hash_sh = secs[".hash"][1]
    nbucket, nchain = struct.unpack_from("<II", data, hash_sh[4])
    assert nchain == n_dynsym, f"SysV hash nchain {nchain} != {n_dynsym}"
    buckets = struct.unpack_from(f"<{nbucket}I", data, hash_sh[4] + 8)
    chains = struct.unpack_from(f"<{nchain}I", data, hash_sh[4] + 8 + 4 * nbucket)

    def sysv_lookup(target):
        idx = buckets[elf_hash(target) % nbucket]
        while idx != 0:
            if syms[idx][0] == target:
                return idx
            idx = chains[idx]
        return None

    assert sysv_lookup("cbc_aot_main") == main_idx, "SysV hash failed to find cbc_aot_main"
    assert sysv_lookup("no_such_symbol") is None, "SysV hash falsely matched missing symbol"

    # Simulate GNU .gnu.hash lookup
    gh_sh = secs[".gnu.hash"][1]
    g_nbuckets, g_symoffset, g_bloom_sz, g_bloom_shift = struct.unpack_from("<IIII", data, gh_sh[4])
    assert g_symoffset == main_idx, f"GNU hash symoffset {g_symoffset} != {main_idx}"
    g_bloom = struct.unpack_from(f"<{g_bloom_sz}Q", data, gh_sh[4] + 16)
    g_buckets = struct.unpack_from(f"<{g_nbuckets}I", data, gh_sh[4] + 16 + 8 * g_bloom_sz)
    g_chains = struct.unpack_from(f"<{n_dynsym - g_symoffset}I", data, gh_sh[4] + 16 + 8 * g_bloom_sz + 4 * g_nbuckets)

    def gnu_lookup(target):
        h = gnu_hash(target)
        word = g_bloom[(h // 64) % g_bloom_sz]
        mask = (1 << (h & 63)) | (1 << ((h >> g_bloom_shift) & 63))
        if (word & mask) != mask:
            return None
        idx = g_buckets[h % g_nbuckets]
        if idx < g_symoffset:
            return None
        while True:
            ch = g_chains[idx - g_symoffset]
            if (ch & ~1) == (h & ~1) and syms[idx][0] == target:
                return idx
            if ch & 1:
                return None
            idx += 1

    assert gnu_lookup("cbc_aot_main") == main_idx, "GNU hash failed to find cbc_aot_main"
    assert gnu_lookup("no_such_symbol") is None, "GNU hash falsely matched missing symbol"

    # Parse .rela.dyn
    rela_sh = secs[".rela.dyn"][1]
    n_rela = rela_sh[5] // 24
    relas = [struct.unpack_from("<QQq", data, rela_sh[4] + i * 24) for i in range(n_rela)]
    relacount = dyn[DT_RELACOUNT]
    assert relacount >= 6, f"DT_RELACOUNT {relacount} < 6"
    for i in range(relacount):
        assert (relas[i][1] & 0xFFFFFFFF) == R_AARCH64_RELATIVE, f"reloc {i} not R_AARCH64_RELATIVE"
    got_relocs = {}
    for off, info, addend in relas[relacount:]:
        rtype = info & 0xFFFFFFFF
        rsym = info >> 32
        if rtype == R_AARCH64_GLOB_DAT:
            got_relocs[off] = syms[rsym][0]
    got_sh = secs[".got"][1]
    assert got_relocs.get(got_sh[3]) == "cbc_aot_shared_main", "GOT[0] must bind cbc_aot_shared_main"

    # Decode cbc_aot_main stub: adrp x3; add x3, x3, lo12; adrp x16; ldr x16, [x16, lo12]; br x16
    main_va = main_sym[3]
    insns = struct.unpack_from("<5I", data, main_va)
    link_va = decode_adrp_target(insns[0], main_va) + ((insns[1] >> 10) & 0xFFF)
    assert (insns[1] & 0xFFC003FF) == 0x91000063, f"expected add x3, x3, #lo12, got {insns[1]:#x}"
    magic = struct.unpack_from("<Q", data, link_va)[0]
    assert magic == CBCLINK1_MAGIC, f"bad CBCLINK1 magic at {link_va:#x}: {magic:#x}"
    got0_va = decode_adrp_target(insns[2], main_va + 8) + (((insns[3] >> 10) & 0xFFF) << 3)
    assert got0_va == got_sh[3], f"cbc_aot_main GOT target {got0_va:#x} != {got_sh[3]:#x}"
    assert insns[4] == 0xD61F0200, "cbc_aot_main must end with br x16"

    # Decode every .plt stub
    plt_sh = secs[".plt"][1]
    n_plt = plt_sh[5] // 16
    assert n_plt >= 1, "expected at least one PLT stub"
    for p in range(n_plt):
        pva = plt_sh[3] + 16 * p
        pi = struct.unpack_from("<4I", data, pva)
        gva = decode_adrp_target(pi[0], pva) + (((pi[1] >> 10) & 0xFFF) << 3)
        assert gva == got_sh[3] + 8 * (p + 1), f"PLT[{p}] targets {gva:#x}, expected {got_sh[3] + 8 * (p + 1):#x}"
        assert gva in got_relocs, f"PLT[{p}] GOT slot {gva:#x} missing R_AARCH64_GLOB_DAT"
        assert pi[2] == 0xD61F0200 and pi[3] == 0xD503201F, f"PLT[{p}] bad tail {pi[2]:#x} {pi[3]:#x}"

    print(
        f"OK: {path} (ET_DYN AArch64, DT_NEEDED={expected_needed}, "
        f"relacount={relacount}, got={len(got_relocs)}, plt={n_plt}, cbc_aot_main={main_va:#x})"
    )


if __name__ == "__main__":
    verify(sys.argv[1], sys.argv[2])
