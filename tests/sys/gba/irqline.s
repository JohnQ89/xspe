@ SPDX-License-Identifier: GPL-3.0-or-later
@ gba_irqline's cartridge (tests/sys/gba/tests.cmake): when the CPU takes an interrupt that is on or off in IE, IF,
@ IME and the CPSR. The vertical blank raises it, its handler counts. At 03000000h, read with --peek:
@   00h  IF once the blank came with the CPSR's I bit set: 1
@   04h  the interrupts taken by then: 0
@   08h  those taken once IF was acknowledged and then I cleared: 0, the line is down again
@   0Ch  those taken at the next blank, I clear: 1
@   10h  those taken when a blank came with IME 0: still 1
@   14h  those taken once IME is 1 again: 2, at once
@   18h  those taken when a blank came with IE 0: still 2
@   1Ch  those taken once IE has it again: 3
@   20h  600D600Dh at the end
        .syntax unified
        .arm
        .text
start:
        b       main
        .space  0xA0 - (. - start)
        .ascii  "XSPEIRQLINE "          @ A0h: the title
        .ascii  "XSPE"                  @ ACh: the game code
        .ascii  "01"                    @ B0h: the maker code
        .byte   0x96, 0, 0
        .space  7
        .byte   0                       @ BCh: the version
        .byte   0x3C                    @ BDh: -(the sum of A0h-BCh) - 19h
        .space  2
        .macro  blank                   @ until a vertical blank is in IF
1:      ldrh    r0, [r9, #2]
        tst     r0, #1
        beq     1b
        .endm
        .macro  taken at                @ the count, after some instructions for an interrupt to come in
        nop
        nop
        nop
        ldr     r0, [r11, #0x40]
        str     r0, [r11, #\at]
        .endm
main:
        ldr     r11, =0x03000000
        ldr     r10, =0x04000000
        add     r9, r10, #0x200         @ IE, IF, IME
        mov     r8, #1
        mov     r7, #0
        str     r7, [r11, #0x40]
        ldr     r0, =0x03007FFC
        ldr     r1, handler_at
        str     r1, [r0]
        msr     cpsr_c, #0x9F           @ system mode, I set
        mov     r0, #8
        strh    r0, [r10, #4]           @ DISPSTAT: the vertical blank's interrupt
        strh    r8, [r9]                @ IE
        strh    r8, [r9, #8]            @ IME
        blank
        ldrh    r0, [r9, #2]
        str     r0, [r11]
        taken   4
        strh    r8, [r9, #2]            @ acknowledged
        msr     cpsr_c, #0x1F           @ I clear
        taken   8
2:      ldr     r0, [r11, #0x40]
        cmp     r0, #0
        beq     2b
        taken   0xC
        strh    r7, [r9, #8]            @ IME 0
        blank
        taken   0x10
        strh    r8, [r9, #8]
        taken   0x14
        strh    r7, [r9]                @ IE 0
        blank
        taken   0x18
        strh    r8, [r9]
        taken   0x1C
        ldr     r0, =0x600D600D
        str     r0, [r11, #0x20]
        strh    r7, [r9, #8]
3:      b       3b
handler_at:
        .word   0x08000000 + (handler - start)
        .ltorg

handler:                                @ r0 is 04000000h, from the BIOS
        add     r1, r0, #0x200
        mov     r2, #1
        strh    r2, [r1, #2]
        ldr     r3, =0x03000040
        ldr     r2, [r3]
        add     r2, r2, #1
        str     r2, [r3]
        bx      lr
        .ltorg
