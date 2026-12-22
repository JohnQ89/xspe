# SPDX-License-Identifier: GPL-3.0-or-later
# ps2_gpu_state's ELF (tests/run/gpustate.cmake): our own code. It draws one sprite through the GIF's DMA
# channel into the frame at block 0 that the PCRTC shows, once, then loops: with the GS on the device the
# picture is in no memory of the machine's until something reads it back.
        .set    noreorder
        .text
header:
        .byte   0x7F, 'E', 'L', 'F', 1, 1, 1
        .org    0x10
        .short  2, 8                    # an executable, MIPS
        .long   1, 0x00100000, 52, 0, 0
        .short  52, 32, 1, 40, 0, 0
        .long   1, 0x100, 0x00100000, 0x00100000, end - code, end - code, 7, 16
        .org    0x100
code:
        lui     $8, 0x1200              # the GS's privileged registers
        li      $9, 0x8066              # PMODE: circuit 2
        sd      $9, 0x00($8)
        li      $9, 0x1400              # DISPFB2: block 0, 640 wide, CT32
        sd      $9, 0x90($8)
        lui     $9, 0x001B              # DISPLAY2: 2560 x 448 at (636, 50), MAGH 3
        ori     $9, $9, 0xF9FF
        dsll32  $9, $9, 0
        lui     $10, 0x0183
        ori     $10, $10, 0x227C
        or      $9, $9, $10
        sd      $9, 0xA0($8)
        lui     $8, 0x1000
        ori     $8, $8, 0xA000          # DMA channel 2, the GIF
        lui     $9, 0x0010
        ori     $9, $9, packet - code
        sw      $9, 0x10($8)            # MADR
        li      $9, 11                  # the tag and its ten
        sw      $9, 0x20($8)            # QWC
        li      $9, 0x101               # CHCR: from memory, start
        sw      $9, 0x00($8)
1:      b       1b
        nop
        .p2align 4
        .macro  ad reg, lo, hi=0
        .long   \lo, \hi, \reg, 0
        .endm
packet:
        .long   0x8000 | ((packet_end - packet) / 16 - 1), 0x10000000, 0x0E, 0      # A+D, EOP
        ad      0x4C, 0x000A0000        # FRAME_1: block 0, 640 wide, CT32
        ad      0x4E, 0, 1              # ZBUF_1: no depth writes
        ad      0x18, 0                 # XYOFFSET_1
        ad      0x40, 0x027F0000, 0x01BF0000    # SCISSOR_1: 640 x 448
        ad      0x47, 0x00030000        # TEST_1: depth always
        ad      0x1A, 1                 # PRMODECONT: PRIM's attributes
        ad      0x00, 6                 # PRIM: sprite
        ad      0x01, 0x802040D0, 0x3F800000    # RGBAQ
        ad      0x05, (100 * 16) | ((80 * 16) << 16)
        ad      0x05, (540 * 16) | ((360 * 16) << 16)
packet_end:
end:
