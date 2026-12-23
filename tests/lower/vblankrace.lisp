;;;; vblankrace.lisp - #3892 RSX label-64 poll and vblank handler ordering lowered to C on host threads.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;; Copyright 2026 the ScarletNX contributors
(in-package :sys.ps3.lv2)

(defvar *cpu* (make-ppu))
(declaim (type ppu *cpu*))

(defun os-tick ()
  "test instrumentation (#4201): service RSX and note 79.8 MHz time base when label 64 becomes 2"
  (let ((t0 (time-mark)))
    (gcm-service)
    (let ((l64 (mem-read 32 (+ prog-data #x440))))
      (declare (type (unsigned-byte 32) l64))
      (when (and (/= l64 0) (= (mem-read 32 l64) 2) (= (mem-read 64 (+ prog-data #x488)) 0))
        (mem-write 64 (+ prog-data #x488) (ppu-timebase))))
    (plat-tick)
    (net-tick-woken)
    (setq *time-plat* (+ *time-plat* (- (time-mark) t0)))))

(define-entry main "main" ()
  (vbr-program *cpu*)
  (setq *sched-until* (+ (clock-now) 20000000))
  (sched-run *cpu* 1000000000)
  (host-write-string "stop ")
  (host-write-dec *sched-stop*)
  (host-newline)
  (show-vbr-results)
  ;; Direct check of bounded vblank deferral (plat-vblank-defer-p) with one array (*thr-woke-deadline*):
  ;; 1. A waiting sleeper whose deadline precedes vb-at is woken and defers the vblank.
  ;; 2. After 1 interpreted guest instruction (os-step), the vblank is STILL deferred (same guest-work
  ;;    measure of +thr-woke-insns+ = 64 instructions in interpreter and recompiler).
  ;; 3. After 64 guest instructions, *thr-woke-deadline* clears to no-deadline and vblank releases.
  ;; 4. At +plat-vb-defer-max-us+ past vb-at, the cap releases the vblank and clears the entry so a
  ;;    starved ready thread holds up at most one vblank (next vblank is not deferred).
  (plat-reset)
  (let* ((vb-at (vblank-time 1))
         (vb-next (vblank-time 2))
         (nop-pc (+ prog-data #x500)))
    (declare (type (unsigned-byte 64) vb-at vb-next) (type (unsigned-byte 32) nop-pc))
    ;; Place 64 NOPs at nop-pc for slot 1 to step through
    (dotimes (i 64) (mem-write 32 (+ nop-pc (* 4 i)) #x60000000))
    (setf (ppu-pc (thr-cpu 1)) nop-pc
          (ppu-npc (thr-cpu 1)) (+ nop-pc 4)
          (aref *thr-state* 1) thread-waiting
          (aref *thr-wait* 1) wait-sleep
          (aref *thr-deadline* 1) (- vb-at 50))
    (let ((d1 (if (plat-vblank-defer-p (+ vb-at 10) vb-at) 1 0))
          (woke (if (= (aref *thr-state* 1) thread-ready) 1 0)))
      (declare (type (unsigned-byte 8) d1 woke))
      ;; 1 interpreted instruction is not enough to release the vblank
      (os-step 1 1)
      (let ((d-one (if (plat-vblank-defer-p (+ vb-at 20) vb-at) 1 0)))
        (declare (type (unsigned-byte 8) d-one))
        ;; Remaining 63 instructions clear *thr-woke-deadline* and release the vblank
        (dotimes (i 63) (os-step 1 1))
        (let ((d-done (if (plat-vblank-defer-p (+ vb-at 30) vb-at) 1 0)))
          (declare (type (unsigned-byte 8) d-done))
          ;; Starved ready thread: cap releases vb 1 and clears deadline so vb 2 is not held up
          (setf (aref *thr-state* 1) thread-waiting
                (aref *thr-wait* 1) wait-sleep
                (aref *thr-deadline* 1) (- vb-at 50))
          (plat-vblank-defer-p (+ vb-at 10) vb-at)
          (setq *gcm-vblank-handler* 1 *plat-vb-deferred-until* (+ vb-at +plat-vb-defer-max-us+))
          (let* ((d-cap-dl (if (= (plat-next-deadline) (+ vb-at +plat-vb-defer-max-us+)) 1 0))
                 (d-cap (if (plat-vblank-defer-p (+ vb-at +plat-vb-defer-max-us+) vb-at) 1 0))
                 (d-vb2 (if (plat-vblank-defer-p (+ vb-next 10) vb-next) 1 0)))
            (declare (type (unsigned-byte 8) d-cap-dl d-cap d-vb2))
            (setq *gcm-vblank-handler* 0 *plat-vb-deferred-until* 0)
            (setf (aref *thr-state* 1) thread-free)
            (show-word "defer before step" d1)
            (show-word "sleeper woken by defer" woke)
            (show-word "still deferred after 1 insn" d-one)
            (show-word "released after 64 insns" (if (= d-done 0) 1 0))
            (show-word "defer deadline uses cap" d-cap-dl)
            (show-word "released at defer cap" (if (= d-cap 0) 1 0))
            (show-word "next vblank not deferred" (if (= d-vb2 0) 1 0))))))))

#-ctil (main)
