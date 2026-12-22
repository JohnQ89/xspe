#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""screens.py: a machine of two screens (the DS) in its windows against its headless picture, byte for byte.

  screens.py --kit KIT --card CARD --out DIR --xvfb tests/window/xvfb.sh [--frames N] [--driver x11]
             [--rects x,y,w,h;...] [--env NAME=VALUE]...

1. The kit runs headless (--headless --deterministic --frames N --shot): its picture in the native layout
   (--rects: the DS's 256 x 384, the top screen above, by default), OUT/kit-shot.ppm.
2. It runs again in windows on an Xvfb of its own (xvfb.sh: never the user's display), SDL's x11 driver, Vulkan on
   lavapipe (the caller's VK_DRIVER_FILES): with the multiplexer (XSPE_WINDOW_MUX, CTIL_WIN_N 2) a window a screen,
   without it one window of the layout the window resolute picked for the display (window.c win_layout_pick, said
   on stderr: "window: 2 screens in N windows, layout ..."). After the frames of the picture are shown, each window
   is read back from the X server (xwd), and the run stopped.
3. Each window's screens must be the headless picture's, pixel for pixel, at the places the layout gives at the
   window's whole scale (centred), and the rest of the window black. So the multiplexer's windows, the one window
   without it, and the headless picture show the same pixels for each screen. Exit 0, or 1 with what differs.
"""
import argparse, os, re, subprocess, sys, time


def ppm(path):
    d = open(path, 'rb').read()
    m = re.match(rb'P6\s+(\d+)\s+(\d+)\s+255\s', d)
    w, h = int(m.group(1)), int(m.group(2))
    px = d[m.end():]
    return w, h, [[tuple(px[(y * w + x) * 3:(y * w + x) * 3 + 3]) for x in range(w)] for y in range(h)]


def xwd(path):
    """an xwd dump of a 24/32-bit TrueColor window: its width, height and rows of (r, g, b)"""
    d = open(path, 'rb').read()
    f = [int.from_bytes(d[i * 4:i * 4 + 4], 'big') for i in range(25)]
    hsize, w, h, order, bpp, bpl, rmask, gmask, bmask, ncolors = f[0], f[4], f[5], f[7], f[11], f[12], f[14], f[15], f[16], f[19]
    if bpp != 32:
        sys.exit('screens: xwd of %d bits a pixel' % bpp)
    at = hsize + 12 * ncolors
    sh = lambda m: (m & -m).bit_length() - 1
    rows = []
    for y in range(h):
        row = []
        for x in range(w):
            o = at + y * bpl + x * 4
            v = int.from_bytes(d[o:o + 4], 'big' if order else 'little')
            row.append(((v & rmask) >> sh(rmask), (v & gmask) >> sh(gmask), (v & bmask) >> sh(bmask)))
        rows.append(row)
    return w, h, rows


def windows():
    """the X server's mapped top-level windows of a size, oldest first: (id, width, height)"""
    out = subprocess.run(['xwininfo', '-root', '-children'], capture_output=True, text=True).stdout
    found = []
    for m in re.finditer(r'^\s+(0x[0-9a-f]+) .*?: \(.*?\)\s+(\d+)x(\d+)\+', out, re.M):
        wid, w, h = int(m.group(1), 16), int(m.group(2)), int(m.group(3))
        if w > 1 and h > 1:
            st = subprocess.run(['xwininfo', '-id', hex(wid)], capture_output=True, text=True).stdout
            if 'IsViewable' in st:
                found.append((wid, w, h))
    return sorted(found)


def inner(a):
    """in the Xvfb: the windowed run, its windows read back"""
    env = dict(os.environ, SDL_VIDEODRIVER=a.driver)
    for e in a.env:
        k, v = e.split('=', 1)
        env[k] = v
    log = open(os.path.join(a.out, 'run.log'), 'w')
    p = subprocess.Popen([a.kit, '--deterministic', '--input-dev', 'none', '--frames', '100000', a.card], cwd=a.out, env=env,
                         stdout=log, stderr=subprocess.STDOUT)
    try:
        t0 = time.time()
        while time.time() - t0 < 60:
            time.sleep(0.5)
            if p.poll() is not None:
                sys.exit('screens: the windowed run ended (%d): %s' % (p.returncode, open(log.name).read()[-2000:]))
            if 'window: ' in open(log.name).read() and time.time() - t0 > a.settle:
                break
        ws = windows()
        for i, (wid, w, h) in enumerate(ws):
            subprocess.run(['xwd', '-silent', '-id', hex(wid), '-out', os.path.join(a.out, 'win%d.xwd' % i)],
                           check=True)
    finally:
        p.terminate()
        try:
            p.wait(10)
        except subprocess.TimeoutExpired:
            p.kill()
            p.wait()
    print('windows %d' % len(ws))


def compare(a):
    nw, nh, pic = ppm(os.path.join(a.out, 'kit-shot.ppm'))
    log = open(os.path.join(a.out, 'run.log')).read()
    m = re.search(r'window: (\d+) screens in (\d+) windows?, layout (\w+) (\d+)x(\d+) \(display (\d+)x(\d+), '
                  r'scale (\d+)\):((?: \d+ at \d+,\d+ \d+x\d+)+)', log)
    if not m:
        sys.exit('screens: the windowed run did not say its layout:\n' + log[-2000:])
    nscreens, nwin, kind, lw, lh = int(m.group(1)), int(m.group(2)), m.group(3), int(m.group(4)), int(m.group(5))
    at = [tuple(map(int, x)) for x in re.findall(r' (\d+) at (\d+),(\d+) (\d+)x(\d+)', m.group(9))]
    # the screens in the native picture (the machine.cmake's XSPE_MACHINE_SCREEN_RECTS)
    native = [tuple(map(int, r.split(','))) for r in a.rects.split(';')]
    files = sorted(f for f in os.listdir(a.out) if re.match(r'win\d+\.xwd$', f))
    if len(files) != nwin:
        sys.exit('screens: %d windows read back, the run said %d' % (len(files), nwin))
    bad = 0
    for i, f in enumerate(files):
        ww, wh, img = xwd(os.path.join(a.out, f))
        if nwin > 1:
            shown = [(i, 0, 0)]
            aw, ah = native[i][2], native[i][3]
        else:
            shown = [(k, x, y) for k, x, y, _, _ in at]
            aw, ah = lw, lh
        s = min(ww // aw, wh // ah)
        if s < 1:
            sys.exit('screens: window %d (%dx%d) is smaller than its screens (%dx%d)' % (i, ww, wh, aw, ah))
        ox, oy = (ww - aw * s) // 2, (wh - ah * s) // 2
        want = {}
        for k, x0, y0 in shown:
            sx, sy, sw, sh = native[k]
            for y in range(sh * s):
                for x in range(sw * s):
                    want[(ox + x0 * s + x, oy + y0 * s + y)] = pic[sy + y // s][sx + x // s]
        diff = [(x, y, img[y][x], want.get((x, y), (0, 0, 0))) for y in range(wh) for x in range(ww)
                if img[y][x] != want.get((x, y), (0, 0, 0))]
        print('window %d: %dx%d, scale %d, screens %s, %d pixels of them, %d differ'
              % (i, ww, wh, s, [k for k, _, _ in shown], len(want), len(diff)))
        for d in diff[:6]:
            print('  (%d, %d): %s, not %s' % d)
        bad += len(diff)
    print('layout %s, %d window(s): %s' % (kind, nwin, 'the same pixels' if bad == 0 else '%d pixels differ' % bad))
    return 1 if bad else 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--kit', required=True)
    ap.add_argument('--card', required=True)
    ap.add_argument('--out', required=True)
    ap.add_argument('--xvfb')
    ap.add_argument('--frames', type=int, default=30)
    ap.add_argument('--rects', default='0,0,256,192;0,192,256,192',
                    help="the screens' places in the native picture, x,y,w,h;... (default the DS's)")
    ap.add_argument('--settle', type=float, default=6)
    ap.add_argument('--driver', default='x11')
    ap.add_argument('--env', action='append', default=[])
    ap.add_argument('--inner', action='store_true')
    a = ap.parse_args()
    a.out = os.path.abspath(a.out)
    if a.inner:
        return inner(a)
    os.makedirs(a.out, exist_ok=True)
    for f in os.listdir(a.out):
        if re.match(r'(win\d+\.xwd|kit-shot\.ppm|run\.log)$', f):
            os.unlink(os.path.join(a.out, f))
    env = dict(os.environ)
    env.pop('DISPLAY', None)
    r = subprocess.run([a.kit, '--headless', '--deterministic', '--input-dev', 'none', '--frames', str(a.frames), '--shot', a.card],
                       cwd=a.out, env=env, capture_output=True, text=True)
    if r.returncode != 0 or not os.path.exists(os.path.join(a.out, 'kit-shot.ppm')):
        sys.exit('screens: the headless run failed (%d): %s' % (r.returncode, r.stdout[-1000:] + r.stderr[-1000:]))
    me = [sys.executable, os.path.abspath(__file__), '--inner', '--kit', a.kit, '--card', a.card, '--out', a.out,
          '--driver', a.driver, '--settle', str(a.settle)] + sum((['--env', e] for e in a.env), [])
    r = subprocess.run(['sh', a.xvfb, os.path.join(a.out, 'xvfb')] + me)
    if r.returncode == 77:
        print('skipped: no Xvfb')
        return 0
    if r.returncode != 0:
        return r.returncode
    return compare(a)


sys.exit(main())
