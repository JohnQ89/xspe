;;;; sbregs.lisp - the Southbridge's registers that no document describes: each keeps what is written, named once.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The PS3's Southbridge has no public manual. [PSDEVHV] ("SB bus")
;;;; gives its devices' MMIO regions from 0x240_0000_0000: each device has a
;;;; 0x200-byte window there (0x2000 SATA 1, 0x2200 SATA 2, 0x2400 USB 1,
;;;; 0x2600 USB 2, 0x2800 Gelic, 0x2C00 ENCDEC, and others from 0x1800),
;;;; and larger regions from 0x300_0000. LV0 and LV1 use these areas
;;;; before any device is described:
;;;;
;;;;   0x1800 .. 0x2FFF   the devices' windows: LV1 reads +168, +170, +188,
;;;;                      +190 and +198 of each, and writes +198 and waits
;;;;                      until it reads back what it wrote (0x0022F5C0)
;;;;   0xD000 .. 0xDFFF   a block whose +FF0 LV1 reads (0x00230C0C), the
;;;;                      clock and reset control of a block, as at
;;;;                      0x8FF0 (sbpic.lisp)
;;;;   0x80000 .. 0x8BFFF syscon's space below its mailbox ([PSDEVSC]):
;;;;                      words at +10C, +240 and +250 that LV1 reads
;;;;                      (the DMA ports +200 .. +23F are in sb.lisp)
;;;;   0x87000            a word whose bits 29:24 LV1 compares with 4
;;;;                      (0x00315490) and LV0 with 1 (0x0800A7B4), maybe
;;;;                      the chip's revision
;;;;   0x88000            a word LV1 writes 0 as it starts the interrupt
;;;;                      controller (0x002BF714)
;;;;   0xFFF500 .. +5FF   words LV0 reads as halfwords (0x08009B14) and
;;;;                      writes (0x08009D04)
;;;;   0x3000000 ..       the +FF0 word of each 4 KiB block of the devices'
;;;;     0x3FFFFFF        own regions ([PSDEVHV]: Gelic at 0x3004000, USB
;;;;                      at 0x3010000 and 0x3020000, ...): the block's clock
;;;;                      and reset control. [PSDEVHV] names Gelic's
;;;;                      GELIC_CKRCTRL at 0xFF0 (run value 0x1D7F0105). For
;;;;                      USB, LV1 sets bits 18 and 8, then 17 and 16, and
;;;;                      waits until bits 17:16 read 3 (0x0023D140), as
;;;;                      Linux does for Toshiba SCC's USB block ([LINUX37]
;;;;                      celleb_scc.h: SCC_UHC_CKRCTRL 0xFF0, PHYEN bit 18,
;;;;                      HCLKEN 8, USBCEN 17, USBEN 16; celleb_scc_uhc.c
;;;;                      waits for USBCEN). Here the enable bits read back
;;;;                      as written: the block runs at once
;;;;
;;;; Each 32-bit word of these areas keeps what is written and reads 0
;;;; until then *(unverified: what each register does is not known; 0 is
;;;; our choice of value at reset)*. The first access to each word is named
;;;; in the log (level 2), so a run shows each register that the boot
;;;; uses before it is described. A unit that is described takes its
;;;; addresses out of this file.

(in-package :sys.ps3.hw)

(defconstant +sbregs-max+ 2048)

(declaim (type u32 *sbregs-n*) (type (simple-array u64 (2048)) *sbregs-at*)
         (type (simple-array u32 (2048)) *sbregs-v*))
(defparameter *sbregs-n* 0)
(defparameter *sbregs-at* (make-array 2048 :element-type 'u64 :initial-element 0))
(defparameter *sbregs-v* (make-array 2048 :element-type 'u32 :initial-element 0))

(defun sbregs-reset ()
  (setq *sbregs-n* 0)
  nil)

(defun sbregs-p (pa size)
  "1 when PA is a word of the areas above, accessed as 32 bits"
  (declare (type u64 pa size))
  (if (or (< pa +sb-base+) (/= size 4) (/= (logand pa 3) 0))
      0
      (let ((o (- pa +sb-base+)))
        (declare (type u64 o))
        (if (or (and (>= o #x1800) (< o #x3000))
                (and (>= o #xD000) (< o #xE000))
                (and (>= o #x80000) (< o #x8C000))
                (= o #x88000)
                (and (>= o #xFFF500) (< o #xFFF600))
                (and (>= o #x3000000) (< o #x4000000) (= (logand o #xFFF) #xFF0)))
            1 0))))

(defun sbregs-slot (pa write v)
  "the index of PA's word, made (and named) on its first access; +sbregs-max+ when the store is full"
  (declare (type u64 pa v) (type u32 write))
  (let ((k +sbregs-max+))
    (declare (type u32 k))
    (dotimes (i *sbregs-n*) (when (= (aref *sbregs-at* i) pa) (setq k i)))
    (when (and (= k +sbregs-max+) (< *sbregs-n* +sbregs-max+))
      (setq k *sbregs-n* *sbregs-n* (+ *sbregs-n* 1))
      (setf (aref *sbregs-at* k) pa (aref *sbregs-v* k) 0)
      (if (= write 1)
          (say 2 "ps3: sb: +" (hex (- pa +sb-base+) 6) " first written " (hex v 8) " (not described: it keeps the value) pc "
               (hex *pc-now* 8))
          (say 2 "ps3: sb: +" (hex (- pa +sb-base+) 6) " first read (not described: 0) pc " (hex *pc-now* 8))))
    k))

(defun sbregs-read (pa)
  (declare (type u64 pa))
  (let ((k (sbregs-slot pa 0 0)))
    (declare (type u32 k))
    (if (= k +sbregs-max+) 0 (aref *sbregs-v* k))))

(defun sbregs-write (pa v)
  (declare (type u64 pa v))
  (let ((k (sbregs-slot pa 1 v)))
    (declare (type u32 k))
    (unless (= k +sbregs-max+) (setf (aref *sbregs-v* k) (logand v #xFFFFFFFF))))
  nil)
