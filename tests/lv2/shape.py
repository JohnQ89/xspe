#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""The programs that tools/ctil/resolute/lv2/lv2.ld links have the shape of those that a console is known to run
([PSL1GHT] ppu/crt/lv2.ld): the same headers in the same order, a thread-local image with an alignment, the entry's
descriptor in the read-only data, the names of the firmware's libraries at multiples of 4.
usage: shape.py LV2PACK-DIR PROGRAM.elf..."""
import struct
import sys

WANT = [(1, 5), (1, 6), (1, 0x00400004), (1, 0x00600006), (1, 0x06600006), (7, 4), (0x60000001, 0), (0x60000002, 0)]


def faults(lv2pack, path):
    data, heads = lv2pack.program(lv2pack.read(path))
    if [h[:2] for h in heads] != WANT:
        yield 'its headers are ' + ' '.join(f'{t:#x}:{f:#x}' for t, f, *_ in heads)
        return
    text, low, rodata, sdata, empty, tls, _, prx = heads
    for h, at in ((text, 0x10000), (rodata, 0x10000000)):
        if h[3] != at:
            yield f'the segment of flags {h[1]:#x} is at {h[3]:#x}, not {at:#x}'
    if not text[3] + text[6] <= low[3] < rodata[3] < sdata[3]:
        yield 'its segments are not in the order of their addresses'
    for h in (text, low, rodata):
        if h[5] != h[6]:
            yield f'the segment at {h[3]:#x} has {h[5]:#x} bytes in the file and {h[6]:#x} in memory'
    for h in (text, low, rodata, sdata):
        if h[5] < 0x1000:
            yield f'the segment at {h[3]:#x} has {h[5]:#x} bytes in the file, fewer than 0x1000'
    if empty[2:] != (0, 0, 0, 0, 0, 0x10000):
        yield f'the empty segment is {empty}'
    if tls[7] < 8 or tls[6] == 0:
        yield f'the thread-local image has {tls[6]} bytes and the alignment {tls[7]}'
    entry, = struct.unpack_from('>Q', data, 0x18)
    if not rodata[3] <= entry < rodata[3] + rodata[5]:
        yield f'the entry {entry:#x} is not in the read-only data'

    def word(va):
        h = next(h for h in heads[:4] if h[3] <= va < h[3] + h[5])
        return struct.unpack_from('>I', data, h[2] + va - h[3])[0]
    stub, end = word(prx[3] + 24), word(prx[3] + 28)
    if stub == end:
        yield 'it imports nothing'
    while stub < end:
        if word(stub + 16) % 4:
            yield f"a library's name is at {word(stub + 16):#x}"
        stub += 44


def main(tools, *programs):
    sys.path.insert(0, tools)
    import lv2pack
    bad = [f'{p}: {f}' for p in programs for f in faults(lv2pack, p)]
    print('\n'.join(bad + ['FAIL' if bad else 'PASS']))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main(*sys.argv[1:]))
