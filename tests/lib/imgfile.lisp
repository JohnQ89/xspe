;;;; imgfile.lisp - the still picture decoders (src/lib/media/{bmp,pnm,xpm}.lisp) against pixels known beforehand.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Evaluated (lib_imgfile) and lowered to C (lower_lib_imgfile); both print the same. The files and their pixels are
;;;; imgdata.lisp's, which imgref.py makes from the formats' documents. A file to read: its size and "ok" when every byte
;;;; of its pixels is right and the bytes between its rows are as they were; then what it takes to refuse it: a
;;;; destination a byte short and rows a byte short, each length of the file below the one it needs, and how many of the
;;;; files with one byte changed (all its bits, then its lowest) are refused; and the bytes written outside the
;;;; destination by any of these, which must be 0. A file to refuse: the line that names the reason, and the code.
(in-package :lib)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *imgt-kinds* '(:bmp :pnm :xpm))
  (defun imgt-octets (hex)
    (loop for i from 0 below (length hex) by 2 collect (parse-integer hex :start i :end (+ i 2) :radix 16))))

;; every case's file and pixels one after another, and 7 numbers a case: its kind, its file's offset and length, the
;; length it needs, its width and height, its pixels' offset
(defmacro define-imgt-tables ()
  (let ((bytes nil) (rows nil) (at 0))
    (dolist (c *imgt-cases*)
      (let ((file (imgt-octets (third c))) (pixels (imgt-octets (sixth c))))
        (push (list (position (second c) *imgt-kinds*) at (length file) (seventh c) (fourth c) (fifth c)
                    (+ at (length file)))
              rows)
        (push file bytes)
        (push pixels bytes)
        (incf at (+ (length file) (length pixels)))))
    (let ((row-list (loop for r in (reverse rows) append r)) (byte-list (loop for b in (reverse bytes) append b)))
      `(progn
         (defconstant +imgt-cases+ ,(length *imgt-cases*))
         (declaim (type (simple-array u8 (,(length byte-list))) *imgt-bytes*)
                  (type (simple-array u32 (,(length row-list))) *imgt-rows*))
         (defparameter *imgt-bytes* (make-array ,(length byte-list) :element-type 'u8 :initial-contents ',byte-list))
         (defparameter *imgt-rows* (make-array ,(length row-list) :element-type 'u32 :initial-contents ',row-list))))))
(define-imgt-tables)

(defmacro imgt-write-name (i)
  `(case ,i ,@(loop for c in *imgt-cases* for k from 0 collect `(,k (host-write-string ,(first c))))))

(defconstant +imgt-src+ #x10000)
(defconstant +imgt-dst+ #x80000)
(defconstant +imgt-guard+ 64)           ; the bytes watched before and after the destination

(declaim (type u32 *imgt-wrong*))
(defparameter *imgt-wrong* 0)

(defun imgt-field (i k)
  "number K of case I"
  (declare (type u32 i k))
  (aref *imgt-rows* (+ (* 7 i) k)))

(defun imgt-decode (i n size pitch)
  "the file at +IMGT-SRC+, cut to N bytes, by the decoder of case I -> its code"
  (declare (type u32 i n size pitch))
  (case (imgt-field i 0)
    (0 (bmp-decode +imgt-src+ n +imgt-dst+ size pitch))
    (1 (pnm-decode +imgt-src+ n +imgt-dst+ size pitch))
    (t (xpm-decode +imgt-src+ n +imgt-dst+ size pitch))))

(defun imgt-paint (size)
  "the destination and its guards filled with A5h"
  (declare (type u32 size))
  (dotimes (k (+ size (* 2 +imgt-guard+)))
    (mem-write 8 (+ (- +imgt-dst+ +imgt-guard+) k) #xA5)))

(defun imgt-outside (size)
  "the guards' bytes that are not A5h any more"
  (declare (type u32 size))
  (let ((n 0))
    (declare (type u32 n))
    (dotimes (k +imgt-guard+)
      (when (/= (mem-read 8 (+ (- +imgt-dst+ +imgt-guard+) k)) #xA5) (setq n (+ n 1)))
      (when (/= (mem-read 8 (+ +imgt-dst+ size k)) #xA5) (setq n (+ n 1))))
    n))

(defun imgt-differ (i pitch)
  "the bytes of the destination that are not case I's pixels, or between the rows not A5h"
  (declare (type u32 i pitch))
  (let ((w (* 4 (imgt-field i 4))) (h (imgt-field i 5)) (at (imgt-field i 6)) (n 0) (want 0))
    (declare (type u32 w h at n want))
    (dotimes (y h)
      (dotimes (x (if (= y (- h 1)) w pitch))
        (setq want (if (< x w) (aref *imgt-bytes* (+ at (* y w) x)) #xA5))
        (when (/= (mem-read 8 (+ +imgt-dst+ (* y pitch) x)) want) (setq n (+ n 1)))))
    n))

(defun imgt-good (i)
  "a file to read, then its refusals"
  (declare (type u32 i))
  (let* ((n (imgt-field i 2)) (need (imgt-field i 3)) (w (imgt-field i 4)) (h (imgt-field i 5))
         (pitch (+ (* 4 w) 8)) (size (+ (* pitch (- h 1)) (* 4 w)))
         (r 0) (short 0) (cut 0) (changed 0) (differ 0) (outside 0) (b 0))
    (declare (type u32 n need w h pitch size short cut changed differ outside b) (type s32 r))
    (imgt-paint size)
    (setq r (imgt-decode i n size pitch))
    (setq differ (imgt-differ i pitch))
    (setq *fmt-verbose* 0)
    (when (= (imgt-decode i n (- size 1) pitch) fmt-e-space) (setq short (+ short 1)))
    (when (= (imgt-decode i n size (- (* 4 w) 1)) fmt-e-space) (setq short (+ short 1)))
    (dotimes (len need)
      (when (< (imgt-decode i len size pitch) 0) (setq cut (+ cut 1))))
    (dotimes (p n)
      (setq b (mem-read 8 (+ +imgt-src+ p)))
      (mem-write 8 (+ +imgt-src+ p) (logxor b #xFF))
      (when (< (imgt-decode i n size pitch) 0) (setq changed (+ changed 1)))
      (mem-write 8 (+ +imgt-src+ p) (logxor b 1))
      (when (< (imgt-decode i n size pitch) 0) (setq changed (+ changed 1)))
      (mem-write 8 (+ +imgt-src+ p) b))
    (setq *fmt-verbose* 1)
    (setq outside (imgt-outside size))
    (host-write-string ": ") (host-write-dec w) (host-write-string "x") (host-write-dec h)
    (cond ((and (= r fmt-ok) (= differ 0)) (host-write-string " ok"))
          (t (host-write-string " WRONG, code ") (host-write-dec r) (host-write-string ", bytes ")
             (host-write-dec differ)))
    (host-write-string "; refused: ") (host-write-dec short) (host-write-string " of 2 small destinations, ")
    (host-write-dec cut) (host-write-string " of ") (host-write-dec need) (host-write-string " short files, ")
    (host-write-dec changed) (host-write-string " of ") (host-write-dec (* 2 n))
    (host-write-string " changed files; outside ") (host-write-dec outside)
    (host-newline)
    (unless (and (= r fmt-ok) (= differ 0) (= short 2) (= cut need) (= outside 0))
      (setq *imgt-wrong* (+ *imgt-wrong* 1)))))

(defun imgt-bad (i)
  "a file to refuse"
  (declare (type u32 i))
  (let ((r 0))
    (declare (type s32 r))
    (host-write-string ": ")
    (setq r (imgt-decode i (imgt-field i 2) 256 64))
    (when (>= r 0)
      (host-write-string "READ, WRONG") (host-newline)
      (setq *imgt-wrong* (+ *imgt-wrong* 1)))
    (host-write-string "  code ") (host-write-dec r) (host-newline)))

(define-entry main "main" ()
  (setq *fmt-verbose* 1)
  (dotimes (i +imgt-cases+)
    (put-table +imgt-src+ *imgt-bytes* (imgt-field i 1) (imgt-field i 2))
    (imgt-write-name i)
    (if (= (imgt-field i 4) 0) (imgt-bad i) (imgt-good i)))
  (host-write-dec *imgt-wrong*) (host-write-string " wrong") (host-newline)
  0)
