@ SPDX-License-Identifier: GPL-3.0-or-later
@ gba_waits' cartridge (tests/sys/gba/tests.cmake): the cycles of accesses under eight values of WAITCNT. For each
@ value and each of eight addresses (EWRAM, IWRAM, VRAM, the cartridge's three windows, a 128 KiB boundary of the
@ first, the save memory), timer 0 counts, from its start, a halfword's load, a word's load, a load of four words and
@ the fetches between them, from the cartridge too. At 03000000h, read with --peek:
@   00h-1Ch  for each WAITCNT, the eight counts folded: h := 31 h + count, from 0
@   20h-3Ch  the eight counts under the first WAITCNT, 0
@   40h      600D600Dh at the end
@ waits.py says what they are from the rule in src/sys/gba/bus.lisp's header.
        .syntax unified
        .arm
        .text
start:
        b       main
        .space  0xA0 - (. - start)
        .ascii  "XSPEWAITS   "          @ A0h: the title
        .ascii  "XSPE"                  @ ACh: the game code
        .ascii  "01"                    @ B0h: the maker code
        .byte   0x96, 0, 0
        .space  7
        .byte   0                       @ BCh: the version
        .byte   0x88                    @ BDh: -(the sum of A0h-BCh) - 19h
        .space  2
waitcnts:
        .hword  0x0000, 0x4317, 0x0004, 0x0018, 0x00E1, 0x0702, 0x03FF, 0x07FF
addresses:
        .word   0x02000100, 0x03000100, 0x06000100, 0x08000200, 0x0A000200, 0x0C000200, 0x08020000, 0x0E000000
main:
        ldr     r10, =0x04000100        @ timer 0
        ldr     r12, =0x04000204        @ WAITCNT
        ldr     r11, =0x03000000
        adr     r9, waitcnts
        mov     lr, #0                  @ the WAITCNT's number
next_waitcnt:
        ldrh    r0, [r9], #2
        strh    r0, [r12]
        mov     r13, #0                 @ the fold
        mov     r8, #0                  @ the address's number
next_address:
        adr     r7, addresses
        ldr     r7, [r7, r8, lsl #2]
        mov     r0, #0
        str     r0, [r10]               @ stopped, its reload 0
        mov     r0, #0x80
        strh    r0, [r10, #2]           @ started
        ldrh    r1, [r7]
        ldr     r1, [r7]
        ldmia   r7, {r1-r4}
        ldrh    r5, [r10]
        rsb     r13, r13, r13, lsl #5
        add     r13, r13, r5
        cmp     lr, #0
        addeq   r6, r11, #0x20
        streq   r5, [r6, r8, lsl #2]
        add     r8, r8, #1
        cmp     r8, #8
        bne     next_address
        str     r13, [r11, lr, lsl #2]
        add     lr, lr, #1
        cmp     lr, #8
        bne     next_waitcnt
        ldr     r0, =0x600D600D
        str     r0, [r11, #0x40]
1:      b       1b
        .ltorg
