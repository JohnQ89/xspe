;;;; bits.lisp - the limits and result codes, the bit unpacker and the helper equations ([VORBIS1] 2, 9).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :lib.vorbis)

;;; ---- result codes --------------------------------------------------------------

(defconstant +vorbis-ok+ 0)
(defconstant +vorbis-end+ -1)          ; the stream driver: no more packets
(defconstant +vorbis-e-state+ -2)      ; a call out of order (a header twice, audio before the headers)
(defconstant +vorbis-e-header+ -3)     ; a header packet that is cut short, or without its magic or framing bit
(defconstant +vorbis-e-version+ -4)    ; vorbis_version is not 0, or channels, rate or block sizes are not allowed
(defconstant +vorbis-e-capacity+ -5)   ; a legal stream past a limit of this decoder (below)
(defconstant +vorbis-e-codebook+ -6)
(defconstant +vorbis-e-time+ -7)       ; a time domain transform that is not 0
(defconstant +vorbis-e-floor+ -8)
(defconstant +vorbis-e-residue+ -9)
(defconstant +vorbis-e-mapping+ -10)
(defconstant +vorbis-e-mode+ -11)
(defconstant +vorbis-e-not-audio+ -12) ; a header packet or an empty one where audio is: ignore it (4.3)
(defconstant +vorbis-e-packet+ -13)    ; an audio packet cut short before its window, or with no such mode
(defconstant +vorbis-e-buffer+ -14)    ; the caller's buffer holds fewer samples than the packet gives
(defconstant +vorbis-e-gap+ -15)       ; the stream driver: a page was lost
(defconstant +vorbis-e-ogg+ -16)       ; the stream driver: a bad or cut page, or a packet too long

(defconstant +vorbis-s16+ 0)           ; VORBIS-DECODE's sample formats, little-endian and interleaved
(defconstant +vorbis-f32+ 1)

;;; ---- the limits (README.md) ----------------------------------------------------

(defconstant +vb-channels+ 8)          ; the channel orders that 4.3.9 defines
(defconstant +vb-block+ 8192)          ; 4.2.2: the longest block
(defconstant +vb-half+ 4096)
(defconstant +vb-books+ 256)           ; 4.2.4: the most there can be
(defconstant +vb-book-entries+ 65536)  ; entries of one codebook
(defconstant +vb-entries+ 131072)      ; used entries of all codebooks
(defconstant +vb-mults+ 262144)        ; multiplicands of all codebooks
(defconstant +vb-fast+ 10)             ; codewords up to this many bits are read from a table
(defconstant +vb-configs+ 64)          ; floors, residues, mappings, modes: the most there can be

;;; ---- the bit unpacker (2) ------------------------------------------------------

(defstruct (vbr (:conc-name br-))
  (ea 0 :type (unsigned-byte 64))      ; the packet, in the wide space
  (pos 0 :type (unsigned-byte 32))     ; bits read
  (end 0 :type (unsigned-byte 32))     ; bits there are
  (eop 0 :type (unsigned-byte 1)))     ; a read went past the end: every later one fails too (2.1.8)

(defun br-start (br ea len)
  (declare (type vbr br) (type u64 ea) (type u32 len))
  (setf (br-ea br) ea (br-pos br) 0 (br-end br) (* 8 (min len #x1000000)) (br-eop br) 0)
  nil)

(defun br-peek (br n)
  "the next N (0 to 32) bits, the first one the lowest, without reading them; bits past the end are 0"
  (declare (type vbr br) (type u32 n))
  (let ((byte (ash (br-pos br) -3)) (nbytes (ash (br-end br) -3)) (skew (logand (br-pos br) 7)) (v 0))
    (declare (type u32 byte nbytes skew) (type u64 v))
    (dotimes (i 5)
      (when (< (+ byte i) nbytes)
        (setq v (logior v (ash (wmem-read 8 (+ (br-ea br) byte i)) (* 8 i))))))
    (logand (ash v (- skew)) (- (ash 1 n) 1))))

(defun br-skip (br n)
  "read N bits -> 1, or 0 at the end of the packet"
  (declare (type vbr br) (type u32 n))
  (cond ((or (= (br-eop br) 1) (> n (- (br-end br) (br-pos br))))
         (setf (br-eop br) 1 (br-pos br) (br-end br))
         0)
        (t (incf (br-pos br) n) 1)))

(defun br-read (br n)
  "the unsigned integer of the next N (0 to 32) bits; 0 past the end, with BR-EOP set"
  (declare (type vbr br) (type u32 n))
  (let ((v (br-peek br n)))
    (declare (type u32 v))
    (if (= (br-skip br n) 1) v 0)))

(defun br-flag (br)
  (declare (type vbr br))
  (br-read br 1))

;;; ---- helper equations (9.2) ----------------------------------------------------

(defun vb-ilog (x)
  "9.2.1: the position of the highest set bit; 0 for 0"
  (declare (type u32 x))
  (integer-length x))

(defun vb-rev32 (x)
  "the 32 bits of X in the other order"
  (declare (type u32 x))
  (setq x (logior (ash (logand x #x55555555) 1) (logand (ash x -1) #x55555555)))
  (setq x (logior (ash (logand x #x33333333) 2) (logand (ash x -2) #x33333333)))
  (setq x (logior (ash (logand x #x0F0F0F0F) 4) (logand (ash x -4) #x0F0F0F0F)))
  (setq x (logior (ash (logand x #x00FF00FF) 8) (logand (ash x -8) #x00FF00FF)))
  (logior (wrap 32 (ash x 16)) (ash x -16)))

(defun vb-float32 (x)
  "9.2.2, float32_unpack: a 21-bit magnitude, a sign, and an exponent biased by 788. The exponent is held to
-63..63, as [LIBVORBIS] _float32_unpack holds it"
  (declare (type u32 x))
  (let* ((mant (logand x #x1FFFFF))
         (e (- (logand (ash x -21) #x3FF) 788))
         (scale (bits-f64 (ash (+ 1023 (max -63 (min 63 e))) 52)))
         (m (float (if (logbitp 31 x) (- mant) mant) 1d0)))
    (declare (type u32 mant) (type s32 e) (type double-float scale m))
    (float (* m scale) 1.0)))

(defun vb-power-fits (base dims limit)
  "1 when BASE to the power DIMS is at most LIMIT"
  (declare (type u32 base dims limit))
  (let ((p 1))
    (declare (type u64 p))
    (if (<= base 1)
        (if (<= base limit) 1 0)
        (progn
          (dotimes (i dims)
            (setq p (* p base))
            (when (> p limit) (return-from vb-power-fits 0)))
          1))))

(defun vb-lookup1-values (entries dims)
  "9.2.3: the greatest r with r^DIMS <= ENTRIES (DIMS at least 1, ENTRIES at least 1)"
  (declare (type u32 entries dims))
  (let ((lo 1) (hi entries))
    (declare (type u32 lo hi))
    (loop while (< lo hi) do
      (let ((mid (ash (+ lo hi 1) -1)))
        (declare (type u32 mid))
        (if (= (vb-power-fits mid dims entries) 1)
            (setq lo mid)
            (setq hi (- mid 1)))))
    lo))
