;;;; main.lisp - CDC Cyber 205 executable kit: bit-addressed 64-bit memory, vector pipes, station console.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(defpackage :sys.cy205.main
  (:use :cl :core :lib :isa.cy200 :sys.cy205 :run))

(in-package :sys.cy205.main)

(declaim (type u32 *opt-org* *opt-start* *opt-mon* *opt-input* *opt-dump*))
(defparameter *opt-org* 0)
(defparameter *opt-start* #xFFFFFFFF)
(defparameter *opt-mon* 1)
(defparameter *opt-input* arg-none)
(defparameter *opt-dump* #xFFFFFFFF)

(define-machine-options "IMAGE: a Cyber 205 hex image (big-endian bytes/32-bit parcels/64-bit words, \"@HEXBYTE\" origins, \"#\" comments)"
  (:number "--org" *opt-org* "BYTE" "default virtual byte address of IMAGE's first byte in decimal (default 0)" :range (0 262140))
  (:number "--start" *opt-start* "BYTE" "initial byte address for P (converted to bit address P = BYTE*8; default: --org)" :range (0 262140))
  (:number "--mon" *opt-mon* "0|1" "initial Monitor mode flag (default 1)" :range (0 1))
  (:path "--input" *opt-input* "FILE" "station processor channel input bytes (default: none)")
  (:number "--dump" *opt-dump* "WORD" "at the end: print 4 64-bit words from physical word index WORD in hex (default: none)" :range (0 32764)))

(defconstant +slice+      100000)
(defconstant +text-buf+   #x02100000)
(defconstant +text-room+  #x00F00000)

(define-state :packages (:sys.cy205 :sys.cy205.main))

(defun apply-options ()
  (setq *fmt-verbose* (min *opt-log* 3)
        *opt-no-gpu* 1
        *con-host-echo* 1)
  nil)

(define-machine-counters :frames *slices* :insns *insns* :clock *insns* :loaded ((apply-options)))

(defun machine-peek (address)
  "low 32 bits of physical 64-bit word at word index ADDRESS"
  (declare (type u32 address))
  (if (< address +ram-words+) (wrap 32 (cy205-phys-word address)) 0))

(define-machine-files "cy205" (+text-buf+ +text-room+)
  :before ((apply-options)
           ;; P is a bit address, the option a byte's
           (cy205-power-on 1 (ash (wrap 64 (if (= *opt-start* #xFFFFFFFF) *opt-org* *opt-start*)) 3)
                           (wrap 8 *opt-mon*)))
  :image (cy205-load-hex-bytes *opt-org*)
  :streams (("--input" *opt-input* 1024 cy205-con-load-bytes))
  :loaded (*loaded* "bytes"))

(define-machine-frame cy205-run-sys nil nil *insn-limit* :slice (+slice+ *slices*)
  :ends ((:exit (= (cy200-exc *cpu*) +exc-halt+))
         (:fault (/= (cy200-exc *cpu*) +exc-none+)
                 "cy205: exception " (udec (cy200-exc *cpu*)) " at P " (hex (cy200-p *cpu*) 12)
                 " faddr " (hex (cy200-faddr *cpu*) 12))))

(define-machine-report "cy205"
  :line ("P " (hex (cy200-p *cpu*) 12) " R1 " (hex (aref (cy200-r *cpu*) 1) 16)
         " R2 " (hex (aref (cy200-r *cpu*) 2) 16) " R20 " (hex (aref (cy200-r *cpu*) 20) 16))
  :dump ((w *opt-dump* 4 1) (< w +ram-words+) (hex (cy205-phys-word w) 16)))

(define-machine-entry)
