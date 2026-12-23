;;;; latte.lisp - Latte / Hollywood MMIO, tri-core IPC mailboxes and GX2 display controller registers.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): a device's registers decoded by a case. Wanted: DEFDEVREG (src/core/devreg.lisp).
;;;;
;;;; Covers the hardware registers observed by Espresso code and Cafe OS HLE:
;;;;   - 0D800000h (and 0D000000h mirror): Hollywood/Latte system registers:
;;;;       +0x010  LT_TIMER          (free-running 1.898 MHz / timebase-derived counter)
;;;;       +0x030  LT_INTSR_PPC0     +0x034  LT_INTMR_PPC0
;;;;       +0x038  LT_INTSR_PPC1     +0x03C  LT_INTMR_PPC1
;;;;       +0x040  LT_INTSR_PPC2     +0x044  LT_INTMR_PPC2
;;;;       +0x214  HW_VERSION        (#x00000021 Hollywood compatibility revision)
;;;;       +0x400..+0x42C  LT_IPC_PPCMSG0..2 / PPCCTRL0..2 / ARMMSG0..2 / ARMCTRL0..2
;;;;       +0x5A0  LT_CHIPREVID      (#xCAFE0021 Latte silicon revision)
;;;;   - 0C200000h: Latte GPU (R700-derived) display controller & CP ring buffer registers:
;;;;       +0x6100 D1GRPH_ENABLE     +0x6104 D1GRPH_CONTROL
;;;;       +0x6110 D1GRPH_PRIMARY_SURFACE_ADDRESS
;;;;       +0x6120 D1GRPH_PITCH      +0x6134 D1GRPH_X_END    +0x6138 D1GRPH_Y_END
;;;;       +0x6900..+0x6938 D2GRPH_* (GamePad DRC display controller)
;;;;       +0x8000 CP_RB_BASE        +0x8004 CP_RB_CNTL
;;;;       +0x8010 CP_RB_RPTR        +0x8014 CP_RB_WPTR
;;;;       +0x8040 VBL_COUNT         (vertical blank counter)

(in-package :sys.wiiu)

(defconstant +tv-fmt-rgba8888+ 0)       ; big-endian R,G,B,A (#xRRGGBBAA)
(defconstant +tv-fmt-xrgb8888+ 1)       ; big-endian X,R,G,B (#x00RRGGBB)
(defconstant +tv-fmt-rgb565+ 2)         ; big-endian 16-bit R5G6B5

(declaim (type u32 *tv-fb-addr* *tv-fb-w* *tv-fb-h* *tv-fb-stride* *tv-fb-fmt*
               *drc-fb-addr* *drc-fb-w* *drc-fb-h* *drc-fb-stride*
               *cp-rb-base* *cp-rb-cntl* *cp-rb-rptr* *cp-rb-wptr*
               *vbl-count* *vpad-hold*)
         (type u64 *gx2-swap-count* *gx2-flip-count*)
         (type u8 *tv-enabled* *drc-enabled*)
         (type (simple-array (unsigned-byte 32) (3))
               *ipc-ppc-msg* *ipc-ppc-ctrl* *ipc-arm-msg* *ipc-arm-ctrl*
               *lt-intsr* *lt-intmr*))

(defparameter *tv-fb-addr* 0)
(defparameter *tv-fb-w* 640)
(defparameter *tv-fb-h* 360)
(defparameter *tv-fb-stride* 640)
(defparameter *tv-fb-fmt* +tv-fmt-rgba8888+)
(defparameter *tv-enabled* 0)

(defparameter *drc-fb-addr* 0)
(defparameter *drc-fb-w* 854)
(defparameter *drc-fb-h* 480)
(defparameter *drc-fb-stride* 854)
(defparameter *drc-enabled* 0)

(defparameter *cp-rb-base* 0)
(defparameter *cp-rb-cntl* 0)
(defparameter *cp-rb-rptr* 0)
(defparameter *cp-rb-wptr* 0)
(defparameter *vbl-count* 0)
(defparameter *gx2-swap-count* 0)
(defparameter *gx2-flip-count* 0)
(defparameter *vpad-hold* 0)

(defparameter *ipc-ppc-msg* (make-array 3 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *ipc-ppc-ctrl* (make-array 3 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *ipc-arm-msg* (make-array 3 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *ipc-arm-ctrl* (make-array 3 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *lt-intsr* (make-array 3 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *lt-intmr* (make-array 3 :element-type '(unsigned-byte 32) :initial-element 0))

(defun latte-reset ()
  (setq *tv-fb-addr* 0 *tv-fb-w* 640 *tv-fb-h* 360 *tv-fb-stride* 640
        *tv-fb-fmt* +tv-fmt-rgba8888+ *tv-enabled* 0
        *drc-fb-addr* 0 *drc-fb-w* 854 *drc-fb-h* 480 *drc-fb-stride* 854 *drc-enabled* 0
        *cp-rb-base* 0 *cp-rb-cntl* 0 *cp-rb-rptr* 0 *cp-rb-wptr* 0
        *vbl-count* 0 *gx2-swap-count* 0 *gx2-flip-count* 0 *vpad-hold* 0)
  (dotimes (i 3)
    (setf (aref *ipc-ppc-msg* i) 0 (aref *ipc-ppc-ctrl* i) 0
          (aref *ipc-arm-msg* i) 0 (aref *ipc-arm-ctrl* i) 0
          (aref *lt-intsr* i) 0 (aref *lt-intmr* i) 0))
  nil)

(defun latte-irq-pending-p ()
  "Non-zero when the active core has an enabled Latte IRQ pending."
  (if (/= (logand (aref *lt-intsr* *core-id*) (aref *lt-intmr* *core-id*)) 0) 1 0))

(defun latte-raise-vsync ()
  "Increment VBlank counter and latch VSync IRQ bit (bit 1) for all three cores."
  (setq *vbl-count* (wrap 32 (+ *vbl-count* 1)))
  (dotimes (i 3)
    (setf (aref *lt-intsr* i) (logior (aref *lt-intsr* i) 2)))
  nil)

(defun ipc-service-core (core)
  "Synchronous Starbuck IOSU mailbox stub: acknowledges PPC->ARM send (bit 0) and posts a reply."
  (declare (type u8 core))
  (let ((msg (aref *ipc-ppc-msg* core)))
    (declare (type u32 msg))
    ;; Echo message with high bit cleared and acknowledge (X2=bit 1, Y1=bit 2)
    (setf (aref *ipc-arm-msg* core) (logxor msg #xCAFE0000)
          (aref *ipc-ppc-ctrl* core) (logior (logand (aref *ipc-ppc-ctrl* core) #xFFFFFFFE) #x06)
          (aref *lt-intsr* core) (logior (aref *lt-intsr* core) (ash 1 30))))
  nil)

(defun hollywood-read32 (off)
  "Read 32-bit Hollywood/Latte system register at offset OFF from 0D800000h/0D000000h."
  (declare (type u32 off))
  (let ((a (logand off #xFFFF)))
    (declare (type u32 a))
    (cond ((= a #x0010) (wrap 32 (ash (ppu-timebase) -5)))
          ((= a #x0030) (aref *lt-intsr* 0))
          ((= a #x0034) (aref *lt-intmr* 0))
          ((= a #x0038) (aref *lt-intsr* 1))
          ((= a #x003C) (aref *lt-intmr* 1))
          ((= a #x0040) (aref *lt-intsr* 2))
          ((= a #x0044) (aref *lt-intmr* 2))
          ((= a #x0214) #x00000021)
          ((= a #x05A0) #xCAFE0021)
          ((and (>= a #x0400) (< a #x0430))
           (let ((core (ash (- a #x0400) -4))
                 (reg (logand (- a #x0400) #xF)))
             (declare (type u32 core reg))
             (case reg
               (#x0 (aref *ipc-ppc-msg* core))
               (#x4 (aref *ipc-ppc-ctrl* core))
               (#x8 (aref *ipc-arm-msg* core))
               (#xC (aref *ipc-arm-ctrl* core))
               (t 0))))
          (t 0))))

(defun hollywood-write32 (off v)
  "Write 32-bit Hollywood/Latte system register at offset OFF from 0D800000h/0D000000h."
  (declare (type u32 off v))
  (let ((a (logand off #xFFFF)))
    (declare (type u32 a))
    (cond ((= a #x0030) (setf (aref *lt-intsr* 0) (logandc2 (aref *lt-intsr* 0) v)))
          ((= a #x0034) (setf (aref *lt-intmr* 0) v))
          ((= a #x0038) (setf (aref *lt-intsr* 1) (logandc2 (aref *lt-intsr* 1) v)))
          ((= a #x003C) (setf (aref *lt-intmr* 1) v))
          ((= a #x0040) (setf (aref *lt-intsr* 2) (logandc2 (aref *lt-intsr* 2) v)))
          ((= a #x0044) (setf (aref *lt-intmr* 2) v))
          ((and (>= a #x0400) (< a #x0430))
           (let ((core (ash (- a #x0400) -4))
                 (reg (logand (- a #x0400) #xF)))
             (declare (type u32 core reg))
             (case reg
               (#x0 (setf (aref *ipc-ppc-msg* core) v))
               (#x4
                ;; Clear ack bits written as 1 (bits 1, 2); trigger IOSU stub if bit 0 (X1) set
                (setf (aref *ipc-ppc-ctrl* core)
                      (logior (logandc2 (aref *ipc-ppc-ctrl* core) (logand v #x06))
                              (logand v #x39)))
                (when (/= (logand v 1) 0)
                  (ipc-service-core core)))
               (#x8 (setf (aref *ipc-arm-msg* core) v))
               (#xC (setf (aref *ipc-arm-ctrl* core) v)))))))
  nil)

(defun latte-read32 (off)
  "Read 32-bit Latte GPU / display controller register at offset OFF from 0C200000h."
  (declare (type u32 off))
  (let ((a (logand off #xFFFF)))
    (declare (type u32 a))
    (case a
      (#x6100 *tv-enabled*)
      (#x6104 *tv-fb-fmt*)
      (#x6110 *tv-fb-addr*)
      (#x6120 *tv-fb-stride*)
      (#x6134 *tv-fb-w*)
      (#x6138 *tv-fb-h*)
      (#x6900 *drc-enabled*)
      (#x6910 *drc-fb-addr*)
      (#x6920 *drc-fb-stride*)
      (#x6934 *drc-fb-w*)
      (#x6938 *drc-fb-h*)
      (#x8000 *cp-rb-base*)
      (#x8004 *cp-rb-cntl*)
      (#x8010 *cp-rb-rptr*)
      (#x8014 *cp-rb-wptr*)
      (#x8040 *vbl-count*)
      (t 0))))

(defun latte-write32 (off v)
  "Write 32-bit Latte GPU / display controller register at offset OFF from 0C200000h."
  (declare (type u32 off v))
  (let ((a (logand off #xFFFF)))
    (declare (type u32 a))
    (case a
      (#x6100 (setq *tv-enabled* (if (/= (logand v 1) 0) 1 0)))
      (#x6104 (setq *tv-fb-fmt* (logand v 3)))
      (#x6110 (setq *tv-fb-addr* v))
      (#x6120 (when (> v 0) (setq *tv-fb-stride* (min v 1920))))
      (#x6134 (when (> v 0) (setq *tv-fb-w* (min v 1920))))
      (#x6138 (when (> v 0) (setq *tv-fb-h* (min v 1080))))
      (#x6900 (setq *drc-enabled* (if (/= (logand v 1) 0) 1 0)))
      (#x6910 (setq *drc-fb-addr* v))
      (#x6920 (when (> v 0) (setq *drc-fb-stride* (min v 1280))))
      (#x6934 (when (> v 0) (setq *drc-fb-w* (min v 1280))))
      (#x6938 (when (> v 0) (setq *drc-fb-h* (min v 720))))
      (#x8000 (setq *cp-rb-base* v))
      (#x8004 (setq *cp-rb-cntl* v))
      (#x8010 (setq *cp-rb-rptr* v))
      (#x8014 (setq *cp-rb-wptr* v *cp-rb-rptr* v))))
  nil)
