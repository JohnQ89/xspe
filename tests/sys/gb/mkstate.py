#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""mkstate.py OUT.gb: gb_state's cartridge (tests/run/statesnd.cmake). It starts sound channel 2 with no length, so
the channel stays on, and each frame writes NR52 (bit 1: channel 2 is on) to $C000 and counts the frame at $C001. At
frame 32 it turns the channel off by its DAC (NR22 = 0)."""
import sys
code = bytes.fromhex(
    'F3'            # di
    '3E80E026'      # ld a,$80 ; ldh (NR52),a: the sound on
    '3EF0E017'      # ld a,$F0 ; ldh (NR22),a: volume 15, no envelope
    '3E87E019'      # ld a,$87 ; ldh (NR24),a: start, no length
    'AFEA01C0'      # xor a ; ld ($C001),a
    # loop: wait for line 144
    'F044FE9020FA'  # ldh a,(LY) ; cp 144 ; jr nz,-6
    'F026EA00C0'    # ldh a,(NR52) ; ld ($C000),a
    '2101C034'      # ld hl,$C001 ; inc (hl)
    '7EFE202003'    # ld a,(hl) ; cp 32 ; jr nz,+3
    'AFE017'        # xor a ; ldh (NR22),a: the DAC off
    'F044FE9028FA'  # ldh a,(LY) ; cp 144 ; jr z,-6
    '18E1')         # jr loop
rom = bytearray(32768)
rom[0x100:0x104] = bytes.fromhex('00C35001')    # nop ; jp $0150
rom[0x134:0x13D] = b'XSPESTATE'
rom[0x14D] = -sum(b + 1 for b in rom[0x134:0x14D]) & 0xFF
rom[0x150:0x150 + len(code)] = code
open(sys.argv[1], 'wb').write(rom)
