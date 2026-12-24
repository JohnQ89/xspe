;;;; dev.lisp - CDC 3300 hardware unit tests: 24-bit one's-complement arithmetic, 6-bit LCH/SCH,
;;;;            262K core, 16x2K Page Index File relocation & write-protect fault enforcement,
;;;;            card reader INP, and 18-bit buffered Channel 2 transfer.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cdc48)

(defun test-cdc3300-dev ()
  (power-on 1 0 1 0)
  (setq *tty-host-echo* 0)

  ;; 1. 24-bit one's-complement arithmetic (-0 + -0 = -0, -5 + 3 = -2, LCH/SCH 6-bit chars)
  (core-set-word #o000100 #o77777777)          ; -0 (24-bit one's complement)
  (core-set-word #o000101 #o77777772)          ; -5 (24-bit one's complement)
  (core-set-word #o000102 #o00000003)          ; +3
  (core-set-word #o000103 #o30254343)          ; "HELL" (4 x 6-bit BCD chars)
  (core-set-word #o000000 #o20000100)          ; LDA 00100 (-0)
  (core-set-word #o000001 #o30000100)          ; ADD 00100 (-0 + -0 = -0)
  (core-set-word #o000002 #o40000104)          ; STA 00104
  (core-set-word #o000003 #o20000101)          ; LDA 00101 (-5)
  (core-set-word #o000004 #o30000102)          ; ADD 00102 (-5 + +3 = -2 = 77777775)
  (core-set-word #o000005 #o40000105)          ; STA 00105
  (core-set-word #o000006 #o60100103)          ; LCH 1, 00103 ('E' = #o25)
  (core-set-word #o000007 #o61300103)          ; SCH 3, 00103 ("HELL" -> "HELE" = #o30254325)
  (core-set-word #o000010 #o76000010)          ; SLS 0, 00010
  (cpu-run 100)
  (say 0 "oc24 negzero " (hex (core-word #o000104) 6)
       " negsum " (hex (core-word #o000105) 6)
       " lch " (udec (wrap 24 (aref (isa.cdc48::cdc48-r *cpu*) 0)))
       " sch " (hex (core-word #o000103) 6))

  ;; 2. 262K 18-bit core storage across physical frames 0, 5, 127
  (core-set-word #o000200 #o11223344)
  (core-set-word #o024200 #o22334455)
  (core-set-word #o774200 #o77665544)
  (say 0 "core " (hex (core-word #o000200) 6) " "
       (hex (core-word #o024200) 6) " "
       (hex (core-word #o774200) 6))

  ;; 3. Page Index File (PIF) relocation & write-protect fault enforcement
  (power-on 1 0 1 0)
  (setq *tty-host-echo* 0)
  ;; Map logical page 1 -> physical frame 5 (valid + read-only: #x185 = #o605)
  (setf (aref (isa.cdc48::cdc48-r *cpu*) 0) #x185)
  (isa.cdc48::cdc48-exf-select *cpu* #o0121)    ; PIF[1] = #x185 (frame 5, RO, valid)
  (isa.cdc48::cdc48-exf-select *cpu* #o0140)    ; enable PIF relocation
  (core-set-word #o024050 #o12345670)          ; phys frame 5 + #o50
  (core-set-word #o000000 #o20004050)          ; LDA 04050 (read through RO page 1 -> OK)
  (core-set-word #o000001 #o40004050)          ; STA 04050 (write to RO page 1 -> fault!)
  (cpu-step *cpu*)
  (let ((loaded (wrap 24 (aref (isa.cdc48::cdc48-r *cpu*) 0))))
    (declare (type u32 loaded))
    (setf (aref (isa.cdc48::cdc48-r *cpu*) 0) #o77777777)
    (cpu-step *cpu*)
    (let ((fset (isa.cdc48::cdc48-exf-sense *cpu* #o0150))
          (preserved (core-word #o024050)))
      (declare (type u32 fset) (type u64 preserved))
      (isa.cdc48::cdc48-exf-select *cpu* #o0101) ; clear fault
      (let ((fclr (isa.cdc48::cdc48-exf-sense *cpu* #o0151)))
        (declare (type u32 fclr))
        (say 0 "pif read " (hex loaded 6) " fault " (udec fset) " clr " (udec fclr)
             " stop " (udec (cdc48-stop *cpu*))
             " preserved " (hex preserved 6)))))

  ;; 4. Card Reader INP + EXF 7 ready sense (#o0234) into relocated page 2 -> frame 9 (#o44000)
  (power-on 1 0 1 0)
  (setq *tty-host-echo* 0)
  (let ((cd (stage-alloc 4)))
    (mem-write 8 (+ cd 0) 51)                   ; '3'
    (mem-write 8 (+ cd 1) 51)                   ; '3'
    (mem-write 8 (+ cd 2) 48)                   ; '0'
    (mem-write 8 (+ cd 3) 48)                   ; '0'
    (card-load-bytes cd 4))
  (setf (aref (isa.cdc48::cdc48-r *cpu*) 0) #x109) ; frame 9, writable, valid
  (isa.cdc48::cdc48-exf-select *cpu* #o0122)    ; PIF[2] = frame 9
  (isa.cdc48::cdc48-exf-select *cpu* #o0140)    ; enable PIF
  (let ((r0 (isa.cdc48::cdc48-exf-sense *cpu* #o0234)))
    (declare (type u32 r0))
    (isa.cdc48::cdc48-exf-select *cpu* #o0034)  ; Card Reader
    (isa.cdc48::cdc48-transfer *cpu* 8 #o10200 4) ; INP 4 words -> logical page 2 -> phys #o44200..#o44203
    (let ((r1 (isa.cdc48::cdc48-exf-sense *cpu* #o0234)))
      (declare (type u32 r1))
      (say 0 "card ready " (udec r0) " eof " (udec r1)
           " frame9 " (udec (core-word #o044200)) " " (udec (core-word #o044201))
           " " (udec (core-word #o044202)) " " (udec (core-word #o044203)))))

  ;; 5. Cross-page 18-bit buffered Output Channel 2 (reads 4-word BCD string from frame 5!)
  (tty-reset)
  (core-set-word #o024300 #o30254343)          ; "HELL"
  (core-set-word #o024301 #o46736023)          ; "O, C"
  (core-set-word #o024302 #o24236003)          ; "DC 3"
  (core-set-word #o024303 #o03000052)          ; "300!"
  (core-set-word #o000304 #o00024300)          ; BCW word 0: FWA = #o024300
  (core-set-word #o000305 #o00024304)          ; BCW word 1: LWA = #o024304
  (isa.cdc48::cdc48-exf-select *cpu* #o0010)
  (isa.cdc48::cdc48-transfer *cpu* 2 #o00304 0)
  (let ((a0 (isa.cdc48::cdc48-channel-active *cpu* 2)))
    (declare (type u32 a0))
    (tick-channels)
    (tick-channels)
    (let ((a1 (isa.cdc48::cdc48-channel-active *cpu* 2)))
      (declare (type u32 a1))
      (tick-channels)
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

#+ctil (test-cdc3300-dev)
