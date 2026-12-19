# SPDX-License-Identifier: GPL-3.0-or-later
# X1 verification: cbcaot_exe on Linux is a freestanding -nostdlib static ELF64 runtime at 0x70000000 with
# zero system libc.a / dynamic linker dependencies (tools/cbcaot/linux_rt.c + linux_rt.ld).
# cmake -DRUNTIME=$<TARGET_FILE:cbcaot_exe> -DPYTHON=${Python3_EXECUTABLE} -P x1_nostdlib.cmake
cmake_minimum_required(VERSION 3.28)
if(NOT EXISTS "${RUNTIME}")
    message(FATAL_ERROR "cbcaot_exe not found at ${RUNTIME}")
endif()
execute_process(COMMAND "${PYTHON}" -c [=[
import struct, sys
from pathlib import Path

p = Path(sys.argv[1])
b = p.read_bytes()
assert b[:4] == b"\x7fELF" and b[4] == 2 and b[5] == 1, "not little-endian ELF64"
e_type, e_mach, _, e_entry, e_phoff, e_shoff, _, _, e_phentsz, e_phnum, e_shentsz, e_shnum, _ = struct.unpack_from(
    "<HHIQQQIHHHHHH", b, 16
)
assert e_type == 2, f"expected ET_EXEC (2), got {e_type}"
assert e_phentsz == 56 and e_phnum >= 2
lo = 1 << 64
load_filesz = 0
for i in range(e_phnum):
    pt, pf, poff, pvaddr, _, pfsz, pmsz, palign = struct.unpack_from("<IIQQQQQQ", b, e_phoff + 56 * i)
    assert pt not in (2, 3), f"unexpected PT_DYNAMIC/PT_INTERP ({pt})"
    if pt == 1:
        lo = min(lo, pvaddr)
        load_filesz += pfsz
assert lo == 0x70000000, f"expected base 0x70000000, got 0x{lo:x}"
assert load_filesz < 256 * 1024, f"freestanding PT_LOAD unexpectedly large: {load_filesz} bytes"

# Scan SHT_SYMTAB: must define _start, aot_rec_step, cbc_aot_link, cbc_aot_call, and zero libc startup symbols
syms = set()
for i in range(e_shnum):
    sh = e_shoff + e_shentsz * i
    sh_name, sh_type, _, _, sh_off, sh_sz, sh_link = struct.unpack_from("<IIQQQQI", b, sh)
    if sh_type == 2:
        str_off, = struct.unpack_from("<Q", b, e_shoff + e_shentsz * sh_link + 24)
        for j in range(sh_sz // 24):
            st_name, = struct.unpack_from("<I", b, sh_off + 24 * j)
            end = b.index(0, str_off + st_name)
            syms.add(b[str_off + st_name : end].decode("ascii", "replace"))
for req in ("_start", "aot_rec_step", "cbc_aot_link", "cbc_aot_call", "aot_cbc_sys"):
    assert req in syms, f"missing required runtime symbol {req}"
for bad in ("__libc_start_main", "__glibc_fatal", "_dl_start"):
    assert bad not in syms, f"found system libc symbol {bad} in freestanding cbcaot_exe"
print(f"OK: freestanding cbcaot_exe ({len(b)} bytes, base 0x{lo:x}, {len(syms)} symbols, 0 libc deps)")
]=] "${RUNTIME}" OUTPUT_VARIABLE out ERROR_VARIABLE err RESULT_VARIABLE rc)
if(NOT rc EQUAL 0)
    message(FATAL_ERROR "x1_nostdlib verification failed (${rc}):\n${out}${err}")
endif()
