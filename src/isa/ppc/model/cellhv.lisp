;;;; cellhv.lisp - the Cell PPU with its 64-bit operating environment, for a PS3 lle build.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The same PPU as cell.lisp (64-bit PowerISA 2.02, VMX, the Cell's estimate
;;;; tables and VMX left/right loads), with the feature :oea64: the operating
;;;; environment of PowerISA 2.02 Book III (oea64.lisp, slb.lisp) in place of
;;;; LV2's HLE. A PS3 lle build selects it with XSPE_PPC_MODEL=cellhv; the
;;;; hle and mle builds keep cell, which has no :oea64, so their kits are unchanged.
;;;;
;;;; Its implementation facts, each as the Cell documents give them (not in the
;;;; local manual, so each is marked *(unverified)* until the CBE documents are
;;;; in ~/sh0inx/data/manuals, see docs/refs.md [CBEREG]):
;;;;   :large-page-shift  the large page size of an SLB entry with L = 1: 16 MB
;;;;                      (2^24) *(unverified: HID6 selects the size)*
;;;;   :pvr               the processor version the PVR reads: version 0x0070 (the Cell, as
;;;;                      [LINUXPPC]'s cputable matches it), revision 5.1 *(unverified: a PS3's
;;;;                      /proc/cpuinfo as remembered)*. LV1 refuses a revision of 0 (its
;;;;                      check at 0x2C76F0 of the 4.84 image)
;;;;   :bp-vr             the BP_VR (SPR 1022) value: the 90 nm DD 3.1 power-on value x'00000201'
;;;;                      ([CBEREG] 12.1.19, Table 12-1 row 1022). *(unverified: the PS3's design
;;;;                      level, DD 3.1 or 3.2 (x'202'), is not in the local documents)*
;;;;   :hw-threads        two hardware threads per PPU; the machine sets each
;;;;                      thread's PIR (SPR 1023) and its own ppu struct
;;;;   :rmls-shifts       the real mode limit of each LPCR[RMLS] value 0 to 15, as the power of 2
;;;;                      ([CBEHB] 11.2.3, Table 11-1: 256 GB, 16 GB, 1 GB, 64 MB, 256 MB, 16 MB,
;;;;                      8 MB, 128 MB, reserved, 4 MB, 2 MB, 1 MB, reserved x4; "all reserved
;;;;                      values are treated as 1 MB"). Book III leaves the limits to the
;;;;                      implementation (4.2.6.2)

(in-package :isa.ppc)

(defmodel cellhv :family ppc :isa ppu
  :doc "Cell Broadband Engine PPU with the PowerISA 2.02 Book III operating environment (lle)"
  :endian :big
  :xlen 64
  :features (:estimate-tables :fctiw-sext :vmx-left-right :ppc64 :vmx :fsqrt :oea64)
  :cache-line 128
  :reservation 128
  :timebase-hz 79800000
  :large-page-shift 24
  :pvr #x00700501
  :bp-vr #x00000201
  :hw-threads 2
  :rmls-shifts (38 34 30 26 28 24 23 27 20 22 21 20 20 20 20 20))
