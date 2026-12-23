;;;; bus.lisp - Zeebo 32-bit little-endian memory map and A32 bus hooks (XSPE_A32_BUS).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#1259): this machine's bus, its regions tested in code. Wanted: DEFBUSMAP.

(in-package :sys.zeebo)

(defun bus-reset ()
  ;; Clear the active framebuffer and BREW object/stub region via mem-zero if needed;
  ;; core's sparse page table starts zero-filled on fresh runs.
  nil)

(defun ram-addr-p (a)
  (declare (type u32 a))
  (or (< a +ram-size+)
      (and (>= a +vram-base+) (< a (+ +vram-base+ +vram-size+)))))

(defun mmio-addr-p (a)
  (declare (type u32 a))
  (and (>= a +mmio-base+) (< a (+ +mmio-base+ +mmio-size+))))

(defun zb-read8 (a)
  (declare (type u32 a))
  (cond ((ram-addr-p a) (mem-read 8 a))
        ((mmio-addr-p a)
         (let ((w (hw-mmio-read32 (logand (- a +mmio-base+) #xFFFC)))
               (sh (* 8 (logand a 3))))
           (declare (type u32 w) (type u8 sh))
           (ldb (byte 8 sh) w)))
        (t (setq *unmapped-reads* (+ *unmapped-reads* 1)) 0)))

(defun zb-read16 (a)
  (declare (type u32 a))
  (cond ((ram-addr-p a) (mem-read 16 a :le))
        ((mmio-addr-p a)
         (let ((w (hw-mmio-read32 (logand (- a +mmio-base+) #xFFFC))))
           (declare (type u32 w))
           (if (= (logand a 2) 0) (ldb (byte 16 0) w) (ldb (byte 16 16) w))))
        (t (setq *unmapped-reads* (+ *unmapped-reads* 1)) 0)))

(defun zb-read32 (a)
  (declare (type u32 a))
  (cond ((ram-addr-p a) (mem-read 32 a :le))
        ((mmio-addr-p a) (hw-mmio-read32 (logand (- a +mmio-base+) #xFFFC)))
        (t (setq *unmapped-reads* (+ *unmapped-reads* 1)) 0)))

(defun zb-write8 (a v)
  (declare (type u32 a) (type u8 v))
  (cond ((ram-addr-p a) (mem-write 8 a v))
        ((mmio-addr-p a)
         (let* ((base (logand (- a +mmio-base+) #xFFFC))
                (sh (* 8 (logand a 3)))
                (old (hw-mmio-read32 base))
                (nw (logior (logandc2 old (ash #xFF sh)) (ash v sh))))
           (declare (type u32 base old nw) (type u8 sh))
           (hw-mmio-write32 base nw)))
        (t (setq *unmapped-writes* (+ *unmapped-writes* 1))))
  nil)

(defun zb-write16 (a v)
  (declare (type u32 a) (type u16 v))
  (cond ((ram-addr-p a) (mem-write 16 a v :le))
        ((mmio-addr-p a)
         (let* ((base (logand (- a +mmio-base+) #xFFFC))
                (old (hw-mmio-read32 base))
                (nw (if (= (logand a 2) 0)
                        (logior (logand old #xFFFF0000) v)
                        (logior (ash v 16) (logand old #xFFFF)))))
           (declare (type u32 base old nw))
           (hw-mmio-write32 base nw)))
        (t (setq *unmapped-writes* (+ *unmapped-writes* 1))))
  nil)

(defun zb-write32 (a v)
  (declare (type u32 a v))
  (cond ((ram-addr-p a) (mem-write 32 a v :le))
        ((mmio-addr-p a) (hw-mmio-write32 (logand (- a +mmio-base+) #xFFFC) v))
        (t (setq *unmapped-writes* (+ *unmapped-writes* 1))))
  nil)

(defun zb-peek32 (a)
  (declare (type u32 a))
  (if (ram-addr-p a) (mem-read 32 a :le) (zb-read32 a)))

;;; ---- XSPE_A32_BUS hooks (redefine ISA.A32:ARM-BUS-*) -----------------------------------

(defun arm-bus-read8 (a)  (declare (type u32 a)) (zb-read8 a))
(defun arm-bus-read16 (a) (declare (type u32 a)) (zb-read16 a))
(defun arm-bus-read32 (a) (declare (type u32 a)) (zb-read32 a))
(defun arm-bus-read64 (a)
  (declare (type u32 a))
  (logior (zb-read32 a) (ash (zb-read32 (wrap 32 (+ a 4))) 32)))

(defun arm-bus-write8 (a v)  (declare (type u32 a) (type u8 v))  (zb-write8 a v))
(defun arm-bus-write16 (a v) (declare (type u32 a) (type u16 v)) (zb-write16 a v))
(defun arm-bus-write32 (a v) (declare (type u32 a v))            (zb-write32 a v))
(defun arm-bus-write64 (a v)
  (declare (type u32 a) (type u64 v))
  (zb-write32 a (ldb (byte 32 0) v))
  (zb-write32 (wrap 32 (+ a 4)) (ldb (byte 32 32) v))
  nil)
