@ SPDX-License-Identifier: GPL-3.0-or-later
@ gba_rec_thumb's cartridge (tests/sys/gba/tests.cmake): a recompiled block goes on into the next one through its
@ exit's link in either state, and an exit that BX leaves for one address in both states never takes the other
@ state's block. What it saw at 03000000h, which the test reads with --peek:
@   00h  the passes of a Thumb loop of one block: 10000 (2710h). Linked, its passes take few runs of the board's
@        loop; the test bounds how many
@   04h  both_states reached from one BX in Thumb, in turn as Thumb and as ARM, 50 times each: the sum of its Thumb
@        reading's ADDS r1, #5: 250 (FAh)
@   08h  how often its Thumb tail ran: 50 (32h)
@   0Ch  how often its ARM tail ran: 50 (32h)
@   10h, 14h, 18h  the same from one BX in ARM
@   1Ch  600D600Dh at the end
        .syntax unified
        .arm
        .text
start:
        b       main
        .space  0xA0 - (. - start)
        .ascii  "XSPERECLINKS"          @ A0h: the title
        .ascii  "XSPE"                  @ ACh: the game code
        .ascii  "01"                    @ B0h: the maker code
        .byte   0x96, 0, 0              @ B2h: the fixed byte, the unit, the device
        .space  7
        .byte   0                       @ BCh: the version
        .byte   0x15                    @ BDh: -(the sum of A0h-BCh) - 19h
        .space  2
main:
        ldr     r11, =0x03000000
        ldr     r4, =0x08000000 + (both_states - start)
        mov     r5, #0
        adr     r0, thumb_part + 1
        bx      r0
arm_part:
        str     r8, [r11, #0x00]
        str     r1, [r11, #0x04]
        str     r6, [r11, #0x08]
        str     r2, [r11, #0x0C]
        mov     r1, #0
        mov     r2, #0
        mov     r6, #0
        mov     r7, #100
1:      and     r0, r7, #1              @ odd: Thumb
        add     r0, r0, r4
        mov     lr, pc
        bx      r0
        subs    r7, r7, #1
        bne     1b
        str     r1, [r11, #0x10]
        str     r6, [r11, #0x14]
        str     r2, [r11, #0x18]
        ldr     r0, =0x600D600D
        str     r0, [r11, #0x1C]
2:      b       2b
arm_tail:
        add     r2, r2, #1
        bx      lr
        .ltorg

        .balign 4
both_states:
        .word   0xE0013105              @ ARM: AND r3, r1, r5, LSL #2. Thumb: ADDS r1, #5, then B to both_states + 8
        b       arm_tail                @ ARM only
        .thumb
        adds    r6, #1                  @ both_states + 8: Thumb only
        bx      lr

thumb_part:
        ldr     r0, =10000
        movs    r3, #0
1:      adds    r3, #1
        subs    r0, #1
        bne     1b
        mov     r8, r3
        movs    r1, #0
        movs    r2, #0
        movs    r6, #0
        movs    r7, #100
2:      movs    r0, #1
        ands    r0, r7                  @ odd: Thumb
        adds    r0, r0, r4
        bl      thumb_site
        subs    r7, #1
        bne     2b
        ldr     r0, =0x08000000 + (arm_part - start)
        bx      r0
thumb_site:
        bx      r0
        .ltorg
