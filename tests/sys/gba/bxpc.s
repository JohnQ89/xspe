@ SPDX-License-Identifier: GPL-3.0-or-later
@ gba_bxpc's cartridge (tests/sys/gba/tests.cmake): BX to an A32 address with bit 1 set. The ARM7TDMI runs the word
@ below it and R15 keeps the bit ([MGBA2964]). At 03000000h, read with --peek:
@   00h  R15 as the first word reads it after bx pc from Thumb, less that word's address: 8 and the bit, 0Ah
@   04h  1, from the word after it
@   08h  the same after bx r0 from A32: 0Ah
@   0Ch  2, from the word after it
@   10h  after a branch the pc is a word's again: R15 less the word's address, less 8: 0
@   14h  600D600Dh at the end
        .syntax unified
        .arm
        .text
start:
        b       main
        .space  0xA0 - (. - start)
        .ascii  "XSPEBXPC    "          @ A0h: the title
        .ascii  "XSPE"                  @ ACh: the game code
        .ascii  "01"                    @ B0h: the maker code
        .byte   0x96, 0, 0
        .space  7
        .byte   0                       @ BCh: the version
        .byte   0xC3                    @ BDh: -(the sum of A0h-BCh) - 19h
        .space  2
main:
        ldr     r11, =0x03000000
        add     r0, pc, #1              @ thumb, in Thumb
        bx      r0
        .thumb
thumb:
        nop
        bx      pc                      @ at an address 2 past a word's: to first + 2
        .arm
first:
        mov     r1, pc
        mov     r2, #1
        b       went
went:
        adr     r3, first
        sub     r1, r1, r3
        str     r1, [r11]
        str     r2, [r11, #4]
        adr     r0, second
        add     r0, r0, #2
        bx      r0
        mov     r2, #0x99               @ not run
second:
        mov     r1, pc
        mov     r2, #2
        b       again
again:
        mov     r4, pc
        adr     r3, second
        sub     r1, r1, r3
        str     r1, [r11, #8]
        str     r2, [r11, #12]
        adr     r3, again
        sub     r4, r4, r3
        sub     r4, r4, #8
        str     r4, [r11, #16]
        ldr     r0, =0x600D600D
        str     r0, [r11, #20]
1:      b       1b
        .ltorg
