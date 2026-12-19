/* linux_rt.ld - static placement at 0x70000000 for freestanding Linux cbcaot_exe (X1).
 * Works identically with GNU ld, LLD, and gold without needing -Ttext-segment or --image-base.
 * SPDX-License-Identifier: GPL-3.0-or-later */
ENTRY(_start)
PHDRS
{
	text PT_LOAD FILEHDR PHDRS FLAGS(5); /* PF_R | PF_X */
	data PT_LOAD FLAGS(6);               /* PF_R | PF_W */
	stack PT_GNU_STACK FLAGS(6);         /* PF_R | PF_W (non-executable stack) */
}
SECTIONS
{
	. = 0x70000000 + SIZEOF_HEADERS;
	.text : {
		*(.text .text.*)
		*(.rodata .rodata.*)
	} :text
	. = ALIGN(0x4000);
	.data : {
		*(.data .data.*)
	} :data
	.bss : {
		*(.bss .bss.*)
		*(COMMON)
	} :data
	/DISCARD/ : {
		*(.eh_frame .eh_frame_hdr .note.* .comment)
	}
}
