;;;; rsxregs.lisp - the names of the RSX registers LV1 uses, from envytools, for the run's log.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Each entry is an offset in the RSX's BAR0 and its name in [ENVYTOOLS]
;;;; rnndb for the NV40 family (the file it is in follows). The RSX is
;;;; chipset 0x4D, which envytools does not list: the NV40 family's names
;;;; are the nearest. Of the 272 offsets LV1 uses in its first run, these
;;;; 29 have an NV40 register in envytools; the others (most of PFB and
;;;; PGRAPH: this commit of envytools has no NV40 PGRAPH file) are named by
;;;; their offset only. The list was made by a model from envytools and
;;;; checked by the lead at samples.

(in-package :sys.ps3.hw)

(defmacro def-rsx-names (&rest regs)
  "RSX-SAY-FIRST: the log line for the first access to an RSX register, with its name when REGS has it"
  `(defun rsx-say-first (o write v)
     (declare (type u32 o write) (type u64 v))
     (cond ,@(loop for (off name) in regs
                   collect `((= o ,off)
                             (if (= write 1)
                                 (say 2 "ps3: rsx: +" (hex o 6) " " ,name " first written " (hex v 8) " (kept) pc "
                                      (hex *pc-now* 8))
                                 (say 2 "ps3: rsx: +" (hex o 6) " " ,name " first read (0) pc " (hex *pc-now* 8)))))
           (t (if (= write 1)
                  (say 2 "ps3: rsx: +" (hex o 6) " first written " (hex v 8) " (kept) pc " (hex *pc-now* 8))
                  (say 2 "ps3: rsx: +" (hex o 6) " first read (0) pc " (hex *pc-now* 8)))))
     nil))

(def-rsx-names
  (#x000000 "PMC.ID")                      ; rnndb/bus/pmc.xml
  (#x000004 "PMC.ENDIAN")                  ; rnndb/bus/pmc.xml
  (#x000200 "PMC.ENABLE")                  ; rnndb/bus/pmc.xml
  (#x001084 "PBUS.DEBUG_1")                ; rnndb/bus/pbus.xml
  (#x001098 "PBUS.DEBUG_6")                ; rnndb/bus/pbus.xml
  (#x001540 "PBUS.HWUNITS_0")              ; rnndb/bus/pbus.xml
  (#x00C040 "PCONTROL.MASTER")             ; rnndb/pm/nv40_pclock.xml
  (#x088200 "PPCI.P2P_READ_REPLY(0)")      ; rnndb/bus/pci.xml
  (#x088204 "PPCI.P2P_READ_REPLY(1)")      ; rnndb/bus/pci.xml
  (#x100210 "PFB.REFCTRL")                 ; rnndb/memory/nv10_pfb.xml
  (#x100220 "PFB.MEM_TIMINGS_0")           ; rnndb/memory/nv10_pfb.xml
  (#x100224 "PFB.MEM_TIMINGS_1")           ; rnndb/memory/nv10_pfb.xml
  (#x100228 "PFB.MEM_TIMINGS_2")           ; rnndb/memory/nv10_pfb.xml
  (#x10022C "PFB.MEM_TIMINGS_3")           ; rnndb/memory/nv10_pfb.xml
  (#x100230 "PFB.MEM_TIMINGS_REFRESH")     ; rnndb/memory/nv10_pfb.xml
  (#x100234 "PFB.MEM_TIMINGS_5")           ; rnndb/memory/nv10_pfb.xml
  (#x100238 "PFB.MEM_TIMINGS_6")           ; rnndb/memory/nv10_pfb.xml
  (#x100240 "PFB.TILE_REGION(0).BASE")     ; rnndb/memory/nv10_pfb.xml
  (#x1002C0 "PFB.RAMCHIP_CFG.BANK0_MR")    ; rnndb/memory/nv10_pfb.xml
  (#x1002C4 "PFB.RAMCHIP_CFG.BANK0_EMR1")  ; rnndb/memory/nv10_pfb.xml
  (#x1002D0 "PFB.RAMCHIP_CFG.REFRESH")     ; rnndb/memory/nv10_pfb.xml
  (#x1002D4 "PFB.RAMCHIP_CFG.PRECHARGE")   ; rnndb/memory/nv10_pfb.xml
  (#x1002D8 "PFB.RAMCHIP_CFG.UNK2D8")      ; rnndb/memory/nv10_pfb.xml
  (#x100308 "PFB.COMP_REGION(2)")          ; rnndb/memory/nv10_pfb.xml
  (#x10030C "PFB.COMP_REGION(3)")          ; rnndb/memory/nv10_pfb.xml
  (#x100310 "PFB.COMP_REGION(4)")          ; rnndb/memory/nv10_pfb.xml
  (#x100314 "PFB.COMP_REGION(5)")          ; rnndb/memory/nv10_pfb.xml
  (#x100318 "PFB.COMP_REGION(6)")          ; rnndb/memory/nv10_pfb.xml
  (#x10031C "PFB.COMP_REGION(7)")          ; rnndb/memory/nv10_pfb.xml
  )
