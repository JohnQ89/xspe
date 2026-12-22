@ SPDX-License-Identifier: GPL-3.0-or-later
@ wifi7.s - nds_arm7_wifi's ARM7 program (mkcard.cmake), at 02380000h: our own code, no game content. It drives the
@ Wi-Fi (registers at 04808000h, RAM at 04804000h) with nobody in the air and leaves at 02300000h:
@   00h  W_ID before POWCNT2 powers the Wi-Fi (0) and after (bits 16-31): 14400000h
@   04h  W_POWERSTATE once a power up is asked (0302h), and W_IF bit 11 (bits 16-31): 08000302h
@   08h  a word written to the RAM, read through its mirror at 0480C000h: 12345678h
@   0Ch  after a byte written there, which is lost: 00005678h
@   10h  the baseband's register 00h (6Dh) and 01h once written 5Ah: 005A006Dh
@   14h  W_RANDOM's first two values: 00070003h
@   18h  W_TXBUF_WR_ADDR after two halfwords written from 0100h, and W_RXBUF_RD_ADDR after two read: 01040104h
@   1Ch  the two halfwords read: 22221111h
@   20h  W_IF bit 14 after the ARM7's interrupt 24 by W_US_COMPARE at 800h: 00004000h
@   24h  1: W_US_COUNT then from 800h to 0FFFh
@   28h  W_TXBUSY with a frame started in LOC1, and no interrupt 7 yet: 00000001h
@   2Ch  W_IF bits 1 and 7 after interrupt 24: the frame's end and start, 00000082h
@   30h  the frame's header status: 00000001h
@   34h  W_TXBUSY and LOC1's address register (bits 16-31) after: 01000000h
@   38h  W_TXSTAT: 00000001h
@   3Ch  W_RANDOM's third value: 0000000Fh
@   40h  600D600Dh: the program came to its end
@   44h  W_RF_STATUS and W_RF_PINS (bits 16-31) once W_POWERSTATE is 0: 00840001h
@   48h  W_MACADDR's first halfword at the reset: 0000FFFFh
@   4Ch  W_TXSEQNO after the frame: 00000001h
@   50h  a CMD frame's header once interrupt 12 came: status 5, client 1 not replied: 00020005h
@   54h  W_CMDSTAT0, read twice (bits 16-31): 00000100h
@   58h  W_IF bit 12: 00001000h
@   5Ch  W_TXBUSY, set to 1 through its mirror in the area at 1000h with no frame started, once it is 0 again, and 1
@        (bits 16-31): 00010000h
@   60h  W_IF bits 1 and 7, 64 us after a bit of no slot was set there: none sent; and 1 (bits 16-31): 00010000h
        .syntax unified
        .arm
        .text
        .macro  wput reg, val            @ the halfword val to the Wi-Fi's register reg
        ldr     r0, =\val
        ldr     r1, =0x04808000 + \reg
        strh    r0, [r1]
        .endm
        .macro  wget rd, reg
        ldr     r1, =0x04808000 + \reg
        ldrh    \rd, [r1]
        .endm
        .macro  result off              @ r0 to the word at off
        str     r0, [r9, #\off]
        .endm
start:
        ldr     r9, =0x02300000
        ldr     r11, =0x04000214        @ IF
        wget    r4, 0x000
        ldr     r1, =0x04000304         @ POWCNT2
        ldrh    r0, [r1]
        orr     r0, r0, #2
        strh    r0, [r1]
        wget    r0, 0x000
        orr     r0, r4, r0, lsl #16
        result  0x00
        wget    r0, 0x018
        result  0x48
        wput    0x004, 0x0001           @ W_MODE_RST
        wput    0x036, 0x0000           @ W_POWER_US
        wput    0x040, 0x8001           @ W_POWERFORCE: off
        wput    0x040, 0x0000
        wput    0x006, 0x0003           @ W_MODE_WEP: mode 3, W_POWERSTATE writable
        wput    0x03C, 0x0002           @ W_POWERSTATE
        wget    r4, 0x03C
        wget    r0, 0x010
        and     r0, r0, #0x800
        orr     r0, r4, r0, lsl #16
        result  0x04
1:      wget    r0, 0x03C
        tst     r0, #0x200
        bne     1b
        wget    r4, 0x214
        wget    r0, 0x19C
        orr     r0, r4, r0, lsl #16
        result  0x44
        ldr     r2, =0x04804000
        ldr     r0, =0x12345678
        str     r0, [r2]
        ldr     r3, =0x0480C000
        ldr     r0, [r3]
        result  0x08
        mov     r0, #0xFF
        strb    r0, [r2]
        ldrh    r0, [r2]
        result  0x0C
        wput    0x158, 0x6000           @ W_BB_CNT: read register 0
        wget    r4, 0x15C
        wput    0x15A, 0x005A
        wput    0x158, 0x5001
        wput    0x158, 0x6001
        wget    r0, 0x15C
        orr     r0, r4, r0, lsl #16
        result  0x10
        wget    r4, 0x044
        wget    r0, 0x044
        orr     r0, r4, r0, lsl #16
        result  0x14
        wget    r0, 0x044
        result  0x3C
        wput    0x050, 0x4000           @ W_RXBUF_BEGIN, END
        wput    0x052, 0x4800
        wput    0x068, 0x0100           @ W_TXBUF_WR_ADDR
        wput    0x070, 0x1111
        wput    0x070, 0x2222
        wput    0x058, 0x0100           @ W_RXBUF_RD_ADDR
        wget    r4, 0x060
        wget    r0, 0x060
        orr     r0, r4, r0, lsl #16
        result  0x1C
        wget    r4, 0x068
        wget    r0, 0x058
        orr     r0, r4, r0, lsl #16
        result  0x18
        @ the microsecond compare
        wput    0x010, 0xFFFF
        wput    0x012, 0x4000           @ W_IE
        wput    0x0F8, 0
        wput    0x0FA, 0
        wput    0x0FC, 0
        wput    0x0FE, 0
        wput    0x0F0, 0x0800           @ W_US_COMPARE
        wput    0x0F2, 0
        wput    0x0F4, 0
        wput    0x0F6, 0
        wput    0x0EA, 0x0001
        wput    0x0E8, 0x0001
        mov     lr, pc
        b       wait
        wget    r0, 0x010
        and     r0, r0, #0x4000
        result  0x20
        wget    r0, 0x0F8
        sub     r0, r0, #0x800
        cmp     r0, #0x800
        movlo   r0, #1
        movhs   r0, #0
        result  0x24
        @ a frame of 100 bytes at 2 Mbit/s in the RAM at 0200h
        wput    0x0E8, 0x0000
        wput    0x012, 0x0000
        wput    0x010, 0xFFFF
        wput    0x012, 0x0002
        ldr     r2, =0x04804200
        mov     r0, #0
        strh    r0, [r2]
        mov     r0, #0x14
        strh    r0, [r2, #8]
        mov     r0, #100
        strh    r0, [r2, #10]
        wput    0x030, 0x8000           @ W_RXCNT
        wput    0x0AE, 0x0001           @ W_TXREQ_SET
        wput    0x0A0, 0x8100           @ W_TXBUF_LOC1
        wget    r4, 0x0B6
        wget    r0, 0x010
        and     r0, r0, #0x80
        orr     r0, r4, r0
        result  0x28
        mov     lr, pc
        b       wait
        wget    r0, 0x010
        and     r0, r0, #0x82
        result  0x2C
        ldr     r2, =0x04804200
        ldrh    r0, [r2]
        result  0x30
        wget    r4, 0x0B6
        wget    r0, 0x0A0
        orr     r0, r4, r0, lsl #16
        result  0x34
        wget    r0, 0x0B8
        result  0x38
        wget    r0, 0x210
        result  0x4C
        @ a CMD frame at 0300h for client 1, who is not there
        wput    0x012, 0x0000
        wput    0x010, 0xFFFF
        wput    0x012, 0x1000
        ldr     r2, =0x04804300
        mov     r0, #0x14
        strh    r0, [r2, #8]
        mov     r0, #100
        strh    r0, [r2, #10]
        mov     r0, #2
        strh    r0, [r2, #38]
        wput    0x118, 1000             @ W_CMD_COUNT
        wput    0x0EE, 0x0001           @ W_CMD_COUNTCNT
        wput    0x0AE, 0x0002
        wput    0x090, 0x8180           @ W_TXBUF_CMD
        mov     lr, pc
        b       wait
        ldr     r2, =0x04804300
        ldr     r0, [r2]
        result  0x50
        wget    r4, 0x1D0
        wget    r0, 0x1D0
        orr     r0, r4, r0, lsl #16
        result  0x54
        wget    r0, 0x010
        and     r0, r0, #0x1000
        result  0x58
        @ W_TXBUSY written behind the port's back: time goes on, and no frame is made of a bit that has no slot
        ldr     r1, =0x048010B6
        mov     r0, #1
        strh    r0, [r1]
3:      wget    r0, 0x0B6
        tst     r0, #1
        bne     3b
        and     r0, r0, #0x1F
        orr     r0, r0, #0x10000
        result  0x5C
        wput    0x010, 0xFFFF
        ldr     r1, =0x048010B6
        mov     r0, #0x8000
        strh    r0, [r1]
        wput    0x0E8, 0x0001           @ W_US_COUNTCNT: it counts again
        wget    r4, 0x0F8               @ W_US_COUNT's low halfword
4:      wget    r0, 0x0F8
        sub     r0, r0, r4
        mov     r0, r0, lsl #16
        cmp     r0, #0x00400000
        blo     4b
        wget    r0, 0x010
        and     r0, r0, #0x82
        orr     r0, r0, #0x10000
        result  0x60
        ldr     r0, =0x600D600D
        result  0x40
2:      b       2b

wait:   ldr     r0, [r11]               @ the Wi-Fi's interrupt, waited for and cleared
        tst     r0, #0x01000000
        beq     wait
        mov     r0, #0x01000000
        str     r0, [r11]
        bx      lr
        .ltorg
