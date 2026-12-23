;;;; main.lisp - CDC Cyber 180 Virtual State executable kit: segmented PVA MMU, console I/O and hex loader.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;; BY HAND (#4131): the machine's frame, a copy a machine. Wanted: one of the family.

(defpackage :sys.cy180.main
  (:use :cl :core :lib :isa.cy180 :sys.cy180 :run))

(in-package :sys.cy180.main)

(declaim (type u32 *opt-ring* *opt-seg* *opt-start* *opt-mon* *opt-input* *opt-dump*))
(defparameter *opt-ring* 1)
(defparameter *opt-seg* 0)
(defparameter *opt-start* 0)
(defparameter *opt-mon* 1)
(defparameter *opt-input* arg-none)
(defparameter *opt-dump* #xFFFFFFFF)

(define-machine-options "IMAGE: a Cyber 180 virtual-state hex image (big-endian bytes/halfwords/words, \"@SEG:OFF\" origins, \"#\" comments)"
  (:number "--ring" *opt-ring* "R" "initial execution ring 1..15 (default 1)" :range (1 15))
  (:number "--seg" *opt-seg* "S" "initial code segment 0..63 (default 0)" :range (0 63))
  (:number "--start" *opt-start* "OFF" "initial byte offset within --seg (default 0)" :range (0 65534))
  (:number "--mon" *opt-mon* "0|1" "initial Monitor State flag (default 1)" :range (0 1))
  (:path "--input" *opt-input* "FILE" "console channel input bytes (default: none)")
  (:number "--dump" *opt-dump* "PA" "at the end: print 4 64-bit words from physical byte address PA in hex (default: none)" :range (0 262112)))

(defconstant +slice+      100000)
(defconstant +stage-path+ #x02000000)
(defconstant +stage-room+ #x0000F000)
(defconstant +text-buf+   #x02100000)
(defconstant +text-room+  #x00F00000)

(define-state :packages (:sys.cy180 :sys.cy180.main))

(defun apply-options ()
  (setq *fmt-verbose* (min *opt-log* 3)
        *opt-no-gpu* 1
        *con-host-echo* 1)
  nil)

(defun virtual-usec () (* *insns* 1))
(define-machine-counters :frames *slices* :insns *insns* :clock (virtual-usec) :loaded ((apply-options)))

(defun machine-peek (address)
  "low 32 bits of physical word at ADDRESS"
  (declare (type u32 address))
  (if (<= (+ address 4) +ram-bytes+) (mem-read 32 address :be) 0))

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
        (progn (say 0 "cy180: the image does not open") fmt-e-io)
        (let ((size (host-file-size h)))
          (if (or (< size 0) (> size +text-room+) (/= (host-file-read h 0 +text-buf+ (wrap 32 size)) size))
              (progn (host-file-close h) (say 0 "cy180: the image does not read whole") fmt-e-io)
              (progn
                (host-file-close h)
                (cy180-load-hex-bytes +text-buf+ (wrap 32 size) *opt-seg* *opt-start*)))))))

(defun load-input-file (i)
  (declare (type u32 i))
  (let ((h (open-arg i)))
    (if (< h 0)
        (progn (say 0 "cy180: --input does not open") fmt-e-io)
        (let ((size (host-file-size h)))
          (if (or (< size 0) (> size 1024) (and (> size 0) (/= (host-file-read h 0 +text-buf+ (wrap 32 size)) size)))
              (progn (host-file-close h) (say 0 "cy180: --input does not read (max 1024 bytes)") fmt-e-io)
              (progn
                (host-file-close h)
                (cy180-con-load-bytes +text-buf+ (wrap 32 size))
                fmt-ok))))))

(defun machine-boot ()
  (apply-options)
  (cy180-power-on 1 (wrap 8 *opt-ring*) (wrap 16 *opt-seg*) *opt-start* (wrap 8 *opt-mon*))
  (let ((r (load-image-file *opt-image*)))
    (when (and (= r fmt-ok) (/= *opt-input* arg-none))
      (setq r (load-input-file *opt-input*)))
    (when (= r fmt-ok)
      (say 1 "cy180: " (udec *loaded*) " bytes loaded"))
    r))

(defun machine-run (until)
  (declare (type u64 until) (ignorable until))
  (let ((cpu *cpu*))
    (declare (type cy180 cpu))
    (setq *insn-limit* *opt-insns*)
    (cy180-run-sys +slice+)
    (setq *slices* (+ *slices* 1))
    (cond
      ((= (cy180-exc cpu) +exc-halt+) +run-exit+)
      ((/= (cy180-exc cpu) +exc-none+)
       (say 0 "cy180: exception " (udec (cy180-exc cpu)) " at P " (hex (cy180-p cpu) 12)
            " tpva " (hex (cy180-tpva cpu) 12))
       +run-fault+)
      (t +run-go+))))

(defun machine-exit-status () 0)

(defun registers ()
  (let ((cpu *cpu*))
    (declare (type cy180 cpu))
    (host-write-string "cy180: P ")
    (host-write-hex (cy180-p cpu) 12)
    (host-write-string " MON ")
    (host-write-dec (cy180-mon cpu))
    (host-write-string " X1 ")
    (host-write-hex (aref (cy180-x cpu) 1) 16)
    (host-write-string " X2 ")
    (host-write-hex (aref (cy180-x cpu) 2) 16)
    (host-write-string " A1 ")
    (host-write-hex (aref (cy180-a cpu) 1) 12)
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
      (let ((pa (+ *opt-dump* (* i 8))))
        (declare (type u32 pa))
        (when (<= (+ pa 8) +ram-bytes+)
          (host-write-string " ")
          (host-write-hex (cy180-phys-read64 pa) 16))))
    (host-newline))
  nil)

(define-machine-entry)
