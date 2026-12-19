;;;; ioc.lisp - the IOC's inbound I/O address translation, for the devices' DMA ([CBEHB] 7.3, 7.4).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A device on an IOIF (the Southbridge on IOIF1) gives I/O addresses.
;;;; When IOC_IOST_Origin's E bit is 0, an I/O address is a real address.
;;;; When it is 1, the IOC uses the address's low 35 bits ([CBEHB] 7.4.1):
;;;; bits 34:28 select one of the 128 IOST entries at IOST_Origin (7.3.2),
;;;; the entry gives the segment's page size, its IOPT and the number of
;;;; IOPT entries (7.3.3), and the IOPT entry gives the page's protection,
;;;; its real page number and the IOID that may use it (7.3.4). Bit numbers
;;;; here are LSB-0; the handbook's are MSB-0 on 64 bits.
;;;;
;;;; Not described yet:
;;;; - the IOST and IOPT caches (7.6). With IOC_IOST_Origin[HW] = 1 the
;;;;   hardware loads them from the tables on a miss, so a walk of the
;;;;   tables gives the same result. With HW = 0 software loads them
;;;;   through MMIO: that case is refused (named once) and the access
;;;;   faults.
;;;; - the I/O exceptions (7.5): a fault is named, the access is not
;;;;   done, and IOC_IO_ExcpStat is not set.
;;;; - the IOID check: the IOPT entry's IOID is named and not compared,
;;;;   because the IOIDs of the Southbridge's devices are not known.
;;;;   *(unverified)*

(in-package :sys.ps3.hw)

(defconstant +io-fault+ #xFFFFFFFFFFFFFFFF)  ; ioc-translate's answer when the access is not allowed

(declaim (type u32 *ioc-said*))
(defparameter *ioc-said* 0)                  ; bit 0: the state named; bit 1: HW = 0 named; bit 2: a fault named

(defun ioc-reset () (setq *ioc-said* 0) nil)

(defun ioc-fault (ioaddr why)
  "name the first fault: WHY 0 IOST entry not valid, 1 page beyond NPPT, 2 protection, 3 page size, 4 HW = 0"
  (declare (type u64 ioaddr) (type u32 why))
  (unless (logbitp 2 *ioc-said*)
    (setq *ioc-said* (logior *ioc-said* 4))
    (case why
      (0 (say 1 "ps3: ioc: I/O address " (hex ioaddr 9) ": its IOST entry is not valid (an I/O segment fault, not described)"))
      (1 (say 1 "ps3: ioc: I/O address " (hex ioaddr 9) ": beyond its segment's IOPT (an I/O page fault, not described)"))
      (2 (say 1 "ps3: ioc: I/O address " (hex ioaddr 9) ": its page does not allow the access (an I/O page fault, not described)"))
      (3 (say 1 "ps3: ioc: I/O address " (hex ioaddr 9) ": its segment's page size is not 4 KB, 64 KB, 1 MB or 16 MB"))
      (t (say 1 "ps3: ioc: I/O address " (hex ioaddr 9) ": IOC_IOST_Origin[HW] is 0, and the software-loaded caches are not described"))))
  +io-fault+)

(defun ioc-translate (ioaddr write)
  "the real address of I/O address IOADDR for a device's DMA (WRITE 1: a write), or +io-fault+"
  (declare (type u64 ioaddr) (type u32 write))
  (let ((origin (be-read (+ +be-base+ #x510918) 8)))
    (declare (type u64 origin))
    (unless (logbitp 0 *ioc-said*)
      (setq *ioc-said* (logior *ioc-said* 1))
      (say 2 "ps3: ioc: the first device DMA: IOC_IOST_Origin " (hex origin 16) ", IOC_IOCmd_Cfg "
           (hex (be-read (+ +be-base+ #x511C00) 8) 16)))
    (cond ((not (logbitp 63 origin)) ioaddr)          ; E = 0: untranslated
          ((not (logbitp 11 origin)) (ioc-fault ioaddr 4))
          (t
           (let* ((seg (ldb (byte 7 28) ioaddr))
                  (st (phys-read (+ (logand origin #x3FFFFFFF000) (* seg 8)) 8))
                  (ps (ldb (byte 4 0) st))
                  (p (+ 10 (* 2 ps)))
                  (page (ash (ldb (byte 28 0) ioaddr) (- p))))
             (declare (type u64 seg st ps page) (type s32 p))
             (cond ((not (logbitp 63 st)) (ioc-fault ioaddr 0))
                   ((not (or (= ps 1) (= ps 3) (= ps 5) (= ps 7))) (ioc-fault ioaddr 3))
                   ((>= page (* 512 (+ (ldb (byte 7 5) st) 1))) (ioc-fault ioaddr 1))
                   (t
                    (let* ((pt (phys-read (+ (logand st #x3FFFFFFF000) (* page 8)) 8))
                           (pp (ldb (byte 2 62) pt)))
                      (declare (type u64 pt pp))
                      (if (= (logand pp (if (= write 1) 2 1)) 0)
                          (ioc-fault ioaddr 2)
                          (+ (logand pt #x3FFFFFFF000) (logand ioaddr (- (ash 1 p) 1))))))))))))
