;;;; usb.lisp - the PS3 Southbridge USB OHCI controller glued to src/dev/usb/ohci.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Maps the shared OpenHCI 1.0a controller (src/dev/usb/ohci) at LPAR/MMIO
;;;; address +LV1-OHCI-PA+ (4 KiB, big-endian 32-bit MMIO registers per
;;;; [LINUX37] drivers/usb/host/ohci-ps3.c OHCI_QUIRK_BE_MMIO; little-endian
;;;; DMA descriptors in XDR via LV1's linear DMA region at 0x80000000).
;;;; Root-hub port 0 carries the shared USB 1.1 HID Boot Keyboard
;;;; (src/dev/usb/core/hidkbd.lisp).

(in-package :sys.ps3.hw)

(defvar *lv1-ohci* (dev.usb.ohci:make-ohci))
(declaim (type u64 *lv1-ohci-next-ms*)
         (type u32 *lv1-ohci-line*))
(defparameter *lv1-ohci-next-ms* 0)
(defparameter *lv1-ohci-line* 0)

(defun lv1-ohci-sync-irq (force)
  "propagate the OHCI interrupt line to LV1's IO IRQ outlet on rising edge (or while asserted if FORCE=1)"
  (declare (type u32 force))
  (let ((l (dev.usb.ohci:ohci-line *lv1-ohci*)))
    (declare (type u32 l))
    (when (and (= l 1) (or (= *lv1-ohci-line* 0) (= force 1)))
      (lv1-raise-outlet *lv1-ohci-outlet*))
    (setq *lv1-ohci-line* l))
  nil)

;; the controller writes XDR past PHYS-WRITE: the recompiled code of what it writes over goes as with a thread's store
(defun dev.usb.core:usb-hc-wide-stored (pa size)
  (declare (type u64 pa) (type u32 size) (ignorable pa size))
  (build-case (:interp nil) (t (hw-code-stored pa size)))
  nil)

(defun lv1-ohci-reset ()
  (dev.usb.ohci:ohci-set-ports *lv1-ohci* 2)
  (dev.usb.ohci:ohci-set-wide-memory *lv1-ohci* #x80000000 +lv1-ram-total+)
  (dev.usb.ohci:ohci-attach-hid-kbd *lv1-ohci* 0)
  (dev.usb.ohci:ohci-reset *lv1-ohci*)
  (setq *lv1-ohci-next-ms* (floor +ppu-hz+ 1000)
        *lv1-ohci-line* 0)
  nil)

(defun lv1-ohci-tick ()
  "advance OHCI by 1 ms (12000 bit times at 12 MHz) per emulated millisecond"
  (when (and (= *lv1-active* 1) (>= *ticks* *lv1-ohci-next-ms*))
    (let ((step (floor +ppu-hz+ 1000)))
      (declare (type u64 step))
      (loop while (>= *ticks* *lv1-ohci-next-ms*) do
        (setq *lv1-ohci-next-ms* (+ *lv1-ohci-next-ms* step))
        (dev.usb.ohci:ohci-advance *lv1-ohci* 12000)
        (lv1-ohci-sync-irq 1))))
  nil)

(defun lv1-ohci-p (pa size)
  (declare (type u64 pa) (type u32 size))
  (if (and (= *lv1-active* 1) (= size 4)
           (>= pa +lv1-ohci-pa+) (< pa (+ +lv1-ohci-pa+ +lv1-ohci-size+)))
      1 0))

(defun lv1-ohci-read (pa)
  (declare (type u64 pa))
  (dev.usb.ohci:ohci-read *lv1-ohci* (wrap 32 (- pa +lv1-ohci-pa+))))

(defun lv1-ohci-write (pa val)
  (declare (type u64 pa val))
  (dev.usb.ohci:ohci-write *lv1-ohci* (wrap 32 (- pa +lv1-ohci-pa+)) (wrap 32 val) #xFFFFFFFF)
  (lv1-ohci-sync-irq 0)
  nil)

(defun say-lv1-ohci ()
  (let ((k (dev.usb.ohci:ohci-kbd *lv1-ohci*)))
    (say 1 "ps3: ohci: ctl " (hex (dev.usb.ohci:ohci-read *lv1-ohci* #x04) 8)
         " istat " (hex (dev.usb.ohci:ohci-read *lv1-ohci* #x0C) 8)
         " p0 " (hex (dev.usb.ohci:ohci-read *lv1-ohci* #x54) 8)
         " fault " (udec (dev.usb.core:usb-hc-fault *lv1-ohci*))
         " kbd addr=" (udec (dev.usb.core:usb-hid-kbd-addr k))
         " cfg=" (udec (dev.usb.core:usb-hid-kbd-cfg k))
         " reports=" (udec (dev.usb.core:usb-hid-kbd-reports k))))
  nil)
