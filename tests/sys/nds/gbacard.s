@ SPDX-License-Identifier: GPL-3.0-or-later
@ gbacard.s - the GBA cartridge of nds_gba_card's and nds_gba_flash's second slot (mkcard.cmake): 512 bytes of our
@ own, no game content and no logo. It names SRAM, with FLASH (--defsym) a flash of 128 KiB.
        .text
header:
        .org    0xA0
        .ascii  "XSPEGBASLOT "          @ 0A0h the title
        .ascii  "XSGB01"                @ 0ACh the game code, 0B0h the maker
        .org    0xC0
        .word   0x11223344, 0x55667788
        .ifdef  FLASH
        .asciz  "FLASH1M_V103"
        .else
        .asciz  "SRAM_V113"
        .endif
        .org    0x1FC
        .word   0xCAFEF00D
