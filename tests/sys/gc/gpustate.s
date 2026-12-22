# SPDX-License-Identifier: GPL-3.0-or-later
# gc_gpu_state's DOL (tests/run/gpustate.cmake): our own code, no game content. It shows a colour that only a
# display copy GX keeps on the GPU holds, then loops and draws nothing again: the VI shows the XFB at 00300000h,
# the EFB is cleared to the colour by a first copy and copied to the XFB by a second.
        .text
        .macro  bp reg, val
        li      3, 0x61
        stb     3, 0(10)
        lis     4, (((\reg) << 8) | ((\val) >> 16))
        ori     4, 4, ((\val) & 0xFFFF)
        stw     4, 0(10)
        .endm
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
        lis     10, 0xCC00
        ori     10, 10, 0x8000          # the write-gather pipe
        lis     11, 0xCC00
        ori     11, 11, 0x2000          # VI
        li      3, 0x0F06               # 240 active lines
        sth     3, 0(11)
        li      3, 0x0005               # enabled, not interlaced
        sth     3, 2(11)
        li      3, 0x2828               # 640 pixels, rows 1280 bytes apart
        sth     3, 0x48(11)
        lis     3, 0x0030
        stw     3, 0x1C(11)
        stw     3, 0x24(11)
        bp      0x41, 0x18              # colour and alpha written
        bp      0x4F, 0xFFD0            # clear: alpha FFh, red D0h
        bp      0x50, 0x4020            # clear: green 40h, blue 20h
        bp      0x49, 0                 # the copies' source: 640 x 240 at (0, 0)
        bp      0x4A, (639 | (239 << 10))
        bp      0x4B, (0x00300000 >> 5)
        bp      0x4D, 40
        bp      0x52, 0x4800            # a display copy that clears the EFB after it
        bp      0x52, 0x4000            # a display copy of the cleared EFB
1:      b       1b
        .p2align 5
end:
