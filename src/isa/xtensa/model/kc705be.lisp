;;;; kc705be.lisp - the Xtensa model kc705be: QEMU's test_kc705_be core (LX6.0.2), big-endian.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From QEMU's target/xtensa/core-test_kc705_be/core-isa.h [QEMUXT]
;;;; (Tensilica's generated header, MIT). The big-endian configuration of
;;;; the tests (qemu-xtensaeb -cpu test_kc705_be): the instruction word's
;;;; fields in the big-endian order and big-endian memory (defxt.lisp,
;;;; state.lisp). It adds the 32-bit high multiply (MULUH, MULSH) to the
;;;; options of de233, and has no FPU. Its audio engine, HiFi2, is named by
;;;; the table and refused (README.md).

(in-package :isa.xtensa)

(defmodel kc705be :family xtensa :isa xtensa
  :doc "Xtensa LX6.0.2 as QEMU's test_kc705_be: big-endian, 32 ARs"
  :endian :big
  :hw-version 260002
  :l1d-line 32
  :nareg 32
  :nlevels 6
  :excm-level 4
  :nmi-level 7
  :nmisc 2
  :ntimers 3
  :vecbase-reset #x00002000
  :reset-pc #xFE000000
  :kernel-vecofs #x300 :user-vecofs #x340 :double-vecofs #x3C0
  :window-vecofs (#x000 #x040 #x080 #x0C0 #x100 #x140)
  :level-vecofs (#x180 #x1C0 #x200 #x240 #x280 #x2C0)
  :int-levels (1 1 1 1 1 1 2 1 2 3 3 3 5 5 7 4 1 1 1 1 1 3)
  :int-types (:level :level :level :level :level :level :timer :software :level :level :timer :software
              :level :timer :nmi :profiling :edge :edge :edge :edge :edge :edge)
  :features (:density :windowed :loop :mul16 :mul32 :mul32high :div32 :mac16 :sext :nsa :minmax :clamps
             :boolean :exception :interrupt :high-priority-interrupt :relocatable-vector :s32c1i :misc-sr
             :unaligned-exception :depc :release-sync :rings
             :coprocessor :debug :mmu :icache :dcache :timer :prid :threadptr :extern-regs))
(defisa xtensa :width 24 :endian :big :state xtensa :doc "Xtensa, the model kc705be")
