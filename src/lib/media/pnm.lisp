;;;; pnm.lisp - Netpbm pictures (PBM, PGM, PPM, plain and raw) decoded guest to guest, as 8-bit RGBA.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; (pnm-parse src n) reads the header of the file of N bytes at guest SRC and sets *pnm-width* and *pnm-height*;
;;;; (pnm-decode src n dst size pitch) parses the file and writes its first picture at DST (SIZE bytes, rows PITCH
;;;; bytes apart), the top row first, each pixel the bytes R, G, B and 255. The layout is src/lib/mediafmt/pnm.lisp's.
;;;; A sample becomes the 8-bit level nearest sample / maxval; no transfer curve is applied. As the documents say, a
;;;; comment is one only before the raster. Refused by name: PAM (P7) and PFM (PF, Pf), a sample above the maxval, a
;;;; raster that ends early.

(in-package :lib)

(define-img-reader pnm-read-magic pnm-magic "pnm")
(define-img-table *pnm-formats* pnm-formats u8)

(declaim (type u32 *pnm-width* *pnm-height* *pnm-maxval* *pnm-raster* *pnm-plain* *pnm-samples* *pnm-bitmap*))
(defparameter *pnm-width* 0)
(defparameter *pnm-height* 0)
(defparameter *pnm-maxval* 0)           ; 1 for a PBM
(defparameter *pnm-raster* 0)           ; the raster's offset in the file
(defparameter *pnm-plain* 0)            ; 1: the raster is text
(defparameter *pnm-samples* 0)          ; a pixel's samples, 1 or 3
(defparameter *pnm-bitmap* 0)           ; 1: a PBM

(defun pnm-space-p (c)
  "true when C is a white space character"
  (declare (type u32 c))
  (img-member c pnm-space))

(defun pnm-comment (src pos n)
  "POS, or the end of the comment that starts there: the CR or LF after it, or the file's end"
  (declare (type u32 src pos n))
  (when (and (< pos n) (= (mem-read 8 (+ src pos)) 35))
    (loop while (and (< pos n) (/= (mem-read 8 (+ src pos)) 10) (/= (mem-read 8 (+ src pos)) 13))
          do (setq pos (+ pos 1))))
  pos)

(defun pnm-field (src pos n)
  "the header's next number from offset POS, after white space and comments -> it, *IMG-AT* after it, or negative"
  (declare (type u32 src pos n))
  (loop while (and (< pos n) (or (pnm-space-p (mem-read 8 (+ src pos))) (= (mem-read 8 (+ src pos)) 35)))
        do (setq pos (if (= (mem-read 8 (+ src pos)) 35) (pnm-comment src pos n) (+ pos 1))))
  (img-dec src pos n))

(defun pnm-row-bytes ()
  "the bytes of a raw row"
  (cond ((= *pnm-bitmap* 1) (the u64 (floor (+ *pnm-width* 7) 8)))
        (t (the u64 (* *pnm-width* *pnm-samples* (if (> *pnm-maxval* 255) 2 1))))))

