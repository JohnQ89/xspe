@ SPDX-License-Identifier: GPL-3.0-or-later
@ gba_rec_refill's cartridge (tests/sys/gba/tests.cmake): 81 words of code in IWRAM written over at once by a DMA,
@ more lines than the board keeps, so that the recompiler drops every block; the code that comes to the same address,
@ and its block to the same slot, has a first run of another length. Its cycles are its own, not those of the block
@ before.
@   00h  64 + 16 ADDs: 80 (50h)
@   04h  three ADDs, a load, an ADD: 4 and the word loaded, 600D600Dh: 600D6011h
        .syntax unified
        .arm
        .text
start:
        b       main
        .space  0xA0 - (. - start)
        .ascii  "XSPERECFILL "          @ A0h: the title
        .ascii  "XSPE"                  @ ACh: the game code
        .ascii  "01"                    @ B0h: the maker code
        .byte   0x96, 0, 0              @ B2h: the fixed byte, the unit, the device
        .space  7
        .byte   0                       @ BCh: the version
        .byte   0x4F                    @ BDh: -(the sum of A0h-BCh) - 19h
        .space  2
main:
        ldr     r11, =0x03000000
        ldr     r10, =0x03001000
        adr     r9, word
        ldr     r8, =0x08000000 + (many - start)
        mov     lr, pc
        b       run
        str     r0, [r11, #0x00]
        ldr     r8, =0x08000000 + (few - start)
        mov     lr, pc
        b       run
        str     r0, [r11, #0x04]
1:      b       1b
run:                                    @ the 81 words at r8 to r10, run twice; r0 what the last run gives
        ldr     r1, =0x040000D4         @ DMA3, at once: a loop's stores would drop the blocks a line at a time
        ldr     r2, =0x84000000 + 81
        stmia   r1, {r8, r10}
        str     r2, [r1, #8]
        mov     r7, lr
        mov     r0, #0
        mov     lr, pc
        bx      r10
        mov     r0, #0
        mov     lr, pc
        bx      r10
        bx      r7
word:
        .word   0x600D600D
        .ltorg
many:
        .rept   80
        add     r0, r0, #1
        .endr
        bx      lr
few:
        add     r0, r0, #1
        add     r0, r0, #1
        add     r0, r0, #1
        ldr     r3, [r9]
        add     r0, r0, #1
        add     r0, r0, r3
        bx      lr
        .rept   74
        mov     r0, r0
        .endr
