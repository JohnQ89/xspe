;;;; dev.lisp - CDC 1604 hardware unit tests: core storage, BCD, EXF/INT/OUT, paper tape and buffered channels.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cdc48)

(defun test-cdc1604-dev ()
  (power-on 1 0 1)
  (setq *tty-host-echo* 0)

  ;; 1. Core storage 48-bit R/W and 6-bit BCD table
  (core-set-word #o100 #o3025434346736023)
  (say 0 "core " (hex (core-word #o100) 12)
       " bcdH " (udec (bcd-to-ascii #o30))
       " bcd0 " (udec (bcd-to-ascii #o00))
       " bcd! " (udec (bcd-to-ascii #o52)))

  ;; 2. Paper tape reader INT + EXF 7 ready sense (#o0220)
  (let ((pt (stage-alloc 3)))
    (mem-write 8 (+ pt 0) 65)           ; 'A'
    (mem-write 8 (+ pt 1) 66)           ; 'B'
    (mem-write 8 (+ pt 2) 67)           ; 'C'
    (pt-load-bytes pt 3))
  (let ((r0 (isa.cdc48::cdc48-exf-sense *cpu* #o0220)))
    (declare (type u32 r0))
    (isa.cdc48::cdc48-exf-select *cpu* #o0020)
    (isa.cdc48::cdc48-transfer *cpu* 8 #o200 3) ; INT 3 words to #o200..#o202
    (let ((r1 (isa.cdc48::cdc48-exf-sense *cpu* #o0220)))
      (declare (type u32 r1))
      (say 0 "pt ready " (udec r0) " eof " (udec r1)
           " words " (udec (core-word #o200)) " " (udec (core-word #o201)) " " (udec (core-word #o202)))))

  ;; 3. Concurrent buffered Output Channel 2 (2 words = 16 BCD chars)
  (tty-reset)
  (core-set-word #o300 #o3025434346736023) ; "HELLO, C"
  (core-set-word #o301 #o2423600106000452) ; "DC 1604!"
  (core-set-word #o302 #o0000030000000302) ; BCW: FWA=#o300, LWA=#o302
  (isa.cdc48::cdc48-exf-select *cpu* #o0010)
  (isa.cdc48::cdc48-transfer *cpu* 2 #o302 0)
  (let ((a0 (isa.cdc48::cdc48-channel-active *cpu* 2)))
    (declare (type u32 a0))
    (tick-channels)
    (let ((a1 (isa.cdc48::cdc48-channel-active *cpu* 2)))
      (declare (type u32 a1))
      (tick-channels)
      (let ((a2 (isa.cdc48::cdc48-channel-active *cpu* 2))
            (done (isa.cdc48::cdc48-exf-sense *cpu* #o0202))
            (done2 (isa.cdc48::cdc48-exf-sense *cpu* #o0202)))
        (declare (type u32 a2 done done2))
        (say 0 "chan2 act " (udec a0) " " (udec a1) " " (udec a2)
             " done " (udec done) "/" (udec done2) " len " (udec *tty-out-len*))
        (host-write-string "tty ")
        (dotimes (i *tty-out-len*) (host-write-char (aref *tty-out* i)))
        (host-newline)))))

#+ctil (test-cdc1604-dev)
