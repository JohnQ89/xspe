;;;; main.lisp - the CDC 3300 as an executable kit: 262K 24-bit paged core, Page Index File,
;;;;             data channels, console typewriter, paper tape and card reader.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): the machine's frame, a copy a machine. Wanted: one of the family.

(defpackage :sys.cdc3300.main
  (:use :cl :core :lib :isa.cdc48 :sys.cdc3300 :run))

(in-package :sys.cdc3300.main)

(declaim (type u32 *opt-org* *opt-start* *opt-bank* *opt-keys* *opt-input* *opt-cards* *opt-dump*))
(defparameter *opt-org* 0)
(defparameter *opt-start* #xFFFFFFFF)
(defparameter *opt-bank* 0)
(defparameter *opt-keys* 1)
(defparameter *opt-input* arg-none)
(defparameter *opt-cards* arg-none)
(defparameter *opt-dump* #xFFFFFFFF)

(define-machine-options "IMAGE: a CDC 3300 core image, octal 24-bit words (\"@OOOOOO\" sets 18-bit origin, \"*\" comments)"
  (:number "--org" *opt-org* "ADDR" "18-bit word address of IMAGE's first word in decimal (default 0)" :range (0 262143))
  (:number "--start" *opt-start* "ADDR" "15-bit logical word address where execution starts (default: low 15 bits of --org)" :range (0 32767))
  (:number "--bank" *opt-bank* "N" "initial Instruction/Operand bank 0..7 (default 0)" :range (0 7))
  (:number "--keys" *opt-keys* "N" "console switches: bits 0-2 jump keys 1-3, bits 3-5 stop keys 1-3 (default 1)" :range (0 63))
  (:path "--input" *opt-input* "FILE" "paper tape reader input bytes (default: none)")
  (:path "--cards" *opt-cards* "FILE" "card reader input deck bytes (default: none)")
  (:number "--dump" *opt-dump* "ADDR" "at the end: print 8 24-bit words from 18-bit ADDR in octal (default: none)" :range (0 262143)))

(defconstant +slice+ 100000)
(defconstant +stage-path+ #x00400000)
(defconstant +stage-room+ #x0000F000)
(defconstant +text-buf+   #x01000000)
(defconstant +text-room+  #x00F00000)

(define-state :packages (:sys.cdc3300 :sys.cdc3300.main))

(defun apply-options ()
  (setq *fmt-verbose* (min *opt-log* 3)
        *opt-no-gpu* 1
        *tty-host-echo* 1)
  nil)

;; Virtual clock: ~1.25 us CDC 3300 core cycle (~2 us per instruction nominal)
(defun virtual-usec () (* *insns* 2))
(define-machine-counters :frames *slices* :insns *insns* :clock (virtual-usec) :loaded ((apply-options)))

(defun machine-peek (address)
  "24-bit core word at 18-bit word ADDRESS (0..262143)"
  (declare (type u32 address))
  (if (< address +mwords+) (c3300-word address) 0))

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
        (progn (say 0 "cdc3300: the image does not open") fmt-e-io)
        (let ((size (host-file-size h)))
          (if (or (< size 0) (> size +text-room+) (/= (host-file-read h 0 +text-buf+ (wrap 32 size)) size))
              (progn (host-file-close h) (say 0 "cdc3300: the image does not read whole") fmt-e-io)
              (progn
                (host-file-close h)
                (c3300-load-octal-bytes +text-buf+ (wrap 32 size) *opt-org*)))))))

(defun load-stream-file (i kind)
  "KIND 0 = paper tape (--input), 1 = card reader (--cards)"
  (declare (type u32 i) (type u8 kind))
  (let ((h (open-arg i)))
    (if (< h 0)
        (progn
          (if (= kind 0)
              (say 0 "cdc3300: --input does not open")
              (say 0 "cdc3300: --cards does not open"))
          fmt-e-io)
        (let ((size (host-file-size h)))
          (if (or (< size 0) (> size 1024) (and (> size 0) (/= (host-file-read h 0 +text-buf+ (wrap 32 size)) size)))
              (progn (host-file-close h) (say 0 "cdc3300: input file does not read (max 1024 bytes)") fmt-e-io)
              (progn
                (host-file-close h)
                (if (= kind 0)
                    (c3300-pt-load-bytes +text-buf+ (wrap 32 size))
                    (c3300-card-load-bytes +text-buf+ (wrap 32 size)))
                fmt-ok))))))

(defun write-octal24 (v)
  "print 24-bit word V as 8 octal digits"
  (declare (type u32 v))
  (dotimes (k 8)
    (let ((d (logand (ash v (- (* 3 (- 7 k)))) 7)))
      (declare (type u8 d))
      (host-write-char (+ 48 d))))
  nil)

(defun write-octal15 (v)
  "print 15-bit address V as 5 octal digits"
  (declare (type u32 v))
  (dotimes (k 5)
    (let ((d (logand (ash v (- (* 3 (- 4 k)))) 7)))
      (declare (type u8 d))
      (host-write-char (+ 48 d))))
  nil)

(defun machine-boot ()
  (apply-options)
  (dotimes (i +mwords+) (mem-write 32 (* i 4) 0 :be))
  (let ((r (load-image-file *opt-image*)))
    (when (and (= r fmt-ok) (/= *opt-input* arg-none))
      (setq r (load-stream-file *opt-input* 0)))
    (when (and (= r fmt-ok) (/= *opt-cards* arg-none))
      (setq r (load-stream-file *opt-cards* 1)))
    (when (= r fmt-ok)
      (say 1 "cdc3300: " (udec *loaded*) " words loaded")
      (let ((start (if (= *opt-start* #xFFFFFFFF) (logand *opt-org* #x7FFF) *opt-start*)))
        (declare (type u32 start))
        (c3300-power-on 0 start (logand *opt-keys* 63) (logand *opt-bank* 7))))
    r))

(defun machine-run (until)
  (declare (type u64 until) (ignorable until))
  (let ((cpu *cpu*))
    (declare (type cdc48 cpu))
    (setq *insn-limit* *opt-insns*)
    (c3300-run +slice+)
    (setq *slices* (+ *slices* 1))
    (cond
      ((/= (cdc48-exc cpu) 0)
       (say 0 "cdc3300: instruction refused at P " (hex (cdc48-pc cpu) 4)
            " (refusal " (udec (cdc48-refused cpu)) ")")
       +run-fault+)
      ((/= (cdc48-stop cpu) +stop-run+) +run-exit+)
      (t +run-go+))))

(defun machine-exit-status () 0)

(defun registers ()
  (let ((cpu *cpu*))
    (declare (type cdc48 cpu))
    (host-write-string "cdc3300: RELOC ")
    (host-write-char (+ 48 (logand (cdc48-reloc cpu) 1)))
    (host-write-string " IB ")
    (host-write-char (+ 48 (logand (cdc48-ib cpu) 7)))
    (host-write-string " OB ")
    (host-write-char (+ 48 (logand (cdc48-ob cpu) 7)))
    (host-write-string " P ")
    (write-octal15 (cdc48-pc cpu))
    (host-write-string " A ")
    (write-octal24 (wrap 24 (aref (isa.cdc48::cdc48-r cpu) 0)))
    (host-write-string " Q ")
    (write-octal24 (wrap 24 (aref (isa.cdc48::cdc48-r cpu) 1)))
    (host-write-string " B1 ")
    (write-octal15 (aref (cdc48-b cpu) 1))
    (host-write-string " B2 ")
    (write-octal15 (aref (cdc48-b cpu) 2))
    (host-write-string " B3 ")
    (write-octal15 (aref (cdc48-b cpu) 3))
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
    (dotimes (i 8)
      (let ((a (+ *opt-dump* i)))
        (declare (type u32 a))
        (when (< a +mwords+)
          (host-write-string " ")
          (write-octal24 (c3300-word a)))))
    (host-newline))
  nil)

(define-machine-entry)
