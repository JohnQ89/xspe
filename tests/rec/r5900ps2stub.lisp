;;;; r5900ps2stub.lisp - minimal sys.ps2 stub for tests/rec/r5900ppc.lisp (modeled on vrn64.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(defpackage :sys.ps2
  (:use :cl :core :isa.mips))
;; read by src/rec/ps2.lisp's part for the IOP, which this build of one CPU leaves out
(defpackage :sys.ps2.iopram
  (:use :cl :core))

(in-package :sys.ps2)

(declaim (type u64 *ee-insns*))
(defparameter *ee-insns* 0)

(define-code-watch :base 0 :bytes #x2000000 :views (0 #x80000000))

(declaim (notinline cpu-steps))
(defun cpu-steps (cpu max)
  (declare (type mips cpu) (type u32 max) (ignore max))
  (r5900-step cpu)
  (setq *ee-insns* (+ *ee-insns* 1))
  1)

;; Map EE RAM [0..32 MiB) and scratchpad [0x70000000..0x70004000) -> 0x2000..0x5FFF in PS2 little-endian order
(defun r59-stub-addr (a mask)
  (declare (type u32 a mask))
  (if (and (>= a #x70000000) (< a #x70004000))
      (+ #x2000 (logand a (logand #x3FFF mask)))
      (logand a mask)))

(defun isa.mips:mips-bus-read8 (a)
  (declare (type u32 a))
  (mem-read 8 (r59-stub-addr a #x1FFFFFF)))

(defun isa.mips:mips-bus-read16 (a)
  (declare (type u32 a))
  (bswap 16 (mem-read 16 (r59-stub-addr a #x1FFFFFE))))

(defun isa.mips:mips-bus-read32 (a)
  (declare (type u32 a))
  (bswap 32 (mem-read 32 (r59-stub-addr a #x1FFFFFC))))

(defun isa.mips:mips-bus-read64 (a)
  (declare (type u32 a))
  (bswap 64 (mem-read 64 (r59-stub-addr a #x1FFFFF8))))

(defun isa.mips:mips-bus-write8 (a lines)
  (declare (type u32 a lines))
  (mem-write 8 (r59-stub-addr a #x1FFFFFF) (ldb (byte 8 (* 8 (logand a 3))) lines))
  nil)

(defun isa.mips:mips-bus-write16 (a lines)
  (declare (type u32 a lines))
  (let ((v (ldb (byte 16 (* 8 (logand a 2))) lines)))
    (mem-write 16 (r59-stub-addr a #x1FFFFFE) (bswap 16 v)))
  nil)

(defun isa.mips:mips-bus-write32 (a v)
  (declare (type u32 a v))
  (mem-write 32 (r59-stub-addr a #x1FFFFFC) (bswap 32 v))
  nil)

(defun isa.mips:mips-bus-write64 (a v)
  (declare (type u32 a) (type u64 v))
  (mem-write 64 (r59-stub-addr a #x1FFFFF8) (bswap 64 v))
  nil)

(defun isa.mips:mips-bus-fetch32 (a)
  (declare (type u32 a))
  (bswap 32 (mem-read 32 (logand a #x1FFFFFC))))
