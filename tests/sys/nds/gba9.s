@ SPDX-License-Identifier: GPL-3.0-or-later
@ gba9.s - nds_gba_card's ARM9 program (mkcard.cmake), at 02000000h: our own code. The GBA slot holds gbacard.s's
@ cartridge; this leaves at 02300000h:
@   00h  the ROM's word at 080000C0h: 11223344h
@   04h  its halfword at 080000C6h: 5566h
@   08h  its byte at 080000C1h: 33h
@   0Ch  the word past the image's end, 08000200h, at the wait time 0: FF09FF08h
@   10h  the image's last word, 080001FCh: CAFEF00Dh
@   14h  the SRAM's word at 0A000100h before a write: FFFFFFFFh, with a save file of an earlier run BEEFA55Ah
@   18h  its halfword at 0A008100h, the same bytes again, after 5Ah was written at 0A000100h: FF5Ah, then A55Ah
@   1Ch  the byte at 0A000103h, the high one of a halfword BEEFh written at 0A000102h: BEh
@   20h  080000C4h by DMA channel 3: 55667788h
@   24h  0A000100h by DMA channel 3: BEEFFF5Ah, with the earlier run's file BEEFA55Ah
@   28h  080000C0h, the slot the ARM7's: 0
@   2Ch  0A000100h, the same: 0 (and a write of 11h there is lost)
@   30h  the ARM7's read of 080000C0h, the slot its own: 11223344h
@   34h  the ARM7's of 0A000100h: as 24h (it then writes A5h at 0A000101h)
@   38h  the ARM7's of 080000C0h, the slot the ARM9's: 0 (and its write of 0 at 0A000101h is lost)
@   3Ch  the byte at 0A000101h: A5h
@   40h  600D600Dh: both came to their ends
@   44h  the halfword at 0A000202h after the word 44332211h was written at 0A000200h: 4433h
        .syntax unified
        .arm
        .text
start:
        ldr     r9, =0x02300000
        ldr     r8, =0x04000204         @ EXMEMCNT
        ldr     r7, =0x080000C0
        ldr     r5, =0x0A000100
        ldrh    r6, [r8]
        bic     r6, r6, #0x8C           @ the slot the ARM9's, the wait time 0
        strh    r6, [r8]
        ldr     r0, [r7]
        str     r0, [r9]
        ldrh    r0, [r7, #6]
        str     r0, [r9, #4]
        ldrb    r0, [r7, #1]
        str     r0, [r9, #8]
        ldr     r1, =0x08000200
        ldr     r0, [r1]
        str     r0, [r9, #0x0C]
        ldr     r1, =0x080001FC
        ldr     r0, [r1]
        str     r0, [r9, #0x10]
        ldr     r0, [r5]
        str     r0, [r9, #0x14]
        mov     r0, #0x5A
        strb    r0, [r5]
        ldr     r1, =0x0A008100
        ldrh    r0, [r1]
        str     r0, [r9, #0x18]
        ldr     r0, =0xBEEF
        strh    r0, [r5, #2]
        ldrb    r0, [r5, #3]
        str     r0, [r9, #0x1C]
        ldr     r1, =0x040000D4         @ DMA channel 3: one word at once
        add     r0, r7, #4
        str     r0, [r1]
        add     r0, r9, #0x20
        str     r0, [r1, #4]
        ldr     r2, =0x84000001
        str     r2, [r1, #8]
        str     r5, [r1]
        add     r0, r9, #0x24
        str     r0, [r1, #4]
        str     r2, [r1, #8]
        ldr     r0, =0x44332211
        ldr     r1, =0x0A000200
        str     r0, [r1]
        ldrh    r0, [r1, #2]
        str     r0, [r9, #0x44]
        orr     r0, r6, #0x80
        strh    r0, [r8]
        ldr     r0, [r7]
        str     r0, [r9, #0x28]
        ldr     r0, [r5]
        str     r0, [r9, #0x2C]
        mov     r0, #0x11
        strb    r0, [r5]
        ldr     r3, =0x02300100         @ the word both wait on: 1 the ARM7 reads, 2 it has, 3 again, 4 it has
        mov     r0, #1
        str     r0, [r3]
1:      ldr     r0, [r3]
        cmp     r0, #2
        bne     1b
        strh    r6, [r8]
        mov     r0, #3
        str     r0, [r3]
2:      ldr     r0, [r3]
        cmp     r0, #4
        bne     2b
        ldrb    r0, [r5, #1]
        str     r0, [r9, #0x3C]
        ldr     r0, =0x600D600D
        str     r0, [r9, #0x40]
3:      b       3b
        .ltorg
