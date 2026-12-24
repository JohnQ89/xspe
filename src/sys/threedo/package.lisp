;;;; package.lisp - the SYS.THREEDO package: ARM60 (arm7di), DRAM/VRAM/NVRAM, MADAM, CLIO, VDL display, AIF/Opera loader.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(defpackage :sys.threedo
  (:use :cl :core :lib :isa.a32 :os.portfolio)
  (:export
    ;; CPU, clocks and run state (sched.lisp, loop.lisp)
    #:*cpu* #:*cycles* #:*insns* #:*frames* #:*td-stop* #:*frame-limit* #:*insn-limit*
    #:*scanline* #:*rom-size* #:*rom-overlay* #:*entry*
    #:td-clock-usec #:td-power-on #:td-step #:td-run #:td-cycles
    ;; memory regions (sched.lisp)
    #:+dram+ #:+dram-size+ #:+vram+ #:+vram-size+ #:+nvram+ #:+nvram-size+
    #:+rom+ #:+rom-max+ #:+screen+ #:+load-base+
    ;; MADAM, CLIO, VDL and bus (madam.lisp, clio.lisp, vdl.lisp, mem.lisp)
    #:*madam-mctl* #:*madam-sysbits* #:*sport-src* #:*sport-color* #:*sport-mask*
    #:madam-read32 #:madam-write32 #:sport-fill #:sport-copy
    #:*clio-vdlptr* #:*clio-dispctl* #:*clio-int0* #:*clio-int0-en* #:*clio-int1* #:*clio-int1-en*
    #:clio-read32 #:clio-write32 #:clio-raise-int0 #:clio-tick
    #:vdl-rgb555 #:vdl-render-frame
    #:td-read8 #:td-read16 #:td-read32 #:td-write8 #:td-write16 #:td-write32
    #:td-peek8 #:td-peek32
    ;; loaders (loader.lisp)
    #:*td-portfolio* #:*td-disc* #:td-portfolio-boot #:td-portfolio-load #:td-portfolio-run-program
    #:td-portfolio-run-disc
    #:image-load #:image-load-bytes #:bios-load #:bios-load-bytes #:*opera-detected*
    ;; picture (present.lisp)
    #:td-size #:screen-pixel #:td-frame-hash #:td-show #:*hash-every*))
