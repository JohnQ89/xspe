;;;; ntsync.lisp - in-kernel multi-object syncpoint wait (/dev/ntsync, XSPE_SYNC_HOST=ntsync), as a command ISA.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Multi-object synchronization primitives (events, semaphores, mutexes) with atomic WAIT_ANY and WAIT_ALL in
;;;; one ioctl over /dev/ntsync (tools/ctil/resolute/unix/ntsync.h, tested by tests/hostisa/ntsync.c).
;;;;
;;;; Measured on cachyos-x8664 (Linux 7.3.5, 2026-12-21, tests/hostisa/ntsync.c --bench, CPU 0 -> CPU 2
;;;; cross-core + no-sleep), ns:
;;;;   futex_userspace_nosleep:   med   22, p99     23
;;;;   ntsync_wait_any_1_nosleep: med  490, p99    497
;;;;   ntsync_wait_all_4_nosleep: med  631, p99    646
;;;;   pthread_cond_xcore_0to2:   med 1530, p99   2524
;;;;   ntsync_wait_any_1_xcore:   med 1510, p99   2610
;;;;   ntsync_wait_any_4_xcore:   med 1536, p99   2106
;;;;   ntsync_wait_all_4_xcore:   med 1613, p99   1990
;;;;   ntsync_timeout_1ms:        med 4626, p99 118075
;;;;
;;;; FreeBSD 16.0-CURRENT (ntsync.ko / linux_ntsync.ko) exposes the same /dev/ntsync ioctl ABI and can override
;;;; these rows once measured on a FreeBSD host.

(in-package :isel)

(defhostisa wait-ntsync :row ("XSPE_SYNC_HOST" "ntsync"))

;; uncontended no-sleep wait ioctl (single signaled object), ns
(defhostcmd wait-ntsync nosleep :kind :wait :on :kernel :cost (:cpu 490 :p99 497))

;; cross-core wake on wait-any (1..N objects), ns
(defhostcmd wait-ntsync wait-any :kind :wait :on :kernel :cost (:cpu 1510 :p99 2610))

;; cross-core wake on atomic wait-all (4 objects), ns
(defhostcmd wait-ntsync wait-all :kind :wait :on :kernel :cost (:cpu 1613 :p99 1990))

;; 1 ms deadline timeout lateness (median, p99), ns
(defhostcmd wait-ntsync mux-wait :kind :wait :on :kernel :late 4626 :p99 118075)
