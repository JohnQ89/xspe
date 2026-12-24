;;;; pokey.lisp - Atari POKEY (C012294): 4-channel poly-counter audio, RNG, timers & keyboard.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): a device's registers decoded by a case. Wanted: DEFDEVREG (src/core/devreg.lisp).
;;;;
;;;; Write registers (0h..Fh):
;;;;   0/2/4/6  AUDF1..AUDF4  Channel 1..4 frequency divider
;;;;   1/3/5/7  AUDC1..AUDC4  Channel 1..4 distortion (bits 7:5), vol-only (4), volume (3:0)
;;;;   8        AUDCTL        Bit 7=9-bit poly, 6=Ch1 1.79MHz, 5=Ch3 1.79MHz, 4=Ch1+2 16-bit,
;;;;                          3=Ch3+4 16-bit, 2=HPF1, 1=HPF2, 0=15kHz base (else 64kHz)
;;;;   9        STIMER        Reload all channel dividers from AUDF
;;;;   A        SKRES         Reset serial status latches
;;;;   B        POTGO         Start paddle scan
;;;;   D        SEROUT        Serial output data
;;;;   E        IRQEN         Interrupt enable (bit 0=T1, 1=T2, 2=T4, 6=Key, 7=Break)
;;;;   F        SKCTL         Bits 1:0 = 00 holds poly counters in reset (RANDOM = FFh)
;;;;
;;;; Read registers (0h..Fh):
;;;;   0..7     POT0..POT7    Paddle counters
;;;;   8        ALLPOT        Pot completion flags
;;;;   9        KBCODE        Latched keyboard scan code
;;;;   A        RANDOM        8-bit slice of 17-bit (or 9-bit) LFSR
;;;;   D        SERIN         Serial input byte
;;;;   E        IRQST         Active-low interrupt status (0 = pending, 1 = idle)
;;;;   F        SKSTAT        Serial/keyboard status (bit 2 = 0 while key held)

(in-package :dev.audio.pokey)

(declaim (type (simple-array u8 (4)) *pokey-audf* *pokey-audc* *pokey-out*)
         (type (simple-array u32 (4)) *pokey-cnt*)
         (type (simple-array u8 (8)) *pokey-pot*)
         (type u8 *pokey-audctl* *pokey-irqen* *pokey-irqst* *pokey-skctl*
                  *pokey-skstat* *pokey-kbcode* *pokey-serin* *pokey-irq*
                  *pokey-poly4* *pokey-poly5*)
         (type u32 *pokey-poly17* *pokey-poly9* *pokey-base-cnt*)
         (type u64 *pokey-writes*))

