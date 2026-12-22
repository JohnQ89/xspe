;;;; swkbd.lisp - the text a console's on-screen keyboard answers in the player's place (--swkbd-text).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A machine whose system draws a keyboard over the game (the 3DS's software keyboard, the PS3's on-screen
;;;; keyboard) has no box here to ask the player in: it answers this text when the option gives one, else what its
;;;; own file says. The text is UTF-8, the keyboards' UTF-16.
(in-package :lib)

;; the platform's --swkbd-text: its UTF-8 bytes at EA (at most MAX) -> how many it has (more than
;; MAX when it is longer), or -1 when it is not set. The reference: *REF-SWKBD-TEXT*, set by the tests
(defvar *ref-swkbd-text* nil "Reference only: the text --swkbd-text gives, as a string of bytes")
(defhost host-swkbd-text ((ea u32) (max u32)) s32
  (let ((tx *ref-swkbd-text*))
    (if (null tx)
        -1
        (progn (dotimes (i (min max (length tx))) (mem-write 8 (+ ea i) (char-code (char tx i))))
               (length tx)))))

(defun utf16-put (ea unit be)
  "the UTF-16 UNIT at EA, big-endian when BE is 1, little-endian when 0"
  (declare (type u32 ea unit) (type (integer 0 1) be))
  (mem-write 8 (+ ea (- 1 be)) (ldb (byte 8 8) unit))
  (mem-write 8 (+ ea be) (ldb (byte 8 0) unit))
  nil)

(defun utf8-units (src n dst most be)
  "the UTF-8 of N bytes at SRC as UTF-16 units at DST (their order BE, utf16-put's), its first MOST at most: a byte
   that starts no character, a sequence cut short, an overlong form or a surrogate each U+FFFD [SCARLETNX swkbd.c]
   -> the units the whole text makes, which UTF16-CUT cuts"
  (declare (type u32 src n dst most) (type (integer 0 1) be))
  (let ((i 0) (all 0))
    (declare (type u32 i all))
    (loop while (< i n) do
      (let ((c (mem-read 8 (+ src i))) (need 0))
        (declare (type u32 c need))
        (setq i (+ i 1))
        (when (>= c #x80)
          (setq need (cond ((and (>= c #xC2) (<= c #xDF)) 1) ((and (>= c #xE0) (<= c #xEF)) 2)
                           ((and (>= c #xF0) (<= c #xF4)) 3) (t 0)))
          (if (= need 0)
              (setq c #xFFFD)
              (let ((k 0))
                (declare (type u32 k))
                (setq c (logand c (ash #x3F (- need))))
                (loop while (and (< k need) (< (+ i k) n) (= (logand (mem-read 8 (+ src i k)) #xC0) #x80))
                      do (setq c (logior (ash c 6) (logand (mem-read 8 (+ src i k)) #x3F)) k (+ k 1)))
                (setq i (+ i k))
                (when (or (< k need) (and (= need 2) (< c #x800)) (and (= need 3) (or (< c #x10000) (> c #x10FFFF)))
                          (and (>= c #xD800) (< c #xE000)))
                  (setq c #xFFFD)))))
        (when (>= c #x10000)
          (when (< all most) (utf16-put (+ dst (* 2 all)) (+ #xD800 (ash (- c #x10000) -10)) be))
          (setq all (+ all 1) c (+ #xDC00 (logand (- c #x10000) #x3FF))))
        (when (< all most) (utf16-put (+ dst (* 2 all)) c be))
        (setq all (+ all 1))))
    all))

(defun utf16-cut (ea n most be)
  "how many of the N units at EA are kept when MOST are at most: one less than MOST where it would split a pair"
  (declare (type u32 ea n most) (type (integer 0 1) be))
  (cond ((<= n most) n)
        ((= most 0) 0)
        ((= (logand (mem-read 8 (+ ea (* 2 (- most 1)) (- 1 be))) #xFC) #xD8) (- most 1))
        (t most)))
