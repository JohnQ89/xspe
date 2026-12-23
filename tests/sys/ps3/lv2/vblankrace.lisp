;;;; vblankrace.lisp - PPU program testing RSX label-64 poll and vblank handler ordering (#3892).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;; Copyright 2026 the ScarletNX contributors
;;;;
;;;; Reproduces the #3892 pattern on a self-contained PS3 program:
;;;;   1. Registers a cellGcmSys vblank handler that counts vblanks, tracks the
;;;;      vblank phase origin on the guest's 79.8 MHz time base (mftb), decrements
;;;;      label 64 when nonzero, and writes 1 to label 65 when label 64 reaches 0.
;;;;   2. Part 1 (20 valid trials): sleeps into the ~880 us window before the next
;;;;      vblank, verifies via the guest time base (mftb) that the long sleep ended
;;;;      at least ~200 us before that vblank (excluding trials whose long sleep
;;;;      overshot on a loaded host), emits NV4097_BACK_END_WRITE_SEMAPHORE_RELEASE
;;;;      writing 2 to label 64, updates control->put, and polls
;;;;      `while (*label64 != 2) sys_timer_usleep(30)`.
;;;;   3. Part 2 (10 valid trials): sleeps into the ~380 us window before the next
;;;;      vblank, verifies via mftb that the 30 us deadline falls strictly before
;;;;      that vblank, sets label 64 = 2 and sleeps 30 us, verifying the vblank
;;;;      never overtakes a due sleeper.
;;;;   4. Part 3: sleeps 56 ms past multiple vblanks, verifying vblanks continue to
;;;;      advance normally while a thread sleeps past them.
(in-package :sys.ps3.lv2)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun vbr-gcall (name)
    "call cellGcmSys's NAME through its HLE thunk (clobbers r0, ctr, lr)"
    (let ((a (hle-thunk-address (hfn-index (find-hle-fn "cellGcmSys" name)))))
      `((lis 0 ,(ash a -16)) (ori 0 0 ,(logand a #xFFFF)) (mtctr 0) (bctrl))))

  ;; 59.94 Hz vblank period in 79.8 MHz time-base ticks: 1001/60000 * 79,800,000 = 1,331,330 (#x145072)
  (defparameter *vbr-asm*
    `(main-vr
      (lis 30 4)                                     ; r30 = prog-data (#x40000)
      ;; Init cellGcmSys, fetch control register and labels 64 / 65, install vblank handler
      (addi 3 30 #x400)                              ; context ptr out
      (lis 4 1)                                      ; cmd_size = #x10000
      (lis 5 #x10)                                   ; io_size = #x100000
      (lis 6 #x3010)                                 ; io_addr = #x30100000
      ,@(vbr-gcall "_cellGcmInitBody")
      ,@(vbr-gcall "cellGcmGetControlRegister")
      (stw 3 #x448 30)
      (li 3 64) ,@(vbr-gcall "cellGcmGetLabelAddress")
      (stw 3 #x440 30)
      (li 3 65) ,@(vbr-gcall "cellGcmGetLabelAddress")
      (stw 3 #x444 30)
      (addi 3 30 #x410) ,@(vbr-gcall "cellGcmSetVBlankHandler")

      ;; Warm up 4 vblanks so min_origin (#x480) tracks the vblank phase tightly
      warm-wait
      (lwz 5 #x460 30)
      (cmpwi 5 4)
      (bge warm-done)
      (li 3 1000) ,@(syscall 141)
      (b warm-wait)
      warm-done

      ;; Part 1: 20 valid trials (at most 60 attempts) of RSX semaphore release + 30 us poll
      (li 29 0)                                      ; valid count
      (li 28 0)                                      ; attempt count
      p1-loop
      (cmpwi 29 20)
      (bge p1-done)
      (cmpwi 28 60)
      (bge p1-done)
      (addi 28 28 1)
      ;; Sync to a fresh vblank edge V (in r26)
      (lwz 26 #x460 30)
      p1-sync
      (lwz 5 #x460 30)
      (cmplw 5 26)
      (bne p1-synced)
      (li 3 100) ,@(syscall 141)
      (b p1-sync)
      p1-synced
      (mr 26 5)                                      ; r26 = V
      ;; Sleep 15,400 us (plenty of margin under heavy load), then step in 100 us increments
      ;; until within ~850 us of vb_next_est (inside main's 1 ms sched-host-tick window)
      (li 3 15400) ,@(syscall 141)
      (addi 24 26 1)
      (lis 7 #x14) (ori 7 7 #x5072)                  ; 1,331,330 ticks/vblank
      (mulld 24 24 7)
      (ld 8 #x480 30)
      (add 24 8 24)                                  ; r24 = vb_next_est
      p1-step
      (lwz 5 #x460 30)
      (cmplw 5 26)
      (bne p1-loop)                                  ; vblank already arrived
      (mftb 25)                                      ; r25 = tb_pre
      (lis 7 1) (ori 7 7 #x0800)                     ; 67,584 ticks (~850 us)
      (add 7 25 7)
      (cmpd 7 24)
      (bge p1-in-window)
      (li 3 100) ,@(syscall 141)
      (b p1-step)
      p1-in-window
      ;; Require >= 400 us (31,920 ticks) before vb_next_est so RSX + first 30 us poll precede V+1
      (addi 7 25 31920)
      (cmpd 7 24)
      (bge p1-loop)

      (lwz 20 #x440 30)                              ; label 64 addr
      (lwz 21 #x444 30)                              ; label 65 addr
      (li 5 0) (stw 5 0 20) (stw 5 0 21) (std 5 #x478 30)

      ;; Emit NV4097_SET_SEMAPHORE_OFFSET(#x400) + NV4097_BACK_END_WRITE_SEMAPHORE_RELEASE(#x00020000)
      (lwz 22 #x400 30)
      (lwz 23 8 22)                                  ; ctx->current
      (lis 5 #x0008) (ori 5 5 #x1D6C) (stw 5 0 23)
      (li 5 #x400) (stw 5 4 23)
      (lis 5 2) (stw 5 8 23)
      (addi 23 23 12)
      (stw 23 8 22)
      (lis 6 #x3010)
      (sub 5 23 6)                                   ; put = current - #x30100000
      (lwz 24 #x448 30)                              ; control
      (sync)
      (stw 5 0 24)                                   ; control->put = put

      p1-poll
      (lwz 5 0 20)
      (cmpwi 5 2)
      (beq p1-ok)
      (lwz 6 0 21)
      (cmpwi 6 0)
      (bne p1-stall)
      (li 3 30) ,@(syscall 141)
      (b p1-poll)

      p1-ok
      (li 5 0) (stw 5 0 20)
      (lwz 5 #x450 30) (addi 5 5 1) (stw 5 #x450 30)
      (addi 29 29 1)
      (b p1-loop)

      p1-stall
      ;; Confirm via mftb that the first 30 us deadline (tb_pre + 2394) preceded the hitting vblank
      (ld 6 #x478 30)                                ; tb_vb_hit
      (addi 7 25 2394)                               ; tb_pre + 30 us
      (cmpd 7 6)
      (bge p1-loop)                                  ; sleep did not end before vblank: exclude
      (lwz 5 #x454 30) (addi 5 5 1) (stw 5 #x454 30)
      (addi 29 29 1)
      (b p1-loop)
      p1-done

      ;; Part 2: 10 valid trials (at most 60 attempts) of due sleeper ~50-250 us before vblank
      (li 29 0)                                      ; valid count
      (li 28 0)                                      ; attempt count
      p2-loop
      (cmpwi 29 10)
      (bge p2-done)
      (cmpwi 28 60)
      (bge p2-done)
      (addi 28 28 1)
      (lwz 26 #x460 30)
      p2-sync
      (lwz 5 #x460 30)
      (cmplw 5 26)
      (bne p2-synced)
      (li 3 100) ,@(syscall 141)
      (b p2-sync)
      p2-synced
      (mr 26 5)                                      ; r26 = V
      ;; Sleep 15,600 us (plenty of margin under heavy load), then step in 50 us increments
      ;; until within ~250 us of vb_next_est (so we land cleanly in [50..250 us] before V+1)
      (li 3 15600) ,@(syscall 141)
      (addi 24 26 1)
      (lis 7 #x14) (ori 7 7 #x5072)                  ; 1,331,330 ticks/vblank
      (mulld 24 24 7)
      (ld 8 #x480 30)
      (add 24 8 24)                                  ; r24 = vb_next_est
      p2-step
      (lwz 5 #x460 30)
      (cmplw 5 26)
      (bne p2-loop)                                  ; vblank already arrived
      (mftb 25)                                      ; r25 = tb_pre
      (addi 7 25 20000)                              ; tb_pre + ~250 us
      (cmpd 7 24)
      (bge p2-in-window)
      (li 3 50) ,@(syscall 141)
      (b p2-step)
      p2-in-window
      ;; Require >= 50 us (4000 ticks) before vb_next_est so the 30 us deadline strictly precedes V+1
      (addi 7 25 4000)
      (cmpd 7 24)
      (bge p2-loop)

      (lwz 20 #x440 30)
      (lwz 21 #x444 30)
      (li 5 2) (stw 5 0 20)
      (li 5 0) (stw 5 0 21) (std 5 #x478 30)
      (li 3 30) ,@(syscall 141)
      (lwz 5 0 20)
      (li 6 0) (stw 6 0 20)
      (cmpwi 5 2)
      (bne p2-miss)
      (lwz 5 #x458 30) (addi 5 5 1) (stw 5 #x458 30)
      (addi 29 29 1)
      (b p2-loop)

      p2-miss
      ;; Exclude trial if the 30 us deadline did not precede the vblank that hit label 64
      (ld 6 #x478 30)
      (addi 7 25 2394)
      (cmpd 7 6)
      (bge p2-loop)
      (lwz 5 #x45C 30) (addi 5 5 1) (stw 5 #x45C 30)
      (addi 29 29 1)
      (b p2-loop)
      p2-done

      ;; Part 3: long sleep (56 ms) past multiple vblanks must still advance vblanks
      (lwz 26 #x460 30)
      (li 3 #x6D60) (oris 3 3 0)                     ; 28000 us
      ,@(syscall 141)
      (li 3 #x6D60) (oris 3 3 0)                     ; +28000 us = 56 ms (> 3 vblanks)
      ,@(syscall 141)
      (lwz 5 #x460 30)
      (sub 5 5 26)
      (li 6 0)
      (cmpwi 5 2)
      (blt p3-store)
      (li 6 1)
      p3-store
      (stw 6 #x464 30)

      ;; Remove handler and exit cleanly
      (li 3 0) ,@(vbr-gcall "cellGcmSetVBlankHandler")
      (li 3 0) ,@(syscall 41)

      ;; VBlank handler: count vblanks, update min_origin = min(tb - k * 1331330),
      ;; decrement label 64 when nonzero (recording tb_vb_hit on 2 -> 1), set label 65 = 1 at 0
      vb-handler
      (lis 3 4)
      (lwz 4 #x460 3)
      (addi 4 4 1)
      (stw 4 #x460 3)
      (mftb 8)
      (std 8 #x470 3)
      (lis 9 #x14) (ori 9 9 #x5072)                  ; 1,331,330 ticks/vblank
      (mulld 9 4 9)
      (sub 9 8 9)                                    ; origin = tb - vb_count * period
      (cmpwi 4 1)
      (beq vb-store-orig)
      (ld 10 #x480 3)
      (cmpd 9 10)
      (bge vb-orig-done)
      vb-store-orig
      (std 9 #x480 3)
      vb-orig-done
      (lwz 4 #x440 3)
      (lwz 5 0 4)
      (cmpwi 5 0)
      (beq vb-done)
      (cmpwi 5 2)
      (bne vb-dec)
      (std 8 #x478 3)                                ; tb_vb_hit when label 64 drops from 2
      vb-dec
      (addi 5 5 -1)
      (stw 5 0 4)
      (cmpwi 5 0)
      (bne vb-done)
      (lwz 6 #x444 3)
      (li 7 1)
      (stw 7 0 6)
      vb-done
      (blr))))

(defconstant vbr-org #x32000)

(defmacro define-vbr-program (name)
  `(define-words ,name ,(ppu-assemble *vbr-asm* vbr-org)))

(define-vbr-program *vbr-prog*)

(defmacro vbr-label (label) (asm-label *vbr-asm* label vbr-org))

(defun vbr-program (cpu)
  "boot the #3892 vblank/sleeper ordering program on CPU"
  (declare (type ppu cpu))
  (sched-program cpu (vbr-label main-vr))
  (dotimes (i (length *vbr-prog*))
    (mem-write 32 (+ vbr-org (* 4 i)) (aref *vbr-prog* i)))
  (mem-write 32 (+ prog-data #x410) (vbr-label vb-handler))
  (mem-write 32 (+ prog-data #x414) 0)
  nil)

(defun show-vbr-results ()
  (show-word "rsx label-64 trials ok" (mem-read 32 (+ prog-data #x450)))
  (show-word "rsx label-64 trials stalled" (mem-read 32 (+ prog-data #x454)))
  (show-word "due sleeper trials ok" (mem-read 32 (+ prog-data #x458)))
  (show-word "due sleeper trials overtaken" (mem-read 32 (+ prog-data #x45C)))
  (show-word "vblanks advanced during long sleep" (mem-read 32 (+ prog-data #x464))))
