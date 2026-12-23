@ SPDX-License-Identifier: GPL-3.0-or-later
@ gba_rec_sites' cartridge (tests/sys/gba/tests.cmake, #3979): a routine in IWRAM with interpreted
@ bus accesses (LDR/STR) is rewritten in place 1,200 times and called each time. Each rewrite drops
@ the block and recompiles it into the same slot; with site reuse (src/rec/a32.lisp, rec-slot-filled),
@ the site table stops growing after the first compilation instead of allocating new sites on every
@ rewrite. What it leaves at 03000000h (--peek):
@   00h  iterations completed: 1200 (000004B0h)
@   04h  sum of 1..1200: 720600 (000AFED8h)
@   08h  last value stored by the rewritten routine: 1200 (000004B0h)
@   0Ch  600D600Dh at the end
        .syntax unified
        .arm
        .text
start:
        b       main
        .space  0xA0 - (. - start)
        .ascii  "XSPESITES   "          @ A0h: the title
        .ascii  "XSPE"                  @ ACh: the game code
        .ascii  "01"                    @ B0h: the maker code
        .byte   0x96, 0, 0              @ B2h: the fixed byte, the unit, the device
        .space  7
        .byte   0                       @ BCh: the version
        .byte   0x88                    @ BDh: -(the sum of A0h-BCh) - 19h
        .space  2
main:
        ldr     r11, =0x03000000
        ldr     r4, =0x03001000         @ IWRAM routine address
        ldr     r9, =0x03001100         @ IWRAM scratch word read/written by routine
        mov     r0, #0
        str     r0, [r9]
        @ Copy the 4-word ARM routine (MOV r0, #imm; LDR r2, [r1]; ADD r0, r0, r2; STR r0, [r1]; BX lr)
        adr     r1, arm_func
        ldmia   r1, {r2, r3, r5, r6, r7}
        stmia   r4, {r2, r3, r5, r6, r7}

        mov     r6, #0                  @ sum
        mov     r7, #1                  @ iteration 1..1200
        ldr     r8, =1200
        ldr     r10, =0xE3A00000        @ encoding of: mov r0, #<imm8>
1:
        @ Rewrite word 0 of the routine at 0x03001000 so the block is dropped and recompiled each pass
        and     r2, r7, #1
        orr     r2, r10, r2             @ alternates mov r0, #1 and mov r0, #0
        str     r2, [r4]
        mov     r1, r9
        str     r7, [r9]
        mov     lr, pc
        bx      r4                      @ returns (r7 + (r7 & 1)), stores it back to [r9]
        and     r2, r7, #1
        sub     r0, r0, r2              @ r0 == r7
        add     r6, r6, r0
        add     r7, r7, #1
        cmp     r7, r8
        ble     1b

        str     r8, [r11, #0x00]        @ 1200 (000004B0h)
        str     r6, [r11, #0x04]        @ 720600 (000AFED8h)
        ldr     r0, [r9]                @ last value stored = 1200 (since 1200 & 1 == 0)
        str     r0, [r11, #0x08]
        ldr     r0, =0x600D600D
        str     r0, [r11, #0x0C]
2:      b       2b
        .ltorg
        .balign 4
arm_func:
        mov     r0, #1                  @ word 0: rewritten on every pass
        ldr     r2, [r1]                @ interpreted bus load (allocates a site)
        add     r0, r0, r2              @ native ALU between two interpreted instructions
        str     r0, [r1]                @ interpreted bus store (allocates a site)
        bx      lr                      @ end of block
