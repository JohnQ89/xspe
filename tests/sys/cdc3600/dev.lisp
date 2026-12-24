;;;; dev.lisp - CDC 3600 hardware unit tests: 262K banked core, OB/IB switching, storage protect,
;;;;            paper tape, card reader, and cross-bank 18-bit buffered Channel 2 transfer.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cdc48)

(defun test-cdc3600-dev ()
  (power-on 1 0 1 0)
  (setq *tty-host-echo* 0)

  ;; 1. 262K 18-bit banked core storage across Banks 0, 1, 7
  (core-set-word #o000100 #o1111111111111111)
  (core-set-word #o100100 #o2222222222222222)
  (core-set-word #o700100 #o7777777777777770)
  (say 0 "banks " (hex (core-word #o000100) 12) " "
       (hex (core-word #o100100) 12) " "
       (hex (core-word #o700100) 12))

  ;; 2. OB/IB bank switching via EXF 0, #o005x / #o006x
  (isa.cdc48::cdc48-exf-select *cpu* #o0053) ; OB = 3
  (isa.cdc48::cdc48-exf-select *cpu* #o0065) ; IB = 5
  (say 0 "bankreg OB " (udec (cdc48-ob *cpu*)) " IB " (udec (cdc48-ib *cpu*)))

  ;; 3. Hardware Storage Protect bounds enforcement (allow Bank 1 only: #o100000..#o200000)
  (isa.cdc48::cdc48-exf-select *cpu* #o0050) ; OB = 0
  (isa.cdc48::cdc48-exf-select *cpu* #o0060) ; IB = 0
  (setf (aref (isa.cdc48::cdc48-r *cpu*) 0) (logior (ash #o100000 18) #o200000))
  (isa.cdc48::cdc48-exf-select *cpu* #o0100) ; load bounds from A & enable protect
  ;; Program at Bank 0 word 0: STA 00050 (OB=0 -> out of bounds! must fault & preserve word)
  (core-set-word #o000050 #o1234567012345670)
  (core-set-word #o000000 #o2000005076000000) ; STA 00050 ; SLS 0, 00000
  (cpu-step *cpu*)
  (let ((fset (isa.cdc48::cdc48-exf-sense *cpu* #o0150))
        (preserved (core-word #o000050)))
    (declare (type u32 fset) (type u64 preserved))
    (isa.cdc48::cdc48-exf-select *cpu* #o0101) ; disable protect & clear fault
    (let ((fclr (isa.cdc48::cdc48-exf-sense *cpu* #o0151)))
      (declare (type u32 fclr))
      (say 0 "protect fault " (udec fset) " clr " (udec fclr)
           " stop " (udec (cdc48-stop *cpu*))
           " preserved " (hex preserved 12))))

  ;; 4. Card Reader INT + EXF 7 ready sense (#o0234) into Bank 2 (OB = 2)
  (power-on 1 0 1 0)
  (setq *tty-host-echo* 0)
  (let ((cd (stage-alloc 4)))
    (mem-write 8 (+ cd 0) 51)           ; '3'
    (mem-write 8 (+ cd 1) 54)           ; '6'
    (mem-write 8 (+ cd 2) 48)           ; '0'
    (mem-write 8 (+ cd 3) 48)           ; '0'
    (card-load-bytes cd 4))
  (let ((r0 (isa.cdc48::cdc48-exf-sense *cpu* #o0234)))
    (declare (type u32 r0))
    (isa.cdc48::cdc48-exf-select *cpu* #o0052) ; OB = 2
    (isa.cdc48::cdc48-exf-select *cpu* #o0034) ; Card Reader
    (isa.cdc48::cdc48-transfer *cpu* 8 #o00200 4) ; INT 4 words -> Bank 2 #o200200..#o200203
    (let ((r1 (isa.cdc48::cdc48-exf-sense *cpu* #o0234)))
      (declare (type u32 r1))
      (say 0 "card ready " (udec r0) " eof " (udec r1)
           " bank2 " (udec (core-word #o200200)) " " (udec (core-word #o200201))
           " " (udec (core-word #o200202)) " " (udec (core-word #o200203)))))

  ;; 5. Cross-bank 18-bit buffered Output Channel 2 (reads string from Bank 1!)
  (tty-reset)
  (isa.cdc48::cdc48-exf-select *cpu* #o0050) ; OB = 0 for BCW
  (core-set-word #o100300 #o3025434346736023) ; Bank 1: "HELLO, C"
  (core-set-word #o100301 #o2423600306000052) ; Bank 1: "DC 3600!"
  (core-set-word #o000302 #o0010030000100302) ; 18-bit BCW: FWA=100300, LWA=100302
  (isa.cdc48::cdc48-exf-select *cpu* #o0010)
  (isa.cdc48::cdc48-transfer *cpu* 2 #o00302 0)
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

#+ctil (test-cdc3600-dev)
