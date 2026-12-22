@ SPDX-License-Identifier: GPL-3.0-or-later
@ gba_mirror's cartridge (tests/sys/gba/tests.cmake), an image of 1 MiB: the cartridge shows it four times in 4 MiB.
@ At 03000000h, read with --peek:
@   00h  the word at 080FFFFCh, the image's last: 4D495252h
@   04h  the same word a MiB on, at 081FFFFCh
@   08h  and in the fourth copy, at 083FFFFCh, through the window of wait states 1
@   0Ch  the halfword at 08100100h less the one at 08000100h, code here: 0
@   10h  the halfword at 08400100h, past the copies: the address the cartridge latched, 0080h
@   14h  600D600Dh at the end
        .syntax unified
        .arm
        .text
start:
        b       main
        .space  0xA0 - (. - start)
        .ascii  "XSPEMIRROR  "          @ A0h: the title
        .ascii  "XSPE"                  @ ACh: the game code
        .ascii  "01"                    @ B0h: the maker code
        .byte   0x96, 0, 0
        .space  7
        .byte   0                       @ BCh: the version
        .byte   0x55                    @ BDh: -(the sum of A0h-BCh) - 19h
        .space  2
main:
        ldr     r11, =0x03000000
        ldr     r0, =0x080FFFFC
        ldr     r1, [r0]
        str     r1, [r11]
        ldr     r0, =0x081FFFFC
        ldr     r1, [r0]
        str     r1, [r11, #4]
        ldr     r0, =0x0A3FFFFC
        ldr     r1, [r0]
        str     r1, [r11, #8]
        ldr     r0, =0x08100100
        ldrh    r1, [r0]
        ldr     r2, =0x08000100
        ldrh    r2, [r2]
        subs    r1, r1, r2
        str     r1, [r11, #12]          @ their difference, 0
        ldr     r0, =0x08400100
        ldrh    r1, [r0]
        str     r1, [r11, #16]
        ldr     r1, =0x600D600D
        str     r1, [r11, #20]
1:      b       1b
        .ltorg
        .space  0xFFFFC - (. - start)
        .word   0x4D495252
