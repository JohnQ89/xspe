;;;; mem.lisp - the Neo Geo 68000's 24-bit memory map, I/O registers and bus hooks.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#1259): this machine's bus, its regions tested in code. Wanted: DEFBUSMAP.
;;;;
;;;; 24-bit address space (big-endian):
;;;;   000000h-0FFFFFh  P-ROM bank 0 (000000h-00007Fh switchable with BIOS vectors)
;;;;   100000h-1FFFFFh  64 KiB 68000 Work RAM (mirrored)
;;;;   200000h-2FFFFFh  Bankswitched P-ROM window (bank register at 2FFFF0h-2FFFFFh)
;;;;   300000h-30FFFFh  R even: REG_P1CNT; R odd: REG_DIPSW; W: REG_WATCHDOG
;;;;   320000h-32FFFFh  R/W even: REG_SOUND; R odd: REG_STATUS_A
;;;;   340000h-34FFFFh  R even: REG_P2CNT
;;;;   380000h-38FFFFh  R even: REG_STATUS_B; W: system output latches
;;;;   3A0000h-3AFFFFh  W odd: system latches (shadow, BIOS/ROM vectors, SRAM lock, palette bank)
;;;;   3C0000h-3CFFFFh  LSPC2 16-bit registers
;;;;   400000h-7FFFFFh  Palette RAM (8 KiB active bank, mirrored)
;;;;   800000h-BFFFFFh  Memory Card (2 KiB on odd bytes)
;;;;   C00000h-CFFFFFh  System BIOS (128 KiB, mirrored)
;;;;   D00000h-DFFFFFh  Backup RAM (64 KiB MVS SRAM, writes gated by *SRAM-UNLOCKED*)

(in-package :sys.neogeo)

(declaim (type u8 *bios-vectors* *sram-unlocked* *prom-bank* *dipsw* *p1-cnt* *p2-cnt* *status-b* *code-dirty*)
         (type (simple-array (unsigned-byte 8) (256)) *code-lines*))
