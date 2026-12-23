;;;; main.lisp - Amiga 500 (OCS) as an executable kit.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(defpackage :sys.amiga.main
  (:use :cl :core :lib :isa.m68k :sys.amiga :run))

(in-package :sys.amiga.main)

(declaim (type u64 *opt-hash*)
         (type u32 *opt-kick*))
(defparameter *opt-hash* 0)
(defparameter *opt-kick* arg-none)

(define-machine-options "IMAGE: an AmigaDOS Hunk executable or raw 68000 binary"
  (:number "--frame-hash" *opt-hash* "N" "print a hash of the screen every N frames (default 0: never)")
  (:path "--kickstart" *opt-kick* "FILE" "optional 256 KiB or 512 KiB Kickstart ROM"))

(define-state :packages (:sys.amiga))

(defun apply-options ()
  (setq *fmt-verbose* (min *opt-log* 3)
        *hash-every* *opt-hash*)
  nil)

(defun virtual-usec () (amiga-clock-usec))
(defun machine-size () (amiga-size))
(define-machine-counters :frames *frames* :insns *insns* :clock (virtual-usec) :loaded ((apply-options)))

(defun machine-peek (address)
  (declare (type u32 address))
  (ami-peek32 address))

(defun machine-boot ()
  (apply-options)
  (amiga-reset)
  (let ((r 0))
    (declare (type (signed-byte 32) r))
    (when (/= *opt-kick* arg-none)
      (setq r (amiga-load-kickstart *opt-kick*)))
    (when (= r 0)
      (setq r (amiga-load-file *opt-image*)))
    (when (= r 0) (amiga-boot))
    r))

(defun machine-open ()
  (present:present-video-mode +screen-w+ +screen-h+ 4 3)
  0)

(define-machine-frame amiga-run *amiga-stop* *frame-limit* *insn-limit*)

(defun machine-status ()
  (say 0 "ok frame " (udec *frames*) " insns " (udec *insns*)
       " line " (udec *scanline*) " pc " (hex (m68k-pc *cpu*) 6)
       " blits " (udec *blits-run*))
  nil)

(defun machine-summary (real-us)
  (declare (type u64 real-us))
  (let ((virtual (virtual-usec)))
    (say 0 "run: instructions " (udec *insns*) ", frames " (udec *frames*)
         ", blits " (udec *blits-run*) ", copper " (udec *cop-insns*)
         ", pc " (hex (m68k-pc *cpu*) 6))
    (say-run-times virtual real-us *frames* *insns*))
  nil)

(define-machine-entry)
