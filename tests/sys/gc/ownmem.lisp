;;;; ownmem.lisp - GC/Wii ARAM and locked cache fit in a 1 GiB window without touching staging.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.gc)

(gc-reset)
(format t "window: stage=~8,'0X size=~8,'0X aram=~8,'0X lc-mem=~8,'0X~%"
        stage-base stage-size +aram-base+ +lc-mem+)

;; Sentinel at staging's start (20000000h in a 1 GiB window) must stay untouched
(mem-write 32 stage-base #xDEADC0DE)

;; Locked cache (E0000000h-E0003FFFh) backs at +lc-mem+ across 8/16/32/64-bit accesses and fetches
(gc-write32 #xE0000000 #x11223344)
(gc-write16 #xE0000004 #x5566)
(gc-write8  #xE0000006 #x77)
(gc-write8  #xE0000007 #x88)
(gc-write64 #xE0000008 #xAABBCCDDEEFF0011)
(gc-write32 #xE0000100 #x3860002A)      ; li r3, 42
(setf (ppu-msr *cpu*) 0)                ; real mode: EA = PA for fetch
(format t "lc: r32=~8,'0X r16=~4,'0X r8=~2,'0X/~2,'0X r64=~16,'0X fetch=~8,'0X~%"
        (gc-read32 #xE0000000) (gc-read16 #xE0000004)
        (gc-read8 #xE0000006) (gc-read8 #xE0000007)
        (gc-read64 #xE0000008) (ppc-bus-fetch32 #xE0000100))
(format t "lc-backing: w0=~8,'0X w1=~8,'0X w2=~16,'0X w64=~8,'0X~%"
        (mem-read 32 +lc-mem+)
        (mem-read 32 (+ +lc-mem+ 4))
        (mem-read 64 (+ +lc-mem+ 8))
        (mem-read 32 (+ +lc-mem+ #x100)))

;; ARAM DMA writes to +aram-base+ (02000000h), not staging (20000000h)
(dotimes (i 8) (mem-write 32 (+ #x2000 (* i 4)) (logior #x5A000000 i)))
(gc-write32 #x0C005020 #x00002000)
(gc-write32 #x0C005024 #x00000000)
(gc-write32 #x0C005028 32)
(setq *now* (+ *now* 32))
(run-events)
(format t "aram-backing: w0=~8,'0X w7=~8,'0X stage=~8,'0X unmapped=~D~%"
        (mem-read 32 +aram-base+)
        (mem-read 32 (+ +aram-base+ 28))
        (mem-read 32 stage-base)
        *gc-unmapped*)