(defparameter *bios-vectors* 0)         ; 1: 000000h-00007Fh reads BIOS vectors
(defparameter *sram-unlocked* 0)        ; 1: writes to D00000h Backup RAM enabled
(defparameter *prom-bank* 0)            ; 1 MiB bank index for 200000h-2FFFFFh
(defparameter *dipsw* #xFF)             ; MVS DIP switches (active-low: FFh = all off)
(defparameter *p1-cnt* #xFF)            ; Player 1 inputs (active-low)
(defparameter *p2-cnt* #xFF)            ; Player 2 inputs (active-low)
(defparameter *status-b* #x0F)          ; Start/Select active-low (low 4 bits = 1)
(defparameter *code-dirty* 0)           ; 1: a WRAM write or bank/vector switch invalidated code
(defparameter *code-lines* (make-array 256 :element-type '(unsigned-byte 8) :initial-element 0))

(defun mem-power-on ()
  (setq *bios-vectors* (if (> *bios-size* 0) 1 0)
        *sram-unlocked* 0
        *prom-bank* 0
        *dipsw* #xFF
        *p1-cnt* #xFF
        *p2-cnt* #xFF
        *status-b* #x0F
        *code-dirty* 0)
  (dotimes (i 256) (setf (aref *code-lines* i) 0))
  (dotimes (i #x10000) (mem-write 8 (+ +ram+ i) 0))
  (dotimes (i #x10000) (mem-write 8 (+ +sram+ i) 0))
  (dotimes (i #x800) (mem-write 8 (+ +memcard+ i) 0))
  nil)

(defun pad-set (port bits)
  "update active-low Neo Geo controller state from abstract HID pad bits"
  (declare (type u8 port) (type u16 bits))
  ;; Map abstract pad bits (0=Up 1=Down 2=Left 3=Right 4=A 5=B 6=X/C 7=Y/D 8=Start 9=Select)
  (let ((cnt (logxor #xFF (logand bits #xFF)))
        (st (ldb (byte 1 8) bits))
        (sel (ldb (byte 1 9) bits)))
    (declare (type u8 cnt st sel))
    (if (= port 0)
        (setq *p1-cnt* cnt
              *status-b* (logior (logand *status-b* #xFC)
                                 (logxor 1 st)
                                 (ash (logxor 1 sel) 1)))
        (setq *p2-cnt* cnt
              *status-b* (logior (logand *status-b* #xF3)
                                 (ash (logxor 1 st) 2)
                                 (ash (logxor 1 sel) 3)))))
  nil)

(defun prom-read8 (off)
  (declare (type u32 off))
  (if (and (< off #x80) (= *bios-vectors* 1) (> *bios-size* 0))
      (mem-read 8 (+ +bios+ off))
      (if (and (> *prom-size* 0) (< off *prom-size*))
          (mem-read 8 (+ +prom+ off))
          (if (> *prom-size* 0) (mem-read 8 (+ +prom+ (mod off *prom-size*))) #xFF))))

(defun prom-bank-read8 (off)
  (declare (type u32 off))
  (let ((addr (+ #x100000 (* *prom-bank* #x100000) off)))
    (declare (type u32 addr))
    (if (and (> *prom-size* 0) (< addr *prom-size*))
        (mem-read 8 (+ +prom+ addr))
        (if (> *prom-size* 0) (mem-read 8 (+ +prom+ (mod addr *prom-size*))) #xFF))))

(defun sys-latch-write (off)
  "system control latches at 3A0000h-3AFFFFh (decoded on bits 4..1)"
  (declare (type u32 off))
  (case (logand off #x1F)
    (#x01 (setq *shadow-mode* 0))       ; REG_NOSHADOW
    (#x11 (setq *shadow-mode* 1))       ; REG_SHADOW
    (#x03 (when (and (> *bios-size* 0) (/= *bios-vectors* 1))
            (setq *bios-vectors* 1 *code-dirty* 1))) ; REG_SWPBIOS
    (#x13 (when (/= *bios-vectors* 0)
            (setq *bios-vectors* 0 *code-dirty* 1))) ; REG_SWPROM
    (#x0B (setq *use-brd-fix* 1))       ; REG_BRDFIX
    (#x1B (setq *use-brd-fix* 0))       ; REG_CRTFIX
    (#x0D (setq *sram-unlocked* 0))     ; REG_SRAMLOCK
    (#x1D (setq *sram-unlocked* 1))     ; REG_SRAMUNLOCK
    (#x0F (setq *pal-bank* 1))          ; REG_PALBANK1
    (#x1F (setq *pal-bank* 0))          ; REG_PALBANK0
    (t nil))
  nil)

(defun ng-read8 (a)
  (declare (type u32 a))
  (let ((addr (logand a #xFFFFFF)))
    (declare (type u32 addr))
    (cond ((< addr #x100000) (prom-read8 addr))
          ((< addr #x200000) (mem-read 8 (+ +ram+ (logand addr #xFFFF))))
          ((< addr #x300000) (prom-bank-read8 (- addr #x200000)))
          ((< addr #x320000) (if (= (logand addr 1) 0) *p1-cnt* *dipsw*))
          ((< addr #x340000)
           (if (= (logand addr 1) 0)
               (progn (z80-catch-up) *sound-reply*)
               #xFF))                   ; REG_STATUS_A (coins/service inactive)
          ((< addr #x380000) (if (= (logand addr 1) 0) *p2-cnt* #xFF))
          ((< addr #x3A0000)
           (if (= (logand addr 1) 0)
               (logior *status-b* (if (= *aes-mode* 1) #x30 #xB0)) ; bit 7: 1=MVS, 0=AES; bits 4-5=no memcard
               #xFF))
          ((< addr #x3C0000) #xFF)
          ((< addr #x400000)
           (let ((w (lspc-read16 (logand addr #xE))))
             (declare (type u16 w))
             (if (= (logand addr 1) 0) (ash w -8) (logand w #xFF))))
          ((< addr #x800000)
           (let ((w (pal-read16 (ash (logand addr #x1FFE) -1))))
             (declare (type u16 w))
             (if (= (logand addr 1) 0) (ash w -8) (logand w #xFF))))
          ((< addr #xC00000)
           (if (= (logand addr 1) 1)
               (mem-read 8 (+ +memcard+ (ash (logand addr #xFFE) -1)))
               #xFF))
          ((< addr #xD00000)
           (if (> *bios-size* 0)
               (mem-read 8 (+ +bios+ (mod (logand addr #x1FFFF) *bios-size*)))
               #xFF))
          ((< addr #xE00000) (mem-read 8 (+ +sram+ (logand addr #xFFFF))))
          (t (setq *unmapped* (+ *unmapped* 1)) #xFF))))

(defun ng-read16 (a)
  (declare (type u32 a))
  (let ((addr (logand a #xFFFFFE)))
    (declare (type u32 addr))
    (cond ((and (>= addr #x3C0000) (< addr #x400000)) (lspc-read16 (logand addr #xE)))
          ((and (>= addr #x400000) (< addr #x800000)) (pal-read16 (ash (logand addr #x1FFE) -1)))
          (t (logior (ash (ng-read8 addr) 8) (ng-read8 (+ addr 1)))))))

(defun ng-write8 (a v)
  (declare (type u32 a) (type u8 v))
  (let ((addr (logand a #xFFFFFF)))
    (declare (type u32 addr))
    (cond ((< addr #x100000) nil)       ; P-ROM read-only
          ((< addr #x200000)
           (let ((off (logand addr #xFFFF)))
             (declare (type u16 off))
             (mem-write 8 (+ +ram+ off) v)
             (when (= (aref *code-lines* (ash off -8)) 1) (setq *code-dirty* 1))))
          ((< addr #x300000)
           (when (>= addr #x2FFFF0)
             (let ((nb (logand v 7)))
               (declare (type u8 nb))
               (when (/= nb *prom-bank*)
                 (setq *prom-bank* nb *code-dirty* 1)))))
          ((< addr #x320000)
           ;; REG_WATCHDOG kick
           (setq *watchdog-frames* 0 *watchdog-kicks* (+ *watchdog-kicks* 1)))
          ((< addr #x340000)
           (when (= (logand addr 1) 0) (z80-send-command v)))
          ((< addr #x3A0000) nil)       ; REG_POUTPUT / LED / RTC outputs
          ((< addr #x3C0000) (sys-latch-write addr))
          ((< addr #x400000) (lspc-write16 (logand addr #xE) (logior (ash v 8) v)))
          ((< addr #x800000)
           (let* ((idx (ash (logand addr #x1FFE) -1))
                  (old (pal-read16 idx)))
             (declare (type u16 idx old))
             (pal-write16 idx (if (= (logand addr 1) 0)
                                  (logior (ash v 8) (logand old #xFF))
                                  (logior (logand old #xFF00) v)))))
          ((< addr #xC00000)
           (when (= (logand addr 1) 1)
             (mem-write 8 (+ +memcard+ (ash (logand addr #xFFE) -1)) v)))
          ((< addr #xD00000) nil)       ; BIOS read-only
          ((< addr #xE00000)
           (when (= *sram-unlocked* 1)
             (mem-write 8 (+ +sram+ (logand addr #xFFFF)) v)))
          (t (setq *unmapped* (+ *unmapped* 1)))))
  nil)

(defun ng-write16 (a v)
  (declare (type u32 a) (type u16 v))
  (let ((addr (logand a #xFFFFFE)))
    (declare (type u32 addr))
    (cond ((and (>= addr #x3C0000) (< addr #x400000)) (lspc-write16 (logand addr #xE) v))
          ((and (>= addr #x400000) (< addr #x800000)) (pal-write16 (ash (logand addr #x1FFE) -1) v))
          (t (ng-write8 addr (ash v -8)) (ng-write8 (+ addr 1) (logand v #xFF)))))
  nil)

(defun ng-peek16 (a)
  "side-effect-free 16-bit read for decoder look-ahead and --peek"
  (declare (type u32 a))
  (let ((addr (logand a #xFFFFFE)))
    (declare (type u32 addr))
    (cond ((< addr #x100000) (logior (ash (prom-read8 addr) 8) (prom-read8 (+ addr 1))))
          ((< addr #x200000) (mem-read 16 (+ +ram+ (logand addr #xFFFE))))
          ((< addr #x300000) (logior (ash (prom-bank-read8 (- addr #x200000)) 8)
                                     (prom-bank-read8 (- (+ addr 1) #x200000))))
          ((and (>= addr #x400000) (< addr #x800000)) (pal-read16 (ash (logand addr #x1FFE) -1)))
          ((and (>= addr #xC00000) (< addr #xD00000))
           (if (> *bios-size* 0)
               (mem-read 16 (+ +bios+ (mod (logand addr #x1FFFE) *bios-size*)))
               #xFFFF))
          ((and (>= addr #xD00000) (< addr #xE00000)) (mem-read 16 (+ +sram+ (logand addr #xFFFE))))
          (t 0))))

;;; ---- 68000 bus callbacks (redefining src/isa/m68k/bus.lisp) ----------------------------------

(defun m68k-bus-read8 (a)
  (declare (type u32 a))
  (let ((v (ng-read8 a)))
    (declare (type u8 v))
    (ng-cycles +bus-clocks+)
    v))

(defun m68k-bus-read16 (a)
  (declare (type u32 a))
  (let ((v (ng-read16 a)))
    (declare (type u16 v))
    (ng-cycles +bus-clocks+)
    v))

(defun m68k-bus-read32 (a)
  (declare (type u32 a))
  (let ((hi (m68k-bus-read16 a))
        (lo (m68k-bus-read16 (wrap 32 (+ a 2)))))
    (declare (type u16 hi lo))
    (logior (ash hi 16) lo)))

(defun m68k-bus-write8 (a v)
  (declare (type u32 a) (type u8 v))
  (ng-write8 a v)
  (ng-cycles +bus-clocks+)
  nil)

(defun m68k-bus-write16 (a v)
  (declare (type u32 a) (type u16 v))
  (ng-write16 a v)
  (ng-cycles +bus-clocks+)
  nil)

(defun m68k-bus-write32 (a v)
  (declare (type u32 a v))
  (m68k-bus-write16 a (ash v -16))
  (m68k-bus-write16 (wrap 32 (+ a 2)) (logand v #xFFFF))
  nil)

(defun m68k-bus-peek16 (a)
  (declare (type u32 a))
  (ng-peek16 a))

(defun m68k-bus-iack (level ivec)
  (declare (type u8 level) (type u16 ivec) (ignore level ivec))
  +ivec-autovector+)
