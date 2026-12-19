;;;; sbpic.lisp - the Southbridge's interrupt controller at 0x240_0000_8000: Spider's register layout.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; No document of the PS3's Southbridge is public. Its interrupt
;;;; controller has the register layout of Toshiba's Spider interrupt
;;;; controller, which Linux describes from "Spider spec, table 7.4-4"
;;;; ([LINUX37] arch/powerpc/platforms/cell/spider-pic.c): LV1 writes 1 to
;;;; +508, +004 and +444 (Spider's REISWAITEN, TIR_DEN and TIR_PIEN) after
;;;; it starts the block, clears the edge logic of sources 47 to 50 through
;;;; +0C0 (TIR_EDC) and the packet pending bits through +400 and +404
;;;; (TIR_PPNDA, TIR_PPNDB) *(our reading of Rebug 4.84.2's LV1,
;;;; 0x002BF6DC; that the PS3's block is a Spider is unverified)*. Its
;;;; interrupt handler reads +100 and +104 (TIR_PNDA, TIR_PNDB) ([PSDEVHV]
;;;; "SB Bus Interrupt Handling"). There are 64 sources ([LINUX37]
;;;; SPIDER_SRC_COUNT; [PSDEVHV]: a table of 64 handlers).
;;;;
;;;; Offsets from 0x240_0000_8000, 32 bits each ([LINUX37]):
;;;;
;;;;   +004 TIR_DEN    detection enable       +084 TIR_MSK   mask level
;;;;   +0C0 TIR_EDC    edge detection clear: a write of 0x100 | (source &
;;;;                   0xF) clears the edge logic of source 47 to 50
;;;;   +100 TIR_PNDA   pending, A             +104 TIR_PNDB  pending, B
;;;;   +144 TIR_CS     current status: bits 31:24 the source, 63 for none
;;;;   +150 .. +15C    TIR_LCSA to TIR_LCSD, level current status
;;;;   +200 + 8n       TIR_CFGA of source n: bits 29:28 enable it (Linux's
;;;;                   unmask sets both), 25:24 its sense (0 level low, 1
;;;;                   level high, 2 falling edge, 3 rising edge; only 47
;;;;                   to 50 take an edge), 23:16 a priority, 7:0 the
;;;;                   destination (BIF node << 4 | x'E', the IIC's thread 0)
;;;;   +204 + 8n       TIR_CFGB of source n (Linux writes 2 << 16 | n)
;;;;   +400 TIR_PPNDA  packet pending, A      +404 TIR_PPNDB packet pending, B
;;;;   +408 TIR_PIERA  packet output error A  +40C TIR_PIERB packet output error B
;;;;   +444 TIR_PIEN   packet output enable   +454 TIR_PIPND packet output pending
;;;;   +484 TIRDID     the device ID          +500 REISTIM   reissue timeout
;;;;   +504 REISTIMEN  reissue timeout enable +508 REISWAITEN reissue wait
;;;;
;;;; +FF0 is the block's clock and reset control: LV1 writes 0, then
;;;; 0x00010001, and waits until bit 16 reads 1 (0x002BF70C). Toshiba's SCC,
;;;; Spider's successor, has such a register at +FF0 in each block, whose
;;;; enable bits read back as written once the block runs ([LINUX37]
;;;; celleb_scc.h SCC_UHC_CKRCTRL, celleb_scc_uhc.c uhc_clkctrl_ready).
;;;; Here the block runs at once: the register reads what was written
;;;; *(unverified)*.
;;;;
;;;; Each register keeps what is written, except TIR_EDC (an action) and
;;;; the pending and status registers, which the sources set. No source of
;;;; the Southbridge raises an interrupt yet, so they read 0 and TIR_CS
;;;; reads 63 << 24, no source *(the packets to the IIC are described with
;;;; the first source that raises one)*. A write to a pending or status
;;;; register, or to an offset not named above, is named once.

(in-package :sys.ps3.hw)

(defconstant +sbpic-base+ #x24000008000)
(defconstant +sbpic-none+ 63)                 ; [LINUX37] SPIDER_IRQ_INVALID

(declaim (type (simple-array u32 (1024)) *sbpic*) (type (simple-array u8 (1024)) *sbpic-named*))
(defparameter *sbpic* (make-array 1024 :element-type 'u32 :initial-element 0))        ; the words at +0 .. +FFC
(defparameter *sbpic-named* (make-array 1024 :element-type 'u8 :initial-element 0))

(defun sbpic-reset ()
  (dotimes (i 1024) (setf (aref *sbpic* i) 0 (aref *sbpic-named* i) 0))
  nil)

(defun sbpic-p (pa size)
  "1 when PA is a word of the interrupt controller, accessed as 32 bits"
  (declare (type u64 pa size))
  (if (and (>= pa +sbpic-base+) (< pa (+ +sbpic-base+ #x1000)) (= size 4) (= (logand pa 3) 0)) 1 0))

(defun sbpic-kept-p (o)
  "1 when the register at offset O keeps what is written"
  (declare (type u64 o))
  (if (or (= o #x004) (= o #x084) (and (>= o #x200) (< o #x400)) (= o #x444) (= o #x484)
          (= o #x500) (= o #x504) (= o #x508) (= o #xFF0))
      1 0))

(defun sbpic-read (pa)
  (declare (type u64 pa))
  (let ((o (- pa +sbpic-base+)))
    (declare (type u64 o))
    (cond ((= o #x144) (ash +sbpic-none+ 24))
          ((= (sbpic-kept-p o) 1) (aref *sbpic* (ash o -2)))
          (t 0))))

(defun sbpic-write (pa v)
  (declare (type u64 pa v))
  (let ((o (- pa +sbpic-base+)))
    (declare (type u64 o))
    (cond ((= (sbpic-kept-p o) 1) (setf (aref *sbpic* (ash o -2)) (logand v #xFFFFFFFF)))
          ;; the edge clear, and a 1 written to a packet pending bit: no source has raised one yet
          ((or (= o #x0C0) (= o #x400) (= o #x404)) nil)
          ((= (aref *sbpic-named* (ash o -2)) 0)
           (setf (aref *sbpic-named* (ash o -2)) 1)
           (say 1 "ps3: sb pic: a write of " (hex v 8) " at +" (hex o 3) " is not described (pc " (hex *pc-now* 8)
                ")"))))
  nil)
