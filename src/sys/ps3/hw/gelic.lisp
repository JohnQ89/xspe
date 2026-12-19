;;;; gelic.lisp - the Southbridge's Gigabit Ethernet (Gelic): its registers and its transmit descriptor chain.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; [PSDEVHV] puts Gelic's region at 0x300_4000 in the Southbridge, and
;;;; LV1 uses its registers at the offsets of Toshiba's Spider network
;;;; controller, which Linux describes ([LINUX37] spider_net.h; facts
;;;; only): GHIINT0STS at +000, GDTDCHA (the transmit descriptor chain's
;;;; address) at +E00, GDTDMACCNTR (its DMA control, TX_DMA_EN bit 31) at
;;;; +E04, ECMODE at +F00. The block's +FF0 is its clock control
;;;; (sbregs.lisp). That Gelic is a Spider is *(our reading of LV1,
;;;; 0x003ABF3C: it starts a chain at +E00 and +E04, then waits for
;;;; GHIINT0STS bit 24)*.
;;;;
;;;; A descriptor is 32 bytes (spider_net_hw_descr): buf_addr, buf_size,
;;;; next_descr_addr, dmac_cmd_status, result_size, valid_size,
;;;; data_status, data_error, each 32 bits. The status's top 4 bits say who owns it: x'A' the card
;;;; (CARDOWNED), x'0' done (COMPLETE). Its addresses are on the
;;;; Southbridge's bus: sb-dma-ra gives the real address (Gelic's port 2).
;;;;
;;;; Described: a write of GDTDMACCNTR with TX_DMA_EN walks the chain from
;;;; GDTDCHA. Each card-owned descriptor's frame is sent, its status
;;;; becomes COMPLETE, and GHIINT0STS's GDTFDCINT (bit 18) is set unless
;;;; the descriptor has NOINTR_COMPLETE (bit 23). At the first descriptor
;;;; the card does not own, or a next address of 0, the chain ends:
;;;; GHIINT0STS's GDTDCEINT (bit 24) is set and TX_DMA_EN reads 0
;;;; *(unverified: spider_net.c reads TX_DMA_EN to know if the DMA runs)*.
;;;; A write of 1s to GHIINT0STS clears those bits (spider_net.c, the
;;;; interrupt handler writes back what it read).
;;;;
;;;; Not described: the frames go nowhere (the lle has no network yet;
;;;; they are counted and the first are named), the receive chains, the
;;;; PHY, the interrupt line to the Southbridge's interrupt controller.
;;;; Every other register keeps what is written.

(in-package :sys.ps3.hw)

(defconstant +gelic-base+ #x24003004000)
(defconstant +gelic-words+ 1024)             ; the 4 KiB block, as words

(declaim (type (simple-array u32 (1024)) *gelic*) (type u32 *gelic-frames* *gelic-bytes*))
(defparameter *gelic* (make-array 1024 :element-type 'u32 :initial-element 0))
(defparameter *gelic-frames* 0)              ; the frames sent
(defparameter *gelic-bytes* 0)

(defun gelic-reset ()
  (dotimes (k +gelic-words+) (setf (aref *gelic* k) 0))
  (setq *gelic-frames* 0 *gelic-bytes* 0)
  nil)

(defun gelic-p (pa size)
  "1 when PA is a word of Gelic's block, its clock control (+FF0) left out"
  (declare (type u64 pa size))
  (if (and (>= pa +gelic-base+) (< pa (+ +gelic-base+ #x1000)) (= size 4) (= (logand pa 3) 0)
           (/= (logand pa #xFFF) #xFF0))
      1 0))

(defun gelic-read (pa)
  (declare (type u64 pa))
  (aref *gelic* (ash (- pa +gelic-base+) -2)))

(defun gelic-io-read (ioaddr)
  "a 32-bit word at Southbridge bus address IOADDR, or 0 when the IOC refuses it"
  (declare (type u64 ioaddr))
  (let ((ra (sb-dma-ra +sb-port-gelic+ ioaddr 0)))
    (declare (type u64 ra))
    (if (= ra +io-fault+) 0 (phys-read ra 4))))

(defun gelic-tx ()
  "walk the transmit chain from GDTDCHA ([LINUX37] spider_net.h)"
  (let ((at (aref *gelic* (ash #xE00 -2))) (n 0))
    (declare (type u64 at) (type u32 n))
    (loop
      (when (or (= at 0) (>= n 256)) (return))
      (let ((ra (sb-dma-ra +sb-port-gelic+ at 1)))
        (declare (type u64 ra))
        (when (= ra +io-fault+) (return))
        (let ((st (phys-read (+ ra 12) 4)))
          (declare (type u64 st))
          (unless (= (ldb (byte 4 28) st) #xA) (return))
          (let ((size (phys-read (+ ra 4) 4)))
            (declare (type u64 size))
            (setq *gelic-frames* (+ *gelic-frames* 1) *gelic-bytes* (wrap 32 (+ *gelic-bytes* size)))
            (when (<= *gelic-frames* 4)
              (say 2 "ps3: gelic: frame " (udec *gelic-frames*) ": " (udec size) " bytes at " (hex (phys-read ra 4) 8)
                   ", first word " (hex (gelic-io-read (phys-read ra 4)) 8) ", command " (hex st 8)
                   " (no network: not sent)")))
          (phys-write (+ ra 12) 4 (logand st #x0FFFFFFF))
          (unless (logbitp 23 st)
            (setf (aref *gelic* 0) (logior (aref *gelic* 0) (ash 1 18))))
          (setq at (phys-read (+ ra 8) 4) n (+ n 1))))))
  (setf (aref *gelic* 0) (logior (aref *gelic* 0) (ash 1 24)))
  (setf (aref *gelic* (ash #xE04 -2)) (logand (aref *gelic* (ash #xE04 -2)) #x7FFFFFFF))
  nil)

(defun gelic-write (pa v)
  (declare (type u64 pa v))
  (let ((o (- pa +gelic-base+)) (w (logand v #xFFFFFFFF)))
    (declare (type u64 o w))
    (cond ((= o 0) (setf (aref *gelic* 0) (logand (aref *gelic* 0) (logxor w #xFFFFFFFF))))
          (t (setf (aref *gelic* (ash o -2)) w)
             (when (and (= o #xE04) (logbitp 31 w)) (gelic-tx)))))
  nil)

(defun say-gelic ()
  (unless (= *gelic-frames* 0)
    (say 1 "ps3: gelic: " (udec *gelic-frames*) " frames (" (udec *gelic-bytes*) " bytes) not sent: the lle has no network")))
