/* SPDX-License-Identifier: GPL-3.0-or-later */
/* draw.s's layout: the text at 10000h, the data at 20000h, the IO region at 100000h, and the
   sys_process_prx_param segment (60000002h) that names the import table */
ENTRY(opd)
PHDRS
{
  text PT_LOAD;
  data PT_LOAD;
  prx 0x60000002;
  io PT_LOAD;
}
SECTIONS
{
  . = 0x10000;
  .text : { *(.text) } :text
  . = 0x20000;
  .data : { *(.data) } :data
  .prxparam : { *(.prxparam) } :data :prx
  . = 0x100000;
  .bss : { *(.bss) } :io
  /DISCARD/ : { *(.comment) *(.note*) }
}
