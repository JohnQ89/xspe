@ pfprog.s - our own ARM60 test program for src/os/portfolio, position independent.
@ SPDX-License-Identifier: GPL-3.0-or-later
@
@ `python3 pfgen.py --regen` assembles it into pfwords.lisp (llvm-mc).
@ It is the code of an AIF image, at +0x100. Its first word, SEL, picks what it
@ does: the test patches it. 0 runs the calls that are implemented and returns
@ 7; 1 to 6 each make one call that must be refused.
@ At the entry: r5 argc, r6 argv, r7 KernelBase.

.text
start:
        b       main
sel:    .word   0

@ call folio function at \off of the base in \base
.macro vcall base, off
        mov     lr, pc
        ldr     pc, [\base, #\off]
.endm

@ the address of \label, position independent: \reg = r7 + its offset
.macro la reg, label
        ldr     \reg, =\label - start
        add     \reg, \reg, r7
.endm

@ FindItem(\ctype, {TAG_ITEM_NAME, \name, TAG_END}) -> r0
.macro find ctype, name, swi=0x10004
        la      r0, \name
        str     r0, [sp, #4]
        mov     r0, #1
        str     r0, [sp]
        mov     r0, #0
        str     r0, [sp, #8]
        str     r0, [sp, #12]
        ldr     r0, =\ctype
        mov     r1, sp
        swi     \swi
.endm

main:
        mov     r4, r7                  @ KernelBase
        sub     r7, pc, #(. + 8 - start)    @ this code's address, for LA
        mov     r11, lr                 @ the header's exit
        sub     sp, sp, #32
        ldr     r0, sel
        cmp     r0, #1
        beq     no_swi
        cmp     r0, #2
        beq     no_vector
        cmp     r0, #3
        beq     no_wait
        cmp     r0, #4
        beq     no_gap
        cmp     r0, #5
        beq     no_folio
        cmp     r0, #6
        beq     disc

        la      r0, f_hello
        mov     r1, #42
        swi     0x1000e
        la      r0, f_args
        mov     r1, r5
        ldr     r2, [r6]
        swi     0x1000e

        @ memory: the task's lists
        ldr     r8, [r4, #0x98]         @ kb_CurrentTask
        ldr     r8, [r8, #0xa8]         @ t_FreeMemoryLists
        mov     r0, r8
        mov     r1, #64
        ldr     r2, =0x15a              @ MEMTYPE_FILL | 0x5a
        vcall   r4, -28
        mov     r9, r0
        ldr     r10, [r9, #60]          @ the fill
        mov     r0, r9
        mov     r1, #0x33
        mov     r2, #8
        vcall   r4, -52                 @ memset
        ldr     r3, [r9, #4]
        la      r0, f_alloc
        mov     r1, r9
        mov     r2, r10
        swi     0x1000e
        mov     r0, r8
        mov     r1, r9
        mov     r2, #64
        vcall   r4, -32                 @ FreeMem
        mov     r0, r8
        mov     r1, #64
        mov     r2, #0x10000            @ MEMTYPE_VRAM
        vcall   r4, -28
        mov     r1, r0
        la      r0, f_vram
        swi     0x1000e

        @ lists: InsertNodeFromTail by priority, then RemHead twice
        ldr     r9, =0x00060000         @ a list, then two nodes of priority 1 and 5
        mov     r0, r9
        mov     r1, #0
        vcall   r4, -36
        add     r10, r9, #0x40
        mov     r0, #1
        strb    r0, [r10, #10]
        mov     r0, r9
        mov     r1, r10
        vcall   r4, -20
        add     r10, r9, #0x80
        mov     r0, #5
        strb    r0, [r10, #10]
        mov     r0, r9
        mov     r1, r10
        vcall   r4, -20
        mov     r0, r9
        vcall   r4, -4
        sub     r10, r0, r9
        mov     r0, r9
        vcall   r4, -4
        sub     r2, r0, r9
        la      r0, f_list
        mov     r1, r10
        swi     0x1000e

        @ a semaphore: create, find, lock twice, unlock three times, delete
        find    0x107, s_sem, 0x10000
        mov     r9, r0
        find    0x107, s_SEM
        mov     r10, r0
        mov     r0, r9
        mov     r1, #1
        swi     0x10007
        str     r0, [sp, #16]
        mov     r0, r9
        mov     r1, #0
        swi     0x10007
        str     r0, [sp, #20]
        la      r0, f_sem
        mov     r1, r9
        mov     r2, r10
        ldr     r3, [sp, #16]
        ldr     r12, [sp, #20]
        str     r12, [sp]               @ kprintf's fifth argument
        swi     0x1000e
        mov     r0, r9
        swi     0x10006
        mov     r0, r9
        swi     0x10006
        mov     r0, r9
        swi     0x10006
        mov     r8, r0                  @ not the owner now
        mov     r0, r9
        swi     0x10003
        mov     r10, r0
        find    0x107, s_sem
        mov     r3, r0
        la      r0, f_gone
        mov     r1, r8
        mov     r2, r10
        swi     0x1000e

        @ a folio by name, its node
        find    0x104, s_graphics, 0x10024
        mov     r9, r0
        vcall   r4, -48                 @ LookupItem
        ldrb    r2, [r0, #9]
        la      r0, f_folio
        mov     r1, r9
        swi     0x1000e

        @ signals
        mov     r0, #0
        swi     0x10015
        mov     r9, r0
        mov     r1, r0
        mov     r0, #0
        swi     0x10002
        mov     r0, r9
        swi     0x10001
        mov     r2, r0
        mov     r1, r9
        la      r0, f_sig
        swi     0x1000e
        swi     0x10009                 @ Yield
        mov     r0, #7
        mov     pc, r11

no_swi:
        mov     r0, #1
        swi     0x10018                 @ SendIO
        b       fell
no_vector:
        find    0x104, s_graphics
        vcall   r4, -48
        mov     r9, r0
        vcall   r9, -172                @ DrawCels
        b       fell
no_wait:
        mov     r0, #0
        swi     0x10015
        swi     0x10001
        b       fell
no_gap:
        vcall   r4, -124
        b       fell
no_folio:
        find    0x104, s_comp
        b       fell
fell:   la      r0, f_fell              @ a refusal must not come back
        swi     0x1000e
        mov     r0, #99
        mov     pc, r11

disc:   la      r0, p_data
        swi     0x30000
        mov     r9, r0
        la      r0, p_none
        swi     0x30000
        mov     r2, r0
        mov     r0, r9
        swi     0x30001
        mov     r3, r0
        la      r0, f_disc
        mov     r1, r9
        swi     0x1000e
        mov     r0, #3
        swi     0x11

        .ltorg
f_hello: .asciz "hello %d\n"
f_args:  .asciz "argc %d argv0 %s\n"
f_alloc: .asciz "alloc %x fill %x set %x\n"
f_vram:  .asciz "vram %x\n"
f_list:  .asciz "list %x %x\n"
f_sem:   .asciz "sem %d found %d lock %d %d\n"
f_gone:  .asciz "unlock %x delete %d found %x\n"
f_folio: .asciz "folio %d type %d\n"
f_sig:   .asciz "signal %x got %x\n"
f_fell:  .asciz "FELL THROUGH\n"
f_disc:  .asciz "open %d missing %x close %d\n"
s_sem:   .asciz "lock"
s_SEM:   .asciz "LOCK"
s_graphics: .asciz "Graphics"
s_comp:  .asciz "Compression"
p_data:  .asciz "data/file.txt"
p_none:  .asciz "data/none"
        .balign 4
