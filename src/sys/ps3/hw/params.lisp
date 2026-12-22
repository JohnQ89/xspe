;;;; params.lisp - the PS3's sizes and clocks under LV1.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The clocks: the PPU runs one instruction a tick of +PPU-HZ+, the
;;;; Cell's 3.2 GHz; the time base counts at +TB-HZ+, 79.8 MHz (the cell
;;;; model's :timebase-hz). The memory: XDR, 256 MiB at real address 0
;;;; *(unverified: the size LV1's own image and the Linux kernel's ps3
;;;; platform see; no document of the board is at hand)*. The wide space
;;;; (src/core: host memory a machine reserves, sparse) holds XDR at 0.

(in-package :sys.ps3.hw)

(defconstant +ppu-hz+ 3200000000)
(defconstant +tb-hz+ 79800000)
(defconstant +xdr-size+ #x10000000)        ; 256 MiB of XDR at real address 0
(defconstant +threads+ 2)                  ; the PPU's two hardware threads ([PPCISA] Book III 1.7; PIR 0, 1)
(defconstant +slice+ 20000)                ; ticks a thread runs at most before the other one and the timers
(defconstant +smp-slice+ 160000)           ; ticks per parallel SMP slice (50 us virtual) when both PPU threads run on 2 host threads

(declaim (type u64 *ticks* *insns*))
(defparameter *ticks* 0)
(defparameter *insns* 0)

(declaim (type u64 *pc-now*))
(define-tls *pc-now*)
(defparameter *pc-now* 0)                  ; the running thread's pc, for the names (cpu.lisp sets it)

;;; ---- host thread primitives for non-deterministic SMP (XSPE_THREADS_HOST) --------------------------

(defhost host-sched-start ((slot (unsigned-byte 32))) (signed-byte 32) -1)
(defhost host-sched-lock () nil nil)
(defhost host-sched-unlock () nil nil)
(defhost host-sched-wait ((who (unsigned-byte 32)) (usec (unsigned-byte 64))) nil nil)
(defhost host-sched-signal ((who (unsigned-byte 32))) nil nil)
(defhost host-sched-broadcast () nil nil)
(defhost host-sched-self () (unsigned-byte 32) 256)

(declaim (type u8 *smp-on* *hw-lock-held*))
(define-tls *hw-lock-held*)
(defparameter *smp-on* 0 "1 while non-deterministic 2-thread host SMP is active")
(defparameter *hw-lock-held* 0 "1 while this host thread holds the hardware lock")

(declaim (type u32 *hw-fence-at*))
(defparameter *hw-fence-at* 0 "128 bytes of flat memory, a line for each host thread's HW-FENCE (mem-reset)")

(defun hw-fence ()
  "a full barrier: this host thread's stores are seen by the other before its loads after them. A store and a later load
   pass each other even on x86, where every other pair keeps its order. Nothing while one host thread runs both"
  (when (/= *smp-on* 0)
    (mem-cas 32 (+ *hw-fence-at* (if (= (host-sched-self) 1) 64 0)) 0 0 :le))
  nil)

(defmacro with-hw-lock (&body body)
  "run BODY under the shared hardware lock when SMP is active (re-entrant safe via TLS flag)"
  `(if (and (/= *smp-on* 0) (= *hw-lock-held* 0))
       (progn
         (host-sched-lock)
         (setq *hw-lock-held* 1)
         ,@body
         (setq *hw-lock-held* 0)
         (host-sched-unlock)
         nil)
       (progn ,@body nil)))

(defmacro with-hw-lock-u64 (&body body)
  "run BODY returning u64 under the shared hardware lock when SMP is active"
  (let ((r (gensym "R")))
    `(if (and (/= *smp-on* 0) (= *hw-lock-held* 0))
         (progn
           (host-sched-lock)
           (setq *hw-lock-held* 1)
           (let ((,r (progn ,@body)))
             (declare (type u64 ,r))
             (setq *hw-lock-held* 0)
             (host-sched-unlock)
             ,r))
         (progn ,@body))))
