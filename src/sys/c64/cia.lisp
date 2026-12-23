;;;; cia.lisp - MOS 6526 CIA1 ($DC00, IRQ) and CIA2 ($DD00, NMI and VIC-II bank select).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): a device's registers decoded by a case. Wanted: DEFDEVREG (src/core/devreg.lisp).
;;;;
;;;; Each 6526 provides two 8-bit I/O ports (PRA/PRB + DDRA/DDRB), two
;;;; 16-bit count-down timers (Timer A and Timer B, supporting continuous,
;;;; one-shot, and Timer B counting Timer A underflows), and an Interrupt
;;;; Control Register (ICR: read returns and clears pending flags; write
;;;; sets or clears mask bits according to bit 7).
;;;;
;;;; CIA1 drives CPU IRQ and reads joystick port 2 on PRA / port 1 on PRB.
;;;; CIA2 drives CPU NMI (rising edge on active flag) and selects the
;;;; VIC-II's 16 KiB memory bank via PRA bits 1..0 (inverted).

(in-package :sys.c64)

(defstruct (cia (:conc-name cia-))
  (pra #xFF :type u8) (prb #xFF :type u8)
  (ddra 0 :type u8) (ddrb 0 :type u8)
  (ta #xFFFF :type u16) (ta-latch #xFFFF :type u16)
  (tb #xFFFF :type u16) (tb-latch #xFFFF :type u16)
  (tod0 0 :type u8) (tod1 0 :type u8) (tod2 0 :type u8) (tod3 0 :type u8)
  (sdr 0 :type u8)
  (icr-data 0 :type u8) (icr-mask 0 :type u8)
  (cra 0 :type u8) (crb 0 :type u8)
  (irq-out 0 :type u8))

(declaim (type cia *cia1* *cia2*) (type u8 *joy1* *joy2*))
(defvar *cia1* (make-cia))
(defvar *cia2* (make-cia))
(defparameter *joy1* #xFF)              ; active-low joystick port 1 (bits 0..4: U D L R Fire)
(defparameter *joy2* #xFF)              ; active-low joystick port 2

(declaim (notinline c64-update-irq))
(defun c64-update-irq () nil)

(defun c64-joy-set (port bits)
  "map abstract HID pad bits (0=Up 1=Down 2=Left 3=Right 4=Fire) to active-low C64 joystick port"
  (declare (type u8 port) (type u16 bits))
  (let ((v (logxor #xFF (logand bits #x1F))))
    (declare (type u8 v))
    (if (= port 0) (setq *joy2* v) (setq *joy1* v)))
  nil)

(defun cia-reset-one (c)
  (declare (type cia c))
  (setf (cia-pra c) #xFF (cia-prb c) #xFF (cia-ddra c) 0 (cia-ddrb c) 0
        (cia-ta c) #xFFFF (cia-ta-latch c) #xFFFF
        (cia-tb c) #xFFFF (cia-tb-latch c) #xFFFF
        (cia-tod0 c) 0 (cia-tod1 c) 0 (cia-tod2 c) 0 (cia-tod3 c) 0
        (cia-sdr c) 0 (cia-icr-data c) 0 (cia-icr-mask c) 0
        (cia-cra c) 0 (cia-crb c) 0 (cia-irq-out c) 0)
  nil)

(defun cia-power-on ()
  (cia-reset-one *cia1*)
  (cia-reset-one *cia2*)
  ;; CIA2 PRA bits 1..0 = 11b -> VIC bank 0 ($0000-$3FFF)
  (setf (cia-ddra *cia2*) #x3F (cia-pra *cia2*) #x03)
  (setq *joy1* #xFF *joy2* #xFF)
  nil)

(defun cia-vic-bank ()
  "VIC-II 16 KiB bank base address selected by CIA2 PRA bits 1..0 (inverted)"
  (let* ((c *cia2*)
         (eff (logior (logand (cia-pra c) (cia-ddra c))
                      (logand #xFF (wrap 8 (lognot (cia-ddra c)))))))
    (declare (type u8 eff))
    (* (logxor (logand eff 3) 3) #x4000)))

(defun cia-update-line (c is-nmi)
  (declare (type cia c) (type u8 is-nmi))
  (let ((active (if (/= (logand (cia-icr-data c) (cia-icr-mask c) #x1F) 0) 1 0))
        (prev (cia-irq-out c)))
    (declare (type u8 active prev))
    (setf (cia-irq-out c) active)
    (if (= is-nmi 1)
        (when (and (= active 1) (= prev 0))
          (setf (m6502-nmi *cpu*) 1))
        (c64-update-irq)))
  nil)

(defun cia-tick-one (c is-nmi)
  "advance one CPU clock cycle for CIA C"
  (declare (type cia c) (type u8 is-nmi))
  (let ((ta-under 0))
    (declare (type u8 ta-under))
    ;; Timer A: ticks on PHI2 when CRA bit 0 = 1 and bit 5 = 0
    (when (and (= (logand (cia-cra c) #x21) 1))
      (if (= (cia-ta c) 0)
          (progn
            (setq ta-under 1)
            (setf (cia-ta c) (cia-ta-latch c)
                  (cia-icr-data c) (logior (cia-icr-data c) 1))
            (when (logbitp 3 (cia-cra c))
              (setf (cia-cra c) (logandc2 (cia-cra c) 1)))
            (cia-update-line c is-nmi))
          (setf (cia-ta c) (- (cia-ta c) 1))))
    ;; Timer B: ticks on PHI2 (bits 6..5 = 00) or Timer A underflow (bits 6..5 = 10)
    (let ((crb (cia-crb c)))
      (declare (type u8 crb))
      (when (logbitp 0 crb)
        (let ((mode (logand (ash crb -5) 3)))
          (declare (type u8 mode))
          (when (or (= mode 0) (and (= mode 2) (= ta-under 1)))
            (if (= (cia-tb c) 0)
                (progn
                  (setf (cia-tb c) (cia-tb-latch c)
                        (cia-icr-data c) (logior (cia-icr-data c) 2))
                  (when (logbitp 3 crb)
                    (setf (cia-crb c) (logandc2 crb 1)))
                  (cia-update-line c is-nmi))
                (setf (cia-tb c) (- (cia-tb c) 1))))))))
  nil)

(defun cia-tick ()
  (cia-tick-one *cia1* 0)
  (cia-tick-one *cia2* 1)
  nil)

(defun cia-read (c reg is-cia2)
  (declare (type cia c) (type u8 reg is-cia2))
  (case (logand reg #xF)
    (#x0 (let ((in (if (= is-cia2 0) *joy2* #xFF)))
           (declare (type u8 in))
           (logior (logand (cia-pra c) (cia-ddra c))
                   (logand in (wrap 8 (lognot (cia-ddra c)))))))
    (#x1 (let ((in (if (= is-cia2 0) *joy1* #xFF)))
           (declare (type u8 in))
           (logior (logand (cia-prb c) (cia-ddrb c))
                   (logand in (wrap 8 (lognot (cia-ddrb c)))))))
    (#x2 (cia-ddra c))
    (#x3 (cia-ddrb c))
    (#x4 (logand (cia-ta c) #xFF))
    (#x5 (ash (cia-ta c) -8))
    (#x6 (logand (cia-tb c) #xFF))
    (#x7 (ash (cia-tb c) -8))
    (#x8 (cia-tod0 c))
    (#x9 (cia-tod1 c))
    (#xA (cia-tod2 c))
    (#xB (cia-tod3 c))
    (#xC (cia-sdr c))
    (#xD (let ((v (logior (logand (cia-icr-data c) #x1F)
                          (if (= (cia-irq-out c) 1) #x80 0))))
           (declare (type u8 v))
           (setf (cia-icr-data c) 0)
           (cia-update-line c is-cia2)
           v))
    (#xE (logand (cia-cra c) #xEF))
    (t (logand (cia-crb c) #xEF))))

(defun cia-write (c reg v is-cia2)
  (declare (type cia c) (type u8 reg v is-cia2))
  (case (logand reg #xF)
    (#x0 (setf (cia-pra c) v))
    (#x1 (setf (cia-prb c) v))
    (#x2 (setf (cia-ddra c) v))
    (#x3 (setf (cia-ddrb c) v))
    (#x4 (setf (cia-ta-latch c) (logior (logand (cia-ta-latch c) #xFF00) v)))
    (#x5 (setf (cia-ta-latch c) (logior (logand (cia-ta-latch c) #x00FF) (ash v 8)))
         (unless (logbitp 0 (cia-cra c)) (setf (cia-ta c) (cia-ta-latch c))))
    (#x6 (setf (cia-tb-latch c) (logior (logand (cia-tb-latch c) #xFF00) v)))
    (#x7 (setf (cia-tb-latch c) (logior (logand (cia-tb-latch c) #x00FF) (ash v 8)))
         (unless (logbitp 0 (cia-crb c)) (setf (cia-tb c) (cia-tb-latch c))))
    (#x8 (setf (cia-tod0 c) v))
    (#x9 (setf (cia-tod1 c) v))
    (#xA (setf (cia-tod2 c) v))
    (#xB (setf (cia-tod3 c) v))
    (#xC (setf (cia-sdr c) v))
    (#xD (if (logbitp 7 v)
             (setf (cia-icr-mask c) (logior (cia-icr-mask c) (logand v #x1F)))
             (setf (cia-icr-mask c) (logandc2 (cia-icr-mask c) (logand v #x1F))))
         (cia-update-line c is-cia2))
    (#xE (setf (cia-cra c) (logand v #xEF))
         (when (logbitp 4 v) (setf (cia-ta c) (cia-ta-latch c))))
    (t (setf (cia-crb c) (logand v #xEF))
       (when (logbitp 4 v) (setf (cia-tb c) (cia-tb-latch c)))))
  nil)
