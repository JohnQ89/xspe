@ SPDX-License-Identifier: GPL-3.0-or-later
@ gba_state's cartridge (tests/run/statesnd.cmake). It starts square 2 with no length, so the channel stays on, and
@ each frame writes SOUNDCNT_X (82h: the sound and square 2 are on) to 03000000h and counts the frame at 03000004h. At
@ frame 32 it turns the channel off by its DAC (an envelope of 0, going down).
        .syntax unified
        .arm
        .text
start:
        b       main
        .space  0xA0 - (. - start)
        .ascii  "XSPESTATE   "          @ A0h: the title
        .ascii  "XSPE"                  @ ACh: the game code
        .ascii  "01"                    @ B0h: the maker code
        .byte   0x96, 0, 0
        .space  7
        .byte   0                       @ BCh: the version
        .byte   0x86                    @ BDh: -(the sum of A0h-BCh) - 19h
        .space  2
main:
        mov     r11, #0x03000000
        mov     r10, #0x04000000
        mov     r0, #0
        str     r0, [r11, #4]
        mov     r0, #0x80
        strh    r0, [r10, #0x84]        @ SOUNDCNT_X: on
        mov     r0, #0xF000
        strh    r0, [r10, #0x68]        @ SOUND2CNT_L: volume 15, no envelope
        mov     r0, #0x8400
        strh    r0, [r10, #0x6C]        @ SOUND2CNT_H: start, no length
1:      ldrh    r0, [r10, #6]           @ VCOUNT: the vertical blank's first line
        cmp     r0, #160
        bne     1b
        ldrh    r0, [r10, #0x84]
        str     r0, [r11]
        ldr     r0, [r11, #4]
        add     r0, r0, #1
        str     r0, [r11, #4]
        cmp     r0, #32
        moveq   r0, #0
        strheq  r0, [r10, #0x68]
2:      ldrh    r0, [r10, #6]
        cmp     r0, #160
        beq     2b
        b       1b
