;;;; bioscopy.lisp - CpuFastSet, SWI 0Ch, of the BIOS9 and the BIOS7: as many words as asked for.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Only the static subset (docs/lisp.md): ctil evaluates it (nds_bios_copy,
;;;; with runboot.lisp) and lowers it to C (lower_nds_bios_copy); both must
;;;; print tests/golden/nds_bios_copy.out. The GBA's call rounds its count up to
;;;; 8 words, the DS's two do not: for each CPU a copy and a fill of 3 words
;;;; into five of A5A5A5A5h leave the last two as they were.

(in-package :sys.nds)

(defun t-copy (cpu control)
  "CPU's call from 02000000h (1, 2, 3, 4, 5) to 02000100h, then the five words there"
  (declare (type u32 cpu control))
  (dotimes (i 5)
    (cpu-write 32 (+ #x02000000 (* 4 i)) (+ i 1))
    (cpu-write 32 (+ #x02000100 (* 4 i)) #xA5A5A5A5))
  (setf (gr 0) #x02000000 (gr 1) #x02000100 (gr 2) control)
  (if (= cpu 9) (bios-swi #x0C) (bios7-swi #x0C))
  (host-write-hex cpu 1)
  (host-write-string (if (= (ash control -24) 1) " fill:" " copy:"))
  (dotimes (i 5)
    (host-write-string " ")
    (host-write-hex (cpu-read 32 (+ #x02000100 (* 4 i))) 8))
  (host-newline)
  nil)

(define-entry main "main" ()
  (setq *fmt-verbose* 0)
  (board-power-on)
  (t-copy 9 3)
  (t-copy 9 #x01000003)
  (t-copy 7 3)
  (t-copy 7 #x01000003)
  0)
