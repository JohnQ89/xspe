;;;; main.lisp - NEC PC-FX as an executable kit.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(defpackage :sys.pcfx.main
  (:use :cl :core :lib :isa.v810 :sys.pcfx :run))

(in-package :sys.pcfx.main)

(declaim (type u64 *opt-hash*))
(defparameter *opt-hash* 0)

(define-machine-options "IMAGE: a NEC PC-FX 1 MiB BIOS ROM, V810 ELF32 or flat V810 binary"
  (:number "--frame-hash" *opt-hash* "N" "print a hash of the screen every N frames (default 0: never)"))

(define-state :packages (:sys.pcfx))

(defun apply-options ()
  (setq *fmt-verbose* (min *opt-log* 3)
        *hash-every* *opt-hash*)
  nil)

(defun virtual-usec () (pcfx-clock-usec))
(defun machine-size () (pcfx-size))
(define-machine-counters :frames *frames* :insns *insns* :clock (virtual-usec) :loaded ((apply-options)))

(defun machine-peek (address)
  "Little-endian 32-bit peek at 32-bit V810 memory ADDRESS (e.g. 0x00001000 in Main RAM)."
  (declare (type u32 address))
  (pcfx-peek32 address))

(defun machine-boot ()
  (apply-options)
  (let ((r (pcfx-load-file *opt-image*)))
    (when (= r fmt-ok) (pcfx-power-on))
    r))

(defun machine-open ()
  (present:present-video-mode +screen-w+ +screen-h+ 4 3)
  0)

(define-machine-frame pcfx-run *pcfx-stop* *frame-limit* *insn-limit*)

(defun machine-status ()
  (say 0 "ok frame " (udec *frames*) " insns " (udec *insns*)
       " line " (udec *scanline*) " pc " (hex (v810-pc *cpu*) 8))
  nil)

(defun machine-summary (real-us)
  (declare (type u64 real-us))
  (let ((virtual (virtual-usec)))
    (say 0 "run: instructions " (udec *insns*) ", cycles " (udec *cycles*)
         ", frames " (udec *frames*) ", dmas " (udec *vdc-dmas*)
         ", pc " (hex (v810-pc *cpu*) 8))
    (say-run-times virtual real-us *frames* *insns*))
  nil)

(define-machine-entry)
