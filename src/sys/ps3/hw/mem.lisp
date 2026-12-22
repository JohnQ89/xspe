;;;; mem.lisp - the PS3's real address space: XDR, and the decode of what is not described yet.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A real address (what the PPU's translation gives: [PPCISA] Book III
;;;; 4.4, 4.5) below +XDR-SIZE+ is XDR, big-endian bytes in the wide space
;;;; at the same offset. The NOR flash (flash.lisp), syscon's mailbox
;;;; (sc.lisp) and the Southbridge's windows and serial port (sb.lisp, their
;;;; 32-bit accesses) answer theirs. Every other real address is a unit of the Cell
;;;; (its MMIO), the Southbridge's or the RSX's, not described yet: a read gives 0 and a write is dropped, and each one is counted
;;;; and named once (address, size, the thread's pc) so that a run shows
;;;; which unit LV1 needs next (CLAUDE.md: refuse, count or name).

(in-package :sys.ps3.hw)

(defconstant +unassigned-max+ 4096)        ; the distinct addresses named; the rest are only counted

(declaim (type u64 *unassigned*) (type u32 *unassigned-n*)
         (type (simple-array u64 (4096)) *unassigned-at*))
(defparameter *unassigned* 0)              ; accesses to an address no unit answers
(defparameter *unassigned-n* 0)
(defparameter *unassigned-at* (make-array 4096 :element-type 'u64 :initial-element 0))

(declaim (type u64 *unassigned-last* *unassigned-last-pc*))
(defparameter *unassigned-last* 0)            ; the last such access, for the summary: a poll shows there
(defparameter *unassigned-last-pc* 0)

(declaim (type u32 *reserved*))
(defparameter *reserved* 0)

(defun mem-reset ()
  "the wide space reserved (XDR: 2^28 bytes, 2^29 with --otheros VRAM, or 2^39 with --hdd) and the counts cleared"
  (when (= *reserved* 0)
    (host-wmem-reserve (max (patac-wide-bits) (if (= *lv1-active* 1) 29 28)))
    (setq *reserved* 1))
  (setq *unassigned* 0 *unassigned-n* 0)
  (be-reset)
  (iic-reset)
  (spe-reset)
  (isolate-reset)
  (sciso-reset)
  (sb-reset)
  (sbpic-reset)
  (sbregs-reset)
  (rsx-reset)
  (ioc-reset)
  (gelic-reset)
  (patac-reset)
  (encdec-reset)
  (sc-reset)
  (flash-reset)
  (lv1-reset)
  (lv1-ohci-reset)
  nil)

(defun unassigned (pa size write v)
  "an access to real address PA that no unit answers: counted, and named the first time"
  (declare (type u64 pa v) (type u32 size write))
  (setq *unassigned* (+ *unassigned* 1) *unassigned-last* pa *unassigned-last-pc* *pc-now*)
  (let ((seen nil))
    (dotimes (k *unassigned-n*)
      (when (= (aref *unassigned-at* k) pa) (setq seen t)))
    (unless (or seen (>= *unassigned-n* +unassigned-max+))
      (setf (aref *unassigned-at* *unassigned-n*) pa)
      (setq *unassigned-n* (+ *unassigned-n* 1))
      (if (= write 1)
          (say 1 "ps3: no unit at " (hex pa 11) ": write" (udec (* size 8)) " " (hex v (* size 2)) " pc " (hex *pc-now* 8))
          (say 1 "ps3: no unit at " (hex pa 11) ": read" (udec (* size 8)) " pc " (hex *pc-now* 8)))))
  nil)

(defun say-unassigned ()
  (say 1 "ps3: " (udec *unassigned*) " accesses to " (udec *unassigned-n*) " addresses no unit answers; the last at "
       (hex *unassigned-last* 11) " pc " (hex *unassigned-last-pc* 8)))

(defun phys-read (pa size)
  "SIZE bytes (1, 2, 4, 8) at real address PA, big-endian"
  (declare (type u64 pa) (type u32 size))
  (let ((lim (if (= *lv1-active* 1) (+ +lv1-vram-pa+ +lv1-vram-size+) +xdr-size+)))
    (declare (type u64 lim))
    (if (and (< pa lim) (<= (+ pa size) lim))
        (case size
          (1 (host-wmem-read8 pa))
          (2 (bswap 16 (host-wmem-read16 pa)))
          (4 (bswap 32 (host-wmem-read32 pa)))
          (t (bswap 64 (host-wmem-read64 pa))))
        (cond ((= (lv1-ohci-p pa size) 1) (lv1-ohci-read pa))
              ((= (iic-p pa size) 1) (iic-read pa))
              ((= (be-p pa size) 1) (be-read pa size))
              ((/= (spe-p pa) 0) (spe-read pa size))
              ((= (sbpic-p pa size) 1) (sbpic-read pa))
              ((= (flash-p pa) 1) (flash-read pa size))
              ((= (sc-p pa) 1) (sc-read pa size))
              ((and (= (win-p pa) 1) (= size 4)) (win-read pa))
              ((and (= (sio-p pa) 1) (= size 4)) (sio-read pa))
              ((= (gelic-p pa size) 1) (gelic-read pa))
              ((= (patac-p pa size) 1) (patac-read pa))
              ((= (sb-port-p pa size) 1) (sb-port-read pa))
              ((= (encdec-p pa size) 1) (encdec-read pa))
              ((= (sbregs-p pa size) 1) (sbregs-read pa))
              ((= (rsx-p pa size) 1) (rsx-read pa))
              (t (unassigned pa size 0 0) 0)))))

(defun phys-write (pa size v)
  "SIZE bytes (1, 2, 4, 8) of V at real address PA, big-endian"
  (declare (type u64 pa v) (type u32 size))
  (let ((lim (if (= *lv1-active* 1) (+ +lv1-vram-pa+ +lv1-vram-size+) +xdr-size+)))
    (declare (type u64 lim))
    (if (and (< pa lim) (<= (+ pa size) lim))
        (case size
          (1 (host-wmem-write8 pa (ldb (byte 8 0) v)))
          (2 (host-wmem-write16 pa (bswap 16 (ldb (byte 16 0) v))))
          (4 (host-wmem-write32 pa (bswap 32 (ldb (byte 32 0) v))))
          (t (host-wmem-write64 pa (bswap 64 v))))
        (cond ((= (lv1-ohci-p pa size) 1) (lv1-ohci-write pa v))
              ((= (iic-p pa size) 1) (iic-write pa v))
              ((= (be-p pa size) 1) (when (= (be-write pa size v) 0) (unassigned pa size 1 v)))
              ((/= (spe-p pa) 0) (spe-write pa size v))
              ((= (sbpic-p pa size) 1) (sbpic-write pa v))
              ((= (flash-p pa) 1) (flash-write pa size v))
              ((= (sc-p pa) 1) (sc-write pa size v))
              ((and (= (win-p pa) 1) (= size 4)) (win-write pa v))
              ((and (= (sio-p pa) 1) (= size 4)) (sio-write pa v))
              ((= (gelic-p pa size) 1) (gelic-write pa v))
              ((= (patac-p pa size) 1) (patac-write pa v))
              ((= (sb-port-p pa size) 1) (sb-port-write pa v))
              ((= (encdec-p pa size) 1) (encdec-write pa v))
              ((= (sbregs-p pa size) 1) (sbregs-write pa v))
              ((= (rsx-p pa size) 1) (rsx-write pa v))
              (t (unassigned pa size 1 v)))))
  nil)
