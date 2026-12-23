;;;; main.lisp - the CDC 3600 as an executable kit: 262K banked core, OB/IB banks, data channels,
;;;;             console typewriter, paper tape and card reader.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): the machine's frame, a copy a machine. Wanted: one of the family.

(defpackage :sys.cdc3600.main
  (:use :cl :core :lib :isa.cdc48 :sys.cdc3600 :run))

(in-package :sys.cdc3600.main)

(declaim (type u32 *opt-org* *opt-start* *opt-bank* *opt-keys* *opt-input* *opt-cards* *opt-dump*))
(defparameter *opt-org* 0)
(defparameter *opt-start* #xFFFFFFFF)
(defparameter *opt-bank* 0)
(defparameter *opt-keys* 1)
(defparameter *opt-input* arg-none)
(defparameter *opt-cards* arg-none)
(defparameter *opt-dump* #xFFFFFFFF)

(define-machine-options "IMAGE: a CDC 3600 core image, octal 48-bit words (\"@OOOOOO\" sets 18-bit origin, \"*\" comments)"
  (:number "--org" *opt-org* "ADDR" "18-bit word address of IMAGE's first word in decimal (default 0)" :range (0 262143))
  (:number "--start" *opt-start* "ADDR" "15-bit word offset within --bank where execution starts (default: low 15 bits of --org)" :range (0 32767))
  (:number "--bank" *opt-bank* "N" "initial Instruction/Operand bank 0..7 (default 0)" :range (0 7))
  (:number "--keys" *opt-keys* "N" "console switches: bits 0-2 jump keys 1-3, bits 3-5 stop keys 1-3 (default 1)" :range (0 63))
  (:path "--input" *opt-input* "FILE" "paper tape reader input bytes (default: none)")
  (:path "--cards" *opt-cards* "FILE" "card reader input deck bytes (default: none)")
  (:number "--dump" *opt-dump* "ADDR" "at the end: print 8 48-bit words from 18-bit ADDR in octal (default: none)" :range (0 262143)))

(defconstant +slice+ 100000)
(defconstant +stage-path+ #x00400000)
(defconstant +stage-room+ #x0000F000)
(defconstant +text-buf+   #x01000000)
(defconstant +text-room+  #x00F00000)

(define-state :packages (:sys.cdc3600 :sys.cdc3600.main))

(defun apply-options ()
  (setq *fmt-verbose* (min *opt-log* 3)
        *opt-no-gpu* 1
        *tty-host-echo* 1)
  nil)

;; Virtual clock: ~1.5 us CDC 3600 storage cycle (~2 us per instruction nominal)
(defun virtual-usec () (* *insns* 2))
(define-machine-counters :frames *slices* :insns *insns* :clock (virtual-usec) :loaded ((apply-options)))

(defun machine-peek (address)
  "low 32 bits of the 48-bit core word at 18-bit word ADDRESS (0..262143)"
  (declare (type u32 address))
  (if (< address +mwords+) (wrap 32 (c3600-word address)) 0))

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
        (progn (say 0 "cdc3600: the image does not open") fmt-e-io)
        (let ((size (host-file-size h)))
          (if (or (< size 0) (> size +text-room+) (/= (host-file-read h 0 +text-buf+ (wrap 32 size)) size))
              (progn (host-file-close h) (say 0 "cdc3600: the image does not read whole") fmt-e-io)
              (progn
                (host-file-close h)
                (c3600-load-octal-bytes +text-buf+ (wrap 32 size) *opt-org*)))))))

(defun load-stream-file (i kind)
  "KIND 0 = paper tape (--input), 1 = card reader (--cards)"
  (declare (type u32 i) (type u8 kind))
  (let ((h (open-arg i)))
    (if (< h 0)
        (progn
          (if (= kind 0)
              (say 0 "cdc3600: --input does not open")
              (say 0 "cdc3600: --cards does not open"))
          fmt-e-io)
        (let ((size (host-file-size h)))
          (if (or (< size 0) (> size 1024) (and (> size 0) (/= (host-file-read h 0 +text-buf+ (wrap 32 size)) size)))
              (progn (host-file-close h) (say 0 "cdc3600: input file does not read (max 1024 bytes)") fmt-e-io)
              (progn
                (host-file-close h)
                (if (= kind 0)
                    (c3600-pt-load-bytes +text-buf+ (wrap 32 size))
                    (c3600-card-load-bytes +text-buf+ (wrap 32 size)))
                fmt-ok))))))

(defun write-octal48 (v)
  "print 48-bit word V as 16 octal digits"
  (declare (type u64 v))
  (dotimes (k 16)
    (let ((d (logand (ash v (- (* 3 (- 15 k)))) 7)))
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
  (dotimes (i +mwords+) (mem-write 64 (* i 8) 0 :be))
  (let ((r (load-image-file *opt-image*)))
    (when (and (= r fmt-ok) (/= *opt-input* arg-none))
      (setq r (load-stream-file *opt-input* 0)))
    (when (and (= r fmt-ok) (/= *opt-cards* arg-none))
      (setq r (load-stream-file *opt-cards* 1)))
    (when (= r fmt-ok)
      (say 1 "cdc3600: " (udec *loaded*) " words loaded")
      (let ((start (if (= *opt-start* #xFFFFFFFF) (logand *opt-org* #x7FFF) *opt-start*)))
        (declare (type u32 start))
        (c3600-power-on 0 start (logand *opt-keys* 63) (logand *opt-bank* 7))))
    r))

(defun machine-run (until)
  (declare (type u64 until) (ignorable until))
  (let ((cpu *cpu*))
    (declare (type cdc48 cpu))
    (setq *insn-limit* *opt-insns*)
    (c3600-run +slice+)
    (setq *slices* (+ *slices* 1))
    (cond
      ((/= (cdc48-exc cpu) 0)
       (say 0 "cdc3600: instruction refused at P " (hex (ash (cdc48-pc cpu) -1) 4)
            " (refusal " (udec (cdc48-refused cpu)) ")")
       +run-fault+)
      ((/= (cdc48-stop cpu) +stop-run+) +run-exit+)
      (t +run-go+))))

(defun machine-exit-status () 0)

(defun registers ()
  (let ((cpu *cpu*))
    (declare (type cdc48 cpu))
    (host-write-string "cdc3600: IB ")
    (host-write-char (+ 48 (logand (cdc48-ib cpu) 7)))
    (host-write-string " OB ")
    (host-write-char (+ 48 (logand (cdc48-ob cpu) 7)))
    (host-write-string " P ")
    (write-octal15 (ash (cdc48-pc cpu) -1))
    (host-write-string " A ")
    (write-octal48 (aref (isa.cdc48::cdc48-r cpu) 0))
    (host-write-string " Q ")
    (write-octal48 (aref (isa.cdc48::cdc48-r cpu) 1))
    (host-write-string " B1 ")
    (write-octal15 (aref (cdc48-b cpu) 1))
    (host-write-string " B2 ")
    (write-octal15 (aref (cdc48-b cpu) 2))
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
          (write-octal48 (c3600-word a)))))
    (host-newline))
  nil)

(define-machine-entry)
