#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""imgref.py - the picture files of tests/lib/imgfile.lisp, made from known pixels by the formats' documents.

Usage: imgref.py OUT.lisp [--files DIR] [--size WxH] [--only-good]
OUT.lisp (tests/lib/imgdata.lisp) holds each file, the pixels a decoder must give, worked out here from the source
pixels with exact fractions and never from a decoder, and the bytes a decoder needs before it can succeed; and files
that must be refused. DIR gets each good file and its pixels (NAME.EXT, NAME.rgba), for another decoder to read.
"""
import argparse, os, random, struct
from fractions import Fraction

CASES = []                                      # (name, kind, file, w, h, pixels, need)


def level(v, top):
    """the 8-bit level nearest v / top, half up"""
    return (Fraction(v * 255, top) + Fraction(1, 2)).__floor__()


def good(name, kind, data, w, h, pixels, need=None):
    assert len(pixels) == w * h, name
    CASES.append((name, kind, data, w, h, b''.join(bytes(p) for p in pixels), len(data) if need is None else need))


def bad(name, kind, data):
    CASES.append((name, kind, data, 0, 0, b'', 0))


# ---- BMP ([BMPFILE], [BMPINFO], [BMPV5], [BMPRLE]) ----
def bmp(w, h, bits, comp, rows, table=b'', used=0, masks=b'', size=40, planes=1, offset=None, magic=b'BM'):
    """a file: h as the header has it, rows the pixels' bytes in the file's order"""
    head = struct.pack('<IiiHHIIiiII', size, w, h, planes, bits, comp, len(rows), 2835, 2835, used, 0)
    if size > 40:
        head += (masks + bytes(16))[:16] + b'BGRs' + bytes(size - 60)
    else:
        head += masks
    at = 14 + len(head) + len(table)
    return magic + struct.pack('<IHHI', at + len(rows), 0, 0, at if offset is None else offset) + head + table + rows


def bmp_rows(values, w, bits, topdown=False):
    """the values (top row first) packed: a pixel's value little-endian, or below 8 bits the leftmost one highest"""
    rows = []
    for y in range(0, len(values), w):
        if bits >= 8:
            row = b''.join(v.to_bytes(bits // 8, 'little') for v in values[y:y + w])
        else:
            text = ''.join(format(v, '0%db' % bits) for v in values[y:y + w])
            text += '0' * (-len(text) % 8)
            row = bytes(int(text[i:i + 8], 2) for i in range(0, len(text), 8))
        rows.append(row + bytes(-len(row) % 4))
    return b''.join(rows if topdown else reversed(rows))


def colours(rnd, n):
    """n colours, and the colour table that holds them"""
    cs = [(rnd.randrange(256), rnd.randrange(256), rnd.randrange(256), 255) for _ in range(n)]
    return cs, b''.join(bytes((b, g, r, 0)) for r, g, b, _ in cs)


def bmp_direct(rnd, name, w, h, bits, comp, masks, **kw):
    """a direct-colour file with random pixels: masks r, g, b, a; a bit outside them is random too"""
    values = [rnd.randrange(1 << bits) for _ in range(w * h)]
    values[0], values[-1] = 0, (1 << bits) - 1

    def part(v, m):
        low = m & -m
        return level((v & m) // low, m // low) if m else 255
    pixels = [tuple(part(v, m) for m in masks) for v in values]
    top = kw.pop('topdown', False)
    data = struct.pack('<IIII', *masks) if kw.get('size', 40) > 40 else struct.pack('<III', *masks[:3])
    good(name, 'bmp', bmp(w, -h if top else h, bits, comp, bmp_rows(values, w, bits, top),
                          masks=data if comp == 3 else b'', **kw), w, h, pixels)


def runs(w, h, lines, cs):
    """the pixels of run-length data: lines from the bottom, each a list of (x, indexes); the rest 0, 0, 0, 0"""
    px = [(0, 0, 0, 0)] * (w * h)
    for y, line in enumerate(lines):
        for x, indexes in line:
            for i, c in enumerate(indexes):
                px[(h - 1 - y) * w + x + i] = cs[c]
    return px


def bmps(rnd, w, h):
    for bits, n in ((1, 0), (4, 7), (8, 20)):
        cs, table = colours(rnd, n or 2)
        v = [rnd.randrange(len(cs)) for _ in range(2 * w * h)]
        good('bmp%d' % bits, 'bmp', bmp(2 * w, h, bits, 0, bmp_rows(v, 2 * w, bits), table, n), 2 * w, h,
             [cs[i] for i in v])
    rgb555, rgb888 = (0x7C00, 0x3E0, 0x1F, 0), (0xFF0000, 0xFF00, 0xFF, 0)
    bmp_direct(rnd, 'bmp555top', w, h, 16, 0, rgb555, topdown=True)
    bmp_direct(rnd, 'bmp565', w, h, 16, 3, (0xF800, 0x7E0, 0x1F, 0))
    bmp_direct(rnd, 'bmp24', w, h, 24, 0, rgb888)
    bmp_direct(rnd, 'bmp32', w, h, 32, 0, rgb888)
    bmp_direct(rnd, 'bmp32v5a', w, h, 32, 3, (0xFF0000, 0xFF00, 0xFF, 0xFF000000), size=124)
    bmp_direct(rnd, 'bmp1010102v4', w, h, 32, 3, (0x3FF00000, 0xFFC00, 0x3FF, 0xC0000000), size=108, topdown=True)
    # the two examples of [BMPRLE], as it says they expand
    cs, table = colours(rnd, 0x79)
    data = bytes.fromhex('030405060003455667000278000205010278' '0000091E0001')
    good('bmprle8', 'bmp', bmp(20, 3, 8, 1, data, table, 0x79), 20, 3,
         runs(20, 3, [[(0, [4] * 3 + [6] * 5 + [0x45, 0x56, 0x67, 0x78, 0x78])], [(18, [0x78] * 2)], [(0, [0x1E] * 9)]], cs))
    cs, table = colours(rnd, 16)
    data = bytes.fromhex('0304050600064556670004780002050104780000091E0001')
    good('bmprle4', 'bmp', bmp(27, 3, 4, 2, data, table), 27, 3,
         runs(27, 3, [[(0, [0, 4, 0, 0, 6, 0, 6, 0, 4, 5, 5, 6, 6, 7, 7, 8, 7, 8])], [(23, [7, 8, 7, 8])],
                      [(0, [1, 14] * 4 + [1])]], cs))


def bmps_bad(rnd):
    cs, table = colours(rnd, 4)
    row = bytes(4)
    bad('not BM', 'bmp', bmp(1, 1, 24, 0, row, magic=b'BA'))
    bad('core header', 'bmp', b'BM' + struct.pack('<IHHI', 30, 0, 0, 26) + struct.pack('<IHHHH', 12, 1, 1, 1, 24) + row)
    bad('two planes', 'bmp', bmp(1, 1, 24, 0, row, planes=2))
    bad('BI_JPEG', 'bmp', bmp(1, 1, 0, 4, row))
    bad('BI_PNG', 'bmp', bmp(1, 1, 0, 5, row))
    bad('compression 11', 'bmp', bmp(1, 1, 32, 11, row))
    bad('2 bits', 'bmp', bmp(1, 1, 2, 0, row, table, 4))
    bad('RLE8 of 4 bits', 'bmp', bmp(1, 1, 4, 1, row, table, 4))
    bad('width 0', 'bmp', bmp(0, 1, 24, 0, row))
    bad('width below 0', 'bmp', bmp(-1, 1, 24, 0, row))
    bad('height -2^31', 'bmp', bmp(1, -2 ** 31, 24, 0, row))
    bad('width and height 2^31-1', 'bmp', bmp(2 ** 31 - 1, 2 ** 31 - 1, 32, 0, row))
    bad('a row short', 'bmp', bmp(1, 2, 24, 0, row))
    bad('table of 5 for 1 bit', 'bmp', bmp(1, 1, 1, 0, row, table + row, 5))
    bad('index past the table', 'bmp', bmp(1, 1, 4, 0, b'\x40' + bytes(3), table, 4))
    bad('masks overlap', 'bmp', bmp(1, 1, 16, 3, row, masks=struct.pack('<III', 0xF800, 0xFE0, 0x1F)))
    bad('mask in two parts', 'bmp', bmp(1, 1, 16, 3, row, masks=struct.pack('<III', 0xF800, 0x5E0, 0x1F)))
    bad('mask past 16 bits', 'bmp', bmp(1, 1, 16, 3, row, masks=struct.pack('<III', 0x1F0000, 0x7E0, 0x1F)))
    bad('no red mask', 'bmp', bmp(1, 1, 16, 3, row, masks=struct.pack('<III', 0, 0x7E0, 0x1F)))
    bad('pixels in the header', 'bmp', bmp(1, 1, 24, 0, row, offset=50))
    bad('pixels past the file', 'bmp', bmp(1, 1, 24, 0, row, offset=2 ** 32 - 1))
    bad('top-down RLE', 'bmp', bmp(1, -1, 8, 1, b'\x01\x00\x00\x01', table, 4))
    bad('RLE run past the row', 'bmp', bmp(2, 1, 8, 1, b'\x03\x00\x00\x01', table, 4))
    bad('RLE delta past the picture', 'bmp', bmp(2, 1, 8, 1, b'\x00\x02\x00\x02\x00\x01', table, 4))
    bad('RLE run above the picture', 'bmp', bmp(2, 1, 8, 1, b'\x00\x00\x01\x00\x00\x01', table, 4))
    bad('RLE index past the table', 'bmp', bmp(2, 1, 8, 1, b'\x01\x04\x00\x01', table, 4))
    bad('RLE with no end', 'bmp', bmp(2, 1, 8, 1, b'\x01\x00', table, 4))


# ---- PBM, PGM, PPM ([PBM], [PGM], [PPM]) ----
def pnm(rnd, name, digit, w, h, top):
    k = 3 if digit in (3, 6) else 1
    v = [rnd.randrange(top + 1) for _ in range(w * h * k)]
    v[0], v[-1] = top, min(top, 7)              # the last number has one digit, so that no shorter file is a whole one
    head = 'P%d\n# made for a test\n%d %d#here too\n' % (digit, w, h) + ('' if digit in (1, 4) else '%d\n' % top)
    if digit == 1:
        body = ''.join(str(x) + ('\n' if i % 9 == 8 else '') for i, x in enumerate(v)).rstrip().encode() + b'\n'
        need = -1
    elif digit < 4:
        body, need = ('\n'.join(' '.join(map(str, v[i:i + 9])) for i in range(0, len(v), 9)) + '\n').encode(), -1
    elif digit == 4:
        body, need = b'', 0
        for y in range(h):
            text = ''.join(map(str, v[y * w:y * w + w]))
            text += '1' * (-w % 8)              # the filling bits are "don't care"
            body += int(text, 2).to_bytes(len(text) // 8, 'big')
    else:
        body, need = b''.join(x.to_bytes(2 if top > 255 else 1, 'big') for x in v), 0
    if digit in (1, 4):
        pixels = [(0, 0, 0, 255) if x else (255, 255, 255, 255) for x in v]
    else:
        lv = [level(x, top) for x in v]
        pixels = [tuple(lv[i:i + 3]) + (255,) if k == 3 else (lv[i],) * 3 + (255,) for i in range(0, len(lv), k)]
    data = head.encode() + body
    good(name, 'pnm', data, w, h, pixels, len(data) + need)


def pnms(rnd, w, h):
    pnm(rnd, 'pbm1', 1, 2 * w, h, 1)
    pnm(rnd, 'pgm2max15', 2, w, h, 15)
    pnm(rnd, 'ppm3max255', 3, w, h, 255)
    pnm(rnd, 'pbm4', 4, 2 * w, h, 1)
    pnm(rnd, 'pgm5max200', 5, w, h, 200)
    pnm(rnd, 'pgm5max1000', 5, w, h, 1000)
    pnm(rnd, 'ppm6max255', 6, w, h, 255)
    pnm(rnd, 'ppm6max65535', 6, w, h, 65535)


def pnms_bad():
    for name, data in (('PAM', b'P7\nWIDTH 1\n'), ('PFM', b'PF\n1 1\n-1.0\n'), ('P8', b'P8\n1 1\n1\n0'),
                       ('no space after P5', b'P51 1 1\n0'), ('no height', b'P5 1\n'), ('width 0', b'P5 0 1 1\n0'),
                       ('width 2^31', b'P5 2147483648 1 1\n0'), ('width of 30 digits', b'P5 ' + b'9' * 30 + b' 1 1\n0'),
                       ('width and height 2^31-1', b'P6 2147483647 2147483647 65535\n0'), ('width -1', b'P5 -1 1 1\n0'),
                       ('maxval 0', b'P5 1 1 0\n0'), ('maxval 65536', b'P5 1 1 65536\n00'),
                       ('no space before the raster', b'P5 1 1 255'), ('raw sample above the maxval', b'P5 1 1 9\n\x0a'),
                       ('plain sample above the maxval', b'P2 1 1 9\n10\n'), ('a digit 2 in a PBM', b'P1 2 1\n12\n'),
                       ('a comment in the raster', b'P2 2 1 9\n1 # no\n2\n'), ('a row short', b'P6 1 2 255\n123')):
        bad(name, 'pnm', data)


# ---- XPM 3 ([XPM], [XPARSECOLOR]) ----
def xpm(values, strings, start='/* XPM */\n', end='};\n'):
    return (start + 'static char * test_xpm[] = {\n/* values */\n' + ',\n'.join('"%s"' % s for s in [values] + strings) +
            '\n' + end).encode()


def xpms(rnd, w, h):
    cs = [('.', '#3A7', (0x30, 0xA0, 0x70, 255)), (' ', 'None', (0, 0, 0, 0)), ('X', '#12fE80', (0x12, 0xFE, 0x80, 255)),
          ('o', '#123456789', (0x12, 0x45, 0x78, 255)), ('+', '#FFFF80007FFF', (0xFF, 0x80, 0x7F, 255))]
    v = [rnd.randrange(5) for _ in range(w * h)]
    rows = [''.join(cs[i][0] for i in v[y * w:y * w + w]) for y in range(h)]
    data = xpm('%d %d 5 1' % (w, h), ['%s c %s' % c[:2] for c in cs] + rows)
    good('xpm1', 'xpm', data, w, h, [cs[i][2] for i in v], len(data) - 2)
    cs = [(chr(33 + 2 * i) + 'ab~'[i % 3], '#%02X%02X%02X' % (i, 255 - i, 7 * i), (i, 255 - i, 7 * i, 255)) for i in range(30)
          if 33 + 2 * i not in (34, 92)]
    v = [rnd.randrange(len(cs)) for _ in range(w * h)]
    rows = [''.join(cs[i][0] for i in v[y * w:y * w + w]) for y in range(h)]
    data = xpm('  %d %d\t%d 2 1 0 XPMEXT' % (w, h, len(cs)),
               ['%s\tm white s name%d  g4 #000 g #888 c %s' % (c[0], i, c[1]) for i, c in enumerate(cs)] + rows +
               ['XPMEXT ext1 data', 'XPMENDEXT'])
    good('xpm2ext', 'xpm', data, w, h, [cs[i][2] for i in v], len(data) - 2)


def xpms_bad():
    one = ['. c #000000', '.']
    for name, data in (('no XPM comment', xpm('1 1 1 1', one, start='/* xpm */\n')), ('XPM2', b'! XPM2\n1 1 1 1\n'),
                       ('three values', xpm('1 1 1', one)), ('five values', xpm('1 1 1 1 0', one)),
                       ('width 0', xpm('0 1 1 1', one)), ('width -1', xpm('-1 1 1 1', one)),
                       ('width 2^31', xpm('2147483648 1 1 1', one)), ('8193 colours', xpm('1 1 8193 1', one)),
                       ('9 characters a pixel', xpm('1 1 1 9', one)), ('a colour name', xpm('1 1 1 1', ['. c red', '.'])),
                       ('an HSV code', xpm('1 1 1 1', ['. c %0F0F0F', '.'])), ('4 digits', xpm('1 1 1 1', ['. c #1234', '.'])),
                       ('no digit', xpm('1 1 1 1', ['. c #12345G', '.'])), ('no key c', xpm('1 1 1 1', ['. g #888888', '.'])),
                       ('an unknown key', xpm('1 1 1 1', ['. q #888888', '.'])), ('a key alone', xpm('1 1 1 1', ['. c', '.'])),
                       ('characters twice', xpm('2 1 2 1', ['. c #000000', '. c #FFFFFF', '..'])),
                       ('characters of no colour', xpm('2 1 1 1', ['. c #000000', '.x'])),
                       ('a row short', xpm('2 1 1 1', one)), ('a row long', xpm('1 1 1 1', ['. c #000000', '..'])),
                       ('a row missing', xpm('1 2 1 1', one)), ('a row too many', xpm('1 1 1 1', one + ['.'])),
                       ('an escape', xpm('1 1 1 1', ['\\\\ c #000000', '\\\\'])),
                       ('no comma', b'/* XPM */ char*a[]={"1 1 1 1" ". c #000000",".\"};')):
        bad(name, 'xpm', data)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('out')
    ap.add_argument('--files')
    ap.add_argument('--size', default='5x3')
    ap.add_argument('--only-good', action='store_true')
    a = ap.parse_args()
    w, h = map(int, a.size.split('x'))
    rnd = random.Random(11)
    bmps(rnd, w, h)
    pnms(rnd, w, h)
    xpms(rnd, w, h)
    if not a.only_good:
        bmps_bad(rnd)
        pnms_bad()
        xpms_bad()
    with open(a.out, 'w') as f:
        f.write(';;;; imgdata.lisp - the picture files of imgfile.lisp and their pixels, made by imgref.py. Do not edit.\n'
                ';;;; SPDX-License-Identifier: GPL-3.0-or-later\n;;;;\n'
                ';;;; (NAME KIND FILE WIDTH HEIGHT PIXELS NEED): the bytes as hexadecimal; width 0 for a file to refuse; NEED, the\n'
                ';;;; bytes of the file without which it cannot be decoded.\n\n(in-package :lib)\n\n'
                '(eval-when (:compile-toplevel :load-toplevel :execute)\n  (defparameter *imgt-cases*\n    \'(')
        for i, (name, kind, data, cw, ch, px, need) in enumerate(CASES):
            f.write('%s("%s" :%s\n       "%s"\n       %d %d "%s" %d)' % ('\n      ' if i else '', name, kind, data.hex(),
                                                                     cw, ch, px.hex(), need))
        f.write(')))\n')
    if a.files:
        os.makedirs(a.files, exist_ok=True)
        for name, kind, data, cw, ch, px, need in CASES:
            if cw:
                ext = {'pnm': name[:3]}.get(kind, kind)
                open(os.path.join(a.files, '%s.%s' % (name, ext)), 'wb').write(data)
                open(os.path.join(a.files, '%s.%dx%d.rgba' % (name, cw, ch)), 'wb').write(px)


if __name__ == '__main__':
    main()
