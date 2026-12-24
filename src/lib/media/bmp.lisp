;;;; bmp.lisp - Windows bitmap files (BMP, DIB) decoded guest to guest, as 8-bit RGBA.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; (bmp-parse src n) reads the headers of the file of N bytes at guest SRC and sets
;;;; *bmp-width*, *bmp-height* and what the decoder needs; (bmp-decode src n dst size pitch)
;;;; parses the file and writes its pixels at DST (SIZE bytes, rows PITCH bytes apart),
;;;; the top row first, each pixel the bytes R, G, B, A. The layout is
;;;; src/lib/mediafmt/bmp.lisp's. Read: 40-, 108- and 124-byte headers; 1, 4 and 8 bits with
;;;; a colour table, 16, 24 and 32 bits (BI_RGB), BI_BITFIELDS with 16 and 32, BI_RLE8,
;;;; BI_RLE4; bottom-up and top-down. A component of N bits becomes the nearest 8-bit level.
;;;; Alpha is the V4 or V5 header's alpha mask's, and 255 without one: with BI_RGB the high
;;;; byte of 32 bits is not used ([BMPV5]). A pixel that run-length data skips (a delta, a
;;;; line or a bitmap ended early) has no colour in the file: it is written as 0, 0, 0, 0.
;;;; Refused by name: other header sizes, BI_JPEG, BI_PNG and other compressions
;;;; (FMT-E-UNSUPPORTED), and as FMT-E-FORMAT a colour index past the table, a run past its
;;;; row, data that ends early.

(in-package :lib)

(define-img-reader bmp-read-file bmp-file "bmp")
(define-img-reader bmp-read-dib bmp-dib "bmp")
(define-img-reader bmp-read-info bmp-info "bmp")
(define-img-reader bmp-read-masks bmp-masks "bmp")
(define-img-reader bmp-read-v4 bmp-v4 "bmp")

(define-img-table *bmp-rgb-masks* bmp-rgb-masks u32)

(defparameter *bmp-width* 0 "Width of the bitmap in pixels.")
(defparameter *bmp-height* 0 "Height of the bitmap in rows.")
(defparameter *bmp-top-down* 0 "1 when the first row in the file is the top one.")
(defparameter *bmp-colours* 0 "Entries in the colour table, 0 without one.")
(defparameter *bmp-table* 0 "Offset of the colour table in the file.")
(defparameter *bmp-stride* 0 "Bytes per uncompressed row.")

(declaim (type u32 *bmp-width* *bmp-height* *bmp-top-down*
             *bmp-colours* *bmp-table* *bmp-stride*))

