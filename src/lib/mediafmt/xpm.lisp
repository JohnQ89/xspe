;;;; xpm.lisp - the X PixMap format, version 3, as data ([XPM] chapter 2).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A file is C source: the comment /* XPM */, then "static char* NAME[] = {", strings with commas between them, "};".
;;;; The strings are, in order: the values, "WIDTH HEIGHT NCOLORS CPP [X_HOTSPOT Y_HOTSPOT] [XPMEXT]" in base 10; NCOLORS
;;;; colours, "CHARS {KEY COLOR}+", CHARS being the CPP characters that stand for the colour and KEY one of XPM-KEYS; HEIGHT
;;;; rows of WIDTH * CPP characters; and with XPMEXT the extensions. XPM-SPACE is between words. A COLOR is # and the RGB
;;;; code in hexadecimal, % and an HSV code ("not implemented"), or a name, None for transparent. This is text, which
;;;; DEFMEDIASYNTAX has no coding for: src/lib/media/xpm.lisp reads it, and takes the tables from here.

(in-package :lib)

;; the contexts a colour is for, each the letters of its key, the first one highest: m mono, s symbolic name, g4 4 greys,
;; g more greys, c colour
(defmediatable xpm-keys
  :spec "[XPM] 2, the Colors section" :dims (5)
  :values (#x6D #x73 #x6734 #x67 #x63))

(defmediatable xpm-space
  :spec "[XPM] 2: tabulation and space" :dims (2)
  :values (9 32))

;; the hexadecimal digits after a #: 4, 8, 12 or 16 bits a component, the most significant ones of 16
(defmediatable xpm-digits
  :spec "[XPARSECOLOR]: #RGB, #RRGGBB, #RRRGGGBBB, #RRRRGGGGBBBB" :dims (4)
  :values (3 6 9 12))
