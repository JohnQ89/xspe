;;;; main.lisp - Atari Jaguar as an executable kit.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(defpackage :sys.jaguar.main
  (:use :cl :core :lib :isa.m68k :sys.jaguar :run))

(in-package :sys.jaguar.main)

(declaim (type u64 *opt-hash*)
         (type u32 *opt-boot*))
(defparameter *opt-hash* 0)
(defparameter *opt-boot* arg-none)

(define-machine-options "IMAGE: a Jaguar cartridge ROM (.j64/.rom), DRI/ABS (.abs) or raw 68000 binary"
  (:number "--frame-hash" *opt-hash* "N" "print a hash of the 320x240 display every N frames (default 0: never)")
  (:path "--boot-rom" *opt-boot* "FILE" "optional 128 KiB Jaguar Boot ROM ($E00000)"))

(define-state :packages (:sys.jaguar))

(defun apply-options ()
  (setq *fmt-verbose* (min *opt-log* 3)
        *hash-every* *opt-hash*)
  nil)

(defun virtual-usec () (jaguar-clock-usec))
(defun machine-size () (jaguar-size))
(define-machine-counters :frames *frames* :insns *insns* :clock (virtual-usec) :loaded ((apply-options)))

(defun machine-peek (address)
  (declare (type u32 address))
  (jag-peek32 address))

(defun machine-boot ()
  (apply-options)
  (jaguar-reset)
  (let ((r 0))
    (declare (type (signed-byte 32) r))
    (when (/= *opt-boot* arg-none)
      (setq r (jaguar-load-bootrom *opt-boot*)))
    (when (= r 0)
      (setq r (jaguar-load-file *opt-image*)))
    (when (= r 0) (jaguar-boot))
    r))

(defun machine-open ()
  (present:present-video-mode +screen-w+ +screen-h+ 4 3)
  0)

(define-machine-frame jaguar-run *jag-stop* *frame-limit* *insn-limit*)

(defun machine-status ()
  (say 0 "ok frame " (udec *frames*) " insns " (udec *insns*)
       " line " (udec *scanline*) " pc " (hex (m68k-pc *cpu*) 6)
       " op " (udec *op-objects*) " blits " (udec *blits-run*))
  nil)

(defun machine-summary (real-us)
  (declare (type u64 real-us))
  (let ((virtual (virtual-usec)))
    (say 0 "run: instructions " (udec *insns*) ", frames " (udec *frames*)
         ", op " (udec *op-objects*) ", blits " (udec *blits-run*)
         ", vi " (udec *vi-irqs*) ", pc " (hex (m68k-pc *cpu*) 6))
    (say-run-times virtual real-us *frames* *insns*))
  nil)

(define-machine-entry)
