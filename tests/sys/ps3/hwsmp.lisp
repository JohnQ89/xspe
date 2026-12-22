;;;; hwsmp.lisp - the PS3's lle PPU, its two threads on two host threads (src/sys/ps3/hw/cpu.lisp, CPU-RUN-SMP).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Lowered to C, both threads run machine code at once. Each program has a rule no order of the two may break, and
;;;; counts how often it was broken, which is all that is printed:
;;;;
;;;;   1. both add to one word by lwarx and stwcx.: no addition is lost;
;;;;   2. each stores to its own word, does sync and loads the other's: never do both find the old value;
;;;;   3. thread 1 stores to a page that thread 0 moves with tlbie, tlbsync and sync: nothing of thread 1's comes to the
;;;;      old page after that;
;;;;   4. thread 0 writes over a function, with dcbst, sync and icbi, and says so; thread 1 does isync and calls it: it
;;;;      gets what the new one gives.
;;;;
;;;; Both run in real addressing mode for their instructions and translated for their data (MSR[DR]).

(in-package :sys.ps3.hw)

;; the options main.lisp declares
(declaim (type u32 *opt-lv0* *opt-lv1* *opt-flash* *opt-ros* *opt-keys*))
(defparameter *opt-lv0* #xFFFFFFFF)
(defparameter *opt-lv1* #xFFFFFFFF)
(defparameter *opt-flash* #xFFFFFFFF)
(defparameter *opt-ros* #xFFFFFFFF)
(defparameter *opt-keys* #xFFFFFFFF)

(defconstant +htab+ #x40000)
(defconstant +t0+ #x4000)
(defconstant +t1+ #x5000)
(defconstant +fn+ #x6000)

;; r29 the shared page (10000h): 0 the counter, 80h and 100h each thread's turn, 180h and 200h their words, 280h and
;; 300h what they found, 380h and 400h their ends, 480h how often the rule was broken, 500h the function's number.
;; r28 the turns, r27 the page that moves (20000h), r26 its entry in the page table
(defmacro define-programs ()
  (let* ((end0 '((li 9 1) (stw 9 #x380 29) stay (b stay)))
         (end1 '((li 9 1) (stw 9 #x400 29) stay (b stay)))
         (add '((mtctr 28)
                again (lwarx 3 0 29) (addi 3 3 1) (stwcx. 3 0 29) (bne again)
                (bdnz again)))
         ;; a turn begins for both when each has seen the other's number
         (turn (lambda (mine other word others found)
                 `((li 20 0)
                   next (addi 20 20 1)
                   (stw 20 ,mine 29)
                   wait (lwz 21 ,other 29) (cmpw 21 20) (blt wait)
                   (stw 20 ,word 29)
                   (sync)
                   (lwz 22 ,others 29)
                   (stw 22 ,found 29)
                   (sync)
                   ;; the turn's end, for both
                   (addi 23 20 0) (stw 23 ,(+ mine 8) 29)
                   wait2 (lwz 21 ,(+ other 8) 29) (cmpw 21 20) (blt wait2))))
         (sb0 `(,@(funcall turn #x80 #x100 #x180 #x200 #x280)
                ;; thread 0 judges: both found a value older than this turn's
                (lwz 24 #x280 29) (lwz 25 #x300 29)
                (cmpw 24 20) (bge fine) (cmpw 25 20) (bge fine)
                (lwz 9 #x480 29) (addi 9 9 1) (stw 9 #x480 29)
                fine
                (sync) (stw 20 #x90 29)
                (cmpw 20 28) (blt next)))
         (sb1 `(,@(funcall turn #x100 #x80 #x200 #x180 #x300)
                wait3 (lwz 21 #x90 29) (cmpw 21 20) (blt wait3)
                (cmpw 20 28) (blt next)))
         ;; r10 the real page thread 1 stores to now, r11 the other, both mapped at their own address too; r12 and r13
         ;; the second doublewords of the entry for each, r14 its first
         (move '((mtctr 28)
                 next
                 (li 9 0) (std 9 0 26) (sync)
                 (tlbie 27 0) (eieio) (tlbsync) (sync)
                 ;; the old page is free: a mark, which must be there after a while
                 (mfctr 15) (std 15 8 10)
                 (std 13 8 26) (eieio) (std 14 0 26) (sync)
                 (li 16 60)
                 spin (addi 16 16 -1) (cmpwi 16 0) (bne spin)
                 (ld 17 8 10) (cmpd 17 15) (beq fine)
                 (lwz 9 #x480 29) (addi 9 9 1) (stw 9 #x480 29)
                 fine
                 (mr 18 10) (mr 10 11) (mr 11 18)
                 (mr 18 12) (mr 12 13) (mr 13 18)
                 (bdnz next)))
         (store '(next (std 3 8 27) (ld 4 16 27) (std 3 8 27) (lwz 5 #x380 29) (cmpwi 5 0) (beq next)))
         ;; r10 the word of li r3,0 at the function, one more each turn
         (patch '((li 20 0)
                  next (addi 20 20 1) (addi 10 10 1)
                  (stw 10 0 25) (dcbst 0 25) (sync) (icbi 0 25) (sync) (isync)
                  (stw 20 #x500 29)
                  wait (lwz 21 #x100 29) (cmpw 21 20) (blt wait)
                  (cmpw 20 28) (blt next)))
         (call '((li 20 0)
                 next (addi 20 20 1)
                 wait (lwz 21 #x500 29) (cmpw 21 20) (blt wait)
                 (isync)
                 (mtctr 25) (bctrl)
                 (cmpw 3 20) (beq fine)
                 (lwz 9 #x480 29) (addi 9 9 1) (stw 9 #x480 29)
                 fine
                 (stw 20 #x100 29)
                 (cmpw 20 28) (blt next)))
         (all (list (list add add) (list sb0 sb1) (list move store) (list patch call))))
    `(progn
       (defun place-program (p)
         "program P's two parts at +T0+ and +T1+"
         (declare (type u32 p))
         (case p
           ,@(loop for (a b) in all for p from 0
                   collect `(,p ,@(loop for w in (ppu-assemble (append a end0) +t0+) for at from +t0+ by 4
                                        collect `(phys-write ,at 4 ,w))
                                ,@(loop for w in (ppu-assemble (append b end1) +t1+) for at from +t1+ by 4
                                        collect `(phys-write ,at 4 ,w))))
           (t nil))
         nil))))
(define-programs)

(defun put-pte (page pa)
  "EA page number PAGE of the VSID 1 at real page PA, its R and C set"
  (declare (type u32 page pa))
  (let ((g (+ +htab+ (* 128 (logand (logxor 1 page) #x7FF)))))
    (declare (type u32 g))
    (phys-write g 8 (logior (ash #x20 7) 1))
    (phys-write (+ g 8) 8 (logior pa #x182)))
  nil)

(defun start (p turns)
  (declare (type u32 p turns))
  (loop for a of-type u32 from #x10000 below #x11000 by 8 do (phys-write a 8 0))
  (put-pte #x10 #x10000)
  (put-pte #x20 #x30000)
  (put-pte #x30 #x30000)
  (put-pte #x31 #x31000)
  (put-pte #x41 #x41000)
  (put-pte 6 +fn+)
  ;; li r3,0; blr
  (phys-write +fn+ 4 #x38600000)
  (phys-write (+ +fn+ 4) 4 #x4E800020)
  (place-program p)
  (dotimes (k 2)
    (let ((c (aref *threads* k)))
      (dotimes (r 32) (setf (aref (ppu-gpr c) r) 0))
      (setf (aref (ppu-gpr c) 29) #x10000 (aref (ppu-gpr c) 28) turns (aref (ppu-gpr c) 27) #x20000
            (aref (ppu-gpr c) 26) #x41080 (aref (ppu-gpr c) 25) +fn+
            (aref (ppu-gpr c) 10) (if (= p 3) #x38600000 #x30000) (aref (ppu-gpr c) 11) #x31000
            (aref (ppu-gpr c) 12) #x30182 (aref (ppu-gpr c) 13) #x31182 (aref (ppu-gpr c) 14) #x1001
            (aref (ppu-gpr c) 3) #xFFFFFFFFFFFFFFFF
            (ppu-pc c) (if (= k 0) +t0+ +t1+) (ppu-msr c) #x9000000000000010 (ppu-exc c) 0
            (aref (ppu-spr c) isa.ppc::+spr-sdr1+) +htab+
            (aref (ppu-slb-e c) 0) (ash 1 27) (aref (ppu-slb-v c) 0) (logior (ash 1 12) #x400)
            (ppu-dec-due c) #xFFFFFFFFFFFF (ppu-hdec-due c) #xFFFFFFFFFFFF
            (aref *running* k) 1)
      (isa.ppc::ppc64-tlb-flush c)))
  nil)

(defun run-program (p turns)
  "-> how often the rule was broken, or FFFFFFFFh when the two did not come to their ends"
  (declare (type u32 p turns))
  (start p turns)
  (let ((slices 0))
    (declare (type u32 slices))
    (loop
      (when (and (/= (phys-read #x10380 4) 0) (/= (phys-read #x10400 4) 0)) (return))
      (when (>= slices 40000) (return-from run-program #xFFFFFFFF))
      (setq slices (+ slices 1))
      (when (= (cpu-run-smp (+ *ticks* +smp-slice+)) +cpu-stop+) (return-from run-program #xFFFFFFFE))))
  (if (= p 0)
      (wrap 32 (- (* 2 turns) (phys-read #x10000 4)))
      (wrap 32 (phys-read #x10480 4))))

(defmacro say-broken (what p turns)
  `(progn (host-write-string ,what) (host-write-string ": ") (host-write-udec (run-program ,p ,turns)) (host-newline)))

(define-entry main "main" ()
  (mem-reset)
  (cpu-reset)
  (setq rec::*rec-enabled* 1)
  ;; a data storage interrupt of thread 1, its page between two places: the instruction again (rfid)
  (phys-write #x300 4 #x4C000024)
  (say-broken "additions lost of 200000" 0 100000)
  (say-broken "turns of 50000 in which both threads found the old value" 1 50000)
  (say-broken "stores that came to a page after it was taken away, 20000 moves" 2 20000)
  (say-broken "calls of 2000 that got a function already written over" 3 2000)
  (host-write-string "both threads ran at once: ")
  (if (= *smp-on* 1) (host-write-string "yes") (host-write-string "no"))
  (host-newline)
  nil)
