;;;; xpm.lisp - X PixMap files, version 3, decoded guest to guest, as 8-bit RGBA.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; (xpm-parse src n) reads the values of the file of N bytes at guest SRC and sets *xpm-width* and *xpm-height*;
;;;; (xpm-decode src n dst size pitch) parses the file and writes its pixels at DST (SIZE bytes, rows PITCH bytes apart),
;;;; the top row first, each pixel the bytes R, G, B, A. The layout is src/lib/mediafmt/xpm.lisp's. A colour is the one of its
;;;; key c, for a colour visual; None is 0, 0, 0, 0 and every other colour has alpha 255. The digits after a # are the
;;;; most significant ones of 16 bits ([XPARSECOLOR]: #3A7 is #3000A0007000), and a component keeps its high 8 bits.
;;;; Refused by name: a colour name but None (X looks names up in a server's database), an HSV code, a colour with no
;;;; key c, an escape in a string, XPM 2, more than 8 characters a pixel or XPM-COLOURS-MAX colours.

(in-package :lib)

(defconstant xpm-colours-max 8192)

(declaim (type u32 *xpm-width* *xpm-height* *xpm-colours* *xpm-cpp* *xpm-ext* *xpm-str* *xpm-end* *xpm-word*
               *xpm-used-n*)
         (type (simple-array u64 (16384)) *xpm-key*)
         (type (simple-array u32 (16384)) *xpm-rgba*)
         (type (simple-array u32 (8192)) *xpm-used*))
(defparameter *xpm-width* 0)
(defparameter *xpm-height* 0)
(defparameter *xpm-colours* 0)
(defparameter *xpm-cpp* 0)              ; characters a pixel
(defparameter *xpm-ext* 0)              ; 1: XPMEXT, extensions follow the pixels
(defparameter *xpm-str* 0)              ; the last string read: the offset of its first character
(defparameter *xpm-end* 0)              ; ... and of the quote after it
(defparameter *xpm-word* 0)             ; the last word read: its offset (its end is *img-at*)
;; the colours by their characters, a hash table with open addresses: the characters (0: an empty slot) and the pixel
(defparameter *xpm-key* (make-array 16384 :element-type 'u64 :initial-element 0))
(defparameter *xpm-rgba* (make-array 16384 :element-type 'u32 :initial-element 0))
(defparameter *xpm-used* (make-array 8192 :element-type 'u32 :initial-element 0)) ; the slots in use
(defparameter *xpm-used-n* 0)           ; how many: at most XPM-COLOURS-MAX, half of the table

(defun xpm-byte (src pos n)
  "the byte at offset POS, 0 at the file's end"
  (declare (type u32 src pos n))
  (if (< pos n) (mem-read 8 (+ src pos)) 0))

(defun xpm-skip (src pos n)
  "the offset after the white space and the comments of C from POS on"
  (declare (type u32 src pos n))
  (loop
    (let ((c (xpm-byte src pos n)))
      (cond ((or (= c 32) (<= 9 c 13)) (setq pos (+ pos 1)))
            ((and (= c 47) (= (xpm-byte src (+ pos 1) n) 42))
             (setq pos (+ pos 2))
             (loop while (and (< pos n) (not (and (= (xpm-byte src pos n) 42) (= (xpm-byte src (+ pos 1) n) 47))))
                   do (setq pos (+ pos 1)))
             (setq pos (min n (+ pos 2))))
            (t (return-from xpm-skip pos))))))

(defun xpm-string (src pos n)
  "the array's next string from offset POS on, *XPM-STR* to *XPM-END*, *IMG-AT* after it -> 1, 0 at the array's }, or a code"
  (declare (type u32 src pos n))
  (setq pos (xpm-skip src pos n))
  (when (= (xpm-byte src pos n) 125) (return-from xpm-string 0))
  (unless (= (xpm-byte src pos n) 34)
    (return-from xpm-string (img-fail "xpm" fmt-e-format "no string at byte " (udec pos))))
  (setq pos (+ pos 1))
  (setq *xpm-str* pos)
  (loop
    (let ((c (xpm-byte src pos n)))
      (cond ((= c 34)
             (setq *xpm-end* pos)
             (setq pos (xpm-skip src (+ pos 1) n))
             (cond ((= (xpm-byte src pos n) 44) (setq pos (+ pos 1)))
                   ((/= (xpm-byte src pos n) 125)
                    (return-from xpm-string
                      (img-fail "xpm" fmt-e-format "no comma or } after the string at byte " (udec *xpm-str*)))))
             (setq *img-at* pos)
             (return-from xpm-string 1))
            ((= c 92)
             (return-from xpm-string
               (img-fail "xpm" fmt-e-unsupported "the escape at byte " (udec pos) " is not described")))
            ((and (< c 32) (/= c 9))
             (return-from xpm-string (img-fail "xpm" fmt-e-format "a string is cut at byte " (udec pos))))
            (t (setq pos (+ pos 1)))))))

(defun xpm-next-word (src pos)
  "the last string's next word from offset POS on, *XPM-WORD* to *IMG-AT* -> its length, 0 at the string's end"
  (declare (type u32 src pos))
  (loop while (and (< pos *xpm-end*) (img-member (mem-read 8 (+ src pos)) xpm-space)) do (setq pos (+ pos 1)))
  (setq *xpm-word* pos)
  (loop while (and (< pos *xpm-end*) (not (img-member (mem-read 8 (+ src pos)) xpm-space))) do (setq pos (+ pos 1)))
  (setq *img-at* pos)
  (- pos *xpm-word*))

(defun xpm-number (src)
  "the last string's next word as a decimal number -> it, or negative"
  (declare (type u32 src))
  (let ((len (xpm-next-word src *img-at*)) (end *img-at*) (v 0))
    (declare (type u32 len end) (type s64 v))
    (setq v (img-dec src *xpm-word* end))
    (if (or (= len 0) (/= *img-at* end)) -1 v)))

(defun xpm-values (src)
  "the values string's numbers and XPMEXT -> fmt-ok, or a code after its reason"
  (declare (type u32 src))
  (let ((after 0) (w 0) (h 0) (colours 0) (cpp 0) (more 0))
    (declare (type u32 after more) (type s64 w h colours cpp))
    (setq after *img-at*)
    (setq *img-at* *xpm-str*)
    (setq w (xpm-number src))
    (setq h (xpm-number src))
    (setq colours (xpm-number src))
    (setq cpp (xpm-number src))
    (setq *xpm-ext* 0)
    (when (or (<= w 0) (<= h 0) (<= colours 0) (<= cpp 0))
      (return-from xpm-values
        (img-fail "xpm" fmt-e-format "the width, height, colours or characters a pixel are missing, 0 or too large")))
    ;; the hotspot, two numbers, and XPMEXT: MORE counts the words before XPMEXT
    (loop while (> (xpm-next-word src *img-at*) 0) do
      (cond ((and (= (- *img-at* *xpm-word*) 6) (= (mem-read 32 (+ src *xpm-word*) :be) #x58504D45)
                  (= (mem-read 16 (+ src *xpm-word* 4) :be) #x5854) (= *xpm-ext* 0))
             (setq *xpm-ext* 1))
            ((= *xpm-ext* 1) (setq more 9))
            (t (setq more (+ more 1)))))
    (unless (or (= more 0) (= more 2))
      (return-from xpm-values (img-fail "xpm" fmt-e-format "the values are not 4 or 6 numbers, with XPMEXT or without")))
    (when (> cpp 8)
      (return-from xpm-values
        (img-fail "xpm" fmt-e-unsupported (udec cpp) " characters a pixel are more than the 8 this decoder keeps")))
    (when (> colours xpm-colours-max)
      (return-from xpm-values
        (img-fail "xpm" fmt-e-space (udec colours) " colours are more than the " (udec xpm-colours-max)
                  " this decoder keeps")))
    (setq *xpm-width* w)
    (setq *xpm-height* h)
    (setq *xpm-colours* colours)
    (setq *xpm-cpp* cpp)
    (setq *img-at* after)
    fmt-ok))

(defun xpm-parse (src n)
  "read the N-byte file at SRC to its values, *IMG-AT* after them -> fmt-ok, or a code after its reason"
  (declare (type u32 src n))
  (let ((pos 9) (r 0))
    (declare (type u32 pos) (type s32 r))
    (when (and (>= n 6) (= (mem-read 32 src :be) #x21205850) (= (mem-read 16 (+ src 4) :be) #x4D32))
      (return-from xpm-parse (img-fail "xpm" fmt-e-unsupported "! XPM2, version 2 of the format, is not described")))
    (unless (and (>= n 9) (= (mem-read 64 src :be) #x2F2A2058504D202A) (= (mem-read 8 (+ src 8)) 47))
      (return-from xpm-parse (img-fail "xpm" fmt-e-format "the file does not start with /* XPM */")))
    ;; the declaration, to its {
    (setq pos (xpm-skip src pos n))
    (loop while (and (< pos n) (/= (xpm-byte src pos n) 123) (/= (xpm-byte src pos n) 34))
          do (setq pos (xpm-skip src (+ pos 1) n)))
    (unless (= (xpm-byte src pos n) 123)
      (return-from xpm-parse (img-fail "xpm" fmt-e-format "no { starts the array of strings")))
    (setq r (xpm-string src (+ pos 1) n))
    (cond ((< r 0) r)
          ((= r 0) (img-fail "xpm" fmt-e-format "the array has no values"))
          (t (xpm-values src)))))

(defun xpm-hex-digit (c)
  "the value of the hexadecimal digit C, 16 for another character"
  (declare (type u32 c))
  (cond ((<= 48 c 57) (- c 48))
        ((<= 65 c 70) (- c 55))
        ((<= 97 c 102) (- c 87))
        (t 16)))

(defun xpm-rgb (src pos digits)
  "the pixel of the DIGITS hexadecimal digits at offset POS -> it, or -1 when one is no digit"
  (declare (type u32 src pos digits))
  (let ((each (floor digits 3)) (pixel #xFF000000) (v 0) (d 0))
    (declare (type u32 each pixel v d))
    (dotimes (k 3)
      (setq v 0)
      (dotimes (i each)
        (setq d (xpm-hex-digit (mem-read 8 (+ src pos (* k each) i))))
        (when (> d 15) (return-from xpm-rgb -1))
        (setq v (logior (* 16 v) d)))
      ;; V is the most significant bits of 16; the high 8 of those
      (setq v (ash (ash v (- 16 (* 4 each))) -8))
      (setq pixel (logior pixel (ash v (* 8 k)))))
    (the s64 pixel)))

(defun xpm-colour (src)
  "the pixel of the last word, a colour -> it, or a negative code after its reason"
  (declare (type u32 src))
  (let* ((pos *xpm-word*) (len (- *img-at* pos)) (c (mem-read 8 (+ src pos))) (pixel -1))
    (declare (type u32 pos len c) (type s64 pixel))
    (cond ((= c 35)
           (when (img-member (- len 1) xpm-digits) (setq pixel (xpm-rgb src (+ pos 1) (- len 1))))
           (if (< pixel 0)
               (img-fail "xpm" fmt-e-format "the colour " (text (+ src pos) len) " is not # and 3, 6, 9 or 12 digits")
               pixel))
          ((= c 37)
           (img-fail "xpm" fmt-e-unsupported "the HSV colour " (text (+ src pos) len) " is not described"))
          ((and (= len 4) (= (logior (mem-read 32 (+ src pos) :be) #x20202020) #x6E6F6E65)) 0) ; none
          (t (img-fail "xpm" fmt-e-unsupported "the colour name " (text (+ src pos) len)
                       " is not described (# and None are)")))))

(defun xpm-chars (src pos)
  "the *XPM-CPP* characters at offset POS as one number, never 0"
  (declare (type u32 src pos))
  (let ((key 0))
    (declare (type u64 key))
    (dotimes (i *xpm-cpp*)
      (setq key (logior (wrap 64 (ash key 8)) (mem-read 8 (+ src pos i)))))
    key))

(defun xpm-slot (key)
  "the table's slot of the characters KEY: theirs, or the empty one where they would go"
  (declare (type u64 key))
  (let ((slot (ash (wrap 64 (* key #x9E3779B97F4A7C15)) -50)))
    (declare (type u32 slot))
    (loop while (and (/= (aref *xpm-key* slot) 0) (/= (aref *xpm-key* slot) key))
          do (setq slot (logand (+ slot 1) 16383)))
    slot))

(defun xpm-colour-line (src i)
  "colour I from the last string: its characters and the colour of its key c -> fmt-ok, or a code after its reason"
  (declare (type u32 src i))
  (let ((slot 0) (key 0) (len 0) (pixel -1) (v 0) (pos 0))
    (declare (type u32 slot key len pos) (type s64 pixel v))
    (when (<= (- *xpm-end* *xpm-str*) *xpm-cpp*)
      (return-from xpm-colour-line (img-fail "xpm" fmt-e-format "colour " (udec i) " is cut")))
    (setq slot (xpm-slot (xpm-chars src *xpm-str*)))
    (when (/= (aref *xpm-key* slot) 0)
      (return-from xpm-colour-line (img-fail "xpm" fmt-e-format "colour " (udec i) " has the characters of another")))
    (setq pos (+ *xpm-str* *xpm-cpp*))
    (unless (img-member (mem-read 8 (+ src pos)) xpm-space)
      (return-from xpm-colour-line (img-fail "xpm" fmt-e-format "colour " (udec i) " has no space after its characters")))
    (loop
      (setq len (xpm-next-word src pos))
      (when (= len 0) (return nil))
      (setq key (cond ((= len 1) (mem-read 8 (+ src *xpm-word*)))
                      ((= len 2) (mem-read 16 (+ src *xpm-word*) :be))
                      (t 0)))
      (when (or (not (img-member key xpm-keys)) (= (xpm-next-word src *img-at*) 0))
        (return-from xpm-colour-line
          (img-fail "xpm" fmt-e-format "colour " (udec i) " is not pairs of a key (m, s, g4, g, c) and a word")))
      (setq pos *img-at*)
      (when (= key 99)                                          ; c
        (setq v (xpm-colour src))
        (when (< v 0) (return-from xpm-colour-line (the s32 v)))
        (setq pixel v)))
    (when (< pixel 0)
      (return-from xpm-colour-line
        (img-fail "xpm" fmt-e-unsupported "colour " (udec i) " has no key c, a colour for a colour visual")))
    (setf (aref *xpm-key* slot) (xpm-chars src *xpm-str*))
    (setf (aref *xpm-rgba* slot) (logand pixel #xFFFFFFFF))
    (setf (aref *xpm-used* *xpm-used-n*) slot)
    (setq *xpm-used-n* (+ *xpm-used-n* 1))
    fmt-ok))

(defun xpm-row (src y out)
  "row Y from the last string to OUT -> fmt-ok, or a code after its reason"
  (declare (type u32 src y) (type u64 out))
  (let ((slot 0))
    (declare (type u32 slot))
    (when (/= (- *xpm-end* *xpm-str*) (* *xpm-width* *xpm-cpp*))
      (return-from xpm-row
        (img-fail "xpm" fmt-e-format "row " (udec y) " has " (udec (- *xpm-end* *xpm-str*)) " characters, not "
                  (udec (* *xpm-width* *xpm-cpp*)))))
    (dotimes (x *xpm-width*)
      (setq slot (xpm-slot (xpm-chars src (+ *xpm-str* (* x *xpm-cpp*)))))
      (when (= (aref *xpm-key* slot) 0)
        (return-from xpm-row
          (img-fail "xpm" fmt-e-format "row " (udec y) " has characters of no colour at column " (udec x))))
      (mem-write 32 (+ out (* 4 x)) (aref *xpm-rgba* slot) :le))
    fmt-ok))

(defun xpm-decode (src n dst size pitch)
  "decode the N-byte file at SRC to 8-bit RGBA at DST, SIZE bytes, a row every PITCH -> fmt-ok, or a code after its reason"
  (declare (type u32 src n dst pitch) (type u64 size))
  (let ((r (xpm-parse src n)))
    (declare (type s32 r))
    (when (= r fmt-ok) (setq r (img-dst-check *xpm-width* *xpm-height* size pitch)))
    (when (/= r fmt-ok) (return-from xpm-decode r))
    (dotimes (i *xpm-used-n*) (setf (aref *xpm-key* (aref *xpm-used* i)) 0)) ; the picture before
    (setq *xpm-used-n* 0)
    (dotimes (i (+ *xpm-colours* *xpm-height*))
      (setq r (xpm-string src *img-at* n))
      (when (= r 0)
        (return-from xpm-decode
          (img-fail "xpm" fmt-e-format "the array ends after " (udec i) " of its " (udec *xpm-colours*)
                    " colours and " (udec *xpm-height*) " rows")))
      (when (> r 0)
        ;; XPM-COLOUR-LINE reads words, which move *IMG-AT*: the offset after the string is kept
        (let ((after *img-at*))
          (declare (type u32 after))
          (setq r (if (< i *xpm-colours*)
                      (xpm-colour-line src i)
                      (xpm-row src (- i *xpm-colours*) (+ dst (* (- i *xpm-colours*) pitch)))))
          (setq *img-at* after)))
      (when (/= r fmt-ok) (return-from xpm-decode r)))
    ;; the extensions, when the values name them, then the array's end
    (loop
      (setq r (xpm-string src *img-at* n))
      (when (<= r 0) (return-from xpm-decode r))
      (when (= *xpm-ext* 0)
        (return-from xpm-decode (img-fail "xpm" fmt-e-format "strings follow the last row, and the values name no XPMEXT"))))))
