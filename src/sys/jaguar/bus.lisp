;;;; bus.lisp - Atari Jaguar 24-bit memory map and m68k bus hooks (XSPE_M68K_BUS).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#1259): this machine's bus, its regions tested in code. Wanted: DEFBUSMAP.

(in-package :sys.jaguar)

(declaim (type u64 *jag-unmapped*)
         (type u8 *boot-loaded*))
(defparameter *jag-unmapped* 0)
(defparameter *boot-loaded* 0)

(defun bus-reset ()
  (setq *jag-unmapped* 0)
  nil)

(defun jag-read8 (addr)
  (declare (type u32 addr))
  (let ((a (logand addr #xFFFFFF)))
    (declare (type u32 a))
    (cond
      ((and (< a +boot-size+) (= (logand *memcon1* 1) 0) (= *boot-loaded* 1))
       (mem-read 8 (+ +boot-base+ a)))
      ((< a +dram-size+) (mem-read 8 (+ +dram-base+ a)))
      ((and (>= a +cart-base+) (< a (+ +cart-base+ +cart-size+)))
       (mem-read 8 a))
      ((and (>= a +boot-base+) (< a (+ +boot-base+ +boot-size+)))
       (mem-read 8 a))
      ((and (>= a #xF00000) (< a #xF10000))
       (let ((w (tom-read16 (logand a #xFFFE))))
         (declare (type u16 w))
         (if (= (logand a 1) 0) (ldb (byte 8 8) w) (ldb (byte 8 0) w))))
      ((and (>= a #xF10000) (< a #xF20000))
       (let ((w (jerry-read16 (logand a #xFFFE))))
         (declare (type u16 w))
         (if (= (logand a 1) 0) (ldb (byte 8 8) w) (ldb (byte 8 0) w))))
      (t (setq *jag-unmapped* (+ *jag-unmapped* 1)) 0))))

(defun jag-write8 (addr v)
  (declare (type u32 addr) (type u8 v))
  (let ((a (logand addr #xFFFFFF)))
    (declare (type u32 a))
    (cond
      ((< a +dram-size+) (mem-write 8 (+ +dram-base+ a) v))
      ((and (>= a +cart-base+) (< a (+ +cart-base+ +cart-size+))) nil) ; Cart ROM read-only
      ((and (>= a +boot-base+) (< a (+ +boot-base+ +boot-size+))) nil) ; Boot ROM read-only
      ((and (>= a #xF03000) (< a #xF04000)) (gpu-sram-w8 (- a #xF03000) v))
      ((and (>= a #xF1B000) (< a #xF1D000)) (jerry-sram-w8 (- a #xF1B000) v))
      ((and (>= a #xF00000) (< a #xF10000))
       (tom-write16 (logand a #xFFFE) (if (= (logand a 1) 0) (ash v 8) v)))
      ((and (>= a #xF10000) (< a #xF20000))
       (jerry-write16 (logand a #xFFFE) (if (= (logand a 1) 0) (ash v 8) v)))
      (t (setq *jag-unmapped* (+ *jag-unmapped* 1)))))
  nil)

(defun jag-read16 (addr)
  (declare (type u32 addr))
  (let ((a (logand addr #xFFFFFE)))
    (declare (type u32 a))
    (cond
      ((and (< a +boot-size+) (= (logand *memcon1* 1) 0) (= *boot-loaded* 1))
       (mem-read 16 (+ +boot-base+ a)))
      ((< a +dram-size+) (mem-read 16 (+ +dram-base+ a)))
      ((and (>= a +cart-base+) (< a (+ +cart-base+ +cart-size+)))
       (mem-read 16 a))
      ((and (>= a +boot-base+) (< a (+ +boot-base+ +boot-size+)))
       (mem-read 16 a))
      ((and (>= a #xF00000) (< a #xF10000)) (tom-read16 (- a #xF00000)))
      ((and (>= a #xF10000) (< a #xF20000)) (jerry-read16 (- a #xF10000)))
      (t (setq *jag-unmapped* (+ *jag-unmapped* 1)) 0))))

(defun jag-write16 (addr v)
  (declare (type u32 addr) (type u16 v))
  (let ((a (logand addr #xFFFFFE)))
    (declare (type u32 a))
    (cond
      ((< a +dram-size+) (mem-write 16 (+ +dram-base+ a) v))
      ((and (>= a +cart-base+) (< a (+ +cart-base+ +cart-size+))) nil)
      ((and (>= a +boot-base+) (< a (+ +boot-base+ +boot-size+))) nil)
      ((and (>= a #xF00000) (< a #xF10000)) (tom-write16 (- a #xF00000) v))
      ((and (>= a #xF10000) (< a #xF20000)) (jerry-write16 (- a #xF10000) v))
      (t (setq *jag-unmapped* (+ *jag-unmapped* 1)))))
  nil)

(defun jag-read32 (addr)
  (declare (type u32 addr))
  (logior (ash (jag-read16 addr) 16) (jag-read16 (wrap 32 (+ addr 2)))))

(defun jag-write32 (addr v)
  (declare (type u32 addr v))
  (jag-write16 addr (ldb (byte 16 16) v))
  (jag-write16 (wrap 32 (+ addr 2)) (ldb (byte 16 0) v))
  nil)

(defun jag-peek16 (addr)
  (declare (type u32 addr))
  (let ((a (logand addr #xFFFFFE)))
    (declare (type u32 a))
    (cond
      ((and (< a +boot-size+) (= (logand *memcon1* 1) 0) (= *boot-loaded* 1))
       (mem-read 16 (+ +boot-base+ a)))
      ((< a +dram-size+) (mem-read 16 (+ +dram-base+ a)))
      ((and (>= a +cart-base+) (< a (+ +cart-base+ +cart-size+))) (mem-read 16 a))
      ((and (>= a +boot-base+) (< a (+ +boot-base+ +boot-size+))) (mem-read 16 a))
      (t (jag-read16 a)))))

(defun jag-peek32 (addr)
  (declare (type u32 addr))
  (logior (ash (jag-peek16 addr) 16) (jag-peek16 (wrap 32 (+ addr 2)))))

;;; ---- XSPE_M68K_BUS hooks -------------------------------------------------------------------

(defun m68k-bus-read8 (a)
  (declare (type u32 a))
  (let ((v (jag-read8 a)))
    (declare (type u8 v))
    (jag-cycles +bus-clocks+)
    v))

(defun m68k-bus-read16 (a)
  (declare (type u32 a))
  (let ((v (jag-read16 a)))
    (declare (type u16 v))
    (jag-cycles +bus-clocks+)
    v))

(defun m68k-bus-read32 (a)
  (declare (type u32 a))
  (let ((hi (m68k-bus-read16 a))
        (lo (m68k-bus-read16 (wrap 32 (+ a 2)))))
    (declare (type u16 hi lo))
    (logior (ash hi 16) lo)))

(defun m68k-bus-write8 (a v)
  (declare (type u32 a) (type u8 v))
  (jag-write8 a v)
  (jag-cycles +bus-clocks+)
  nil)

(defun m68k-bus-write16 (a v)
  (declare (type u32 a) (type u16 v))
  (jag-write16 a v)
  (jag-cycles +bus-clocks+)
  nil)

(defun m68k-bus-write32 (a v)
  (declare (type u32 a v))
  (m68k-bus-write16 a (ash v -16))
  (m68k-bus-write16 (wrap 32 (+ a 2)) (logand v #xFFFF))
  nil)

(defun m68k-bus-peek16 (a)
  (declare (type u32 a))
  (jag-peek16 a))

(defun m68k-bus-iack (level ivec)
  (declare (type u8 level) (type u16 ivec) (ignore level ivec))
  +tom-vector+)
