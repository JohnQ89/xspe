;;;; de233.lisp - the Xtensa model de233: QEMU's de233_fpu core (LX7.1.3), little-endian, with every option this description has.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A configuration of the Xtensa ISA is a model (core's defmodel,
;;;; docs/norm.md topic 9; the properties and features are listed in
;;;; model.lisp). This one is the core that QEMU calls de233_fpu, from its
;;;; target/xtensa/core-de233_fpu/core-isa.h [QEMUXT] (Tensilica's
;;;; generated header, MIT): the configuration of the tests that compare
;;;; with qemu-xtensa -cpu de233_fpu (tests/isa/xtensa).

(in-package :isa.xtensa)

(defmodel de233 :family xtensa :isa xtensa
  :doc "Xtensa LX7.1.3 as QEMU's de233_fpu: little-endian, 32 ARs, every option described here"
  :endian :little
  :hw-version 281030            ; XCHAL_HW_VERSION
  :l1d-line 32                  ; XCHAL_DCACHE_LINESIZE
  :nareg 32                     ; XCHAL_NUM_AREGS
  :nlevels 6                    ; XCHAL_NUM_INTLEVELS
  :excm-level 3                 ; XCHAL_EXCM_LEVEL
  :nmi-level 7                  ; XCHAL_NMILEVEL
  :nmisc 2                      ; XCHAL_NUM_MISC_REGS
  :ntimers 3                    ; XCHAL_NUM_TIMERS
  :vecbase-reset #x00002000     ; XCHAL_VECBASE_RESET_VADDR
  :reset-pc #xFE000000          ; XCHAL_RESET_VECTOR0_VADDR
  ;; the vectors' offsets from VECBASE: XCHAL_KERNEL_VECOFS, USER, DOUBLEEXC
  :kernel-vecofs #x300 :user-vecofs #x340 :double-vecofs #x3C0
  ;; XCHAL_WINDOW_OF4_VECOFS, UF4, OF8, UF8, OF12, UF12
  :window-vecofs (#x000 #x040 #x080 #x0C0 #x100 #x140)
  ;; XCHAL_INTLEVEL<n>_VECOFS for the levels 2 to 7 (7: XCHAL_NMI_VECOFS)
  :level-vecofs (#x180 #x1C0 #x200 #x240 #x280 #x2C0)
  ;; XCHAL_INT<n>_LEVEL and XCHAL_INT<n>_TYPE, interrupts 0 to 21
  :int-levels (1 1 1 1 1 1 1 1 2 3 3 3 4 5 7 1 1 1 1 1 1 3)
  :int-types (:level :level :level :level :level :level :timer :software :level :level :timer :software
              :level :timer :nmi :edge :edge :edge :edge :edge :edge :edge)
  :features (:density :windowed :loop :mul16 :mul32 :div32 :mac16 :sext :nsa :minmax :clamps :boolean
             :exception :interrupt :high-priority-interrupt :relocatable-vector :s32c1i :misc-sr
             :unaligned-exception :depc :release-sync :rings
             :fp :dfp :coprocessor :debug :mmu :icache :dcache :timer :prid :threadptr :extern-regs))
(defisa xtensa :width 24 :endian :little :state xtensa :doc "Xtensa, the model de233")
