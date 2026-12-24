;;;; space.lisp - the address spaces of the hosts: what a process may not use, and what of the kit itself lies there.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The form is src/core/addrspace.lisp's; the sources are in docs/refs.md. A processor is not one host: three
;;;; systems on IA-32 leave a process three different spaces.

(in-package :core)

;; any host of 64-bit addresses: the guest's 4 GiB whole, over a base register
(defspace wide (:bits 64 :sum 2 :disp t))

;; [LNX-ASPACE] A 32-bit process on Linux: 3 GiB under a 32-bit kernel, 4 GiB less 8 KiB under a 64-bit one; this
;; row holds for both. vm.mmap_min_addr is 65536 in the distributions' kernels. The loader, the libraries, the vDSO and
;; the stack come down from the top of the 3 GiB (from the top of the 4 where those are the process's). IMAGE is the most
;; a kit may be (its start says so when it is more): the PS3's largest, with the software rasterizer, is 551 MiB of .bss on
;; x86-64
(defspace linux-i386 (:bits 32 :sum 2 :disp t :twice t)
  (null    #x00000000 #x00010000 :kept)
  (libs    #xB0000000 #x10000000 :kept)
  (kernel  #xC0000000 #x40000000 :kept)
  (image   nil        #x24000000 :ours :align #x10000)
  (code    nil        #x08000000 :ours :align #x10000))

;; [W32-9X] measured on Windows 98 SE, [W32-9XSPACE] the arenas: below 4 MiB nobody's, to 2 GiB the process's, to 3 the
;; shared arena, above it the system's. Of the shared arena 9 and A were free. A place is a multiple of 64 KiB. No kit
;; takes this row yet (#4415), so its IMAGE is not measured
(defspace win98 (:bits 32 :page #x10000 :sum 2 :disp t)
  (compat   #x00000000 #x00400000 :kept)
  (msvcrt   #x78000000 #x08000000 :kept)
  (shared-8 #x80000000 #x10000000 :kept)
  (shared-b #xB0000000 #x10000000 :kept)
  (system   #xC0000000 #x40000000 :kept)
  (image    nil        #x08000000 :ours)
  (code     nil        #x08000000 :ours))

;; tools/dosload/README.md: MS-DOS under XSPE.COM, which owns the MMU. It keeps its own above 2 GiB
(defspace xspe-com (:bits 32 :sum 2 :disp t :twice t)
  (loader  #x80000000 #x00400000 :kept)
  (image   #x80400000 #x0FC00000 :fixed)
  (log     #x90000000 #x10000000 :kept)
  (stack   #xA0000000 #x10000000 :kept)
  (code    #xB0000000 #x10000000 :fixed)
  (mapped  #xF0000000 #x10000000 :kept))
