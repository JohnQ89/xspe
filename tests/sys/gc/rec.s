# SPDX-License-Identifier: GPL-3.0-or-later
# gc_rec's DOL (mkdol.cmake): our own code, no game content, which the recompiler runs a block at a time
# (src/rec/ppcx86.lisp, src/sys/gc/loop.lisp). A DOL header of one text section at 80003100h, its entry there,
# assembled with the code. What it saw at 80200000h, which the test reads with --peek 0x00200000:
#   00h  a function in MEM1 (80100000h) run: 1, li r3, 1
#   04h  after a store of li r3, 2 over it (and dcbst, icbi): 2
#   08h  a loop of 100 addi of 3 run as blocks: 300 (12Ch)
#   0Ch  the time base's ticks across a loop of 120 instructions (mftb, an interpreted instruction that reads the
#        machine's time): what the interpreter reads (gc_rec_same)
#   10h  a load in the middle of a block, then native instructions on it: 0102 0304h + 1
#   14h  600D600Dh
#   24h  inline MEM1 stw/stb/sth + lwz/lhz/lbz across cached (80h) and uncached (C0h) mirrors: 11AA00AAh
#   28h  update forms stwu/lwzu/lbzu/lhzu with negative disp and rs==ra: 0000BC7Ah
#   2Ch  256-byte line and 4 KiB page boundary crossing stw/lwz fallback: CAFEBABEh
#   30h  3-site bl/blr polymorphic return loop (exercises 2-way links + table probe): 000003FCh
#   34h  alternating short-vs-long 2-way branch sum: 00000708h (1800)
#   38h  mftb delta across 200 alternating short/long 2-way chained iterations (matched against --interp)
#   3Ch  static direct-call target (bl func) overwritten after commit-time pre-linking: 00000012h (11h if stale)
# gc_rec_same runs it interpreted and recompiled: the same lines.
        .text
header:
        .long   code - header           # text section 0's offset in the file
        .fill   6, 4, 0
        .fill   11, 4, 0                # the data sections' offsets
        .long   0x80003100              # text section 0's address
        .fill   6, 4, 0
        .fill   11, 4, 0
        .long   end - code              # text section 0's size
        .fill   6, 4, 0
        .fill   11, 4, 0
        .long   0, 0                    # the BSS: none
        .long   0x80003100              # the entry
        .org    0x100
code:
        lis     31, 0x8020              # what it saw
        # a function in MEM1, run, then changed by a store and run again
        lis     4, 0x8010
        lis     5, 0x3860
        ori     5, 5, 1                 # li r3, 1
        stw     5, 0(4)
        lis     5, 0x4E80
        ori     5, 5, 0x0020            # blr
        stw     5, 4(4)
        dcbst   0, 4
        sync
        icbi    0, 4
        isync
        mtctr   4
        bctrl
        stw     3, 0(31)
        lis     5, 0x3860
        ori     5, 5, 2                 # li r3, 2
        stw     5, 0(4)
        dcbst   0, 4
        sync
        icbi    0, 4
        isync
        mtctr   4
        bctrl
        stw     3, 4(31)
        # a loop of native instructions
        li      3, 0
        li      6, 100
        mtctr   6
1:      addi    3, 3, 3
        bdnz    1b
        stw     3, 8(31)
        # the time base's ticks across 120 instructions
        mftb    7
        li      6, 60
        mtctr   6
2:      addi    3, 3, 1
        bdnz    2b
        mftb    8
        subf    9, 7, 8
        stw     9, 12(31)
        # a load in the middle of a block
        lis     5, 0x0102
        ori     5, 5, 0x0304
        stw     5, 0x20(31)
        li      3, 0
        lwz     3, 0x20(31)
        addi    3, 3, 1
        stw     3, 16(31)
        lis     5, 0x600D
        ori     5, 5, 0x600D
        stw     5, 20(31)
        # inline MEM1 stw/stb/sth + lwz/lhz/lbz across cached (80h) and uncached (C0h) mirrors
        lis     10, 0xC020
        lis     5, 0x1122
        ori     5, 5, 0x3344
        stw     5, 0x40(31)
        li      5, 0xAA
        stb     5, 0x41(10)
        ori     5, 0, 0xBBCC
        sth     5, 0x42(31)
        lwz     6, 0x40(10)
        lhz     7, 0x42(31)
        lbz     8, 0x41(31)
        xor     6, 6, 7
        add     6, 6, 8
        stw     6, 0x24(31)
        # update forms with negative disp and rs == ra (stwu r4, -4(r4))
        addi    4, 31, 0x64
        stwu    4, -4(4)
        lwzu    5, 0(4)
        subf    6, 4, 5
        addi    4, 31, 0x40
        lbzu    7, 1(4)
        lhzu    8, 1(4)
        add     6, 6, 7
        add     6, 6, 8
        stw     6, 0x28(31)
        # 256-byte code-line and 4 KiB page boundary crossings
        lis     5, 0xCAFE
        ori     5, 5, 0xBABE
        stw     5, 0xFE(31)
        lwz     6, 0xFE(31)
        stw     6, 0xFFE(31)
        lwz     7, 0xFFE(31)
        stw     7, 0x2C(31)
        # 3-site bl/blr polymorphic return loop (2-way cells + table probe)
        li      3, 0
        li      11, 20
4:      bl      leaf
        bl      leaf
        bl      leaf
        subic.  11, 11, 1
        bne     4b
        stw     3, 0x30(31)
        # alternating short-side (1 insn) vs long-side (17 insns) 2-way branch with mftb
        mftb    7
        li      3, 0
        li      11, 200
5:      andi.   12, 11, 1
        bne     short_side
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        addi    3, 3, 1
        b       merge_side
short_side:
        addi    3, 3, 2
merge_side:
        subic.  11, 11, 1
        bne     5b
        mftb    8
        subf    9, 7, 8
        stw     3, 0x34(31)
        stw     9, 0x38(31)
        # static direct-call target overwritten after commit-time pre-linking (>256B away from label 9)
        li      12, 0
        li      11, 2
        bl      func            # func's block is made here
9:      bl      func            # this block is made after it: linked at its commit
        slwi    12, 12, 4
        or      12, 12, 3
        lis     4, FUNC@ha
        la      4, FUNC@l(4)
        lis     5, 0x3860
        ori     5, 5, 2         # li r3, 2 over func's li r3, 1
        stw     5, 0(4)
        dcbst   0, 4
        sync
        icbi    0, 4
        isync
        subic.  11, 11, 1
        bne     9b
        stw     12, 0x3C(31)    # 12h; 11h if the old function ran again
3:      b       3b
leaf:   addi    3, 3, 17
        blr
        .balign 1024
func:   li      3, 1
        blr
        .set    FUNC, 0x80003100 + func - code
end:
