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

;;; A flush of both threads' translations, and the accesses of the other thread that are under way. After tlbie, tlbsync
;;; and ptesync no access of any thread by a translation that went is still to come ([PPCISA] Book III, tlbsync). A
;;; thread is among its accesses in a run of blocks and in an interpreted instruction, its count (HW-RUN-MOVE) odd. The
;;; thread that flushed, between two of its own, waits until the other's count moved, if it was odd (HW-FLUSH-WAIT). It
;;; ends the other's run at the next link: a linked exit compares its pc with a context of the thread's state, which no
;;; cell holds after HW-KICK. A thread that waits for the lock in an instruction gets it, as the one that waits here
;;; holds none; one that sleeps, or waits here too, has an even count.
(defconstant +link-ctx-none+ (ash #xFFFFF 40))  ; a context the recompiler gives no address space

(declaim (type u8 *hw-flush-due*) (type (simple-array u64 (2)) *hw-flushes* *hw-flush-waits*)
         (notinline hw-pause))
(define-tls *hw-flush-due*)
(defparameter *hw-flush-due* 0 "1: this thread flushed both threads' translations and has not waited for the other yet")
(defparameter *hw-flushes* (make-array 2 :element-type 'u64 :initial-element 0) "such flushes, by thread")
(defparameter *hw-flush-waits* (make-array 2 :element-type 'u64 :initial-element 0) "those that found the other inside")

(defun hw-run-word (k)
  "where thread K's count is: beside its barrier's word, a line of its own"
  (declare (type u32 k))
  (wrap 32 (+ *hw-fence-at* (* 64 k) 8)))

(defun hw-run-move (k)
  "thread K goes in among its accesses, or out: its count moves by one, which is a full barrier too"
  (declare (type u32 k))
  (when (/= *smp-on* 0)
    (let* ((a (hw-run-word k)) (n (mem-read 32 a :le)))
      (declare (type u32 a n))
      (mem-cas 32 a n (wrap 32 (+ n 1)) :le)))
  nil)

(defun hw-kick (k)
  "thread K's run of linked blocks ends at its next link"
  (declare (type u32 k))
  (setf (ppu-link-ctx (aref *threads* k)) +link-ctx-none+)
  nil)

(defun hw-pause (tries)
  "between two looks at the other thread's count: at first nothing, then a sleep (the host may have suspended it)"
  (declare (type u32 tries))
  (when (> tries 2000) (host-wait-run 20000 wait-way-sleep 1))
  nil)

(defun hw-flush-wait (k)
  "thread K flushed both threads' translations: on return the other has no access by an old one under way"
  (declare (type u32 k))
  (setq *hw-flush-due* 0)
  (setf (aref *hw-flushes* k) (+ (aref *hw-flushes* k) 1))
  (when (/= *smp-on* 0)
    (hw-fence)
    (let* ((other (- 1 k)) (a (hw-run-word other)) (n (mem-read 32 a :le)) (tries 0))
      (declare (type u32 other a n tries))
      (when (logbitp 0 n)
        (setf (aref *hw-flush-waits* k) (+ (aref *hw-flush-waits* k) 1))
        (hw-kick other)
        (loop
          (when (= (mem-cas 32 a n n :le) 0) (return))
          (hw-pause tries)
          (when (< tries #xFFFFFFFF) (setq tries (+ tries 1)))))))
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
