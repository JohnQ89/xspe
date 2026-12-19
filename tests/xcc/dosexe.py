#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Verify a DJGPP 32-bit COFF executable emitted by cbcaot --dos (tools/cbcaot/dosexe.lisp, N7)."""
import shutil
import struct
import subprocess
import sys
from pathlib import Path


def read_cstr(buf: bytes, off: int) -> str:
    end = buf.index(0, off)
    return buf[off:end].decode("ascii")


def verify_coff(data: bytes, path: Path | None = None) -> None:
    assert len(data) >= 168, f"file too small: {len(data)}"
    # 1. COFF IMAGE_FILE_HEADER (20 bytes)
    mach, nscns, timdat, symptr, nsyms, opthdr, flags = struct.unpack_from("<HHIIIHH", data, 0)
    assert mach == 0x014C, f"expected IMAGE_FILE_MACHINE_I386 (0x014C), got 0x{mach:04X}"
    assert nscns == 3, f"expected 3 sections, got {nscns}"
    assert timdat == 0, f"expected deterministic timestamp 0, got {timdat}"
    assert opthdr == 28, f"expected 28-byte DJGPP AOUTHDR, got {opthdr}"
    assert flags == 0x0103, f"expected flags 0x0103 (F_RELFLG|F_EXEC|F_AR32WR), got 0x{flags:04X}"
    assert nsyms >= 9, f"expected >= 9 COFF symbols, got {nsyms}"

    # 2. 28-byte DJGPP AOUTHDR (ZMAGIC = 0x010B)
    amagic, vstamp, tsize, dsize, bsize, entry, tstart, dstart = struct.unpack_from("<HHIIIIII", data, 20)
    assert amagic == 0x010B, f"expected ZMAGIC (0x010B), got 0x{amagic:04X}"
    assert vstamp == 0
    assert tstart == 0x1000, f"expected text_start 0x1000, got 0x{tstart:X}"
    assert (dstart & 0xFFF) == 0 and dstart >= tstart + tsize

    # 3. 3 Section headers (.text, .data, .bss)
    secs = {}
    for i in range(nscns):
        raw_name, paddr, vaddr, sz, scnptr, relptr, lnnoptr, nrel, nlno, sflags = struct.unpack_from(
            "<8sIIIIIIHHI", data, 48 + 40 * i
        )
        name = raw_name.rstrip(b"\x00").decode("ascii")
        secs[name] = (paddr, vaddr, sz, scnptr, relptr, nrel, sflags)
        assert paddr == vaddr, f"{name}: paddr 0x{paddr:X} != vaddr 0x{vaddr:X}"
        assert relptr == 0 and nrel == 0, f"{name}: expected resolved relocations"

    assert list(secs.keys()) == [".text", ".data", ".bss"], f"unexpected sections: {list(secs.keys())}"
    _, tvma, tsz, toff, _, _, tflg = secs[".text"]
    _, dvma, dsz, doff, _, _, dflg = secs[".data"]
    _, bvma, bsz, boff, _, _, bflg = secs[".bss"]
    assert tvma == tstart and tsz == tsize and (toff & 0x1FF) == 0 and tflg == 0x60000020
    assert dvma == dstart and dsz == dsize and (doff & 0x1FF) == 0 and dflg == 0xC0000040
    assert (bvma & 0xFFF) == 0 and bvma >= dvma + dsz and bsz == bsize and boff == 0 and bflg == 0xC0000080
    assert tvma <= entry < tvma + tsz, f"entry 0x{entry:X} outside .text [0x{tvma:X}, 0x{tvma+tsz:X})"

    # 4. COFF symbol table + string table
    str_off = symptr + 18 * nsyms
    assert str_off + 4 <= len(data)
    str_size, = struct.unpack_from("<I", data, str_off)
    assert str_off + str_size == len(data), f"string table end mismatch: {str_off + str_size} != {len(data)}"
    syms = {}
    for i in range(nsyms):
        raw = data[symptr + 18 * i : symptr + 18 * (i + 1)]
        z0, soff = struct.unpack_from("<II", raw, 0)
        if z0 == 0:
            name = read_cstr(data, str_off + soff)
        else:
            name = raw[:8].rstrip(b"\x00").decode("ascii")
        val, scnum, stype, sclass, naux = struct.unpack_from("<IhHBB", raw, 8)
        syms[name] = (val, scnum, stype, sclass)

    for req in ("_start", "cbc_aot_link", "cbc_dos_imports", "cbc_aot_text", "cbc_aot_table",
                "cbc_aot_image", "cbc_aot_desc", "cbc_aot_home", "cbc_aot_fns", "aot_rec_step"):
        assert req in syms, f"missing COFF symbol {req}"

    assert syms["_start"][1] == 1 and tvma + syms["_start"][0] == entry
    assert syms["cbc_aot_link"][1] == 2
    assert syms["cbc_dos_imports"][1] == 2
    assert syms["aot_rec_step"][1] == 0

    # 5. CBCLINK1 table
    link_off = syms["cbc_aot_link"][0]
    link_vma = dvma + link_off
    magic, p_img, p_desc, p_tab, p_txt, p_home, p_fns = struct.unpack_from("<8sQQQQQQ", data, doff + link_off)
    assert magic == b"CBCLINK1", f"bad CBCLINK1 magic: {magic!r}"
    assert p_img == dvma + syms["cbc_aot_image"][0]
    assert p_desc == dvma + syms["cbc_aot_desc"][0]
    assert p_tab == dvma + syms["cbc_aot_table"][0]
    assert p_txt == tvma + syms["cbc_aot_text"][0]
    assert p_home == bvma + syms["cbc_aot_home"][0]
    assert p_fns == dvma + syms["cbc_aot_fns"][0]

    # 6. _start stub & DOSIMP01 import table + thunks
    st_off = doff_text = toff + syms["_start"][0]
    assert data[st_off] == 0xB8, f"_start must begin with mov eax, imm32 (0xB8), got 0x{data[st_off]:02X}"
    imm_link, = struct.unpack_from("<I", data, st_off + 1)
    assert imm_link == link_vma, f"_start mov eax imm 0x{imm_link:X} != link_vma 0x{link_vma:X}"
    assert data[st_off + 5] == 0xE8 and data[st_off + 10] == 0xC3
    call_rel, = struct.unpack_from("<i", data, st_off + 6)
    thunk0_vma = entry + 10 + call_rel

    imp_off = syms["cbc_dos_imports"][0]
    imagic, n_slots, imp_link = struct.unpack_from("<8sII", data, doff + imp_off)
    assert imagic == b"DOSIMP01", f"bad DOSIMP01 magic: {imagic!r}"
    assert imp_link == link_vma and n_slots >= 2
    imp_names = []
    for j in range(n_slots):
        slot_vma, name_vma = struct.unpack_from("<II", data, doff + imp_off + 16 + 8 * j)
        assert dvma <= slot_vma < dvma + dsz
        assert dvma <= name_vma < dvma + dsz
        nm = read_cstr(data, doff + (name_vma - dvma))
        imp_names.append(nm)
        th_file = toff + (thunk0_vma - tvma) + 8 * j
        assert data[th_file] == 0xFF and data[th_file + 1] == 0x25
        th_target, = struct.unpack_from("<I", data, th_file + 2)
        assert th_target == slot_vma, f"thunk[{j}] target 0x{th_target:X} != slot_vma 0x{slot_vma:X}"
    assert imp_names[0] == "cbc_aot_dos_main"
    assert "aot_rec_step" in imp_names

    # 7. External LLVM tool decode check when inspecting a standalone COFF file on disk
    if path is not None:
        readobj = shutil.which("llvm-readobj")
        if readobj:
            r = subprocess.run([readobj, "--file-headers", "--sections", "--symbols", str(path)],
                               capture_output=True, text=True)
            assert r.returncode == 0, f"llvm-readobj failed:\n{r.stdout}\n{r.stderr}"
            for tok in ("IMAGE_FILE_MACHINE_I386 (0x14C)", "Name: .text", "Name: .data", "Name: .bss",
                        "Name: _start", "Name: cbc_aot_link", "Name: cbc_dos_imports"):
                assert tok in r.stdout, f"llvm-readobj output missing {tok!r}"
        objdump = shutil.which("llvm-objdump")
        if objdump:
            r = subprocess.run([objdump, "-d", "-h", str(path)], capture_output=True, text=True)
            assert r.returncode == 0, f"llvm-objdump failed:\n{r.stdout}\n{r.stderr}"
            assert "<_start>:" in r.stdout and "movl" in r.stdout and "retl" in r.stdout


def main() -> int:
    mode = sys.argv[1]
    if mode == "coff":
        p = Path(sys.argv[2])
        verify_coff(p.read_bytes(), p)
    elif mode == "stubbed":
        coff_path = Path(sys.argv[2])
        exe_path = Path(sys.argv[3])
        coff_bytes = coff_path.read_bytes()
        exe_bytes = exe_path.read_bytes()
        assert exe_bytes[:2] == b"MZ", "stubbed EXE missing MZ magic"
        e_cblp, e_cp = struct.unpack_from("<HH", exe_bytes, 2)
        assert e_cblp == 0 and e_cp >= 1
        stub_len = e_cp * 512
        assert exe_bytes[stub_len:] == coff_bytes, "embedded COFF payload does not match pure COFF"
        verify_coff(exe_bytes[stub_len:], None)
    else:
        raise SystemExit(f"unknown mode: {mode}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
