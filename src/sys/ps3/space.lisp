;;;; space.lisp - the PS3's address space for a program under LV2's HLE: each region once, and who chose its place.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The form is src/core/addrspace.lisp's. The kernel's files (lv2/) and the kit's host memory read the places here. Where
;;;; a host is short of room the lines that may be shorter grow in the order of the rows: the program's areas first.

(in-package :core)

(defspace ps3 (:bits 32)
  (null        #x00000000 #x00010000 :kept)
  ;; the ELF's segments from 00010000h (its data often at 10000000h), and the PRXs
  (program     #x00010000 #x2DEF0000 :fixed)
  (hle         #x2DF00000 #x01100000 :ours)               ; import stubs and descriptors (1 MiB), then the HLE's objects
  (user        #x30000000 #x0D500000 :told)               ; sys_memory_allocate: 213 MiB
  (rsx-context #x40000000 #x00500000 :told)               ; sys_rsx_context_allocate: DMA control, driver info, reports
  ;; sys_mmapper_allocate_address: areas of 256 MiB, the first where LV2 gives it
  (areas       #x50000000 #x50000000 :told :align #x10000000 :least #x10000000)
  ;; the loader's (src/lib/util.lisp): an executable is read there whole, and one that does not fit is refused by name
  (staging     #xA0000000 #x20000000 :ours :align #x01000000 :least #x0F000000)
  (rsx-local   #xC0000000 #x0F900000 :told)               ; cellGcmGetConfiguration: 249 MiB
  (stacks      #xD0000000 #x01000000 :told)
  (raw-spu     #xE0000000 #x10000000 :kept)               ; the raw SPUs' local stores and registers
  (spu-threads #xF0000000 #x10000000 :kept))              ; a thread group's (src/isa/spu/mfc.lisp)
