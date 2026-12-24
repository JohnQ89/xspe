;;;; bmp.lisp - the Windows bitmap file's headers, as data ([BMPINFO], [BMPV5], [BMPFILE], [BMPRLE]).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A BMP-FILE is followed at byte 14 by an information header whose first field (BMP-DIB) says which one it is:
;;;; 40 bytes BITMAPINFOHEADER, 108 BITMAPV4HEADER, 124 BITMAPV5HEADER; BMP-INFO is the rest of the first 40 bytes,
;;;; the same in all three. BMP-MASKS follows at byte 54: a V4 or V5 header's own fields, or after a 40-byte header
;;;; the masks that BI_BITFIELDS adds. BMP-V4 and BMP-V5 are what these two add after the masks. Then the colour table
;;;; (RGBQUADs: blue, green, red, a reserved byte) and, at bf-off-bits, the pixels: rows of
;;;; floor((width * depth + 31) / 32) * 4 bytes, the last row first unless the height is negative; the leftmost pixel
;;;; of a byte is its high bits. Every value is little-endian. src/lib/media/bmp.lisp derives its header readers from
;;;; these.

(in-package :lib)

(defmediasyntax bmp-file (:spec "BITMAPFILEHEADER, [BMPFILE]" :root t :layer :bytes)
  (bf-type (ul 16) :equal #x4D42 :doc "the letters BM")
  (bf-size (ul 32) :doc "the file's bytes, not held to it")
  (bf-reserved1 (ul 16) :local t)
  (bf-reserved2 (ul 16) :local t)
  (bf-off-bits (ul 32) :doc "where the pixels start, from the file's first byte"))

(defmediasyntax bmp-dib (:spec "biSize, [BMPINFO], [BMPV5]" :root t :layer :bytes)
  (bi-size (ul 32)))

(defmediasyntax bmp-info (:spec "BITMAPINFOHEADER after biSize, [BMPINFO]" :root t :layer :bytes)
  (bi-width (ul 32) :doc "signed, above 0")
  (bi-height (ul 32) :doc "signed: below 0 for a top-down picture")
  (bi-planes (ul 16) :equal 1)
  (bi-bit-count (ul 16))
  (bi-compression (ul 32))
  (bi-size-image (ul 32))
  (bi-x-pels (ul 32) :local t)
  (bi-y-pels (ul 32) :local t)
  (bi-clr-used (ul 32) :doc "0: 2 ^ bi-bit-count")
  (bi-clr-important (ul 32) :local t))

(defmediasyntax bmp-masks (:spec "the colour masks, [BMPINFO], [BMPV5]" :root t :layer :bytes)
  (bi-red-mask (ul 32))
  (bi-green-mask (ul 32))
  (bi-blue-mask (ul 32)))

(defmediasyntax bmp-v4 (:spec "BITMAPV4HEADER after its colour masks, [BMPV5]" :root t :layer :bytes)
  (bi-alpha-mask (ul 32))
  (bi-cs-type (ul 32))
  (bi-red-x (ul 32) :local t)
  (bi-red-y (ul 32) :local t)
  (bi-red-z (ul 32) :local t)
  (bi-green-x (ul 32) :local t)
  (bi-green-y (ul 32) :local t)
  (bi-green-z (ul 32) :local t)
  (bi-blue-x (ul 32) :local t)
  (bi-blue-y (ul 32) :local t)
  (bi-blue-z (ul 32) :local t)
  (bi-gamma-red (ul 32) :local t)
  (bi-gamma-green (ul 32) :local t)
  (bi-gamma-blue (ul 32) :local t))

(defmediasyntax bmp-v5 (:spec "BITMAPV5HEADER after BITMAPV4HEADER's fields, [BMPV5]" :root t :layer :bytes)
  (bi-intent (ul 32))
  (bi-profile-data (ul 32))
  (bi-profile-size (ul 32))
  (bi-reserved (ul 32)))

(defmediatable bmp-headers
  :spec "biSize, [BMPINFO], [BMPV5]"
  :dims (3)
  :values (40 108 124))

;; Each depth and compression that go together, as compression * 256 + depth;
;; compression 0 BI_RGB, 1 BI_RLE8, 2 BI_RLE4, 3 BI_BITFIELDS
;; (4 BI_JPEG and 5 BI_PNG hold another format's file: not described).
(defmediatable bmp-forms
  :spec "biBitCount with biCompression ([BMPV5]; the numbers, [MSWMF] 2.1.1.7)"
  :dims (10)
  :values (#x01 #x04 #x08 #x10 #x18 #x20 #x108 #x204 #x310 #x320))

(defmediatable bmp-rgb-masks
  :spec "biBitCount 16, 24 and 32 with BI_RGB, [BMPV5]"
  :dims (3 3)
  :values (#x7C00 #x3E0 #x1F
           #xFF0000 #xFF00 #xFF
           #xFF0000 #xFF00 #xFF))
