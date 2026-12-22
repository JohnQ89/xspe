@ SPDX-License-Identifier: GPL-3.0-or-later
@ gba7.s - nds_gba_card's ARM7 program (mkcard.cmake), at 02380000h: our own code. It reads and writes the GBA
@ cartridge when gba9.s says so, the slot its own and then the ARM9's (gba9.s's header says what is left where).
        .syntax unified
        .arm
        .text
start:
        ldr     r9, =0x02300000
        ldr     r3, =0x02300100
        ldr     r7, =0x080000C0
        ldr     r5, =0x0A000100
1:      ldr     r0, [r3]
        cmp     r0, #1
        bne     1b
        ldr     r0, [r7]
        str     r0, [r9, #0x30]
        ldr     r0, [r5]
        str     r0, [r9, #0x34]
        mov     r0, #0xA5
        strb    r0, [r5, #1]
        mov     r0, #2
        str     r0, [r3]
2:      ldr     r0, [r3]
        cmp     r0, #3
        bne     2b
        mov     r0, #0
        strb    r0, [r5, #1]
        ldr     r0, [r7]
        str     r0, [r9, #0x38]
        mov     r0, #4
        str     r0, [r3]
3:      b       3b
        .ltorg
