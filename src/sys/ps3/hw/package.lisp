;;;; package.lisp - the SYS.PS3.HW package: the PS3's hardware under LV1, for the lle mode.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The Cell's PPU threads with their hypervisor state (src/isa/ppc, the
;;;; model cellhv), the physical map (mem.lisp: XDR, then the decode of
;;;; what is not described yet), the run loop (cpu.lisp) and the boot
;;;; (boot.lisp: LV0 placed in XDR, as lv0ldr leaves it), the Southbridge
;;;; (sb.lisp: its windows and serial port), syscon (sc.lisp: its mailbox and
;;;; services), the NOR flash (flash.lisp), the Cell's own registers (be.lisp),
;;;; its SPEs (spe.lisp) and the isolation boundary (isolate.lisp).
;;;; README.md.

(defpackage :sys.ps3.hw
  (:use :cl :core :lib :isa.ppc)
  (:export
    ;; params.lisp
    #:+ppu-hz+ #:+tb-hz+ #:*ticks* #:*insns* #:*smp-on*
    ;; mem.lisp
    #:phys-read #:phys-write #:mem-reset #:say-unassigned #:say-gelic #:say-sbpic #:*unassigned*
    #:hw-code-read #:hw-code-block-p #:hw-code-clear-lines
    #:*hw-code-lines* #:*hw-page-gen* #:*hw-code-writes* #:*hw-mmio-written* #:*hw-rec-page-pa*
    #:*hw-code-dirty* #:*hw-dirty-pgs* #:*hw-dirty-pgn* #:*hw-dirty-pg-ovf*
    ;; sb.lisp
    #:sio-flush
    ;; patac.lisp
    #:say-patac
    ;; sc.lisp
    #:sc-tty-flush
    ;; cpu.lisp
    #:+cpu-go+ #:+cpu-stop+ #:cpu-run #:cpu-reset #:say-cpu #:*threads*
    #:hw-cpu-block #:hw-cpu-block-say #:*slice-i* #:*now*
    #:hw-smp-wanted-p #:hw-smp-stop-world #:hw-smp-resume-world #:hw-smp-check-stop #:hw-rec-sync-dirty
    #:hw-run-move #:*smp-stop-req* #:*hw-flushes* #:*hw-flush-waits*
    ;; boot.lisp
    #:load-lv0 #:load-lv1 #:lv0ldr-handoff #:load-flash #:load-otheros
    ;; spp.lisp
    #:spp-keys-load
    ;; lv1.lisp
    #:*lv1-active* #:*lv1-halted* #:lv1-reset #:lv1-hcall #:lv1-irq-pending #:lv1-check-wake #:lv1-tick
    #:lv1-fb-take #:*lv1-fb-w* #:*lv1-fb-h* #:*lv1-fb-stride* #:*lv1-fb-xdr* #:*lv1-fb-src-off* #:say-lv1
    ;; the options main.lisp declares
    #:*opt-lv0* #:*opt-lv1* #:*opt-flash* #:*opt-ros* #:*opt-hdd* #:*opt-hdd-rw* #:*opt-bd* #:*opt-keys*
    #:*opt-otheros*))
