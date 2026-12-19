;;;; sb.lisp - the PS3's Southbridge, as far as it is described: its serial transmitter.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The Southbridge sits on the Cell's IOIF1 ([CBEREG] Table 1-3 names the
;;;; interface, not what is on it). Its window starts at real address
;;;; 0x240_0000_0000: the flash the Cell boots from is at 0x240_1FC0_0000
;;;; (NAND) or 0x240_1FFC_0000 (NOR) [CELLBOOT]. No document of its
;;;; registers is local, so only what LV0's own code shows is described,
;;;; and each fact is *(our reading of Rebug 4.84.2's LV0, unverified)*:
;;;;
;;;;   0x240_00FF_F300 .. F31F  a serial port. LV0's putchar (0x0800CCB0)
;;;;     waits until bit 0x100 of F308 is set, then writes the character to
;;;;     F31C, and sends 0x0D after 0x0A. Its setup (0x0800CD60) writes
;;;;     F300, F304, F310, F314 and F318 (line settings and a divisor).
;;;;
;;;; Here the transmitter is always ready (F308 reads 0x100): the bytes go
;;;; to the log, one line per "ps3: serial:" line, at log level 1. The
;;;; setup registers keep what is written and read it back. The rest of the
;;;; window is not described: mem.lisp names it.

(in-package :sys.ps3.hw)

(defconstant +sb-base+ #x24000000000)
(defconstant +sio-base+ #x24000FFF300)     ; the serial port's 32 bytes
(defconstant +sio-ready+ #x100)            ; F308: the transmitter takes a character
(defconstant +sio-line-max+ 256)

(declaim (type (simple-array u32 (8)) *sio-regs*) (type u32 *sio-line* *sio-len*))
(defparameter *sio-regs* (make-array 8 :element-type 'u32 :initial-element 0))
(defparameter *sio-line* 0)                ; the staged line's guest address
(defparameter *sio-len* 0)

(defun sio-p (pa)
  "1 when real address PA is in the serial port's registers"
  (declare (type u64 pa))
  (if (and (>= pa +sio-base+) (< pa (+ +sio-base+ 32))) 1 0))

(defun sio-flush ()
  (when (> *sio-len* 0)
    (say 1 "ps3: serial: " (text *sio-line* *sio-len*))
    (setq *sio-len* 0))
  nil)

(defun sio-put (b)
  "byte B sent: a line ends at 0x0A (0x0D is dropped), or when the buffer is full"
  (declare (type u32 b))
  (cond ((= b #x0A) (sio-flush))
        ((= b #x0D) nil)
        (t (mem-write 8 (+ *sio-line* *sio-len*) b)
           (setq *sio-len* (+ *sio-len* 1))
           (when (>= *sio-len* +sio-line-max+) (sio-flush))))
  nil)

(defun sio-read (pa)
  "the 32-bit register at PA (its 4-byte word)"
  (declare (type u64 pa))
  (let ((r (ldb (byte 3 0) (ash (- pa +sio-base+) -2))))
    (if (= r 2) +sio-ready+ (aref *sio-regs* r))))

(defun sio-write (pa v)
  "V written to the register at PA: F31C sends its low byte, the others keep V"
  (declare (type u64 pa v))
  (let ((r (ldb (byte 3 0) (ash (- pa +sio-base+) -2))))
    (if (= r 7)
        (sio-put (ldb (byte 8 0) v))
        (setf (aref *sio-regs* r) (ldb (byte 32 0) v))))
  nil)

(defun sb-reset ()
  (dotimes (i 8) (setf (aref *sio-regs* i) 0))
  (setq *sio-line* (stage-alloc +sio-line-max+) *sio-len* 0)
  nil)
