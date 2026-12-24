;;;; pnm.lisp - the Netpbm pictures PBM, PGM and PPM, as data ([PBM], [PGM], [PPM]).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A file is the two letters of PNM-MAGIC, then decimal numbers in ASCII with white space (PNM-SPACE) between them:
;;;; the width, the height and, but for a PBM, the maxval (1 to 65535); a # before the raster starts a comment, to the
;;;; end of its line. One white space character, then the raster, the top row first, its samples as PNM-FORMATS says:
;;;; plain, each a decimal number (in a PBM a digit 0 or 1, white space free); or raw, each a byte, or two with the
;;;; high one first when the maxval is above 255 (in a PBM 8 pixels a byte, the leftmost in the high bit, each row
;;;; filled to a byte). In a PBM 1 is black. The numbers are text, which DEFMEDIASYNTAX has no coding for: src/lib/media/
;;;; pnm.lisp reads them, and takes the letters and the tables from here.

(in-package :lib)

(defmediasyntax pnm-magic (:spec "the magic number, [PBM], [PGM], [PPM]" :root t :layer :bytes)
  (pnm-p (u 8) :equal #x50 :doc "the letter P")
  (pnm-kind (u 8) :doc "the digit 1 to 6"))

;; a row a digit, 1 to 6: 1 for a plain raster, the samples a pixel, 1 for a PBM (bits, no maxval)
(defmediatable pnm-formats
  :spec "[PBM], [PGM], [PPM]: P1 to P6" :dims (6 3)
  :values (1 1 1
           1 1 0
           1 3 0
           0 1 1
           0 1 0
           0 3 0))

(defmediatable pnm-space
  :spec "[PPM]: TAB, LF, VT, FF, CR, space" :dims (6)
  :values (9 10 11 12 13 32))
