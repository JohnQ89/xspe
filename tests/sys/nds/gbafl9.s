@ SPDX-License-Identifier: GPL-3.0-or-later
@ gbafl9.s - nds_gba_flash's ARM9 program (mkcard.cmake), at 02000000h: our own code. The GBA slot holds
@ gbacard.s's cartridge with a flash of 128 KiB; this leaves at 02300000h:
@   00h  the ID mode's two bytes: 1362h
@   04h  the byte at 0A000010h after 5Ah was programmed there: 5Ah
@   08h  after 0Fh was programmed over it (bits are only cleared): 0Ah
@   0Ch  in bank 1: FFh (33h is then programmed there)
@   10h  in bank 0 again: 0Ah
@   14h  after bank 0's first sector was erased: FFh
@   18h  in bank 1: 33h
@   1Ch  after the chip was erased: FFh
@   20h  600D600Dh
        .syntax unified
        .arm
        .text
        .macro  command byte
        mov     r0, #0xAA
        strb    r0, [r2]
        mov     r0, #0x55
        strb    r0, [r3]
        mov     r0, #\byte
        strb    r0, [r2]
        .endm
        .macro  program byte
        command 0xA0
        mov     r0, #\byte
        strb    r0, [r1, #0x10]
        .endm
        .macro  bank n
        command 0xB0
        mov     r0, #\n
        strb    r0, [r1]
        .endm
        .macro  keep at
        ldrb    r0, [r1, #0x10]
        str     r0, [r9, #\at]
        .endm
start:
        ldr     r9, =0x02300000
        ldr     r8, =0x04000204         @ EXMEMCNT: the slot the ARM9's
        ldrh    r0, [r8]
        bic     r0, r0, #0x80
        strh    r0, [r8]
        mov     r1, #0x0A000000
        ldr     r2, =0x0A005555
        ldr     r3, =0x0A002AAA
        command 0x90
        ldrb    r0, [r1]
        ldrb    r4, [r1, #1]
        orr     r0, r0, r4, lsl #8
        str     r0, [r9]
        command 0xF0
        program 0x5A
        keep    0x04
        program 0x0F
        keep    0x08
        bank    1
        keep    0x0C
        program 0x33
        bank    0
        keep    0x10
        command 0x80
        mov     r0, #0xAA
        strb    r0, [r2]
        mov     r0, #0x55
        strb    r0, [r3]
        mov     r0, #0x30
        strb    r0, [r1]
        keep    0x14
        bank    1
        keep    0x18
        command 0x80
        command 0x10
        keep    0x1C
        ldr     r0, =0x600D600D
        str     r0, [r9, #0x20]
1:      b       1b
        .ltorg
