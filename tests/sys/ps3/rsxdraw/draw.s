# SPDX-License-Identifier: GPL-3.0-or-later
# ps3_rsxdraw's program (draw.cmake): a PPU executable of ours that draws with the RSX. It imports three
# functions of cellGcmSys, initialises it over a 1 MiB IO region, sets display buffer 0 (640x480 at local
# offset 0), copies words.lisp's commands into the command buffer and the fragment program to IO offset
# 80000h, moves PUT, waits for GET to reach it and exits (_sys_process_exit, 22) with status 0, or 1 when
# GET never does.
        .text
        .globl  main
main:
        # _cellGcmInitBody(&context, 0x10000, 0x100000, io)
        lis     3, context@h
        ori     3, 3, context@l
        lis     4, 1
        lis     5, 0x10
        lis     6, io@h
        ori     6, 6, io@l
        bl      stub_init
        # cellGcmSetDisplayBuffer(0, 0, 2560, 640, 480)
        li      3, 0
        li      4, 0
        li      5, 2560
        li      6, 640
        li      7, 480
        bl      stub_display
        # the fragment program, then the commands at the context's current pointer
        lis     4, program@h
        ori     4, 4, program@l
        lis     5, (io + 0x80000)@h
        ori     5, 5, (io + 0x80000)@l
        li      6, (program_end - program) / 4
        bl      copy
        lis     9, context@h
        ori     9, 9, context@l
        lwz     9, 0(9)                 # the context: begin, end, current, callback
        lwz     5, 8(9)
        lis     4, commands@h
        ori     4, 4, commands@l
        li      6, (commands_end - commands) / 4
        bl      copy
        stw     5, 8(9)
        # put = current - io
        lis     7, io@h
        ori     7, 7, io@l
        subf    31, 7, 5
        bl      stub_control
        mr      30, 3                   # the control registers: put, get, ref
        sync
        stw     31, 0(30)
        # until get == put
        lis     9, 0x100
        mtctr   9
1:      lwz     8, 4(30)
        cmpw    8, 31
        beq     2f
        bdnz    1b
        li      3, 1
        b       3f
2:      li      3, 0
3:      li      4, 0
        li      5, 0
        li      11, 22
        sc
4:      b       4b

        # copy r6 words from r4 to r5, both left past the last
copy:
        mtctr   6
5:      lwz     8, 0(4)
        stw     8, 0(5)
        addi    4, 4, 4
        addi    5, 5, 4
        bdnz    5b
        blr

        .macro  stub slot
        lis     12, \slot@ha
        lwz     12, \slot@l(12)
        std     2, 40(1)
        lwz     0, 0(12)
        lwz     2, 4(12)
        mtctr   0
        bctr
        .endm
stub_init:      stub slot_init
stub_display:   stub slot_display
stub_control:   stub slot_control

        .data
        .globl  opd
opd:    .long   main, 0
context:
        .long   0
# the imports: the NIDs, the slots the loader fills, and one libstub entry of 0x2C bytes
fnids:  .long   0x15BAE46B              # _cellGcmInitBody
        .long   0xA53D12AE              # cellGcmSetDisplayBuffer
        .long   0xA547ADDE              # cellGcmGetControlRegister
slot_init:      .long 0
slot_display:   .long 0
slot_control:   .long 0
name:   .asciz  "cellGcmSys"
        .balign 4
libstub:
        .byte   0x2C, 0
        .short  1, 9, 3, 0, 0, 0, 0
        .long   name, fnids, slot_init, 0, 0, 0, 0
libstub_end:
        .include "words.inc"

        .section .prxparam, "a"
        .long   0x28, 0x1B434CEC, 4, 0, 0, 0, libstub, libstub_end, 0, 0

        .bss
        .globl  io
io:     .space  0x100000