(defparameter *pokey-audf*   (make-array 4 :element-type 'u8  :initial-element 0))
(defparameter *pokey-audc*   (make-array 4 :element-type 'u8  :initial-element 0))
(defparameter *pokey-out*    (make-array 4 :element-type 'u8  :initial-element 0))
(defparameter *pokey-cnt*    (make-array 4 :element-type 'u32 :initial-element 1))
(defparameter *pokey-pot*    (make-array 8 :element-type 'u8  :initial-element #xE4))
(defparameter *pokey-audctl* 0)
(defparameter *pokey-irqen*  0)
(defparameter *pokey-irqst*  #xFF)
(defparameter *pokey-skctl*  #x03)
(defparameter *pokey-skstat* #xFF)
(defparameter *pokey-kbcode* 0)
(defparameter *pokey-serin*  0)
(defparameter *pokey-irq*    0)
(defparameter *pokey-poly4*  #x0F)
(defparameter *pokey-poly5*  #x1F)
(defparameter *pokey-poly9*  #x1FF)
(defparameter *pokey-poly17* #x1FFFF)
(defparameter *pokey-base-cnt* 0)
(defparameter *pokey-writes* 0)

(defun pokey-update-irq ()
  "recompute POKEY IRQ line from (~IRQST & IRQEN)"
  (let ((act (if (/= (logand (logxor *pokey-irqst* #xFF) *pokey-irqen*) 0) 1 0)))
    (declare (type u8 act))
    (setq *pokey-irq* act)
    act))

(defun pokey-reload-ch (ch)
  (declare (type u8 ch))
  (setf (aref *pokey-cnt* ch) (+ (aref *pokey-audf* ch) 1))
  nil)

(defun pokey-reset ()
  "reset Atari POKEY to power-on state"
  (dotimes (i 4)
    (setf (aref *pokey-audf* i) 0
          (aref *pokey-audc* i) 0
          (aref *pokey-out* i) 0
          (aref *pokey-cnt* i) 1))
  (dotimes (i 8) (setf (aref *pokey-pot* i) #xE4))
  (setq *pokey-audctl* 0 *pokey-irqen* 0 *pokey-irqst* #xFF
        *pokey-skctl* #x03 *pokey-skstat* #xFF *pokey-kbcode* 0
        *pokey-serin* 0 *pokey-irq* 0
        *pokey-poly4* #x0F *pokey-poly5* #x1F
        *pokey-poly9* #x1FF *pokey-poly17* #x1FFFF
        *pokey-base-cnt* 0 *pokey-writes* 0)
  nil)

(defun pokey-irq-p () *pokey-irq*)

(defun pokey-set-key (code pressed)
  "latch keyboard scan CODE; PRESSED=1 raises key IRQ (bit 6) if enabled"
  (declare (type u8 code pressed))
  (if (/= pressed 0)
      (progn
        (setq *pokey-kbcode* code
              *pokey-skstat* (logand *pokey-skstat* #xFB)) ; bit 2 = 0 (key down)
        (when (logbitp 6 *pokey-irqen*)
          (setq *pokey-irqst* (logand *pokey-irqst* #xBF))
          (pokey-update-irq)))
      (setq *pokey-skstat* (logior *pokey-skstat* #x04)))
  nil)

(defun pokey-read (reg)
  "read POKEY register REG (0..15)"
  (declare (type u8 reg))
  (let ((r (logand reg #x0F)))
    (declare (type u8 r))
    (cond
      ((< r 8) (aref *pokey-pot* r))
      ((= r 8) 0)
      ((= r 9) *pokey-kbcode*)
      ((= r 10) ; RANDOM
       (if (= (logand *pokey-skctl* 3) 0)
           #xFF
           (if (logbitp 7 *pokey-audctl*)
               (logand *pokey-poly9* #xFF)
               (logand (ash *pokey-poly17* -9) #xFF))))
      ((= r 13) *pokey-serin*)
      ((= r 14) *pokey-irqst*)
      ((= r 15) *pokey-skstat*)
      (t #xFF))))

(defun pokey-write (reg val)
  "write VAL to POKEY register REG (0..15)"
  (declare (type u8 reg val))
  (setq *pokey-writes* (wrap 64 (+ *pokey-writes* 1)))
  (let ((r (logand reg #x0F)))
    (declare (type u8 r))
    (case r
      (0 (setf (aref *pokey-audf* 0) val))
      (1 (setf (aref *pokey-audc* 0) val))
      (2 (setf (aref *pokey-audf* 1) val))
      (3 (setf (aref *pokey-audc* 1) val))
      (4 (setf (aref *pokey-audf* 2) val))
      (5 (setf (aref *pokey-audc* 2) val))
      (6 (setf (aref *pokey-audf* 3) val))
      (7 (setf (aref *pokey-audc* 3) val))
      (8 (setq *pokey-audctl* val))
      (9 (dotimes (i 4) (pokey-reload-ch i)))
      (10 (setq *pokey-skstat* (logior *pokey-skstat* #xE0)))
      (11 nil) ; POTGO
      (13 (when (logbitp 4 *pokey-irqen*)
            (setq *pokey-irqst* (logand *pokey-irqst* #xEF))
            (pokey-update-irq)))
      (14 (setq *pokey-irqen* val
                *pokey-irqst* (logior *pokey-irqst* (logxor val #xFF)))
          (pokey-update-irq))
      (15 (setq *pokey-skctl* val)
          (when (= (logand val 3) 0)
            (setq *pokey-poly4* #x0F *pokey-poly5* #x1F
                  *pokey-poly9* #x1FF *pokey-poly17* #x1FFFF)))
      (t nil)))
  nil)

(defun pokey-timer-irq (ch)
  "channel CH ran out: timers 1, 2 and 4 are channels 0, 1 and 3"
  (declare (type u8 ch))
  (let ((irq-bit (case ch (0 #x01) (1 #x02) (3 #x04) (t 0))))
    (declare (type u8 irq-bit))
    (when (/= (logand *pokey-irqen* irq-bit) 0)
      (setq *pokey-irqst* (logand *pokey-irqst* (logxor #xFF irq-bit)))
      (pokey-update-irq)))
  nil)

(defvoice pokey-polys ()                ; SKCTL's low two bits 0: held at their start
  (:while (/= (logand *pokey-skctl* 3) 0))
  (:shift *pokey-poly4* :left 4 (logand (logxor (ash *pokey-poly4* -3) (ash *pokey-poly4* -2)) 1))
  (:shift *pokey-poly5* :left 5 (logand (logxor (ash *pokey-poly5* -4) (ash *pokey-poly5* -2)) 1))
  (:shift *pokey-poly9* :left 9 (logand (logxor (ash *pokey-poly9* -8) (ash *pokey-poly9* -3)) 1))
  (:shift *pokey-poly17* :left 17 (logand (logxor (ash *pokey-poly17* -16) (ash *pokey-poly17* -11)) 1)))

(defvoice pokey-base ()                 ; 64 kHz or 15 kHz
  (:every (if (logbitp 0 *pokey-audctl*) 114 28) :up *pokey-base-cnt*)
  (:pulse base))

(defvoice pokey-channel (ch 4)
  ;; AUDCTL: channels 0 and 2 may take the machine's clock (bits 6, 5); 1 and 3 the end of the one before (bits 4, 3)
  (:from ((case ch (0 (logbitp 6 *pokey-audctl*)) (2 (logbitp 5 *pokey-audctl*)) (t nil)) :clock)
         ((case ch (1 (logbitp 4 *pokey-audctl*)) (3 (logbitp 3 *pokey-audctl*)) (t nil)) (ended ch))
         (t (base)))
  (:every (+ (aref *pokey-audf* ch) 1) :down (aref *pokey-cnt* ch))
  (:pulse ended (+ ch 1))
  (:branch                              ; AUDC: bit 4 the volume alone, 7 past the 5-bit poly
   (:while (not (logbitp 4 (aref *pokey-audc* ch))))
   (:while (or (logbitp 7 (aref *pokey-audc* ch)) (logbitp 0 *pokey-poly5*)))
   (:choose (aref *pokey-out* ch)
            ((logbitp 5 (aref *pokey-audc* ch)) :square)
            ((logbitp 6 (aref *pokey-audc* ch)) :noise (logand *pokey-poly4* 1))
            ((logbitp 7 *pokey-audctl*) :noise (logand *pokey-poly9* 1))
            (t :noise (logand *pokey-poly17* 1))))
  (:do (pokey-timer-irq ch))
  (:square (or (logbitp 4 (aref *pokey-audc* ch)) (= (aref *pokey-out* ch) 1))
           (* 256 (logand (aref *pokey-audc* ch) #x0F))))

(defsoundchip pokey :divider 1 :reset (pokey-reset) :step (pokey-step) :out ((pokey-sample))
  :voices (pokey-polys pokey-base pokey-channel))

(defun pokey-step-cycles (cycles)
  "advance POKEY by CYCLES 1.79 MHz clocks"
  (declare (type u32 cycles))
  (dotimes (i cycles) (pokey-step))
  nil)