(defun bmp-mask-ok (m depth)
  "True when M is contiguous, non-zero and fits DEPTH bits."
  (declare (type u32 m depth))
  (when (/= m 0)
    (let ((low (the u64 (logand m (- #x100000000 m)))))
      (and (= (ash (logand m #xFFFFFFFF) (- depth)) 0)
           (= (logand (+ m low) m) 0)))))

(defun bmp-masks-parse (src n)
  "read the masks of BI_BITFIELDS, at byte 54, and hold them to [BMPV5]'s rule -> fmt-ok, or a code after its reason"
  (declare (type u32 src n))
  (let ((r (bmp-read-masks src n 54)) (depth *bi-bit-count*))
    (declare (type s32 r) (type u32 depth))
    (setq *bi-alpha-mask* 0)
    (when (and (= r fmt-ok) (> *bi-size* 40))
      (setq r (bmp-read-v4 src n 66)))
    (cond ((/= r fmt-ok) r)
          ((and (bmp-mask-ok *bi-red-mask* depth) (bmp-mask-ok *bi-green-mask* depth) (bmp-mask-ok *bi-blue-mask* depth)
                (or (= *bi-alpha-mask* 0) (bmp-mask-ok *bi-alpha-mask* depth))
                (= (logand *bi-red-mask* *bi-green-mask*) 0)
                (= (logand (logior *bi-red-mask* *bi-green-mask*) *bi-blue-mask*) 0)
                (= (logand (logior *bi-red-mask* *bi-green-mask* *bi-blue-mask*) *bi-alpha-mask*) 0))
           fmt-ok)
          (t
           (img-fail "bmp" fmt-e-format "the colour masks " (hex *bi-red-mask* 8) " " (hex *bi-green-mask* 8) " "
                     (hex *bi-blue-mask* 8) " " (hex *bi-alpha-mask* 8) " are not separate runs of bits in a "
                     (udec depth) "-bit pixel")))))

(defun bmp-parse (src n)
  "read the headers of the N-byte file at SRC and set what the decoder needs -> fmt-ok, or a code after its reason"
  (declare (type u32 src n))
  (let ((r (bmp-read-file src n 0)) (head 0) (table 0) (stride 0) (row 0))
    (declare (type s32 r) (type u64 head table stride) (type u32 row))
    (when (= r fmt-ok) (setq r (bmp-read-dib src n 14)))
    (when (/= r fmt-ok) (return-from bmp-parse r))
    (unless (img-member *bi-size* bmp-headers)
      (return-from bmp-parse
        (img-fail "bmp" fmt-e-unsupported "an information header of " (udec *bi-size*)
                  " bytes is not described (40, 108 and 124 are)")))
    (setq r (bmp-read-info src n 18))
    (when (/= r fmt-ok) (return-from bmp-parse r))
    (when (> *bi-compression* 3)
      (return-from bmp-parse
        (case *bi-compression*
          (4 (img-fail "bmp" fmt-e-unsupported "BI_JPEG, a JPEG file inside, is not described"))
          (5 (img-fail "bmp" fmt-e-unsupported "BI_PNG, a PNG file inside, is not described"))
          (t (img-fail "bmp" fmt-e-unsupported "compression " (udec *bi-compression*) " is not described")))))
    (unless (and (<= *bi-bit-count* 32) (img-member (+ (* 256 *bi-compression*) *bi-bit-count*) bmp-forms))
      (return-from bmp-parse
        (img-fail "bmp" fmt-e-format (udec *bi-bit-count*) " bits a pixel do not go with compression "
                  (udec *bi-compression*))))
    (when (or (= *bi-width* 0) (> *bi-width* #x7FFFFFFF) (= *bi-height* 0))
      (return-from bmp-parse
        (img-fail "bmp" fmt-e-format "the width or the height is 0, or the width is negative")))
    (setq *bmp-width* *bi-width*)
    (setq *bmp-top-down* (ash *bi-height* -31))
    (setq *bmp-height* (if (= *bmp-top-down* 1) (- #x100000000 *bi-height*) *bi-height*))
    (when (and (= *bmp-top-down* 1) (or (= *bi-compression* 1) (= *bi-compression* 2)))
      (return-from bmp-parse (img-fail "bmp" fmt-e-format "a top-down picture cannot be run-length encoded")))
    (setq head (+ 14 *bi-size* (if (and (= *bi-size* 40) (= *bi-compression* 3)) 12 0)))
    (setq table head)
    (setq *bmp-colours* 0)
    (cond ((<= *bi-bit-count* 8)
           (setq *bmp-colours* (if (= *bi-clr-used* 0) (ash 1 *bi-bit-count*) *bi-clr-used*))
           (when (> *bmp-colours* (ash 1 *bi-bit-count*))
             (return-from bmp-parse
               (img-fail "bmp" fmt-e-format "a colour table of " (udec *bmp-colours*) " entries, more than "
                         (udec *bi-bit-count*) " bits name")))
           (setq head (+ head (* 4 *bmp-colours*))))
          ((= *bi-compression* 3)
           (setq r (bmp-masks-parse src n))
           (when (/= r fmt-ok) (return-from bmp-parse r)))
          (t
           (setq row (* 3 (- (floor *bi-bit-count* 8) 2)))      ; 16, 24, 32 bits: rows 0, 1, 2
           (setq *bi-red-mask* (aref *bmp-rgb-masks* row))
           (setq *bi-green-mask* (aref *bmp-rgb-masks* (+ row 1)))
           (setq *bi-blue-mask* (aref *bmp-rgb-masks* (+ row 2)))
           (setq *bi-alpha-mask* 0)))
    (when (or (> head n) (< *bf-off-bits* head) (> *bf-off-bits* n))
      (return-from bmp-parse
        (img-fail "bmp" fmt-e-format "the pixels at " (udec *bf-off-bits*) " are not between the headers' end, "
                  (udec head) ", and the file's, " (udec n))))
    (setq *bmp-table* (logand table #xFFFFFFFF))
    (setq *bmp-stride* 0)
    (when (or (= *bi-compression* 0) (= *bi-compression* 3))
      (setq stride (* 4 (floor (+ (* *bmp-width* *bi-bit-count*) 31) 32)))
      (when (> *bmp-height* (floor (- n *bf-off-bits*) stride))
        (return-from bmp-parse
          (img-fail "bmp" fmt-e-format "a " (udec *bmp-width*) "x" (udec *bmp-height*) " picture of "
                    (udec *bi-bit-count*) " bits a pixel needs more than the " (udec (- n *bf-off-bits*))
                    " bytes of pixels in the file")))
      (setq *bmp-stride* (logand stride #xFFFFFFFF)))
    fmt-ok))

(declaim (inline bmp-row))
(defun bmp-row (y)
  "Output row for file row Y."
  (declare (type u32 y))
  (if (= *bmp-top-down* 1) y (- *bmp-height* 1 y)))

(defun bmp-colour (src i)
  "RGBA value of colour table entry I."
  (declare (type u32 src i))
  (let ((ea (+ src *bmp-table* (* 4 i))))
    (let ((b (mem-read 8 ea))
          (g (mem-read 8 (+ ea 1)))
          (r (mem-read 8 (+ ea 2))))
      (img-rgba r g b 255))))

(defun bmp-bad-index (i y)
  "refuse colour I, past the table, on the file's row Y"
  (declare (type u32 i y))
  (img-fail "bmp" fmt-e-format "row " (udec y) " of the file names colour " (udec i) " of a table of "
            (udec *bmp-colours*)))

(defun bmp-put (src dst pitch x y i)
  "pixel X of the file's row Y takes colour I -> fmt-ok, or a code when the table has no such colour"
  (declare (type u32 src dst pitch x y i))
  (cond ((>= i *bmp-colours*) (bmp-bad-index i y))
        (t (mem-write 32 (+ dst (* (bmp-row y) pitch) (* 4 x)) (bmp-colour src i) :le)
           fmt-ok)))

(defun bmp-indexed (src dst pitch)
  "the rows of 1, 4 or 8 bits a pixel, the leftmost pixel in a byte's high bits -> fmt-ok, or a code after its reason"
  (declare (type u32 src dst pitch))
  (let ((depth *bi-bit-count*))
    (declare (type u32 depth))
    (dotimes (y *bmp-height*)
      (let ((row (+ src *bf-off-bits* (* y *bmp-stride*))))
        (declare (type u64 row))
        (dotimes (x *bmp-width*)
          (let* ((bit (* x depth))
                 (byte (mem-read 8 (+ row (floor bit 8))))
                 (index (logand (ash byte (- (- 8 depth (logand bit 7)))) (- (ash 1 depth) 1)))
                 (r (bmp-put src dst pitch x y index)))
            (declare (type u64 bit) (type u32 byte index) (type s32 r))
            (when (/= r fmt-ok) (return-from bmp-indexed r))))))
    fmt-ok))

(defun bmp-shift (m)
  "the 0 bits below the lowest 1 bit of M, 0 for M = 0"
  (declare (type u32 m))
  (let ((s 0))
    (declare (type u32 s))
    (loop while (and (< s 31) (= (logand (ash m (- s)) 1) 0)) do (setq s (+ s 1)))
    (if (= m 0) 0 s)))

(defun bmp-direct (src dst pitch)
  "the rows of 16, 24 or 32 bits a pixel, each component the nearest 8-bit level of its mask's bits -> fmt-ok"
  (declare (type u32 src dst pitch))
  (let* ((rs (bmp-shift *bi-red-mask*)) (gs (bmp-shift *bi-green-mask*))
         (bs (bmp-shift *bi-blue-mask*)) (as (bmp-shift *bi-alpha-mask*))
         (rmax (ash *bi-red-mask* (- rs))) (gmax (ash *bi-green-mask* (- gs)))
         (bmax (ash *bi-blue-mask* (- bs))) (amax (ash *bi-alpha-mask* (- as)))
         (bytes (floor *bi-bit-count* 8)))
    (declare (type u32 rs gs bs as rmax gmax bmax amax bytes))
    (dotimes (y *bmp-height*)
      (let ((row (+ src *bf-off-bits* (* y *bmp-stride*)))
            (out (+ dst (* (bmp-row y) pitch))))
        (declare (type u64 row out))
        (dotimes (x *bmp-width*)
          (let* ((ea (+ row (* x bytes)))
                 (v (case bytes
                      (2 (mem-read 16 ea :le))
                      (3 (logior (mem-read 16 ea :le) (ash (mem-read 8 (+ ea 2)) 16)))
                      (t (mem-read 32 ea :le)))))
            (declare (type u64 ea) (type u32 v))
            (mem-write 32 (+ out (* 4 x))
                       (img-rgba (img-unorm8 (ash (logand v *bi-red-mask*) (- rs)) rmax)
                                 (img-unorm8 (ash (logand v *bi-green-mask*) (- gs)) gmax)
                                 (img-unorm8 (ash (logand v *bi-blue-mask*) (- bs)) bmax)
                                 (if (= amax 0) 255 (img-unorm8 (ash (logand v *bi-alpha-mask*) (- as)) amax)))
                       :le)))))
    fmt-ok))

(defun bmp-rle-past (x y)
  "refuse run-length data that leaves the picture at row Y, column X of the file"
  (declare (type u32 x y))
  (img-fail "bmp" fmt-e-format "run-length data goes past the picture at row " (udec y) ", column " (udec x)))

(defun bmp-rle-index (src pos i four)
  "colour I of the absolute run whose data are at offset POS: a byte each, or 4 bits when FOUR is 1, the high ones first"
  (declare (type u32 src pos i four))
  (cond ((= four 0) (mem-read 8 (+ src pos i)))
        ((= (logand i 1) 0) (ash (mem-read 8 (+ src pos (ash i -1))) -4))
        (t (logand (mem-read 8 (+ src pos (ash i -1))) 15))))

(defun bmp-rle-end (y)
  "refuse run-length data that ends without its end of bitmap, at row Y of the file"
  (declare (type u32 y))
  (img-fail "bmp" fmt-e-format "the run-length data ends at row " (udec y) " without its end of bitmap"))

(defun bmp-rle (src n dst pitch)
  "BI_RLE8 and BI_RLE4 ([BMPRLE]); a pixel no run names stays 0, 0, 0, 0 -> fmt-ok, or a code after its reason"
  (declare (type u32 src n dst pitch))
  (dotimes (y *bmp-height*)
    (dotimes (x *bmp-width*)
      (mem-write 32 (+ dst (* y pitch) (* 4 x)) 0 :le)))
  (let ((pos *bf-off-bits*) (x 0) (y 0) (c 0) (v 0) (r fmt-ok) (bytes 0) (four (if (= *bi-compression* 2) 1 0)))
    (declare (type u32 pos x y c v bytes four) (type s32 r))
    (loop
      (when (< (- n pos) 2) (return-from bmp-rle (bmp-rle-end y)))
      (setq c (mem-read 8 (+ src pos)))
      (setq v (mem-read 8 (+ src pos 1)))
      (setq pos (+ pos 2))
      (cond ((> c 0)                                            ; encoded mode: C pixels of the colour or colours in V
             (when (or (>= y *bmp-height*) (> c (- *bmp-width* x))) (return-from bmp-rle (bmp-rle-past x y)))
             (dotimes (i c)
               (setq r (bmp-put src dst pitch (+ x i) y
                                (cond ((= four 0) v) ((= (logand i 1) 0) (ash v -4)) (t (logand v 15)))))
               (when (/= r fmt-ok) (return-from bmp-rle r)))
             (setq x (+ x c)))
            ((= v 0)                                            ; end of line
             (when (>= y *bmp-height*) (return-from bmp-rle (bmp-rle-past x y)))
             (setq x 0)
             (setq y (+ y 1)))
            ((= v 1) (return-from bmp-rle fmt-ok))              ; end of bitmap
            ((= v 2)                                            ; delta: right and up
             (when (< (- n pos) 2) (return-from bmp-rle (bmp-rle-end y)))
             (setq c (mem-read 8 (+ src pos)))
             (setq v (mem-read 8 (+ src pos 1)))
             (when (or (> c (- *bmp-width* x)) (> v (- *bmp-height* y))) (return-from bmp-rle (bmp-rle-past x y)))
             (setq pos (+ pos 2))
             (setq x (+ x c))
             (setq y (+ y v)))
            (t                                                  ; absolute mode: V colours, padded to 16 bits
             (setq bytes (if (= four 0) v (floor (+ v 1) 2)))
             (setq bytes (* 2 (floor (+ bytes 1) 2)))
             (when (> bytes (- n pos)) (return-from bmp-rle (bmp-rle-end y)))
             (when (or (>= y *bmp-height*) (> v (- *bmp-width* x))) (return-from bmp-rle (bmp-rle-past x y)))
             (dotimes (i v)
               (setq r (bmp-put src dst pitch (+ x i) y (bmp-rle-index src pos i four)))
               (when (/= r fmt-ok) (return-from bmp-rle r)))
             (setq x (+ x v))
             (setq pos (+ pos bytes)))))))

(defun bmp-decode (src n dst size pitch)
  "decode the N-byte file at SRC to 8-bit RGBA at DST, SIZE bytes, a row every PITCH -> fmt-ok, or a code after its reason"
  (declare (type u32 src n dst pitch) (type u64 size))
  (let ((r (bmp-parse src n)))
    (declare (type s32 r))
    (when (= r fmt-ok) (setq r (img-dst-check *bmp-width* *bmp-height* size pitch)))
    (cond ((/= r fmt-ok) r)
          ((or (= *bi-compression* 1) (= *bi-compression* 2)) (bmp-rle src n dst pitch))
          ((<= *bi-bit-count* 8) (bmp-indexed src dst pitch))
          (t (bmp-direct src dst pitch)))))