(defun pnm-parse (src n)
  "read the header of the N-byte file at SRC and set what the decoder needs -> fmt-ok, or a code after its reason"
  (declare (type u32 src n))
  (let ((r (pnm-read-magic src n 0)) (row 0) (w 0) (h 0) (maxval 1) (pos 0))
    (declare (type s32 r) (type u32 row pos) (type s64 w h maxval))
    (when (/= r fmt-ok) (return-from pnm-parse r))
    (case *pnm-kind*
      (#x37 (return-from pnm-parse (img-fail "pnm" fmt-e-unsupported "P7, a PAM file, is not described")))
      ((#x46 #x66) (return-from pnm-parse (img-fail "pnm" fmt-e-unsupported "a PFM file is not described"))))
    (when (or (< *pnm-kind* #x31) (> *pnm-kind* #x36) (< n 3)
              (not (or (pnm-space-p (mem-read 8 (+ src 2))) (= (mem-read 8 (+ src 2)) 35))))
      (return-from pnm-parse (img-fail "pnm" fmt-e-format "no magic number P1 to P6 with white space after it")))
    (setq row (* 3 (- *pnm-kind* #x31)))
    (setq *pnm-plain* (aref *pnm-formats* row))
    (setq *pnm-samples* (aref *pnm-formats* (+ row 1)))
    (setq *pnm-bitmap* (aref *pnm-formats* (+ row 2)))
    (setq w (pnm-field src 2 n))
    (when (> w 0) (setq h (pnm-field src *img-at* n)))
    (when (and (> h 0) (= *pnm-bitmap* 0)) (setq maxval (pnm-field src *img-at* n)))
    (when (or (<= w 0) (<= h 0))
      (return-from pnm-parse (img-fail "pnm" fmt-e-format "the width or the height is missing, 0 or above 2^31-1")))
    (when (or (<= maxval 0) (> maxval 65535))
      (return-from pnm-parse (img-fail "pnm" fmt-e-format "the maxval is missing or not from 1 to 65535")))
    (setq *pnm-width* w)
    (setq *pnm-height* h)
    (setq *pnm-maxval* maxval)
    (setq pos (pnm-comment src *img-at* n))
    (unless (and (< pos n) (pnm-space-p (mem-read 8 (+ src pos))))
      (return-from pnm-parse (img-fail "pnm" fmt-e-format "no white space between the header and the raster")))
    (setq *pnm-raster* (+ pos 1))
    (when (and (= *pnm-plain* 0) (> h (floor (- n *pnm-raster*) (pnm-row-bytes))))
      (return-from pnm-parse
        (img-fail "pnm" fmt-e-format "a " (udec *pnm-width*) "x" (udec *pnm-height*) " raster needs more than the "
                  (udec (- n *pnm-raster*)) " bytes the file has for it")))
    fmt-ok))

(defun pnm-plain-sample (src pos n)
  "a plain raster's next sample from offset POS -> it, *IMG-AT* after it, or negative when none is there"
  (declare (type u32 src pos n))
  (loop while (and (< pos n) (pnm-space-p (mem-read 8 (+ src pos)))) do (setq pos (+ pos 1)))
  (cond ((= *pnm-bitmap* 0) (img-dec src pos n))
        ((and (< pos n) (= (logand (mem-read 8 (+ src pos)) #xFE) 48))
         (setq *img-at* (+ pos 1))
         (the s64 (- (mem-read 8 (+ src pos)) 48)))
        (t -1)))

(defun pnm-raw-sample (src row i)
  "sample I of the raw row at offset ROW of the file"
  (declare (type u32 src i) (type u64 row))
  (cond ((= *pnm-bitmap* 1)
         (the s64 (logand (ash (mem-read 8 (+ src row (ash i -3))) (- (- 7 (logand i 7)))) 1)))
        ((> *pnm-maxval* 255) (the s64 (mem-read 16 (+ src row (* 2 i)) :be)))
        (t (the s64 (mem-read 8 (+ src row i))))))

(defun pnm-level (v)
  "the 8-bit level of sample V"
  (declare (type u32 v))
  (if (= *pnm-bitmap* 1) (if (= v 1) 0 255) (img-unorm8 v *pnm-maxval*)))

(defun pnm-decode (src n dst size pitch)
  "decode the N-byte file at SRC to 8-bit RGBA at DST, SIZE bytes, a row every PITCH -> fmt-ok, or a code after its reason"
  (declare (type u32 src n dst pitch) (type u64 size))
  (let ((r (pnm-parse src n)) (pos 0) (v 0) (red 0) (green 0) (level 0))
    (declare (type s32 r) (type u32 pos red green level) (type s64 v))
    (when (= r fmt-ok) (setq r (img-dst-check *pnm-width* *pnm-height* size pitch)))
    (when (/= r fmt-ok) (return-from pnm-decode r))
    (setq pos *pnm-raster*)
    (dotimes (y *pnm-height*)
      (let ((row (+ *pnm-raster* (* y (pnm-row-bytes)))))
        (declare (type u64 row))
        (dotimes (x *pnm-width*)
          (dotimes (k *pnm-samples*)
            (cond ((= *pnm-plain* 1)
                   (setq v (pnm-plain-sample src pos n))
                   (setq pos *img-at*))
                  (t (setq v (pnm-raw-sample src row (+ (* x *pnm-samples*) k)))))
            (when (or (< v 0) (> v *pnm-maxval*))
              (return-from pnm-decode
                (if (< v 0)
                    (img-fail "pnm" fmt-e-format "row " (udec y) " has no sample at column " (udec x))
                    (img-fail "pnm" fmt-e-format "row " (udec y) " has the sample " (udec v) " above the maxval, "
                              (udec *pnm-maxval*)))))
            (setq level (pnm-level v))
            (when (= k 0) (setq red level) (setq green level))
            (when (= k 1) (setq green level)))
          (mem-write 32 (+ dst (* y pitch) (* 4 x)) (img-rgba red green level 255) :le))))
    fmt-ok))
