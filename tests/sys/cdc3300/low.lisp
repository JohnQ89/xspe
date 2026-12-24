;;;; low.lisp - CDC 3300 evaluated and lowered to C: runs a paged 24-bit program that configures
;;;;            the Page Index File, performs 24-bit one's-complement arithmetic across relocated
;;;;            2K frames, streams "HELLO, CDC 3300!\n" via Channel 2, and halts on SLS 0.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.cdc48)

(declaim (type (simple-array u32 (19)) *page0-words*))

(defparameter *page0-words*
  (make-array 19 :element-type 'u32 :initial-contents
    '(#o14000405                        ; 00000: ENA 0, 00405 (PIF[1]: valid + frame 5)
      #o74000121                        ; 00001: EXF 0, 00121 (load PIF[1])
      #o14000411                        ; 00002: ENA 0, 00411 (PIF[2]: valid + frame 9)
      #o74000122                        ; 00003: EXF 0, 00122 (load PIF[2])
      #o74000140                        ; 00004: EXF 0, 00140 (enable PIF relocation)
      #o20004010                        ; 00005: LDA 0, 04010 (logical page 1 -> phys 24010: 0123)
      #o30010010                        ; 00006: ADD 0, 10010 (logical page 2 -> phys 44010: 0234 -> 0357)
      #o40004011                        ; 00007: STA 0, 04011 (logical page 1 -> phys 24011: 0357)
      #o74000010                        ; 00010: EXF 0, 00010 (select TTY BCD)
      #o74200020                        ; 00011: EXF 2, 00020 (start Ch 2, BCW at 00020/00021)
      #o74700021                        ; 00012: EXF 7, 00021 (Ch 2 inactive? skip next)
      #o01000012                        ; 00013: UJP 0, 00012 (poll Ch 2)
      #o74000011                        ; 00014: EXF 0, 00011 (select TTY ASCII)
      #o53100001                        ; 00015: ENI 1, 00001 (B1 = 1)
      #o63100022                        ; 00016: OUT 1, 00022 (emit '\n')
      #o76000017                        ; 00017: SLS 0, 00017 (halt)
      #o00024020                        ; 00020: BCW FWA = 024020 (frame 5 + 020)
      #o00024024                        ; 00021: BCW LWA = 024024 (4 words)
      #o00000012)))                     ; 00022: ASCII '\n'

(define-entry main "main" ()
  (power-on 1 0 1 0)
  (setq *tty-host-echo* 0)
  (dotimes (i 19)
    (core-set-word i (aref *page0-words* i)))
  ;; Physical frame 5 (#o024000) data & 6-bit BCD message
  (core-set-word #o024010 #o00000123)
  (core-set-word #o024011 #o00000000)
  (core-set-word #o024020 #o30254343)          ; "HELL"
  (core-set-word #o024021 #o46736023)          ; "O, C"
  (core-set-word #o024022 #o24236003)          ; "DC 3"
  (core-set-word #o024023 #o03000052)          ; "300!"
  ;; Physical frame 9 (#o044000) data
  (core-set-word #o044010 #o00000234)
  (let ((steps (cpu-run 1000)))
    (declare (type u32 steps))
    (say 0 "steps " (udec steps)
         " stop " (udec (cdc48-stop *cpu*))
         " RELOC " (udec (cdc48-reloc *cpu*))
         " P " (udec (cdc48-pc *cpu*))
         " A " (udec (wrap 24 (aref (isa.cdc48::cdc48-r *cpu*) 0)))
         " frame5sum " (udec (core-word #o024011))
         " len " (udec *tty-out-len*))
    (host-write-string "out ")
    (dotimes (i *tty-out-len*) (host-write-char (aref *tty-out* i)))))
