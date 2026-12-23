;;;; mem.lisp - NEC PC-FX 32-bit V810 memory map, separate I/O port space, 7-source priority ICU,
;;;;            programmable Timer, Joypad ports and XSPE_V810_BUS hooks.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#1259): this machine's bus, its regions tested in code. Wanted: DEFBUSMAP.
;;;;
;;;; V810 Memory space (LD.*/ST.*/fetch):
;;;;   00000000h..001FFFFFh  2 MiB Main Work RAM
;;;;   E0000000h..E000FFFFh  32 KiB Internal Backup RAM (even bytes, write-gated by I/O 0xC80 bit 0)
;;;;   FFF00000h..FFFFFFFFh  1 MiB BIOS ROM (vectors at FFFFFE00h..FFFFFFF0h)
;;;;
;;;; V810 I/O space (IN.*/OUT.*, M/IO# low):
;;;;   0000h..00FFh          Joypad Ports 0 (0x000/0x040) & 1 (0x080/0x0C0)
;;;;   0300h..03FFh          HuC6261 VCE (0x300 AR/Status, 0x304 Data)
;;;;   0400h..04FFh          HuC6270 VDC-A (0x400 AR/SR, 0x404 Data)
;;;;   0500h..05FFh          HuC6270 VDC-B (0x500 AR/SR, 0x504 Data)
;;;;   0600h..06FFh          HuC6272 KING (0x600 AR/SR, 0x604 Data)
;;;;   0700h..07FFh          HuC6271 RAINBOW (0x700 AR/SR, 0x704 Data)
;;;;   0800h..08FFh          HuC6230 SoundBox (PSG + ADPCM registers)
;;;;   0C80h                 Backup RAM write-enable control (bit 0=internal, bit 1=external)
;;;;   0E00h..0EFFh          Interrupt Controller (0xE00 mask, 0xE40 prio 0..3, 0xE80 prio 4..6)
;;;;   0F00h..0FFFh          Programmable Timer (0xF00 ctrl, 0xF80 period, 0xFC0 counter)

(in-package :sys.pcfx)

(declaim (type u16 *icu-mask* *icu-prio0* *icu-prio1* *icu-pending*
                   *timer-ctrl* *timer-period* *timer-counter* *bram-ctrl*
                   *pad0-ctrl* *pad1-ctrl*)
         (type u32 *timer-prescale* *pad0-data* *pad1-data*)
         (type u64 *pcfx-unmapped*))

;; ICU sources (bits 6..0): 0=RAINBOW, 1=Timer, 2=VDC-B, 3=Pad, 4=KING, 5=VDC-A, 6=Ext
(defparameter *icu-mask* #x007F)        ; 1 = masked/disabled (all masked on reset)
(defparameter *icu-prio0* 0)            ; 3-bit priorities for sources 0..3
(defparameter *icu-prio1* 0)            ; 3-bit priorities for sources 4..6
(defparameter *icu-pending* 0)          ; latched active source bits (bits 6..0)

(defparameter *timer-ctrl* 0)           ; bit0=enable, bit1=irq-enable, bit2=irq-pending
(defparameter *timer-period* 0)
(defparameter *timer-counter* 0)
(defparameter *timer-prescale* 0)
(defparameter *bram-ctrl* 0)

(defparameter *pad0-ctrl* 0)
(defparameter *pad1-ctrl* 0)
(defparameter *pad0-data* #xF0000000)   ; standard 6-button FX-PAD signature, no buttons pressed
(defparameter *pad1-data* #xF0000000)
(defparameter *pcfx-unmapped* 0)

(defun mem-reset ()
  (setq *icu-mask* #x007F *icu-prio0* 0 *icu-prio1* 0 *icu-pending* 0
        *timer-ctrl* 0 *timer-period* 0 *timer-counter* 0 *timer-prescale* 0
        *bram-ctrl* 0 *pad0-ctrl* 0 *pad1-ctrl* 0
        *pad0-data* #xF0000000 *pad1-data* #xF0000000
        *pcfx-unmapped* 0)
  nil)

(defun pcfx-update-irq ()
  "Recompute pending ICU source lines from VDC-A (bit 5), VDC-B (bit 2) and Timer (bit 1)."
  (let ((pend 0))
    (declare (type u16 pend))
    (when (/= (logand *timer-ctrl* 4) 0) (setq pend (logior pend #x02)))
    (when (/= (aref *vdc-irq-line* 1) 0) (setq pend (logior pend #x04)))
    (when (/= (aref *vdc-irq-line* 0) 0) (setq pend (logior pend #x20)))
    (setq *icu-pending* pend))
  nil)

(defun icu-source-prio (src)
  "Return 3-bit ICU priority (0..7) for source SRC (0..6)."
  (declare (type u8 src))
  (if (< src 4)
      (ldb (byte 3 (* src 3)) *icu-prio0*)
      (ldb (byte 3 (* (- src 4) 3)) *icu-prio1*)))

(defun pcfx-pending-irq-level ()
  "Return highest unmasked pending V810 IRQ level (9..15), or 0 if none."
  (let ((active (logand *icu-pending* (logxor #x7F (logand *icu-mask* #x7F))))
        (best 0))
    (declare (type u16 active) (type u8 best))
    (when (/= active 0)
      (dotimes (s 7)
        (when (/= (logand active (ash 1 s)) 0)
          (let ((p (icu-source-prio s)))
            (declare (type u8 p))
            (when (and (> p 0) (> (+ 8 p) best))
              (setq best (+ 8 p)))))))
    best))

(defun pcfx-tick-cycles (n)
  "Advance PC-FX master timing by N V810 cycles (1.43 MHz Timer + 262-line NTSC dual-VDC/VCE)."
  (declare (type u32 n))
  (setq *cycles* (+ *cycles* n))
  ;; Programmable Timer: ticks down every 15 V810 cycles (21.47727 MHz / 15 = 1.4318 MHz)
  (when (/= (logand *timer-ctrl* 1) 0)
    (setq *timer-prescale* (+ *timer-prescale* n))
    (loop while (>= *timer-prescale* 15) do
      (setq *timer-prescale* (- *timer-prescale* 15))
      (if (<= *timer-counter* 1)
          (progn
            (setq *timer-counter* (if (= *timer-period* 0) #xFFFF *timer-period*))
            (when (/= (logand *timer-ctrl* 2) 0)
              (setq *timer-ctrl* (logior *timer-ctrl* 4))
              (pcfx-update-irq)))
          (setq *timer-counter* (- *timer-counter* 1)))))
  ;; NTSC scanline timing (1365 cycles/line, 262 lines/frame)
  (setq *line-cyc* (+ *line-cyc* n))
  (loop while (>= *line-cyc* +line-cycles+) do
    (setq *line-cyc* (- *line-cyc* +line-cycles+))
    (when (< *scanline* +screen-h+)
      (dotimes (v 2)
        (when (= (+ *scanline* 64) (logand (vdc-reg v #x06) #x3FF))
          (vdc-raise v #x04 #x04)))
      (vce-render-line *scanline*))
    (setq *scanline* (+ *scanline* 1))
    (cond ((= *scanline* +screen-h+)
           (dotimes (v 2)
             (when (/= (logand (vdc-reg v #x0F) #x10) 0)
               (vdc-run-satb-dma v))
             (vdc-raise v #x20 #x08))
           (setq *frames* (+ *frames* 1) *frame-done* 1)
           (pcfx-frame))
          ((>= *scanline* +lines-per-frame+)
           (setq *scanline* 0))))
  nil)

;;; ---- V810 Memory Map (RAM, Backup RAM, BIOS ROM) --------------------------------------------

(defun pcfx-load-rom-byte (addr val)
  "Write byte VAL into BIOS ROM backing for guest address ADDR in FFF00000h..FFFFFFFFh."
  (declare (type u32 addr) (type u8 val))
  (when (>= addr #xFFF00000)
    (mem-write 8 (+ +bios-base+ (logand addr #xFFFFF)) val))
  nil)

(defun pcfx-mem-read8 (a)
  (declare (type u32 a))
  (cond ((< a +ram-size+) (mem-read 8 (+ +ram-base+ a)))
        ((>= a #xFFF00000) (mem-read 8 (+ +bios-base+ (logand a #xFFFFF))))
        ((and (>= a #xE0000000) (< a #xE0010000))
         (if (= (logand a 1) 0)
             (mem-read 8 (+ +bram-base+ (ash (logand a #xFFFF) -1)))
             #xFF))
        (t (setq *pcfx-unmapped* (+ *pcfx-unmapped* 1)) #xFF)))

(defun pcfx-mem-write8 (a v)
  (declare (type u32 a) (type u8 v))
  (cond ((< a +ram-size+) (mem-write 8 (+ +ram-base+ a) v))
        ((and (>= a #xE0000000) (< a #xE0010000))
         (when (and (= (logand a 1) 0) (/= (logand *bram-ctrl* 1) 0))
           (mem-write 8 (+ +bram-base+ (ash (logand a #xFFFF) -1)) v)))
        ((>= a #xFFF00000) nil)         ; BIOS ROM writes ignored
        (t (setq *pcfx-unmapped* (+ *pcfx-unmapped* 1))))
  nil)

(defun pcfx-peek8 (a)
  "Side-effect-free read of byte at 32-bit V810 memory address A."
  (declare (type u32 a))
  (cond ((< a +ram-size+) (mem-read 8 (+ +ram-base+ a)))
        ((>= a #xFFF00000) (mem-read 8 (+ +bios-base+ (logand a #xFFFFF))))
        ((and (>= a #xE0000000) (< a #xE0010000))
         (if (= (logand a 1) 0)
             (mem-read 8 (+ +bram-base+ (ash (logand a #xFFFF) -1)))
             #xFF))
        (t #xFF)))

(defun pcfx-peek32 (a)
  "Side-effect-free little-endian 32-bit read at 32-bit V810 memory address A."
  (declare (type u32 a))
  (logior (pcfx-peek8 a)
          (ash (pcfx-peek8 (wrap 32 (+ a 1))) 8)
          (ash (pcfx-peek8 (wrap 32 (+ a 2))) 16)
          (ash (pcfx-peek8 (wrap 32 (+ a 3))) 24)))

;;; ---- V810 I/O Port Dispatch (IN.*/OUT.*) ----------------------------------------------------

(defun pcfx-io-r32 (port)
  (declare (type u32 port))
  (let ((p (logand port #xFFFF)))
    (declare (type u32 p))
    (cond ((< p #x0100)
           (case (logand p #xFC)
             (#x00 *pad0-ctrl*)
             (#x40 *pad0-data*)
             (#x80 *pad1-ctrl*)
             (#xC0 *pad1-data*)
             (t 0)))
          ((and (>= p #x0300) (< p #x0400)) (vce-read16 (- p #x0300)))
          ((and (>= p #x0400) (< p #x0500)) (vdc-read16 0 (- p #x0400)))
          ((and (>= p #x0500) (< p #x0600)) (vdc-read16 1 (- p #x0500)))
          ((and (>= p #x0600) (< p #x0700)) (king-read32 (- p #x0600)))
          ((and (>= p #x0700) (< p #x0800)) (rainbow-read16 (- p #x0700)))
          ((and (>= p #x0800) (< p #x0900)) (soundbox-read8 (- p #x0800)))
          ((= (logand p #xFFC) #x0C80) *bram-ctrl*)
          ((and (>= p #x0E00) (< p #x0F00))
           (case (logand p #xC0)
             (#x00 *icu-mask*)
             (#x40 *icu-prio0*)
             (#x80 *icu-prio1*)
             (t *icu-pending*)))
          ((and (>= p #x0F00) (< p #x1000))
           (case (logand p #xC0)
             (#x00 *timer-ctrl*)
             (#x80 *timer-period*)
             (#xC0 *timer-counter*)
             (t 0)))
          (t (setq *pcfx-unmapped* (+ *pcfx-unmapped* 1)) 0))))

(defun pcfx-io-w32 (port val)
  (declare (type u32 port val))
  (let ((p (logand port #xFFFF)))
    (declare (type u32 p))
    (cond ((< p #x0100)
           (case (logand p #xFC)
             (#x00 (setq *pad0-ctrl* (logand val #xFFFF)))
             (#x80 (setq *pad1-ctrl* (logand val #xFFFF)))))
          ((and (>= p #x0300) (< p #x0400)) (vce-write16 (- p #x0300) (logand val #xFFFF)))
          ((and (>= p #x0400) (< p #x0500)) (vdc-write16 0 (- p #x0400) (logand val #xFFFF)))
          ((and (>= p #x0500) (< p #x0600)) (vdc-write16 1 (- p #x0500) (logand val #xFFFF)))
          ((and (>= p #x0600) (< p #x0700)) (king-write32 (- p #x0600) val))
          ((and (>= p #x0700) (< p #x0800)) (rainbow-write16 (- p #x0700) (logand val #xFFFF)))
          ((and (>= p #x0800) (< p #x0900)) (soundbox-write8 (- p #x0800) (logand val #xFF)))
          ((= (logand p #xFFC) #x0C80) (setq *bram-ctrl* (logand val #x3)))
          ((and (>= p #x0E00) (< p #x0F00))
           (case (logand p #xC0)
             (#x00 (setq *icu-mask* (logand val #x7F)))
             (#x40 (setq *icu-prio0* (logand val #x0FFF)))
             (#x80 (setq *icu-prio1* (logand val #x01FF))))
           (pcfx-update-irq))
          ((and (>= p #x0F00) (< p #x1000))
           (case (logand p #xC0)
             (#x00
              (let ((was-en (logand *timer-ctrl* 1))
                    (now-en (logand val 1)))
                (declare (type u16 was-en now-en))
                ;; Bit 2 = 0 clears pending timer IRQ; rising bit 0 reloads counter
                (setq *timer-ctrl* (logand val #x7))
                (when (and (= was-en 0) (= now-en 1))
                  (setq *timer-counter* (if (= *timer-period* 0) #xFFFF *timer-period*)
                        *timer-prescale* 0))
                (pcfx-update-irq)))
             (#x80 (setq *timer-period* (logand val #xFFFF)))))
          (t (setq *pcfx-unmapped* (+ *pcfx-unmapped* 1)))))
  nil)

;;; ---- XSPE_V810_BUS hooks --------------------------------------------------------------------

(defun v810-bus-read8 (a)
  (declare (type u32 a))
  (pcfx-mem-read8 a))

(defun v810-bus-read16 (a)
  (declare (type u32 a))
  (cond ((< a (- +ram-size+ 1)) (mem-read 16 (+ +ram-base+ a) :le))
        ((>= a #xFFF00000) (mem-read 16 (+ +bios-base+ (logand a #xFFFFF)) :le))
        (t (logior (pcfx-mem-read8 a)
                   (ash (pcfx-mem-read8 (wrap 32 (+ a 1))) 8)))))

(defun v810-bus-read32 (a)
  (declare (type u32 a))
  (cond ((< a (- +ram-size+ 3)) (mem-read 32 (+ +ram-base+ a) :le))
        ((>= a #xFFF00000) (mem-read 32 (+ +bios-base+ (logand a #xFFFFF)) :le))
        (t (logior (pcfx-mem-read8 a)
                   (ash (pcfx-mem-read8 (wrap 32 (+ a 1))) 8)
                   (ash (pcfx-mem-read8 (wrap 32 (+ a 2))) 16)
                   (ash (pcfx-mem-read8 (wrap 32 (+ a 3))) 24)))))

(defun v810-bus-write8 (a v)
  (declare (type u32 a) (type u8 v))
  (pcfx-mem-write8 a v)
  nil)

(defun v810-bus-write16 (a v)
  (declare (type u32 a) (type u16 v))
  (cond ((< a (- +ram-size+ 1)) (mem-write 16 (+ +ram-base+ a) v :le))
        (t (pcfx-mem-write8 a (logand v #xFF))
           (pcfx-mem-write8 (wrap 32 (+ a 1)) (ash v -8))))
  nil)

(defun v810-bus-write32 (a v)
  (declare (type u32 a) (type u32 v))
  (cond ((< a (- +ram-size+ 3)) (mem-write 32 (+ +ram-base+ a) v :le))
        (t (pcfx-mem-write8 a (logand v #xFF))
           (pcfx-mem-write8 (wrap 32 (+ a 1)) (logand (ash v -8) #xFF))
           (pcfx-mem-write8 (wrap 32 (+ a 2)) (logand (ash v -16) #xFF))
           (pcfx-mem-write8 (wrap 32 (+ a 3)) (logand (ash v -24) #xFF))))
  nil)

(defun v810-io-read8 (a)
  (declare (type u32 a))
  (let ((w (pcfx-io-r32 (logand a #xFFFFFFFC)))
        (sh (* (logand a 3) 8)))
    (declare (type u32 w) (type u8 sh))
    (logand (ash w (- sh)) #xFF)))

(defun v810-io-read16 (a)
  (declare (type u32 a))
  (logand (pcfx-io-r32 a) #xFFFF))

(defun v810-io-read32 (a)
  (declare (type u32 a))
  (pcfx-io-r32 a))

(defun v810-io-write8 (a v)
  (declare (type u32 a) (type u8 v))
  (pcfx-io-w32 a v)
  nil)

(defun v810-io-write16 (a v)
  (declare (type u32 a) (type u16 v))
  (pcfx-io-w32 a v)
  nil)

(defun v810-io-write32 (a v)
  (declare (type u32 a) (type u32 v))
  (pcfx-io-w32 a v)
  nil)
