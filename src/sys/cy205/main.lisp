;;;; main.lisp - CDC Cyber 205 executable kit: bit-addressed 64-bit memory, vector pipes, station console.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): the machine's frame, a copy a machine. Wanted: one of the family.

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
(defconstant +stage-path+ #x02000000)
(defconstant +stage-room+ #x0000F000)
(defconstant +text-buf+   #x02100000)
(defconstant +text-room+  #x00F00000)

(define-state :packages (:sys.cy205 :sys.cy205.main))

(defun apply-options ()
  (setq *fmt-verbose* (min *opt-log* 3)
        *opt-no-gpu* 1
        *con-host-echo* 1)
  nil)

(defun virtual-usec () (* *insns* 1))
(define-machine-counters :frames *slices* :insns *insns* :clock (virtual-usec) :loaded ((apply-options)))

(defun machine-peek (address)
  "low 32 bits of physical 64-bit word at word index ADDRESS"
  (declare (type u32 address))
  (if (< address +ram-words+) (wrap 32 (cy205-phys-word address)) 0))

(defun open-arg (i)
  (declare (type u32 i))
  (let ((n (host-arg i +stage-path+ +stage-room+)))
    (if (or (<= n 0) (>= n +stage-room+))
        -1
        (host-file-open +stage-path+ (wrap 32 n)))))

(defun load-image-file (i)
  (declare (type u32 i))
  (let ((h (open-arg i)))
    (if (< h 0)
        (progn (say 0 "cy205: the image does not open") fmt-e-io)
        (let ((size (host-file-size h)))
          (if (or (< size 0) (> size +text-room+) (/= (host-file-read h 0 +text-buf+ (wrap 32 size)) size))
              (progn (host-file-close h) (say 0 "cy205: the image does not read whole") fmt-e-io)
              (progn
                (host-file-close h)
                (cy205-load-hex-bytes +text-buf+ (wrap 32 size) *opt-org*)))))))

(defun load-input-file (i)
  (declare (type u32 i))
  (let ((h (open-arg i)))
    (if (< h 0)
        (progn (say 0 "cy205: --input does not open") fmt-e-io)
        (let ((size (host-file-size h)))
          (if (or (< size 0) (> size 1024) (and (> size 0) (/= (host-file-read h 0 +text-buf+ (wrap 32 size)) size)))
              (progn (host-file-close h) (say 0 "cy205: --input does not read (max 1024 bytes)") fmt-e-io)
              (progn
                (host-file-close h)
                (cy205-con-load-bytes +text-buf+ (wrap 32 size))
                fmt-ok))))))

(defun machine-boot ()
  (apply-options)
  (let ((start-byte (if (= *opt-start* #xFFFFFFFF) *opt-org* *opt-start*)))
    (declare (type u32 start-byte))
    (cy205-power-on 1 (ash (wrap 64 start-byte) 3) (wrap 8 *opt-mon*))
    (let ((r (load-image-file *opt-image*)))
      (when (and (= r fmt-ok) (/= *opt-input* arg-none))
        (setq r (load-input-file *opt-input*)))
      (when (= r fmt-ok)
        (say 1 "cy205: " (udec *loaded*) " bytes loaded"))
      r)))

(defun machine-run (until)
  (declare (type u64 until) (ignorable until))
  (let ((cpu *cpu*))
    (declare (type cy200 cpu))
    (setq *insn-limit* *opt-insns*)
    (cy205-run-sys +slice+)
    (setq *slices* (+ *slices* 1))
    (cond
      ((= (cy200-exc cpu) +exc-halt+) +run-exit+)
      ((/= (cy200-exc cpu) +exc-none+)
       (say 0 "cy205: exception " (udec (cy200-exc cpu)) " at P " (hex (cy200-p cpu) 12)
            " faddr " (hex (cy200-faddr cpu) 12))
       +run-fault+)
      (t +run-go+))))

(defun machine-exit-status () 0)

(defun registers ()
  (let ((cpu *cpu*))
    (declare (type cy200 cpu))
    (host-write-string "cy205: P ")
    (host-write-hex (cy200-p cpu) 12)
    (host-write-string " R1 ")
    (host-write-hex (aref (cy200-r cpu) 1) 16)
    (host-write-string " R2 ")
    (host-write-hex (aref (cy200-r cpu) 2) 16)
    (host-write-string " R20 ")
    (host-write-hex (aref (cy200-r cpu) 20) 16)
    (host-newline))
  nil)

(defun machine-status ()
  (say 0 "ok slice " (udec *slices*) " insns " (udec *insns*))
  (registers))

(defun machine-summary (real-us)
  (declare (type u64 real-us) (ignorable real-us))
  (say 1 "run: instructions " (udec *insns*))
  (registers)
  (unless (= *opt-dump* #xFFFFFFFF)
    (host-write-string "words")
    (dotimes (i 4)
      (let ((w (+ *opt-dump* i)))
        (declare (type u32 w))
        (when (< w +ram-words+)
          (host-write-string " ")
          (host-write-hex (cy205-phys-word w) 16))))
    (host-newline))
  nil)

(define-machine-entry)
