#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""The inputs of the Portfolio tests: pfgen.py --regen writes pfwords.lisp from pfprog.s (llvm-mc,
llvm-objcopy); pfgen.py DIR writes into DIR, from pfwords.lisp, AIF programs and Opera volumes (with
LaunchMe and data/file.txt). All of it is our own; no byte of a game or of firmware."""
import os
import re
import struct
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
BLOCK = 2048


def regen():
    with tempfile.TemporaryDirectory() as tmp:
        obj, raw = os.path.join(tmp, 'p.o'), os.path.join(tmp, 'p.bin')
        subprocess.run(['llvm-mc', '-triple=armv4-none-eabi', '-filetype=obj', '-o', obj,
                        os.path.join(HERE, 'pfprog.s')], check=True)
        subprocess.run(['llvm-objcopy', '-O', 'binary', '-j', '.text', obj, raw], check=True)
        data = open(raw, 'rb').read()
    data += bytes(-len(data) % 4)
    # llvm-mc is little-endian: an instruction word is the same word on a big-endian ARM, and the
    # strings, which follow the literal pool, are bytes in order
    strings = data.index(b'hello %d\n\0')
    words = [struct.unpack_from('<I', data, i)[0] for i in range(0, strings, 4)]
    words += [struct.unpack_from('>I', data, i)[0] for i in range(strings, len(data), 4)]
    lines = [' '.join('#x%08X' % w for w in words[i:i + 6]) for i in range(0, len(words), 6)]
    with open(os.path.join(HERE, 'pfwords.lisp'), 'w') as f:
        f.write(';;;; pfwords.lisp - pfprog.s assembled, one word of the big-endian image each.\n'
                ';;;; SPDX-License-Identifier: GPL-3.0-or-later\n'
                ';;;; Generated: python3 tests/sys/threedo/pfgen.py --regen\n\n'
                '(in-package :sys.threedo)\n\n'
                '(defconstant +pf-code-words+ %d)\n'
                '(declaim (type (simple-array u32 (%d)) *pf-code*))\n'
                '(defparameter *pf-code*\n  (make-array %d :element-type \'u32 :initial-contents\n    \'(%s)))\n'
                % (len(words), len(words), len(words), '\n      '.join(lines)))


def aif(sel):
    text = open(os.path.join(HERE, 'pfwords.lisp')).read()
    body = text[text.index("'(") + 2:]
    words = [int(w, 16) for w in re.findall(r'#x([0-9A-F]{8})', body)]
    words[1] = sel
    head = [0] * 64
    head[0] = head[1] = head[2] = 0xE1A00000
    head[3] = 0xEB00003B                        # BL +0x100
    head[4] = 0xEF000011                        # SWI 0x11
    head[5] = 0x100 + 4 * len(words)            # read-only size
    head[8] = 0x40                              # zero-init size
    head[10] = 0x10000                          # image base
    head[12] = 0x20                             # 32-bit
    head[34] = 0x01050000                       # the 3DO header's node: a program
    head[42] = 0x1000                           # stack
    return b''.join(struct.pack('>I', w) for w in head + words)


def entry(flags, name, block, size, kind):
    name = name.encode()
    return (struct.pack('>2I4s5I', flags, 0, kind, BLOCK, size, (size + BLOCK - 1) // BLOCK, 0, 0)
            + name + bytes(32 - len(name)) + struct.pack('>2I', 0, block))


def directory(entries):
    body = b''.join(entries)
    b = struct.pack('>iiIII', -1, -1, 0, 20 + len(body), 20) + body
    return b + bytes(BLOCK - len(b))


def disc(program):
    nblk = (len(program) + BLOCK - 1) // BLOCK
    root_at, data_at, launch_at = 1, 2, 3
    text_at = launch_at + nblk
    head = bytearray(BLOCK)
    head[0] = 1
    head[1:6] = b'ZZZZZ'
    struct.pack_into('>8I', head, 0x48, 1, BLOCK, text_at + 1, 1, 1, BLOCK, 0, root_at)
    root = directory([entry(7, 'data', data_at, BLOCK, b'    '),
                      entry(0xC0000002, 'LaunchMe', launch_at, len(program), b'    ')])
    data = directory([entry(0xC0000002, 'file.txt', text_at, 5, b'    ')])
    return bytes(head) + root + data + program + bytes(nblk * BLOCK - len(program)) + b'text\n' + bytes(BLOCK - 5)


def main():
    if sys.argv[1] == '--regen':
        regen()
        return
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    def put(name, data):
        open(os.path.join(out, name), 'wb').write(data)

    put('pf.aif', aif(0))
    for sel, name in enumerate(('swi', 'vector', 'wait', 'gap', 'folio'), 1):
        put(name + '.aif', aif(sel))
    iso = disc(aif(6))
    put('pf.iso', iso)
    # the same volume as raw Mode 1 sectors: sync, header, 2048 bytes, the rest zero
    sync = bytes([0]) + bytes([0xFF]) * 10 + bytes([0])
    put('pf.bin', b''.join(sync + bytes(4) + iso[i:i + BLOCK] + bytes(288) for i in range(0, len(iso), BLOCK)))
    put('nolaunch.iso', iso.replace(b'LaunchMe\0', b'Launch_e\0'))
    put('cut.iso', iso[:BLOCK * 3])            # LaunchMe's blocks are past the image's end
    bad = bytearray(iso)                        # the root's first entry is far outside its block
    struct.pack_into('>I', bad, BLOCK + 16, 0xFFFFFFC0)
    put('offset.iso', bytes(bad))
    put('flat.bin', bytes(256))

main()
