;;;; lx106.lisp - the Xtensa model lx106: QEMU's lx106 core (LX3.0.1, the ESP8266's), 16 ARs, no windows and no loops.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From QEMU's target/xtensa/core-lx106/core-isa.h [QEMUXT] (Tensilica's
;;;; generated header, MIT). The small configuration of the tests: the
;;;; Windowed Register, Loop, 32-bit Divide, MAC16 and Boolean options and
;;;; most of the Miscellaneous Operations are not configured, so their
;;;; encodings are illegal instructions here. Its memory protection is the
;;;; Region Protection Option's.

(in-package :isa.xtensa)

(defmodel lx106 :family xtensa :isa xtensa
  :doc "Xtensa LX3.0.1 as QEMU's lx106 (the ESP8266's core): little-endian, 16 ARs"
  :endian :little
  :hw-version 230001
  :nareg 16
  :nlevels 2
  :excm-level 1
  :nmi-level 3
  :nmisc 0
  :ntimers 1
  :vecbase-reset #x40000000
  :reset-pc #x50000000
  :kernel-vecofs #x30 :user-vecofs #x50 :double-vecofs #x70
  :window-vecofs (0 0 0 0 0 0)
  ;; levels 2 (XCHAL_INTLEVEL2_VECOFS) and 3 (XCHAL_NMI_VECOFS)
  :level-vecofs (#x10 #x20 0 0 0 0)
  :int-levels (1 1 1 1 1 1 1 1 1 1 1 1 1 1 3)
  :int-types (:level :level :level :level :level :level :timer :software :edge :edge :edge :edge :edge :edge
              :nmi)
  :features (:density :mul16 :mul32 :nsa :exception :interrupt :high-priority-interrupt :relocatable-vector
             :unaligned-exception :depc :extended-l32r :debug :timer :prid :extern-regs
             :region-protection))
(defisa xtensa :width 24 :endian :little :state xtensa :doc "Xtensa, the model lx106")
