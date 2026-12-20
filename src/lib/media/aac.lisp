;;;; aac.lisp - pure-Lisp ISO/IEC 13818-7 & 14496-3 AAC-LC audio decoder.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Complete pure static Lisp AAC-LC decoder (zero external C libraries, zero runtime libm):
;;;;   - ADTS framing (MPEG-2/MPEG-4, optional CRC) and raw frames via AudioSpecificConfig
;;;;   - Syntactic elements: SCE, CPE, LFE, DSE, PCE, FIL, END (up to 8 channels, 1024 samples/ch)
;;;;   - All 4 window sequences (ONLY_LONG, LONG_START, EIGHT_SHORT, LONG_STOP) + sine & KBD windows
;;;;   - All 12 ISO Huffman codebooks (scalefactor + spectral cb 1..11 incl. ESC), compiled to O(1) LUTs
;;;;   - Pulse data, Temporal Noise Shaping (TNS all-pole LPC), M/S stereo, Intensity Stereo, PNS
;;;;   - Fast O(N log N) IMDCT-2048 & 8x IMDCT-256 via shared audsp.lisp + exact overlap-add -> s16 PCM

(in-package :lib)

(defconstant +aac-only-long+  0)
(defconstant +aac-long-start+ 1)
(defconstant +aac-eight-short+ 2)
(defconstant +aac-long-stop+  3)

(defconstant +aac-bt-zero+  0)
(defconstant +aac-bt-noise+ 13)
(defconstant +aac-bt-is2+   14)
(defconstant +aac-bt-is+    15)

;; ISO/IEC 14496-3 static tables (Huffman codebooks, SWB offsets, windows, pow43, pow2sf)
(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *aac-iso-sf-codes* '(
    #x3FFE8 #x3FFE6 #x3FFE7 #x3FFE5 #x7FFF5 #x7FFF1 #x7FFED #x7FFF6 #x7FFEE #x7FFEF #x7FFF0 #x7FFFC #x7FFFD #x7FFFF #x7FFFE #x7FFF7
    #x7FFF8 #x7FFFB #x7FFF9 #x3FFE4 #x7FFFA #x3FFE3 #x1FFEF #x1FFF0 #xFFF5 #x1FFEE #xFFF2 #xFFF3 #xFFF4 #xFFF1 #x7FF6 #x7FF7
    #x3FF9 #x3FF5 #x3FF7 #x3FF3 #x3FF6 #x3FF2 #x1FF7 #x1FF5 #xFF9 #xFF7 #xFF6 #x7F9 #xFF4 #x7F8 #x3F9 #x3F7
    #x3F5 #x1F8 #x1F7 #xFA #xF8 #xF6 #x79 #x3A #x38 #x1A #xB #x4 #x0 #xA #xC #x1B
    #x39 #x3B #x78 #x7A #xF7 #xF9 #x1F6 #x1F9 #x3F4 #x3F6 #x3F8 #x7F5 #x7F4 #x7F6 #x7F7 #xFF5
    #xFF8 #x1FF4 #x1FF6 #x1FF8 #x3FF8 #x3FF4 #xFFF0 #x7FF4 #xFFF6 #x7FF5 #x3FFE2 #x7FFD9 #x7FFDA #x7FFDB #x7FFDC #x7FFDD
    #x7FFDE #x7FFD8 #x7FFD2 #x7FFD3 #x7FFD4 #x7FFD5 #x7FFD6 #x7FFF2 #x7FFDF #x7FFE7 #x7FFE8 #x7FFE9 #x7FFEA #x7FFEB #x7FFE6 #x7FFE0
    #x7FFE1 #x7FFE2 #x7FFE3 #x7FFE4 #x7FFE5 #x7FFD7 #x7FFEC #x7FFF4 #x7FFF3))
  (defparameter *aac-iso-sf-bits* '(
    18 18 18 18 19 19 19 19 19 19 19 19 19 19 19 19
    19 19 19 18 19 18 17 17 16 17 16 16 16 16 15 15
    14 14 14 14 14 14 13 13 12 12 12 11 12 11 10 10
    10 9 9 8 8 8 7 6 6 5 4 3 1 4 4 5
    6 6 7 7 8 8 9 9 10 10 10 11 11 11 11 12
    12 13 13 13 14 14 16 15 16 15 18 19 19 19 19 19
    19 19 19 19 19 19 19 19 19 19 19 19 19 19 19 19
    19 19 19 19 19 19 19 19 19))
  (defparameter *aac-iso-cb1-codes* '(
    #x7F8 #x1F1 #x7FD #x3F5 #x68 #x3F0 #x7F7 #x1EC #x7F5 #x3F1 #x72 #x3F4 #x74 #x11 #x76 #x1EB
    #x6C #x3F6 #x7FC #x1E1 #x7F1 #x1F0 #x61 #x1F6 #x7F2 #x1EA #x7FB #x1F2 #x69 #x1ED #x77 #x17
    #x6F #x1E6 #x64 #x1E5 #x67 #x15 #x62 #x12 #x0 #x14 #x65 #x16 #x6D #x1E9 #x63 #x1E4
    #x6B #x13 #x71 #x1E3 #x70 #x1F3 #x7FE #x1E7 #x7F3 #x1EF #x60 #x1EE #x7F0 #x1E2 #x7FA #x3F3
    #x6A #x1E8 #x75 #x10 #x73 #x1F4 #x6E #x3F7 #x7F6 #x1E0 #x7F9 #x3F2 #x66 #x1F5 #x7FF #x1F7
    #x7F4))
  (defparameter *aac-iso-cb1-bits* '(
    11 9 11 10 7 10 11 9 11 10 7 10 7 5 7 9
    7 10 11 9 11 9 7 9 11 9 11 9 7 9 7 5
    7 9 7 9 7 5 7 5 1 5 7 5 7 9 7 9
    7 5 7 9 7 9 11 9 11 9 7 9 11 9 11 10
    7 9 7 5 7 9 7 10 11 9 11 10 7 9 11 9
    11))
  (defparameter *aac-iso-cb2-codes* '(
    #x1F3 #x6F #x1FD #xEB #x23 #xEA #x1F7 #xE8 #x1FA #xF2 #x2D #x70 #x20 #x6 #x2B #x6E
    #x28 #xE9 #x1F9 #x66 #xF8 #xE7 #x1B #xF1 #x1F4 #x6B #x1F5 #xEC #x2A #x6C #x2C #xA
    #x27 #x67 #x1A #xF5 #x24 #x8 #x1F #x9 #x0 #x7 #x1D #xB #x30 #xEF #x1C #x64
    #x1E #xC #x29 #xF3 #x2F #xF0 #x1FC #x71 #x1F2 #xF4 #x21 #xE6 #xF7 #x68 #x1F8 #xEE
    #x22 #x65 #x31 #x2 #x26 #xED #x25 #x6A #x1FB #x72 #x1FE #x69 #x2E #xF6 #x1FF #x6D
    #x1F6))
  (defparameter *aac-iso-cb2-bits* '(
    9 7 9 8 6 8 9 8 9 8 6 7 6 5 6 7
    6 8 9 7 8 8 6 8 9 7 9 8 6 7 6 5
    6 7 6 8 6 5 6 5 3 5 6 5 6 8 6 7
    6 5 6 8 6 8 9 7 9 8 6 8 8 7 9 8
    6 7 6 4 6 8 6 7 9 7 9 7 6 8 9 7
    9))
  (defparameter *aac-iso-cb3-codes* '(
    #x0 #x9 #xEF #xB #x19 #xF0 #x1EB #x1E6 #x3F2 #xA #x35 #x1EF #x34 #x37 #x1E9 #x1ED
    #x1E7 #x3F3 #x1EE #x3ED #x1FFA #x1EC #x1F2 #x7F9 #x7F8 #x3F8 #xFF8 #x8 #x38 #x3F6 #x36 #x75
    #x3F1 #x3EB #x3EC #xFF4 #x18 #x76 #x7F4 #x39 #x74 #x3EF #x1F3 #x1F4 #x7F6 #x1E8 #x3EA #x1FFC
    #xF2 #x1F1 #xFFB #x3F5 #x7F3 #xFFC #xEE #x3F7 #x7FFE #x1F0 #x7F5 #x7FFD #x1FFB #x3FFA #xFFFF #xF1
    #x3F0 #x3FFC #x1EA #x3EE #x3FFB #xFF6 #xFFA #x7FFC #x7F2 #xFF5 #xFFFE #x3F4 #x7F7 #x7FFB #xFF7 #xFF9
    #x7FFA))
  (defparameter *aac-iso-cb3-bits* '(
    1 4 8 4 5 8 9 9 10 4 6 9 6 6 9 9
    9 10 9 10 13 9 9 11 11 10 12 4 6 10 6 7
    10 10 10 12 5 7 11 6 7 10 9 9 11 9 10 13
    8 9 12 10 11 12 8 10 15 9 11 15 13 14 16 8
    10 14 9 10 14 12 12 15 11 12 16 10 11 15 12 12
    15))
  (defparameter *aac-iso-cb4-codes* '(
    #x7 #x16 #xF6 #x18 #x8 #xEF #x1EF #xF3 #x7F8 #x19 #x17 #xED #x15 #x1 #xE2 #xF0
    #x70 #x3F0 #x1EE #xF1 #x7FA #xEE #xE4 #x3F2 #x7F6 #x3EF #x7FD #x5 #x14 #xF2 #x9 #x4
    #xE5 #xF4 #xE8 #x3F4 #x6 #x2 #xE7 #x3 #x0 #x6B #xE3 #x69 #x1F3 #xEB #xE6 #x3F6
    #x6E #x6A #x1F4 #x3EC #x1F0 #x3F9 #xF5 #xEC #x7FB #xEA #x6F #x3F7 #x7F9 #x3F3 #xFFF #xE9
    #x6D #x3F8 #x6C #x68 #x1F5 #x3EE #x1F2 #x7F4 #x7F7 #x3F1 #xFFE #x3ED #x1F1 #x7F5 #x7FE #x3F5
    #x7FC))
  (defparameter *aac-iso-cb4-bits* '(
    4 5 8 5 4 8 9 8 11 5 5 8 5 4 8 8
    7 10 9 8 11 8 8 10 11 10 11 4 5 8 4 4
    8 8 8 10 4 4 8 4 4 7 8 7 9 8 8 10
    7 7 9 10 9 10 8 8 11 8 7 10 11 10 12 8
    7 10 7 7 9 10 9 11 11 10 12 10 9 11 11 10
    11))
  (defparameter *aac-iso-cb5-codes* '(
    #x1FFF #xFF7 #x7F4 #x7E8 #x3F1 #x7EE #x7F9 #xFF8 #x1FFD #xFFD #x7F1 #x3E8 #x1E8 #xF0 #x1EC #x3EE
    #x7F2 #xFFA #xFF4 #x3EF #x1F2 #xE8 #x70 #xEC #x1F0 #x3EA #x7F3 #x7EB #x1EB #xEA #x1A #x8
    #x19 #xEE #x1EF #x7ED #x3F0 #xF2 #x73 #xB #x0 #xA #x71 #xF3 #x7E9 #x7EF #x1EE #xEF
    #x18 #x9 #x1B #xEB #x1E9 #x7EC #x7F6 #x3EB #x1F3 #xED #x72 #xE9 #x1F1 #x3ED #x7F7 #xFF6
    #x7F0 #x3E9 #x1ED #xF1 #x1EA #x3EC #x7F8 #xFF9 #x1FFC #xFFC #xFF5 #x7EA #x3F3 #x3F2 #x7F5 #xFFB
    #x1FFE))
  (defparameter *aac-iso-cb5-bits* '(
    13 12 11 11 10 11 11 12 13 12 11 10 9 8 9 10
    11 12 12 10 9 8 7 8 9 10 11 11 9 8 5 4
    5 8 9 11 10 8 7 4 1 4 7 8 11 11 9 8
    5 4 5 8 9 11 11 10 9 8 7 8 9 10 11 12
    11 10 9 8 9 10 11 12 13 12 12 11 10 10 11 12
    13))
  (defparameter *aac-iso-cb6-codes* '(
    #x7FE #x3FD #x1F1 #x1EB #x1F4 #x1EA #x1F0 #x3FC #x7FD #x3F6 #x1E5 #xEA #x6C #x71 #x68 #xF0
    #x1E6 #x3F7 #x1F3 #xEF #x32 #x27 #x28 #x26 #x31 #xEB #x1F7 #x1E8 #x6F #x2E #x8 #x4
    #x6 #x29 #x6B #x1EE #x1EF #x72 #x2D #x2 #x0 #x3 #x2F #x73 #x1FA #x1E7 #x6E #x2B
    #x7 #x1 #x5 #x2C #x6D #x1EC #x1F9 #xEE #x30 #x24 #x2A #x25 #x33 #xEC #x1F2 #x3F8
    #x1E4 #xED #x6A #x70 #x69 #x74 #xF1 #x3FA #x7FF #x3F9 #x1F6 #x1ED #x1F8 #x1E9 #x1F5 #x3FB
    #x7FC))
  (defparameter *aac-iso-cb6-bits* '(
    11 10 9 9 9 9 9 10 11 10 9 8 7 7 7 8
    9 10 9 8 6 6 6 6 6 8 9 9 7 6 4 4
    4 6 7 9 9 7 6 4 4 4 6 7 9 9 7 6
    4 4 4 6 7 9 9 8 6 6 6 6 6 8 9 10
    9 8 7 7 7 7 8 10 11 10 9 9 9 9 9 10
    11))
  (defparameter *aac-iso-cb7-codes* '(
    #x0 #x5 #x37 #x74 #xF2 #x1EB #x3ED #x7F7 #x4 #xC #x35 #x71 #xEC #xEE #x1EE #x1F5
    #x36 #x34 #x72 #xEA #xF1 #x1E9 #x1F3 #x3F5 #x73 #x70 #xEB #xF0 #x1F1 #x1F0 #x3EC #x3FA
    #xF3 #xED #x1E8 #x1EF #x3EF #x3F1 #x3F9 #x7FB #x1ED #xEF #x1EA #x1F2 #x3F3 #x3F8 #x7F9 #x7FC
    #x3EE #x1EC #x1F4 #x3F4 #x3F7 #x7F8 #xFFD #xFFE #x7F6 #x3F0 #x3F2 #x3F6 #x7FA #x7FD #xFFC #xFFF))
  (defparameter *aac-iso-cb7-bits* '(
    1 3 6 7 8 9 10 11 3 4 6 7 8 8 9 9
    6 6 7 8 8 9 9 10 7 7 8 8 9 9 10 10
    8 8 9 9 10 10 10 11 9 8 9 9 10 10 11 11
    10 9 9 10 10 11 12 12 11 10 10 10 11 11 12 12))
  (defparameter *aac-iso-cb8-codes* '(
    #xE #x5 #x10 #x30 #x6F #xF1 #x1FA #x3FE #x3 #x0 #x4 #x12 #x2C #x6A #x75 #xF8
    #xF #x2 #x6 #x14 #x2E #x69 #x72 #xF5 #x2F #x11 #x13 #x2A #x32 #x6C #xEC #xFA
    #x71 #x2B #x2D #x31 #x6D #x70 #xF2 #x1F9 #xEF #x68 #x33 #x6B #x6E #xEE #xF9 #x3FC
    #x1F8 #x74 #x73 #xED #xF0 #xF6 #x1F6 #x1FD #x3FD #xF3 #xF4 #xF7 #x1F7 #x1FB #x1FC #x3FF))
  (defparameter *aac-iso-cb8-bits* '(
    5 4 5 6 7 8 9 10 4 3 4 5 6 7 7 8
    5 4 4 5 6 7 7 8 6 5 5 6 6 7 8 8
    7 6 6 6 7 7 8 9 8 7 6 7 7 8 8 10
    9 7 7 8 8 8 9 9 10 8 8 8 9 9 9 10))
  (defparameter *aac-iso-cb9-codes* '(
    #x0 #x5 #x37 #xE7 #x1DE #x3CE #x3D9 #x7C8 #x7CD #xFC8 #xFDD #x1FE4 #x1FEC #x4 #xC #x35
    #x72 #xEA #xED #x1E2 #x3D1 #x3D3 #x3E0 #x7D8 #xFCF #xFD5 #x36 #x34 #x71 #xE8 #xEC #x1E1
    #x3CF #x3DD #x3DB #x7D0 #xFC7 #xFD4 #xFE4 #xE6 #x70 #xE9 #x1DD #x1E3 #x3D2 #x3DC #x7CC #x7CA
    #x7DE #xFD8 #xFEA #x1FDB #x1DF #xEB #x1DC #x1E6 #x3D5 #x3DE #x7CB #x7DD #x7DC #xFCD #xFE2 #xFE7
    #x1FE1 #x3D0 #x1E0 #x1E4 #x3D6 #x7C5 #x7D1 #x7DB #xFD2 #x7E0 #xFD9 #xFEB #x1FE3 #x1FE9 #x7C4 #x1E5
    #x3D7 #x7C6 #x7CF #x7DA #xFCB #xFDA #xFE3 #xFE9 #x1FE6 #x1FF3 #x1FF7 #x7D3 #x3D8 #x3E1 #x7D4 #x7D9
    #xFD3 #xFDE #x1FDD #x1FD9 #x1FE2 #x1FEA #x1FF1 #x1FF6 #x7D2 #x3D4 #x3DA #x7C7 #x7D7 #x7E2 #xFCE #xFDB
    #x1FD8 #x1FEE #x3FF0 #x1FF4 #x3FF2 #x7E1 #x3DF #x7C9 #x7D6 #xFCA #xFD0 #xFE5 #xFE6 #x1FEB #x1FEF #x3FF3
    #x3FF4 #x3FF5 #xFE0 #x7CE #x7D5 #xFC6 #xFD1 #xFE1 #x1FE0 #x1FE8 #x1FF0 #x3FF1 #x3FF8 #x3FF6 #x7FFC #xFE8
    #x7DF #xFC9 #xFD7 #xFDC #x1FDC #x1FDF #x1FED #x1FF5 #x3FF9 #x3FFB #x7FFD #x7FFE #x1FE7 #xFCC #xFD6 #xFDF
    #x1FDE #x1FDA #x1FE5 #x1FF2 #x3FFA #x3FF7 #x3FFC #x3FFD #x7FFF))
  (defparameter *aac-iso-cb9-bits* '(
    1 3 6 8 9 10 10 11 11 12 12 13 13 3 4 6
    7 8 8 9 10 10 10 11 12 12 6 6 7 8 8 9
    10 10 10 11 12 12 12 8 7 8 9 9 10 10 11 11
    11 12 12 13 9 8 9 9 10 10 11 11 11 12 12 12
    13 10 9 9 10 11 11 11 12 11 12 12 13 13 11 9
    10 11 11 11 12 12 12 12 13 13 13 11 10 10 11 11
    12 12 13 13 13 13 13 13 11 10 10 11 11 11 12 12
    13 13 14 13 14 11 10 11 11 12 12 12 12 13 13 14
    14 14 12 11 11 12 12 12 13 13 13 14 14 14 15 12
    11 12 12 12 13 13 13 13 14 14 15 15 13 12 12 12
    13 13 13 13 14 14 14 14 15))
  (defparameter *aac-iso-cb10-codes* '(
    #x22 #x8 #x1D #x26 #x5F #xD3 #x1CF #x3D0 #x3D7 #x3ED #x7F0 #x7F6 #xFFD #x7 #x0 #x1
    #x9 #x20 #x54 #x60 #xD5 #xDC #x1D4 #x3CD #x3DE #x7E7 #x1C #x2 #x6 #xC #x1E #x28
    #x5B #xCD #xD9 #x1CE #x1DC #x3D9 #x3F1 #x25 #xB #xA #xD #x24 #x57 #x61 #xCC #xDD
    #x1CC #x1DE #x3D3 #x3E7 #x5D #x21 #x1F #x23 #x27 #x59 #x64 #xD8 #xDF #x1D2 #x1E2 #x3DD
    #x3EE #xD1 #x55 #x29 #x56 #x58 #x62 #xCE #xE0 #xE2 #x1DA #x3D4 #x3E3 #x7EB #x1C9 #x5E
    #x5A #x5C #x63 #xCA #xDA #x1C7 #x1CA #x1E0 #x3DB #x3E8 #x7EC #x1E3 #xD2 #xCB #xD0 #xD7
    #xDB #x1C6 #x1D5 #x1D8 #x3CA #x3DA #x7EA #x7F1 #x1E1 #xD4 #xCF #xD6 #xDE #xE1 #x1D0 #x1D6
    #x3D1 #x3D5 #x3F2 #x7EE #x7FB #x3E9 #x1CD #x1C8 #x1CB #x1D1 #x1D7 #x1DF #x3CF #x3E0 #x3EF #x7E6
    #x7F8 #xFFA #x3EB #x1DD #x1D3 #x1D9 #x1DB #x3D2 #x3CC #x3DC #x3EA #x7ED #x7F3 #x7F9 #xFF9 #x7F2
    #x3CE #x1E4 #x3CB #x3D8 #x3D6 #x3E2 #x3E5 #x7E8 #x7F4 #x7F5 #x7F7 #xFFB #x7FA #x3EC #x3DF #x3E1
    #x3E4 #x3E6 #x3F0 #x7E9 #x7EF #xFF8 #xFFE #xFFC #xFFF))
  (defparameter *aac-iso-cb10-bits* '(
    6 5 6 6 7 8 9 10 10 10 11 11 12 5 4 4
    5 6 7 7 8 8 9 10 10 11 6 4 5 5 6 6
    7 8 8 9 9 10 10 6 5 5 5 6 7 7 8 8
    9 9 10 10 7 6 6 6 6 7 7 8 8 9 9 10
    10 8 7 6 7 7 7 8 8 8 9 10 10 11 9 7
    7 7 7 8 8 9 9 9 10 10 11 9 8 8 8 8
    8 9 9 9 10 10 11 11 9 8 8 8 8 8 9 9
    10 10 10 11 11 10 9 9 9 9 9 9 10 10 10 11
    11 12 10 9 9 9 9 10 10 10 10 11 11 11 12 11
    10 9 10 10 10 10 10 11 11 11 11 12 11 10 10 10
    10 10 10 11 11 12 12 12 12))
  (defparameter *aac-iso-cb11-codes* '(
    #x0 #x6 #x19 #x3D #x9C #xC6 #x1A7 #x390 #x3C2 #x3DF #x7E6 #x7F3 #xFFB #x7EC #xFFA #xFFE
    #x38E #x5 #x1 #x8 #x14 #x37 #x42 #x92 #xAF #x191 #x1A5 #x1B5 #x39E #x3C0 #x3A2 #x3CD
    #x7D6 #xAE #x17 #x7 #x9 #x18 #x39 #x40 #x8E #xA3 #xB8 #x199 #x1AC #x1C1 #x3B1 #x396
    #x3BE #x3CA #x9D #x3C #x15 #x16 #x1A #x3B #x44 #x91 #xA5 #xBE #x196 #x1AE #x1B9 #x3A1
    #x391 #x3A5 #x3D5 #x94 #x9A #x36 #x38 #x3A #x41 #x8C #x9B #xB0 #xC3 #x19E #x1AB #x1BC
    #x39F #x38F #x3A9 #x3CF #x93 #xBF #x3E #x3F #x43 #x45 #x9E #xA7 #xB9 #x194 #x1A2 #x1BA
    #x1C3 #x3A6 #x3A7 #x3BB #x3D4 #x9F #x1A0 #x8F #x8D #x90 #x98 #xA6 #xB6 #xC4 #x19F #x1AF
    #x1BF #x399 #x3BF #x3B4 #x3C9 #x3E7 #xA8 #x1B6 #xAB #xA4 #xAA #xB2 #xC2 #xC5 #x198 #x1A4
    #x1B8 #x38C #x3A4 #x3C4 #x3C6 #x3DD #x3E8 #xAD #x3AF #x192 #xBD #xBC #x18E #x197 #x19A #x1A3
    #x1B1 #x38D #x398 #x3B7 #x3D3 #x3D1 #x3DB #x7DD #xB4 #x3DE #x1A9 #x19B #x19C #x1A1 #x1AA #x1AD
    #x1B3 #x38B #x3B2 #x3B8 #x3CE #x3E1 #x3E0 #x7D2 #x7E5 #xB7 #x7E3 #x1BB #x1A8 #x1A6 #x1B0 #x1B2
    #x1B7 #x39B #x39A #x3BA #x3B5 #x3D6 #x7D7 #x3E4 #x7D8 #x7EA #xBA #x7E8 #x3A0 #x1BD #x1B4 #x38A
    #x1C4 #x392 #x3AA #x3B0 #x3BC #x3D7 #x7D4 #x7DC #x7DB #x7D5 #x7F0 #xC1 #x7FB #x3C8 #x3A3 #x395
    #x39D #x3AC #x3AE #x3C5 #x3D8 #x3E2 #x3E6 #x7E4 #x7E7 #x7E0 #x7E9 #x7F7 #x190 #x7F2 #x393 #x1BE
    #x1C0 #x394 #x397 #x3AD #x3C3 #x3C1 #x3D2 #x7DA #x7D9 #x7DF #x7EB #x7F4 #x7FA #x195 #x7F8 #x3BD
    #x39C #x3AB #x3A8 #x3B3 #x3B9 #x3D0 #x3E3 #x3E5 #x7E2 #x7DE #x7ED #x7F1 #x7F9 #x7FC #x193 #xFFD
    #x3DC #x3B6 #x3C7 #x3CC #x3CB #x3D9 #x3DA #x7D3 #x7E1 #x7EE #x7EF #x7F5 #x7F6 #xFFC #xFFF #x19D
    #x1C2 #xB5 #xA1 #x96 #x97 #x95 #x99 #xA0 #xA2 #xAC #xA9 #xB1 #xB3 #xBB #xC0 #x18F
    #x4))
  (defparameter *aac-iso-cb11-bits* '(
    4 5 6 7 8 8 9 10 10 10 11 11 12 11 12 12
    10 5 4 5 6 7 7 8 8 9 9 9 10 10 10 10
    11 8 6 5 5 6 7 7 8 8 8 9 9 9 10 10
    10 10 8 7 6 6 6 7 7 8 8 8 9 9 9 10
    10 10 10 8 8 7 7 7 7 8 8 8 8 9 9 9
    10 10 10 10 8 8 7 7 7 7 8 8 8 9 9 9
    9 10 10 10 10 8 9 8 8 8 8 8 8 8 9 9
    9 10 10 10 10 10 8 9 8 8 8 8 8 8 9 9
    9 10 10 10 10 10 10 8 10 9 8 8 9 9 9 9
    9 10 10 10 10 10 10 11 8 10 9 9 9 9 9 9
    9 10 10 10 10 10 10 11 11 8 11 9 9 9 9 9
    9 10 10 10 10 10 11 10 11 11 8 11 10 9 9 10
    9 10 10 10 10 10 11 11 11 11 11 8 11 10 10 10
    10 10 10 10 10 10 10 11 11 11 11 11 9 11 10 9
    9 10 10 10 10 10 10 11 11 11 11 11 11 9 11 10
    10 10 10 10 10 10 10 10 11 11 11 11 11 11 9 12
    10 10 10 10 10 10 10 11 11 11 11 11 11 12 12 9
    9 8 8 8 8 8 8 8 8 8 8 8 8 8 8 9
    5))
  (defparameter *aac-swb1024-list* '(
    0 4 8 12 16 20 24 28 32 36 40 44 48
    52 56 64 72 80 88 96 108 120 132 144 156 172
    188 212 240 276 320 384 448 512 576 640 704 768 832
    896 960 1024 1024 1024 1024 1024 1024 1024 1024 1024 1024 1024
    0 4 8 12 16 20 24 28 32 36 40 44 48
    52 56 64 72 80 88 100 112 124 140 156 172 192
    216 240 268 304 344 384 424 464 504 544 584 624 664
    704 744 784 824 864 904 944 984 1024 1024 1024 1024 1024
    0 4 8 12 16 20 24 28 32 36 40 48 56
    64 72 80 88 96 108 120 132 144 160 176 196 216
    240 264 292 320 352 384 416 448 480 512 544 576 608
    640 672 704 736 768 800 832 864 896 928 1024 1024 1024
    0 4 8 12 16 20 24 28 32 36 40 48 56
    64 72 80 88 96 108 120 132 144 160 176 196 216
    240 264 292 320 352 384 416 448 480 512 544 576 608
    640 672 704 736 768 800 832 864 896 928 960 992 1024
    0 4 8 12 16 20 24 28 32 36 40 44 52
    60 68 76 84 92 100 108 116 124 136 148 160 172
    188 204 220 240 260 284 308 336 364 396 432 468 508
    552 600 652 704 768 832 896 960 1024 1024 1024 1024 1024
    0 8 16 24 32 40 48 56 64 72 80 88 100
    112 124 136 148 160 172 184 196 212 228 244 260 280
    300 320 344 368 396 424 456 492 532 572 616 664 716
    772 832 896 960 1024 1024 1024 1024 1024 1024 1024 1024 1024
    0 12 24 36 48 60 72 84 96 108 120 132 144
    156 172 188 204 220 236 252 268 288 308 328 348 372
    396 420 448 476 508 544 580 620 664 712 764 820 880
    944 1024 1024 1024 1024 1024 1024 1024 1024 1024 1024 1024 1024))
  (defparameter *aac-swb128-list* '(
    0 4 8 12 16 20 24 32 40 48 64 92 128 128 128 128
    0 4 8 12 16 20 28 36 44 56 68 80 96 112 128 128
    0 4 8 12 16 20 24 28 36 44 52 64 76 92 108 128
    0 4 8 12 16 20 24 28 32 40 48 60 72 88 108 128
    0 4 8 12 16 20 24 28 36 44 52 60 72 88 108 128))

  (defun aac-gen-vlc-raw ()
    "Build list of 12 raw VLC code lists with pre-unpacked spectral tuple symbols:
     0=scalefactor, 1..4=quads (2b each; unsigned 3..4 pack nz_cnt in bits 10..12),
     5..10=pairs (4b each; unsigned 7..10 pack nz_cnt in bits 10..12),
     11=pairs (5b each; packs nz_cnt in bits 10..12)."
    (flet ((mk-id (codes bits)
             (loop for c in codes for b in bits for i from 0 collect (list c b i)))
           (mk-quad (codes bits unsigned-p)
             (loop for c in codes for b in bits for i from 0
                   for q0 = (truncate i 27)
                   for r0 = (- i (* q0 27))
                   for q1 = (truncate r0 9)
                   for r1 = (- r0 (* q1 9))
                   for q2 = (truncate r1 3)
                   for q3 = (- r1 (* q2 3))
                   for nz = (if unsigned-p
                                (+ (if (/= q0 0) 1 0) (if (/= q1 0) 1 0)
                                   (if (/= q2 0) 1 0) (if (/= q3 0) 1 0))
                                0)
                   collect (list c b (logior q0 (ash q1 2) (ash q2 4) (ash q3 6) (ash nz 10)))))
           (mk-pair (codes bits base shift unsigned-p)
             (loop for c in codes for b in bits for i from 0
                   for q0 = (truncate i base)
                   for q1 = (- i (* q0 base))
                   for nz = (if unsigned-p
                                (+ (if (/= q0 0) 1 0) (if (/= q1 0) 1 0))
                                0)
                   collect (list c b (logior q0 (ash q1 shift) (ash nz 10))))))
      (list (mk-id   *aac-iso-sf-codes*   *aac-iso-sf-bits*)
            (mk-quad *aac-iso-cb1-codes*  *aac-iso-cb1-bits*  nil)
            (mk-quad *aac-iso-cb2-codes*  *aac-iso-cb2-bits*  nil)
            (mk-quad *aac-iso-cb3-codes*  *aac-iso-cb3-bits*  t)
            (mk-quad *aac-iso-cb4-codes*  *aac-iso-cb4-bits*  t)
            (mk-pair *aac-iso-cb5-codes*  *aac-iso-cb5-bits*  9  4 nil)
            (mk-pair *aac-iso-cb6-codes*  *aac-iso-cb6-bits*  9  4 nil)
            (mk-pair *aac-iso-cb7-codes*  *aac-iso-cb7-bits*  8  4 t)
            (mk-pair *aac-iso-cb8-codes*  *aac-iso-cb8-bits*  8  4 t)
            (mk-pair *aac-iso-cb9-codes*  *aac-iso-cb9-bits*  13 4 t)
            (mk-pair *aac-iso-cb10-codes* *aac-iso-cb10-bits* 13 4 t)
            (mk-pair *aac-iso-cb11-codes* *aac-iso-cb11-bits* 17 5 t))))

  (defparameter *aac-vlc-compiled* nil)
  (defparameter *aac-vlc-roots-compiled* nil)
  (multiple-value-setq (*aac-vlc-compiled* *aac-vlc-roots-compiled*)
    (aud-compile-vlc-tables (aac-gen-vlc-raw) 10))
  (defparameter *aac-vlc-len*
    (let ((p 1) (n (length *aac-vlc-compiled*)))
      (loop while (< p n) do (setq p (* p 2)))
      p))
  (defparameter *aac-vlc-mask* (- *aac-vlc-len* 1))
  (defparameter *aac-vlc-padded*
    (append *aac-vlc-compiled*
            (make-list (- *aac-vlc-len* (length *aac-vlc-compiled*)) :initial-element 0)))

  (defun aac-gen-pow43-s9 ()
    (loop for i from 0 below 16
          collect (let ((q (- i 4)))
                    (if (or (< q -4) (> q 4))
                        0.0
                        (let ((m (float (expt (float (abs q) 1d0) (/ 4d0 3d0)) 1.0)))
                          (if (< q 0) (- m) m))))))

  (defun aac-bessel-i0 (x)
    (let ((sum 1d0) (term 1d0) (half (* 0.5d0 x)))
      (loop for k from 1 to 32 do
        (let ((r (/ half (float k 1d0))))
          (setq term (* term r r))
          (setq sum (+ sum term))
          (when (< term (* 1d-16 sum)) (return))))
      sum))

  (defun aac-gen-kbd-win (alpha n)
    "Kaiser-Bessel Derived window matching FFmpeg ff_kbd_window_init(alpha, n)."
    (let* ((pi1 3.141592653589793d0)
           (half (truncate n 2))
           (alpha2 (* 4d0 (expt (/ (* alpha pi1) (float n 1d0)) 2)))
           (tmp (make-array (+ half 1) :initial-element 0d0))
           (scale 0d0)
           (sum 0d0)
           (out (make-array n :initial-element 0.0)))
      (dotimes (i (+ half 1))
        (let ((v (aac-bessel-i0 (sqrt (* (float i 1d0) (float (- n i) 1d0) alpha2)))))
          (setf (aref tmp i) v)
          (setq scale (+ scale (* v (if (and (> i 0) (< i half)) 2d0 1d0))))))
      (setq scale (/ 1d0 (+ scale 1d0)))
      (dotimes (i (+ half 1))
        (setq sum (+ sum (aref tmp i)))
        (setf (aref out i) (float (sqrt (* sum scale)) 1.0)))
      (loop for i from (+ half 1) below n do
        (setq sum (+ sum (aref tmp (- n i))))
        (setf (aref out i) (float (sqrt (* sum scale)) 1.0)))
      (coerce out 'list)))

  (defun aac-gen-sine-win (n)
    (let ((pi1 3.141592653589793d0))
      (loop for i from 0 below n
            collect (float (sin (/ (* pi1 (+ (float i 1d0) 0.5d0)) (float (* 2 n) 1d0))) 1.0))))

  (defun aac-gen-pow43 ()
    (loop for i from 0 below 8192
          collect (float (expt (float i 1d0) (/ 4d0 3d0)) 1.0)))

  (defun aac-gen-pow2sf ()
    (loop for i from 0 below 428
          collect (float (expt 2d0 (/ (float (- i 200) 1d0) 4d0)) 1.0))))

(declaim (type (simple-array (signed-byte 32) (#.*aac-vlc-len*)) *aac-vlc-tab*)
         (type (simple-array (unsigned-byte 32) (12)) *aac-vlc-roots*)
         (type (simple-array (unsigned-byte 32) (16)) *aac-rates*)
         (type (simple-array (unsigned-byte 16) (364)) *aac-swb-1024*)
         (type (simple-array (unsigned-byte 16) (80)) *aac-swb-128*)
         (type (simple-array (unsigned-byte 8) (13))
               *aac-swb1024-map* *aac-swb128-map* *aac-num-swb-1024* *aac-num-swb-128*
               *aac-tns-max-1024* *aac-tns-max-128*)
         (type (simple-array single-float (64)) *aac-tns-map*)
         (type (simple-array single-float (16)) *aac-pow43-s9*)
         (type (simple-array single-float (8192)) *aac-pow43*)
         (type (simple-array single-float (428)) *aac-pow2sf*)
         (type (simple-array single-float (1024)) *aac-sine-1024* *aac-kbd-1024*)
         (type (simple-array single-float (128)) *aac-sine-128* *aac-kbd-128*))

(defparameter *aac-vlc-tab*
  (make-array #.*aac-vlc-len* :element-type '(signed-byte 32) :initial-contents '#.*aac-vlc-padded*))
(defparameter *aac-vlc-roots*
  (make-array 12 :element-type '(unsigned-byte 32) :initial-contents '#.*aac-vlc-roots-compiled*))
(defparameter *aac-rates*
  (make-array 16 :element-type '(unsigned-byte 32)
              :initial-contents '(96000 88200 64000 48000 44100 32000 24000 22050
                                  16000 12000 11025 8000 7350 0 0 0)))
(defparameter *aac-swb-1024*
  (make-array 364 :element-type '(unsigned-byte 16) :initial-contents '#.*aac-swb1024-list*))
(defparameter *aac-swb-128*
  (make-array 80 :element-type '(unsigned-byte 16) :initial-contents '#.*aac-swb128-list*))
(defparameter *aac-swb1024-map*
  (make-array 13 :element-type '(unsigned-byte 8) :initial-contents '(0 0 1 2 2 3 4 4 5 5 5 6 6)))
(defparameter *aac-swb128-map*
  (make-array 13 :element-type '(unsigned-byte 8) :initial-contents '(0 0 0 1 1 1 2 2 3 3 3 4 4)))
(defparameter *aac-num-swb-1024*
  (make-array 13 :element-type '(unsigned-byte 8) :initial-contents '(41 41 47 49 49 51 47 47 43 43 43 40 40)))
(defparameter *aac-num-swb-128*
  (make-array 13 :element-type '(unsigned-byte 8) :initial-contents '(12 12 12 14 14 14 15 15 15 15 15 15 15)))
(defparameter *aac-tns-max-1024*
  (make-array 13 :element-type '(unsigned-byte 8) :initial-contents '(31 31 34 40 42 51 46 46 42 42 42 39 39)))
(defparameter *aac-tns-max-128*
  (make-array 13 :element-type '(unsigned-byte 8) :initial-contents '(9 9 10 14 14 14 14 14 14 14 14 14 14)))
(defparameter *aac-tns-map*
  (make-array 64 :element-type 'single-float
              :initial-contents
              '(;; 0: coef_compress=0, coef_res=0 (3-bit)
                0.0 -0.43388373 -0.78183150 -0.97492790 0.98480773 0.86602539 0.64278758 0.34202015
                0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0
                ;; 1: coef_compress=0, coef_res=1 (4-bit)
                0.0 -0.20791170 -0.40673664 -0.58778524 -0.74314481 -0.86602539 -0.95105654 -0.99452192
                0.99573416 0.96182561 0.89516330 0.79801720 0.67369562 0.52643216 0.36124167 0.18374951
                ;; 2: coef_compress=1, coef_res=0 (2-bit)
                0.0 -0.43388373 0.64278758 0.34202015
                0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0
                ;; 3: coef_compress=1, coef_res=1 (3-bit)
                0.0 -0.20791170 -0.40673664 -0.58778524 0.67369562 0.52643216 0.36124167 0.18374951
                0.0 0.0 0.0 0.0 0.0 0.0 0.0 0.0)))
(defparameter *aac-pow43-s9*
  (make-array 16 :element-type 'single-float :initial-contents '#.(aac-gen-pow43-s9)))
(defparameter *aac-pow43*
  (make-array 8192 :element-type 'single-float :initial-contents '#.(aac-gen-pow43)))
(defparameter *aac-pow2sf*
  (make-array 428 :element-type 'single-float :initial-contents '#.(aac-gen-pow2sf)))
(defparameter *aac-sine-1024*
  (make-array 1024 :element-type 'single-float :initial-contents '#.(aac-gen-sine-win 1024)))
(defparameter *aac-sine-128*
  (make-array 128 :element-type 'single-float :initial-contents '#.(aac-gen-sine-win 128)))
(defparameter *aac-kbd-1024*
  (make-array 1024 :element-type 'single-float :initial-contents '#.(aac-gen-kbd-win 4d0 1024)))
(defparameter *aac-kbd-128*
  (make-array 128 :element-type 'single-float :initial-contents '#.(aac-gen-kbd-win 6d0 128)))

(define-aud-vlc-decoder aac-vlc-get *aac-vlc-tab* 10)

;;; ---- Per-stream persistent state & per-frame working buffers ---------------------------------

(declaim (type (simple-array (unsigned-byte 32) (16)) *aac-sr-idx* *aac-rate* *aac-ch-cfg* *aac-rng*)
         (type (simple-array (unsigned-byte 8) (16)) *aac-raw*)
         (type (simple-array single-float (#.(* 16 8 512))) *aac-saved*)
         (type (simple-array (unsigned-byte 8) (#.(* 16 8))) *aac-prev-wseq* *aac-prev-kbd*)
         ;; Working buffers for current SCE/CPE (up to 2 channels)
         (type (simple-array (signed-byte 32) (2048)) *aac-qcoef*)
         (type (simple-array single-float (2048)) *aac-coef*)
         (type (simple-array (unsigned-byte 8) (256)) *aac-bt*)
         (type (simple-array single-float (256)) *aac-sf*)
         (type (simple-array (unsigned-byte 8) (128)) *aac-ms*)
         (type (simple-array (unsigned-byte 8) (16)) *aac-glens*)
         (type (simple-array (unsigned-byte 32) (2))
               *aac-ics-wseq* *aac-ics-kbd* *aac-ics-nwg* *aac-ics-nwin*
               *aac-ics-maxsfb* *aac-ics-numswb* *aac-ics-tnsmax*)
         (type (simple-array (unsigned-byte 8) (2)) *aac-tns-pres*)
         (type (simple-array (unsigned-byte 8) (16)) *aac-tns-nfilt*)
         (type (simple-array (unsigned-byte 8) (64)) *aac-tns-len* *aac-tns-ord* *aac-tns-dir*)
         (type (simple-array single-float (1280)) *aac-tns-coef*)
         (type (simple-array single-float (32)) *aac-tns-lpc*)
         (type (simple-array (unsigned-byte 16) (4)) *aac-pulse-pos* *aac-pulse-amp*)
         (type (simple-array single-float (1024)) *aac-mdct-buf* *aac-out*)
         (type (simple-array single-float (128)) *aac-win-tmp*)
         (type (simple-array single-float (8)) *aac-q3-tab*)
         (type u32 *aac-pulse-num* *aac-has-is*))

(defparameter *aac-sr-idx*   (make-array 16 :element-type '(unsigned-byte 32) :initial-element 3))
(defparameter *aac-rate*     (make-array 16 :element-type '(unsigned-byte 32) :initial-element 48000))
(defparameter *aac-ch-cfg*   (make-array 16 :element-type '(unsigned-byte 32) :initial-element 2))
(defparameter *aac-rng*      (make-array 16 :element-type '(unsigned-byte 32) :initial-element #x1F2E3D4C))
(defparameter *aac-raw*      (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *aac-saved*    (make-array (* 16 8 512) :element-type 'single-float :initial-element 0.0))
(defparameter *aac-prev-wseq* (make-array (* 16 8) :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *aac-prev-kbd*  (make-array (* 16 8) :element-type '(unsigned-byte 8) :initial-element 0))

(defparameter *aac-qcoef*     (make-array 2048 :element-type '(signed-byte 32) :initial-element 0))
(defparameter *aac-coef*      (make-array 2048 :element-type 'single-float :initial-element 0.0))
(defparameter *aac-bt*        (make-array 256 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *aac-sf*        (make-array 256 :element-type 'single-float :initial-element 0.0))
(defparameter *aac-ms*        (make-array 128 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *aac-glens*     (make-array 16 :element-type '(unsigned-byte 8) :initial-element 1))
(defparameter *aac-ics-wseq*  (make-array 2 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *aac-ics-kbd*   (make-array 2 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *aac-ics-nwg*   (make-array 2 :element-type '(unsigned-byte 32) :initial-element 1))
(defparameter *aac-ics-nwin*  (make-array 2 :element-type '(unsigned-byte 32) :initial-element 1))
(defparameter *aac-ics-maxsfb* (make-array 2 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *aac-ics-numswb* (make-array 2 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *aac-ics-tnsmax* (make-array 2 :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *aac-tns-pres*  (make-array 2 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *aac-tns-nfilt* (make-array 16 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *aac-tns-len*   (make-array 64 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *aac-tns-ord*   (make-array 64 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *aac-tns-dir*   (make-array 64 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *aac-tns-coef*  (make-array 1280 :element-type 'single-float :initial-element 0.0))
(defparameter *aac-tns-lpc*   (make-array 32 :element-type 'single-float :initial-element 0.0))
(defparameter *aac-pulse-pos* (make-array 4 :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *aac-pulse-amp* (make-array 4 :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *aac-mdct-buf*  (make-array 1024 :element-type 'single-float :initial-element 0.0))
(defparameter *aac-out*       (make-array 1024 :element-type 'single-float :initial-element 0.0))
(defparameter *aac-win-tmp*   (make-array 128 :element-type 'single-float :initial-element 0.0))
(defparameter *aac-q3-tab*    (make-array 8 :element-type 'single-float :initial-element 0.0))
(defparameter *aac-pulse-num* 0)
(defparameter *aac-has-is* 0)

(defun aac-rate-to-sr-idx (rate)
  (declare (type u32 rate))
  (cond ((>= rate 92017) 0) ((>= rate 75132) 1) ((>= rate 55426) 2)
        ((>= rate 46009) 3) ((>= rate 37566) 4) ((>= rate 27713) 5)
        ((>= rate 23004) 6) ((>= rate 18783) 7) ((>= rate 13856) 8)
        ((>= rate 11502) 9) ((>= rate 9391) 10) ((>= rate 7675) 11) (t 12)))

(defun aac-reset (h)
  "Reset persistent overlap and window state for AAC stream H."
  (declare (type u32 h))
  (when (< h +aud-max-streams+)
    (setf (aref *aac-rng* h) #x1F2E3D4C)
    (let ((sbase (* h 4096))
          (cbase (* h 8)))
      (declare (type u32 sbase cbase))
      (dotimes (i 4096) (setf (aref *aac-saved* (+ sbase i)) 0.0))
      (dotimes (c 8)
        (setf (aref *aac-prev-wseq* (+ cbase c)) 0
              (aref *aac-prev-kbd* (+ cbase c)) 0))))
  nil)

(defun aac-open-config (h ea n ch rate)
  "Configure AAC-LC stream H from AudioSpecificConfig at guest EA (N bytes), or ADTS when N=0."
  (declare (type u32 h ea n ch rate))
  (aac-reset h)
  (setf (aref *aac-raw* h) 0
        (aref *aac-ch-cfg* h) ch
        (aref *aac-rate* h) (if (> rate 0) rate 48000)
        (aref *aac-sr-idx* h) (if (> rate 0) (aac-rate-to-sr-idx rate) 3))
  (when (>= n 2)
    (let ((cn (if (> n 64) 64 n)))
      (declare (type u32 cn))
      (dotimes (i cn) (setf (aref *aud-bs-buf* i) (mem-read 8 (+ ea i))))
      (dotimes (i 16) (setf (aref *aud-bs-buf* (+ cn i)) 0))
      (aud-bs-pack-words cn)
      (setq *aud-bs-pos* 0 *aud-bs-end* (* cn 8))
      (let ((aot (aud-bs-get 5)))
        (declare (type u32 aot))
        (when (= aot 31) (setq aot (+ 32 (aud-bs-get 6))))
        (let ((sri (aud-bs-get 4))
              (r 0))
          (declare (type u32 sri r))
          (if (= sri 15)
              (progn (setq r (aud-bs-get 24) sri (aac-rate-to-sr-idx r)))
              (if (<= sri 12)
                  (setq r (aref *aac-rates* sri))
                  (return-from aac-open-config host-media-invalid)))
          (let ((cc (aud-bs-get 4)))
            (declare (type u32 cc))
            (setf (aref *aac-raw* h) 1
                  (aref *aac-sr-idx* h) sri
                  (aref *aac-rate* h) r
                  (aref *aac-ch-cfg* h) (if (= cc 7) 8 cc)))))))
  0)

;;; ---- Helper lookups for SWB offsets ----------------------------------------------------------

(defun aac-swb-off (sr-idx is-short sfb)
  (declare (type u32 sr-idx is-short sfb))
  (if (/= is-short 0)
      (aref *aac-swb-128* (+ (* (aref *aac-swb128-map* sr-idx) 16) sfb))
      (aref *aac-swb-1024* (+ (* (aref *aac-swb1024-map* sr-idx) 52) sfb))))

;;; ---- Bitstream parsing: ICS info, section data, scalefactors, pulse, TNS, spectrum -----------

(defun aac-decode-ics-info (sr-idx ci)
  "Decode ics_info() into working ICS slot CI (0 or 1) -> 0 or negative error."
  (declare (type u32 sr-idx ci))
  (aud-bs-get1) ; reserved bit
  (let* ((wseq (aud-bs-get 2))
         (kbd (aud-bs-get1))
         (gbase (* ci 8)))
    (declare (type u32 wseq kbd gbase))
    (setf (aref *aac-ics-wseq* ci) wseq
          (aref *aac-ics-kbd* ci) kbd
          (aref *aac-ics-nwg* ci) 1
          (aref *aac-glens* gbase) 1)
    (if (= wseq +aac-eight-short+)
        (let ((max-sfb (aud-bs-get 4))
              (nwg 1))
          (declare (type u32 max-sfb nwg))
          (dotimes (i 7)
            (if (/= (aud-bs-get1) 0)
                (setf (aref *aac-glens* (+ gbase (- nwg 1)))
                      (+ (aref *aac-glens* (+ gbase (- nwg 1))) 1))
                (progn
                  (setf (aref *aac-glens* (+ gbase nwg)) 1)
                  (setq nwg (+ nwg 1)))))
          (setf (aref *aac-ics-nwg* ci) nwg
                (aref *aac-ics-nwin* ci) 8
                (aref *aac-ics-maxsfb* ci) max-sfb
                (aref *aac-ics-numswb* ci) (aref *aac-num-swb-128* sr-idx)
                (aref *aac-ics-tnsmax* ci) (aref *aac-tns-max-128* sr-idx)))
        (let ((max-sfb (aud-bs-get 6)))
          (declare (type u32 max-sfb))
          (setf (aref *aac-ics-nwin* ci) 1
                (aref *aac-ics-maxsfb* ci) max-sfb
                (aref *aac-ics-numswb* ci) (aref *aac-num-swb-1024* sr-idx)
                (aref *aac-ics-tnsmax* ci) (aref *aac-tns-max-1024* sr-idx))
          ;; predictor_data_present must be 0 in AAC-LC
          (when (/= (aud-bs-get1) 0)
            (return-from aac-decode-ics-info host-media-invalid))))
    (when (> (aref *aac-ics-maxsfb* ci) (aref *aac-ics-numswb* ci))
      (return-from aac-decode-ics-info host-media-invalid))
    0))

(defun aac-decode-section-data (ci)
  "Decode section_data() into *AAC-BT*[ci*128 ..] -> 0 or negative error."
  (declare (type u32 ci))
  (let* ((is-short (if (= (aref *aac-ics-wseq* ci) +aac-eight-short+) 1 0))
         (bits (if (/= is-short 0) 3 5))
         (esc (- (ash 1 bits) 1))
         (nwg (aref *aac-ics-nwg* ci))
         (max-sfb (aref *aac-ics-maxsfb* ci))
         (btbase (* ci 128)))
    (declare (type u32 is-short bits esc nwg max-sfb btbase))
    (when (= ci 1) (setq *aac-has-is* 0))
    (dotimes (g nwg)
      (let ((k 0) (row (* g max-sfb)))
        (declare (type u32 k row))
        (loop while (< k max-sfb) do
          (let ((cb (aud-bs-get 4))
                (sect-end k))
            (declare (type u32 cb sect-end))
            (when (= cb 12) (return-from aac-decode-section-data host-media-invalid))
            (when (and (= ci 1) (or (= cb +aac-bt-is+) (= cb +aac-bt-is2+)))
              (setq *aac-has-is* 1))
            (loop
              (let ((incr (aud-bs-get bits)))
                (declare (type u32 incr))
                (setq sect-end (+ sect-end incr))
                (when (or (< (aud-bs-left) 0) (> sect-end max-sfb))
                  (return-from aac-decode-section-data host-media-invalid))
                (when (/= incr esc) (return))))
            (loop while (< k sect-end) do
              (setf (aref *aac-bt* (+ btbase row k)) cb)
              (setq k (+ k 1)))))))
    0))

(defmacro aac-buf-init (bpos buf64 avail widx)
  "Initialize 64-bit MSB register bit-cache (BUF64, AVAIL in 1..32, WIDX) from *AUD-BS-WORDS* at BPOS."
  `(let* ((b0 ,bpos)
          (wi0 (logand (ash b0 -5) #x3FFF))
          (bo0 (logand b0 31)))
     (declare (type u32 b0 wi0 bo0))
     (setq ,avail (- 32 bo0)
           ,widx (wrap 32 (+ wi0 1))
           ,buf64 (wrap 64 (ash (the u64 (aref *aud-bs-words* wi0)) (+ 32 bo0))))))

(defmacro aac-buf-refill (buf64 avail widx)
  "Ensure AVAIL >= 32 with ONE u32 word load from *AUD-BS-WORDS*."
  `(when (<= ,avail 32)
     (setq ,buf64 (logior ,buf64
                          (wrap 64 (ash (the u64 (aref *aud-bs-words* (logand ,widx #x3FFF)))
                                        (- 32 ,avail))))
           ,widx (wrap 32 (+ ,widx 1))
           ,avail (+ ,avail 32))))

(defmacro aac-buf-vlc (root buf64 avail widx sym-var)
  "Compact O(1) 10-bit-root VLC decode from 64-bit register bit-cache into SYM-VAR (cold helper for >10b)."
  `(progn
     (aac-buf-refill ,buf64 ,avail ,widx)
     (let ((e (aref *aac-vlc-tab* (logand (+ ,root (the u32 (ash ,buf64 -54))) #.*aac-vlc-mask*))))
       (declare (type s32 e))
       (if (= (logand e #x20) 0)
           (let ((l (the u32 (logand e #x1F))))
             (declare (type u32 l))
             (setq ,buf64 (wrap 64 (ash ,buf64 l))
                   ,avail (- ,avail l)
                   ,sym-var (the u32 (ash e -6))))
           (progn
             (setq *aud-bs-pos* (- (ash ,widx 5) ,avail)
                   ,sym-var (the u32 (aac-vlc-get-slow (the u32 (ash ,buf64 -32)) e)))
             (aac-buf-init *aud-bs-pos* ,buf64 ,avail ,widx))))))

(defmacro aac-buf-vlc-signs (root buf64 avail widx sym-var signs-var)
  "Fused 10-bit-root VLC + sign-bit batch extraction: advances BUF64 ONCE by (len + nz_cnt), cutting critical path in half!"
  `(progn
     (aac-buf-refill ,buf64 ,avail ,widx)
     (let ((e (aref *aac-vlc-tab* (logand (+ ,root (the u32 (ash ,buf64 -54))) #.*aac-vlc-mask*))))
       (declare (type s32 e))
       (if (= (logand e #x20) 0)
           (let* ((l (the u32 (logand e #x1F)))
                  (s (the u32 (ash e -6)))
                  (nz (ash s -10))
                  (tot (+ l nz)))
             (declare (type u32 l s nz tot))
             (setq ,signs-var (the u32 (ash (wrap 64 (ash ,buf64 l)) -60))
                   ,buf64 (wrap 64 (ash ,buf64 tot))
                   ,avail (- ,avail tot)
                   ,sym-var s))
           (progn
             (setq *aud-bs-pos* (- (ash ,widx 5) ,avail)
                   ,sym-var (the u32 (aac-vlc-get-slow (the u32 (ash ,buf64 -32)) e)))
             (aac-buf-init *aud-bs-pos* ,buf64 ,avail ,widx)
             (aac-buf-refill ,buf64 ,avail ,widx)
             (let ((nz (ash ,sym-var -10)))
               (declare (type u32 nz))
               (setq ,signs-var (the u32 (ash ,buf64 -60))
                     ,buf64 (wrap 64 (ash ,buf64 nz))
                     ,avail (- ,avail nz))))))))

(defun aac-decode-scalefactors (ci global-gain)
  "Decode scale_factor_data() using 64-bit register bit-cache and dequantize into *AAC-SF*[ci*128 ..]."
  (declare (type u32 ci global-gain))
  (let* ((nwg (aref *aac-ics-nwg* ci))
         (max-sfb (aref *aac-ics-maxsfb* ci))
         (btbase (* ci 128))
         (sf-root (aref *aac-vlc-roots* 0))
         (sf-cur (the s32 global-gain))
         (noise-cur (- (the s32 global-gain) 90))
         (is-cur 0)
         (noise-first 1)
         (idx 0)
         (buf64 0) (avail 0) (widx 0) (sym 0))
    (declare (type u32 nwg max-sfb btbase sf-root noise-first idx avail widx sym)
             (type u64 buf64)
             (type s32 sf-cur noise-cur is-cur))
    (aac-buf-init *aud-bs-pos* buf64 avail widx)
    (dotimes (g nwg)
      (dotimes (sfb max-sfb)
        (let ((bt (aref *aac-bt* (+ btbase idx))))
          (declare (type u32 bt))
          (cond
            ((= bt +aac-bt-zero+)
             (setf (aref *aac-sf* (+ btbase idx)) 0.0))
            ((or (= bt +aac-bt-is+) (= bt +aac-bt-is2+))
             (aac-buf-vlc sf-root buf64 avail widx sym)
             (setq is-cur (+ is-cur (- (the s32 sym) 60)))
             (let ((cl (cond ((< is-cur -155) -155) ((> is-cur 100) 100) (t is-cur))))
               (declare (type s32 cl))
               (setf (aref *aac-sf* (+ btbase idx))
                     (aref *aac-pow2sf* (the u32 (+ (- cl) 200))))))
            ((= bt +aac-bt-noise+)
             (if (/= noise-first 0)
                 (progn
                   (setq noise-first 0)
                   (aac-buf-refill buf64 avail widx)
                   (setq noise-cur (+ noise-cur (- (the s32 (ash buf64 -55)) 256))
                         buf64 (wrap 64 (ash buf64 9))
                         avail (- avail 9)))
                 (progn
                   (aac-buf-vlc sf-root buf64 avail widx sym)
                   (setq noise-cur (+ noise-cur (- (the s32 sym) 60)))))
             (let ((cl (cond ((< noise-cur -100) -100) ((> noise-cur 155) 155) (t noise-cur))))
               (declare (type s32 cl))
               (setf (aref *aac-sf* (+ btbase idx))
                     (- (aref *aac-pow2sf* (the u32 (+ cl 200)))))))
            (t
             (aac-buf-vlc sf-root buf64 avail widx sym)
             (setq sf-cur (+ sf-cur (- (the s32 sym) 60)))
             (when (or (< sf-cur 0) (> sf-cur 255))
               (setq *aud-bs-pos* (- (ash widx 5) avail))
               (return-from aac-decode-scalefactors host-media-invalid))
             (setf (aref *aac-sf* (+ btbase idx))
                   (- (aref *aac-pow2sf* (the u32 (+ (- sf-cur 100) 200))))))))
        (setq idx (+ idx 1))))
    (setq *aud-bs-pos* (- (ash widx 5) avail))
    0))

(defun aac-decode-pulses (sr-idx num-swb)
  "Decode pulse_data() into *AAC-PULSE-* -> 0 or negative error."
  (declare (type u32 sr-idx num-swb))
  (let* ((np (+ (aud-bs-get 2) 1))
         (pswb (aud-bs-get 6))
         (lim (aac-swb-off sr-idx 0 num-swb)))
    (declare (type u32 np pswb lim))
    (when (>= pswb num-swb) (return-from aac-decode-pulses host-media-invalid))
    (let ((pos (+ (aac-swb-off sr-idx 0 pswb) (aud-bs-get 5))))
      (declare (type u32 pos))
      (when (>= pos lim) (return-from aac-decode-pulses host-media-invalid))
      (setf (aref *aac-pulse-pos* 0) pos
            (aref *aac-pulse-amp* 0) (aud-bs-get 4))
      (loop for i from 1 below np do
        (setq pos (+ pos (aud-bs-get 5)))
        (when (>= pos lim) (return-from aac-decode-pulses host-media-invalid))
        (setf (aref *aac-pulse-pos* i) pos
              (aref *aac-pulse-amp* i) (aud-bs-get 4)))
      (setq *aac-pulse-num* np)
      0)))

(defun aac-decode-tns (ci)
  "Decode tns_data() into working TNS arrays for channel CI -> 0 or negative error."
  (declare (type u32 ci))
  (let* ((is8 (if (= (aref *aac-ics-wseq* ci) +aac-eight-short+) 1 0))
         (max-ord (if (/= is8 0) 7 12))
         (nwin (aref *aac-ics-nwin* ci))
         (nf-base (* ci 8))
         (f-base (* ci 32))
         (c-base (* ci 640)))
    (declare (type u32 is8 max-ord nwin nf-base f-base c-base))
    (dotimes (w nwin)
      (let ((nf (aud-bs-get (- 2 is8))))
        (declare (type u32 nf))
        (setf (aref *aac-tns-nfilt* (+ nf-base w)) nf)
        (when (> nf 0)
          (let ((cres (aud-bs-get1)))
            (declare (type u32 cres))
            (dotimes (filt nf)
              (let* ((fi (+ f-base (* w 4) filt))
                     (flen (aud-bs-get (- 6 (* 2 is8))))
                     (ford (aud-bs-get (- 5 (* 2 is8)))))
                (declare (type u32 fi flen ford))
                (when (> ford max-ord) (return-from aac-decode-tns host-media-invalid))
                (setf (aref *aac-tns-len* fi) flen
                      (aref *aac-tns-ord* fi) ford
                      (aref *aac-tns-dir* fi) 0)
                (when (> ford 0)
                  (let* ((fdir (aud-bs-get1))
                         (ccomp (aud-bs-get1))
                         (clen (- (+ cres 3) ccomp))
                         (mbase (* (+ (* 2 ccomp) cres) 16))
                         (co-off (+ c-base (* (+ (* w 4) filt) 20))))
                    (declare (type u32 fdir ccomp clen mbase co-off))
                    (setf (aref *aac-tns-dir* fi) fdir)
                    (dotimes (k ford)
                      (setf (aref *aac-tns-coef* (+ co-off k))
                            (aref *aac-tns-map* (+ mbase (aud-bs-get clen)))))))))))))
    0))

(defun aac-read-esc ()
  "Decode AAC codebook 11 escape sequence -> magnitude (16..8191), or -1 on overflow."
  (let ((n 0))
    (declare (type u32 n))
    (loop while (/= (aud-bs-get1) 0) do
      (setq n (+ n 1))
      (when (> n 8) (return-from aac-read-esc -1)))
    (let ((bits (+ n 4)))
      (declare (type u32 bits))
      (the s32 (+ (ash 1 bits) (aud-bs-get bits))))))

(defmacro aac-peek32-at (bpos)
  "Branchless 32-bit MSB peek from *AUD-BS-WORDS* at bit position BPOS."
  `(let* ((wi (logand (ash ,bpos -5) #x3FFF))
          (bo (logand ,bpos 31))
          (w64 (logior (ash (the u64 (aref *aud-bs-words* wi)) 32)
                       (the u64 (aref *aud-bs-words* (logand (+ wi 1) #x3FFF))))))
     (declare (type u32 wi bo) (type u64 w64))
     (the u32 (logand (ash w64 (- (the s32 bo) 32)) #xFFFFFFFF))))

(defmacro aac-vlc-fast-into (root bpos sym-var rem-var)
  "Inline O(1) VLC decode using register BPOS; binds SYM-VAR and remaining 32-bit bits REM-VAR."
  `(let* ((w (aac-peek32-at ,bpos))
          (e (aref *aac-vlc-tab* (logand (+ ,root (ash w -22)) #.*aac-vlc-mask*))))
     (declare (type u32 w) (type s32 e))
     (if (= (logand e #x20) 0)
         (let ((l (logand e #x1F)))
           (declare (type u32 l))
           (setq ,bpos (wrap 32 (+ ,bpos l))
                 ,sym-var (the u32 (ash e -6))
                 ,rem-var (wrap 32 (ash w l))))
         (progn
           (setq *aud-bs-pos* ,bpos
                 ,sym-var (the u32 (aac-vlc-get-slow w e))
                 ,bpos *aud-bs-pos*
                 ,rem-var (aac-peek32-at ,bpos))))))

(defun aac-decode-spectrum-pulses (h sr-idx ci)
  "Pulse-present fallback path: decode into *AAC-QCOEF*, apply pulses, then dequantize to *AAC-COEF*."
  (declare (type u32 h sr-idx ci))
  (let* ((is-short (if (= (aref *aac-ics-wseq* ci) +aac-eight-short+) 1 0))
         (nwg (aref *aac-ics-nwg* ci))
         (max-sfb (aref *aac-ics-maxsfb* ci))
         (btbase (* ci 128))
         (gbase (* ci 8))
         (qbase (logand (* ci 1024) #x400))
         (wbase 0)
         (idx 0)
         (bpos *aud-bs-pos*))
    (declare (type u32 is-short nwg max-sfb btbase gbase qbase wbase idx bpos))
    (dotimes (i 1024)
      (setf (aref *aac-qcoef* (+ qbase i)) 0
            (aref *aac-coef* (+ qbase i)) 0.0))
    (dotimes (g nwg)
      (let ((glen (aref *aac-glens* (+ gbase g))))
        (declare (type u32 glen))
        (dotimes (sfb max-sfb)
          (let* ((bt (aref *aac-bt* (+ btbase idx)))
                 (s0 (aac-swb-off sr-idx is-short sfb))
                 (s1 (aac-swb-off sr-idx is-short (+ sfb 1)))
                 (slen (- s1 s0)))
            (declare (type u32 bt s0 s1 slen))
            (cond
              ((or (= bt +aac-bt-zero+) (= bt +aac-bt-is+) (= bt +aac-bt-is2+))
               nil)
              ((= bt +aac-bt-noise+)
               (let ((sfv (aref *aac-sf* (+ btbase idx)))
                     (rng (aref *aac-rng* h)))
                 (declare (type single-float sfv) (type u32 rng))
                 (dotimes (grp glen)
                   (let ((off (+ qbase wbase (* grp 128) s0))
                         (en 0.0))
                     (declare (type u32 off) (type single-float en))
                     (dotimes (k slen)
                       (setq rng (wrap 32 (+ (wrap 32 (* rng 1664525)) 1013904223)))
                       (let ((rv (float (sext 32 rng) 1.0)))
                         (declare (type single-float rv))
                         (setf (aref *aac-coef* (logand (+ off k) 2047)) rv)
                         (setq en (+ en (* rv rv)))))
                     (when (> en 0.0)
                       (let ((sc (/ sfv (aud-sqrtf en))))
                         (declare (type single-float sc))
                         (dotimes (k slen)
                           (let ((p (logand (+ off k) 2047)))
                             (declare (type u32 p))
                             (setf (aref *aac-coef* p) (* (aref *aac-coef* p) sc))))))))
                 (setf (aref *aac-rng* h) rng)))
              ((<= bt 11)
               (let ((root (aref *aac-vlc-roots* bt))
                     (sym 0) (rem 0))
                 (declare (type u32 root sym rem))
                 (dotimes (grp glen)
                   (let ((off (+ qbase wbase (* grp 128) s0))
                         (k 0))
                     (declare (type u32 off k))
                     (cond
                       ((<= bt 2)
                        (loop while (< k slen) do
                          (aac-vlc-fast-into root bpos sym rem)
                          (setf (aref *aac-qcoef* (logand (+ off k) 2047))     (- (the s32 (logand sym 3)) 1)
                                (aref *aac-qcoef* (logand (+ off k 1) 2047))   (- (the s32 (logand (ash sym -2) 3)) 1)
                                (aref *aac-qcoef* (logand (+ off k 2) 2047))   (- (the s32 (logand (ash sym -4) 3)) 1)
                                (aref *aac-qcoef* (logand (+ off k 3) 2047))   (- (the s32 (logand (ash sym -6) 3)) 1))
                          (setq k (+ k 4))))
                       ((<= bt 4)
                        (loop while (< k slen) do
                          (aac-vlc-fast-into root bpos sym rem)
                          (let ((v0 (the s32 (logand sym 3)))
                                (v1 (the s32 (logand (ash sym -2) 3)))
                                (v2 (the s32 (logand (ash sym -4) 3)))
                                (v3 (the s32 (logand (ash sym -6) 3))))
                            (declare (type s32 v0 v1 v2 v3))
                            (when (/= v0 0)
                              (when (>= rem #x80000000) (setq v0 (- v0)))
                              (setq rem (wrap 32 (ash rem 1)) bpos (wrap 32 (+ bpos 1))))
                            (when (/= v1 0)
                              (when (>= rem #x80000000) (setq v1 (- v1)))
                              (setq rem (wrap 32 (ash rem 1)) bpos (wrap 32 (+ bpos 1))))
                            (when (/= v2 0)
                              (when (>= rem #x80000000) (setq v2 (- v2)))
                              (setq rem (wrap 32 (ash rem 1)) bpos (wrap 32 (+ bpos 1))))
                            (when (/= v3 0)
                              (when (>= rem #x80000000) (setq v3 (- v3)))
                              (setq rem (wrap 32 (ash rem 1)) bpos (wrap 32 (+ bpos 1))))
                            (setf (aref *aac-qcoef* (logand (+ off k) 2047))   v0
                                  (aref *aac-qcoef* (logand (+ off k 1) 2047)) v1
                                  (aref *aac-qcoef* (logand (+ off k 2) 2047)) v2
                                  (aref *aac-qcoef* (logand (+ off k 3) 2047)) v3))
                          (setq k (+ k 4))))
                       ((<= bt 6)
                        (loop while (< k slen) do
                          (aac-vlc-fast-into root bpos sym rem)
                          (setf (aref *aac-qcoef* (logand (+ off k) 2047))   (- (the s32 (logand sym 15)) 4)
                                (aref *aac-qcoef* (logand (+ off k 1) 2047)) (- (the s32 (logand (ash sym -4) 15)) 4))
                          (setq k (+ k 2))))
                       ((<= bt 10)
                        (loop while (< k slen) do
                          (aac-vlc-fast-into root bpos sym rem)
                          (let ((v0 (the s32 (logand sym 15)))
                                (v1 (the s32 (logand (ash sym -4) 15))))
                            (declare (type s32 v0 v1))
                            (when (/= v0 0)
                              (when (>= rem #x80000000) (setq v0 (- v0)))
                              (setq rem (wrap 32 (ash rem 1)) bpos (wrap 32 (+ bpos 1))))
                            (when (/= v1 0)
                              (when (>= rem #x80000000) (setq v1 (- v1)))
                              (setq rem (wrap 32 (ash rem 1)) bpos (wrap 32 (+ bpos 1))))
                            (setf (aref *aac-qcoef* (logand (+ off k) 2047))   v0
                                  (aref *aac-qcoef* (logand (+ off k 1) 2047)) v1))
                          (setq k (+ k 2))))
                       (t
                        (loop while (< k slen) do
                          (aac-vlc-fast-into root bpos sym rem)
                          (let ((q0 (logand sym 31))
                                (q1 (logand (ash sym -5) 31))
                                (s0b 0) (s1b 0)
                                (v0 0) (v1 0))
                            (declare (type u32 q0 q1 s0b s1b) (type s32 v0 v1))
                            (when (/= q0 0)
                              (setq s0b (ash rem -31) rem (wrap 32 (ash rem 1)) bpos (wrap 32 (+ bpos 1))))
                            (when (/= q1 0)
                              (setq s1b (ash rem -31) rem (wrap 32 (ash rem 1)) bpos (wrap 32 (+ bpos 1))))
                            (setq v0 (the s32 q0) v1 (the s32 q1))
                            (when (= q0 16)
                              (setq *aud-bs-pos* bpos v0 (aac-read-esc) bpos *aud-bs-pos*)
                              (when (< v0 0) (return-from aac-decode-spectrum-pulses host-media-invalid)))
                            (when (= q1 16)
                              (setq *aud-bs-pos* bpos v1 (aac-read-esc) bpos *aud-bs-pos*)
                              (when (< v1 0) (return-from aac-decode-spectrum-pulses host-media-invalid)))
                            (when (/= s0b 0) (setq v0 (- v0)))
                            (when (/= s1b 0) (setq v1 (- v1)))
                            (setf (aref *aac-qcoef* (logand (+ off k) 2047))   v0
                                  (aref *aac-qcoef* (logand (+ off k 1) 2047)) v1))
                          (setq k (+ k 2)))))))))))
          (setq idx (+ idx 1)))
        (setq wbase (+ wbase (* glen 128)))))
    (setq *aud-bs-pos* bpos)
    (dotimes (i *aac-pulse-num*)
      (let* ((pos (aref *aac-pulse-pos* i))
             (amp (the s32 (aref *aac-pulse-amp* i)))
             (cur (aref *aac-qcoef* (logand (+ qbase pos) 2047))))
        (declare (type u32 pos) (type s32 amp cur))
        (setf (aref *aac-qcoef* (logand (+ qbase pos) 2047))
              (if (> cur 0) (+ cur amp) (- cur amp)))))
    (setq wbase 0 idx 0)
    (dotimes (g nwg)
      (let ((glen (aref *aac-glens* (+ gbase g))))
        (declare (type u32 glen))
        (dotimes (sfb max-sfb)
          (let ((bt (aref *aac-bt* (+ btbase idx))))
            (declare (type u32 bt))
            (when (and (>= bt 1) (<= bt 11))
              (let ((s0 (aac-swb-off sr-idx is-short sfb))
                    (s1 (aac-swb-off sr-idx is-short (+ sfb 1)))
                    (sfv (aref *aac-sf* (+ btbase idx))))
                (declare (type u32 s0 s1) (type single-float sfv))
                (dotimes (grp glen)
                  (let ((off (+ qbase wbase (* grp 128))))
                    (declare (type u32 off))
                    (loop for k from s0 below s1 do
                      (let ((qv (aref *aac-qcoef* (logand (+ off k) 2047))))
                        (declare (type s32 qv))
                        (when (/= qv 0)
                          (let* ((aq (if (< qv 0) (- qv) qv))
                                 (cl (if (> aq 8191) 8191 aq))
                                 (mag (* (aref *aac-pow43* (the u32 cl)) sfv)))
                            (declare (type s32 aq cl) (type single-float mag))
                            (setf (aref *aac-coef* (logand (+ off k) 2047))
                                  (if (< qv 0) (- mag) mag)))))))))))
          (setq idx (+ idx 1)))
        (setq wbase (+ wbase (* glen 128)))))
    0))

(defun aac-decode-spectrum (h sr-idx ci pulse-pres)
  "Decode spectral_data() with 64-bit register bit-cache, pre-scaled codebook LUTs, and fused dequant."
  (declare (type u32 h sr-idx ci pulse-pres))
  (when (/= pulse-pres 0)
    (return-from aac-decode-spectrum (aac-decode-spectrum-pulses h sr-idx ci)))
  (let* ((is-short (if (= (aref *aac-ics-wseq* ci) +aac-eight-short+) 1 0))
         (nwg (aref *aac-ics-nwg* ci))
         (max-sfb (aref *aac-ics-maxsfb* ci))
         (btbase (* ci 128))
         (gbase (* ci 8))
         (qbase (logand (* ci 1024) #x400))
         (wbase 0)
         (idx 0)
         (buf64 0) (avail 0) (widx 0) (sym 0) (signs 0))
    (declare (type u32 is-short nwg max-sfb btbase gbase qbase wbase idx avail widx sym signs)
             (type u64 buf64))
    (dotimes (i 1024) (setf (aref *aac-coef* (+ qbase i)) 0.0))
    (aac-buf-init *aud-bs-pos* buf64 avail widx)
    (dotimes (g nwg)
      (let ((glen (aref *aac-glens* (+ gbase g))))
        (declare (type u32 glen))
        (dotimes (sfb max-sfb)
          (let* ((bt (aref *aac-bt* (+ btbase idx)))
                 (s0 (aac-swb-off sr-idx is-short sfb))
                 (s1 (aac-swb-off sr-idx is-short (+ sfb 1)))
                 (slen (- s1 s0)))
            (declare (type u32 bt s0 s1 slen))
            (cond
              ((or (= bt +aac-bt-zero+) (= bt +aac-bt-is+) (= bt +aac-bt-is2+))
               nil)
              ((= bt +aac-bt-noise+)
               (let ((sfv (aref *aac-sf* (+ btbase idx)))
                     (rng (aref *aac-rng* h)))
                 (declare (type single-float sfv) (type u32 rng))
                 (dotimes (grp glen)
                   (let ((off (+ qbase wbase (* grp 128) s0))
                         (en 0.0))
                     (declare (type u32 off) (type single-float en))
                     (dotimes (k slen)
                       (setq rng (wrap 32 (+ (wrap 32 (* rng 1664525)) 1013904223)))
                       (let ((rv (float (sext 32 rng) 1.0)))
                         (declare (type single-float rv))
                         (setf (aref *aac-coef* (logand (+ off k) 2047)) rv)
                         (setq en (+ en (* rv rv)))))
                     (when (> en 0.0)
                       (let ((sc (* sfv (aud-rsqrtf en))))
                         (declare (type single-float sc))
                         (dotimes (k slen)
                           (let ((p (logand (+ off k) 2047)))
                             (declare (type u32 p))
                             (setf (aref *aac-coef* p) (* (aref *aac-coef* p) sc))))))))
                 (setf (aref *aac-rng* h) rng)))
              ((<= bt 11)
               (let* ((root (aref *aac-vlc-roots* bt))
                      (sfv (aref *aac-sf* (+ btbase idx)))
                      (nsfv (- sfv)))
                 (declare (type u32 root) (type single-float sfv nsfv))
                 (cond
                   ((<= bt 2)
                    (setf (aref *aac-q3-tab* 0) nsfv
                          (aref *aac-q3-tab* 1) 0.0
                          (aref *aac-q3-tab* 2) sfv
                          (aref *aac-q3-tab* 3) 0.0)
                    (dotimes (grp glen)
                      (let ((off (+ qbase wbase (* grp 128) s0))
                            (k 0))
                        (declare (type u32 off k))
                        (loop while (< k slen) do
                          (aac-buf-vlc root buf64 avail widx sym)
                          (setf (aref *aac-coef* (logand (+ off k) 2047))     (aref *aac-q3-tab* (logand sym 3))
                                (aref *aac-coef* (logand (+ off k 1) 2047))   (aref *aac-q3-tab* (logand (ash sym -2) 3))
                                (aref *aac-coef* (logand (+ off k 2) 2047))   (aref *aac-q3-tab* (logand (ash sym -4) 3))
                                (aref *aac-coef* (logand (+ off k 3) 2047))   (aref *aac-q3-tab* (logand (ash sym -6) 3)))
                          (setq k (+ k 4))))))
                   ((<= bt 4)
                    (let ((c2 (* #.(float (expt 2d0 (/ 4d0 3d0)) 1.0) sfv)))
                      (declare (type single-float c2))
                      (setf (aref *aac-q3-tab* 1) sfv
                            (aref *aac-q3-tab* 2) c2
                            (aref *aac-q3-tab* 5) nsfv
                            (aref *aac-q3-tab* 6) (- c2)))
                    (dotimes (grp glen)
                      (let ((off (+ qbase wbase (* grp 128) s0))
                            (k 0))
                        (declare (type u32 off k))
                        (loop while (< k slen) do
                          (aac-buf-vlc-signs root buf64 avail widx sym signs)
                          (let ((q0 (logand sym 3))
                                (q1 (logand (ash sym -2) 3))
                                (q2 (logand (ash sym -4) 3))
                                (q3 (logand (ash sym -6) 3)))
                            (declare (type u32 q0 q1 q2 q3))
                            (when (/= q0 0)
                              (setf (aref *aac-coef* (logand (+ off k) 2047))
                                    (aref *aac-q3-tab* (logior q0 (logand (ash signs -1) 4))))
                              (setq signs (ash signs 1)))
                            (when (/= q1 0)
                              (setf (aref *aac-coef* (logand (+ off k 1) 2047))
                                    (aref *aac-q3-tab* (logior q1 (logand (ash signs -1) 4))))
                              (setq signs (ash signs 1)))
                            (when (/= q2 0)
                              (setf (aref *aac-coef* (logand (+ off k 2) 2047))
                                    (aref *aac-q3-tab* (logior q2 (logand (ash signs -1) 4))))
                              (setq signs (ash signs 1)))
                            (when (/= q3 0)
                              (setf (aref *aac-coef* (logand (+ off k 3) 2047))
                                    (aref *aac-q3-tab* (logior q3 (logand (ash signs -1) 4))))))
                          (setq k (+ k 4))))))
                   ((<= bt 6)
                    (dotimes (grp glen)
                      (let ((off (+ qbase wbase (* grp 128) s0))
                            (k 0))
                        (declare (type u32 off k))
                        (loop while (< k slen) do
                          (aac-buf-vlc root buf64 avail widx sym)
                          (setf (aref *aac-coef* (logand (+ off k) 2047))     (* (aref *aac-pow43-s9* (logand sym 15)) sfv)
                                (aref *aac-coef* (logand (+ off k 1) 2047))   (* (aref *aac-pow43-s9* (logand (ash sym -4) 15)) sfv))
                          (setq k (+ k 2))))))
                   ((<= bt 10)
                    (dotimes (grp glen)
                      (let ((off (+ qbase wbase (* grp 128) s0))
                            (k 0))
                        (declare (type u32 off k))
                        (loop while (< k slen) do
                          (aac-buf-vlc-signs root buf64 avail widx sym signs)
                          (let ((q0 (logand sym 15))
                                (q1 (logand (ash sym -4) 15)))
                            (declare (type u32 q0 q1))
                            (when (/= q0 0)
                              (setf (aref *aac-coef* (logand (+ off k) 2047))
                                    (* (aref *aac-pow43* q0) (if (/= (logand signs 8) 0) nsfv sfv)))
                              (setq signs (ash signs 1)))
                            (when (/= q1 0)
                              (setf (aref *aac-coef* (logand (+ off k 1) 2047))
                                    (* (aref *aac-pow43* q1) (if (/= (logand signs 8) 0) nsfv sfv)))))
                          (setq k (+ k 2))))))
                   (t
                    (dotimes (grp glen)
                      (let ((off (+ qbase wbase (* grp 128) s0))
                            (k 0))
                        (declare (type u32 off k))
                        (loop while (< k slen) do
                          (aac-buf-vlc-signs root buf64 avail widx sym signs)
                          (let ((q0 (logand sym 31))
                                (q1 (logand (ash sym -5) 31))
                                (s0b 0) (s1b 0)
                                (v0 0) (v1 0))
                            (declare (type u32 q0 q1 s0b s1b) (type s32 v0 v1))
                            (when (/= q0 0)
                              (setq s0b (logand signs 8) signs (ash signs 1)))
                            (when (/= q1 0)
                              (setq s1b (logand signs 8)))
                            (setq v0 (the s32 q0) v1 (the s32 q1))
                            (when (= q0 16)
                              (aac-buf-refill buf64 avail widx)
                              (let ((n 0))
                                (declare (type u32 n))
                                (loop while (/= (the u32 (ash buf64 -63)) 0) do
                                  (setq buf64 (wrap 64 (ash buf64 1)) avail (- avail 1) n (+ n 1))
                                  (when (> n 8)
                                    (setq *aud-bs-pos* (- (ash widx 5) avail))
                                    (return-from aac-decode-spectrum host-media-invalid)))
                                (setq buf64 (wrap 64 (ash buf64 1)) avail (- avail 1))
                                (let ((ebits (+ n 4)))
                                  (declare (type u32 ebits))
                                  (setq v0 (the s32 (+ (ash 1 ebits) (the u32 (ash buf64 (- (the s32 ebits) 64)))))
                                        buf64 (wrap 64 (ash buf64 ebits))
                                        avail (- avail ebits)))))
                            (when (= q1 16)
                              (aac-buf-refill buf64 avail widx)
                              (let ((n 0))
                                (declare (type u32 n))
                                (loop while (/= (the u32 (ash buf64 -63)) 0) do
                                  (setq buf64 (wrap 64 (ash buf64 1)) avail (- avail 1) n (+ n 1))
                                  (when (> n 8)
                                    (setq *aud-bs-pos* (- (ash widx 5) avail))
                                    (return-from aac-decode-spectrum host-media-invalid)))
                                (setq buf64 (wrap 64 (ash buf64 1)) avail (- avail 1))
                                (let ((ebits (+ n 4)))
                                  (declare (type u32 ebits))
                                  (setq v1 (the s32 (+ (ash 1 ebits) (the u32 (ash buf64 (- (the s32 ebits) 64)))))
                                        buf64 (wrap 64 (ash buf64 ebits))
                                        avail (- avail ebits)))))
                            (when (/= v0 0)
                              (let ((cl (if (> v0 8191) 8191 v0)))
                                (declare (type s32 cl))
                                (setf (aref *aac-coef* (logand (+ off k) 2047))
                                      (* (aref *aac-pow43* (the u32 cl)) (if (/= s0b 0) nsfv sfv)))))
                            (when (/= v1 0)
                              (let ((cl (if (> v1 8191) 8191 v1)))
                                (declare (type s32 cl))
                                (setf (aref *aac-coef* (logand (+ off k 1) 2047))
                                      (* (aref *aac-pow43* (the u32 cl)) (if (/= s1b 0) nsfv sfv))))))
                          (setq k (+ k 2)))))))))))
          (setq idx (+ idx 1)))
        (setq wbase (+ wbase (* glen 128)))))
    (setq *aud-bs-pos* (- (ash widx 5) avail))
    0))

(defun aac-decode-ics (h sr-idx ci common-window)
  "Decode individual_channel_stream() into slot CI -> 0 or negative error."
  (declare (type u32 h sr-idx ci common-window))
  (let ((global-gain (aud-bs-get 8))
        (pulse-pres 0))
    (declare (type u32 global-gain pulse-pres))
    (when (= common-window 0)
      (let ((r (aac-decode-ics-info sr-idx ci)))
        (declare (type s32 r))
        (when (< r 0) (return-from aac-decode-ics r))))
    (let ((r (aac-decode-section-data ci)))
      (declare (type s32 r))
      (when (< r 0) (return-from aac-decode-ics r)))
    (let ((r (aac-decode-scalefactors ci global-gain)))
      (declare (type s32 r))
      (when (< r 0) (return-from aac-decode-ics r)))
    (setq pulse-pres (aud-bs-get1))
    (when (/= pulse-pres 0)
      (when (= (aref *aac-ics-wseq* ci) +aac-eight-short+)
        (return-from aac-decode-ics host-media-invalid))
      (let ((r (aac-decode-pulses sr-idx (aref *aac-ics-numswb* ci))))
        (declare (type s32 r))
        (when (< r 0) (return-from aac-decode-ics r))))
    (let ((tp (aud-bs-get1)))
      (declare (type u32 tp))
      (setf (aref *aac-tns-pres* ci) tp)
      (when (/= tp 0)
        (let ((r (aac-decode-tns ci)))
          (declare (type s32 r))
          (when (< r 0) (return-from aac-decode-ics r)))))
    ;; gain_control_data_present (SSR only; skip if ever set)
    (when (/= (aud-bs-get1) 0)
      (let ((max-band (aud-bs-get 2))
            (mode (aref *aac-ics-wseq* ci)))
        (declare (type u32 max-band mode))
        (let ((wd-num (case mode (0 1) (2 8) (t 2)))
              (wd-test (case mode ((1 3) 1) (t 0)))
              (aloc (case mode ((0 3) 5) (t 2))))
          (declare (type u32 wd-num wd-test aloc))
          (dotimes (bd max-band)
            (dotimes (wd wd-num)
              (let ((adj (aud-bs-get 3))
                    (bits (+ 4 (if (and (= wd 0) (/= wd-test 0)) 4 aloc))))
                (declare (type u32 adj bits))
                (dotimes (a adj) (aud-bs-skip bits))))))))
    (aac-decode-spectrum h sr-idx ci pulse-pres)))

;;; ---- DSP post-processing: M/S, Intensity Stereo, TNS, IMDCT + windowing + overlap-add --------

(defun aac-apply-ms (sr-idx)
  (declare (type u32 sr-idx))
  (let* ((is-short (if (= (aref *aac-ics-wseq* 0) +aac-eight-short+) 1 0))
         (nwg (aref *aac-ics-nwg* 0))
         (max-sfb (aref *aac-ics-maxsfb* 0))
         (wbase 0)
         (idx 0))
    (declare (type u32 is-short nwg max-sfb wbase idx))
    (dotimes (g nwg)
      (let ((glen (aref *aac-glens* g)))
        (declare (type u32 glen))
        (dotimes (sfb max-sfb)
          (when (and (/= (aref *aac-ms* idx) 0)
                     (< (aref *aac-bt* idx) +aac-bt-noise+)
                     (< (aref *aac-bt* (+ 128 idx)) +aac-bt-noise+))
            (let ((s0 (aac-swb-off sr-idx is-short sfb))
                  (s1 (aac-swb-off sr-idx is-short (+ sfb 1))))
              (declare (type u32 s0 s1))
              (dotimes (grp glen)
                (let ((off (+ wbase (* grp 128))))
                  (declare (type u32 off))
                  (loop for k from s0 below s1 do
                    (let* ((p0 (logand (+ off k) 1023))
                           (p1 (+ 1024 p0))
                           (l (aref *aac-coef* p0))
                           (r (aref *aac-coef* p1)))
                      (declare (type u32 p0 p1) (type single-float l r))
                      (setf (aref *aac-coef* p0) (+ l r)
                            (aref *aac-coef* p1) (- l r))))))))
          (setq idx (+ idx 1)))
        (setq wbase (+ wbase (* glen 128))))))
  nil)

(defun aac-apply-is (sr-idx ms-present)
  (declare (type u32 sr-idx ms-present))
  (let* ((is-short (if (= (aref *aac-ics-wseq* 1) +aac-eight-short+) 1 0))
         (nwg (aref *aac-ics-nwg* 1))
         (max-sfb (aref *aac-ics-maxsfb* 1))
         (wbase 0)
         (idx 0))
    (declare (type u32 is-short nwg max-sfb wbase idx))
    (dotimes (g nwg)
      (let ((glen (aref *aac-glens* (+ 8 g))))
        (declare (type u32 glen))
        (dotimes (sfb max-sfb)
          (let ((bt (aref *aac-bt* (+ 128 idx))))
            (declare (type u32 bt))
            (when (or (= bt +aac-bt-is+) (= bt +aac-bt-is2+))
              (let ((sgn (if (= bt +aac-bt-is+) 1.0 -1.0)))
                (declare (type single-float sgn))
                (when (and (/= ms-present 0) (/= (aref *aac-ms* idx) 0))
                  (setq sgn (- sgn)))
                (let ((sc (* sgn (aref *aac-sf* (+ 128 idx))))
                      (s0 (aac-swb-off sr-idx is-short sfb))
                      (s1 (aac-swb-off sr-idx is-short (+ sfb 1))))
                  (declare (type single-float sc) (type u32 s0 s1))
                  (dotimes (grp glen)
                    (let ((off (+ wbase (* grp 128))))
                      (declare (type u32 off))
                      (loop for k from s0 below s1 do
                        (let ((p0 (logand (+ off k) 1023)))
                          (declare (type u32 p0))
                          (setf (aref *aac-coef* (+ 1024 p0))
                                (* (aref *aac-coef* p0) sc))))))))))
          (setq idx (+ idx 1)))
        (setq wbase (+ wbase (* glen 128))))))
  nil)

(defun aac-apply-tns (sr-idx ci)
  (declare (type u32 sr-idx ci))
  (when (= (aref *aac-tns-pres* ci) 0) (return-from aac-apply-tns nil))
  (let* ((is-short (if (= (aref *aac-ics-wseq* ci) +aac-eight-short+) 1 0))
         (nwin (aref *aac-ics-nwin* ci))
         (num-swb (aref *aac-ics-numswb* ci))
         (max-sfb (aref *aac-ics-maxsfb* ci))
         (tns-max (aref *aac-ics-tnsmax* ci))
         (mmm (if (< tns-max max-sfb) tns-max max-sfb))
         (nf-base (* ci 8))
         (f-base (* ci 32))
         (c-base (* ci 640))
         (qbase (* ci 1024)))
    (declare (type u32 is-short nwin num-swb max-sfb tns-max mmm nf-base f-base c-base qbase))
    (when (= mmm 0) (return-from aac-apply-tns nil))
    (dotimes (w nwin)
      (let ((bottom (the s32 num-swb))
            (nf (aref *aac-tns-nfilt* (+ nf-base w))))
        (declare (type s32 bottom) (type u32 nf))
        (dotimes (filt nf)
          (let* ((fi (+ f-base (* w 4) filt))
                 (top bottom)
                 (flen (the s32 (aref *aac-tns-len* fi)))
                 (ord (aref *aac-tns-ord* fi)))
            (declare (type u32 fi ord) (type s32 top flen))
            (setq bottom (if (> top flen) (- top flen) 0))
            (when (> ord 0)
              ;; Reflection coefficients -> LPC all-pole filter (exact match to compute_lpc_coefs)
              (let ((co-off (+ c-base (* (+ (* w 4) filt) 20))))
                (declare (type u32 co-off))
                (dotimes (i ord)
                  (let ((r (- (aref *aac-tns-coef* (+ co-off i))))
                        (half (ash (+ i 1) -1)))
                    (declare (type single-float r) (type u32 half))
                    (setf (aref *aac-tns-lpc* i) r)
                    (dotimes (j half)
                      (let ((f (aref *aac-tns-lpc* j))
                            (b (aref *aac-tns-lpc* (- i 1 j))))
                        (declare (type single-float f b))
                        (setf (aref *aac-tns-lpc* j) (+ f (* r b))
                              (aref *aac-tns-lpc* (- i 1 j)) (+ b (* r f))))))))
              (let* ((b-cl (if (< (the u32 bottom) mmm) (the u32 bottom) mmm))
                     (t-cl (if (< (the u32 top) mmm) (the u32 top) mmm))
                     (start (the s32 (aac-swb-off sr-idx is-short b-cl)))
                     (end (the s32 (aac-swb-off sr-idx is-short t-cl)))
                     (sz (- end start)))
                (declare (type u32 b-cl t-cl) (type s32 start end sz))
                (when (> sz 0)
                  (let ((inc 1))
                    (declare (type s32 inc))
                    (when (/= (aref *aac-tns-dir* fi) 0)
                      (setq inc -1 start (- end 1)))
                    (setq start (+ start (the s32 (* w 128))))
                    (dotimes (m (the u32 sz))
                      (let ((lim (if (< m ord) m ord))
                            (p0 (logand (the u32 (+ (the s32 qbase) start)) 2047))
                            (acc 0.0))
                        (declare (type u32 lim p0) (type single-float acc))
                        (setq acc (aref *aac-coef* p0))
                        (loop for i from 1 to lim do
                          (setq acc (- acc (* (aref *aac-coef*
                                                    (logand (the u32 (+ (the s32 qbase) (- start (* (the s32 i) inc)))) 2047))
                                              (aref *aac-tns-lpc* (logand (- i 1) 31))))))
                        (setf (aref *aac-coef* p0) acc))
                      (setq start (+ start inc))))))))))))
  nil)

(defun aac-fmul-win-to-out (out-off s0-saved s0-off s1-off win-kbd win-short len)
  "Exact match to FFmpeg vector_fmul_window writing 2*LEN floats to *AAC-OUT*[OUT-OFF..].
   When S0-SAVED=1, src0 is *AAC-SAVED*[S0-OFF..]; else src0 is *AAC-MDCT-BUF*[S0-OFF..].
   src1 is always *AAC-MDCT-BUF*[S1-OFF..]."
  (declare (type u32 out-off s0-saved s0-off s1-off win-kbd win-short len))
  (dotimes (k len)
    (let* ((j (- len 1 k))
           (v0 (if (/= s0-saved 0) (aref *aac-saved* (+ s0-off k)) (aref *aac-mdct-buf* (+ s0-off k))))
           (v1 (aref *aac-mdct-buf* (+ s1-off j)))
           (wi (cond ((and (/= win-short 0) (/= win-kbd 0)) (aref *aac-kbd-128* k))
                     ((/= win-short 0) (aref *aac-sine-128* k))
                     ((/= win-kbd 0) (aref *aac-kbd-1024* k))
                     (t (aref *aac-sine-1024* k))))
           (wj (cond ((and (/= win-short 0) (/= win-kbd 0)) (aref *aac-kbd-128* (+ len j)))
                     ((/= win-short 0) (aref *aac-sine-128* (+ len j)))
                     ((/= win-kbd 0) (aref *aac-kbd-1024* (+ len j)))
                     (t (aref *aac-sine-1024* (+ len j))))))
      (declare (type u32 j) (type single-float v0 v1 wi wj))
      (setf (aref *aac-out* (+ out-off k))       (- (* v0 wj) (* v1 wi))
            (aref *aac-out* (+ out-off len j))   (+ (* v0 wi) (* v1 wj)))))
  nil)

(defun aac-fmul-win-to-tmp (s0-off s1-off win-kbd)
  "Short 64-pair vector_fmul_window from *AAC-MDCT-BUF* into *AAC-WIN-TMP*[0..127]."
  (declare (type u32 s0-off s1-off win-kbd))
  (dotimes (k 64)
    (let* ((j (- 63 k))
           (v0 (aref *aac-mdct-buf* (+ s0-off k)))
           (v1 (aref *aac-mdct-buf* (+ s1-off j)))
           (wi (if (/= win-kbd 0) (aref *aac-kbd-128* k) (aref *aac-sine-128* k)))
           (wj (if (/= win-kbd 0) (aref *aac-kbd-128* (+ 64 j)) (aref *aac-sine-128* (+ 64 j)))))
      (declare (type u32 j) (type single-float v0 v1 wi wj))
      (setf (aref *aac-win-tmp* k)        (- (* v0 wj) (* v1 wi))
            (aref *aac-win-tmp* (+ 64 j)) (+ (* v0 wi) (* v1 wj)))))
  nil)

(defun aac-fmul-win-to-saved (sav-off s0-off s1-off win-kbd)
  "Short 64-pair vector_fmul_window from *AAC-MDCT-BUF* into *AAC-SAVED*[SAV-OFF..+127]."
  (declare (type u32 sav-off s0-off s1-off win-kbd))
  (dotimes (k 64)
    (let* ((j (- 63 k))
           (v0 (aref *aac-mdct-buf* (+ s0-off k)))
           (v1 (aref *aac-mdct-buf* (+ s1-off j)))
           (wi (if (/= win-kbd 0) (aref *aac-kbd-128* k) (aref *aac-sine-128* k)))
           (wj (if (/= win-kbd 0) (aref *aac-kbd-128* (+ 64 j)) (aref *aac-sine-128* (+ 64 j)))))
      (declare (type u32 j) (type single-float v0 v1 wi wj))
      (setf (aref *aac-saved* (+ sav-off k))      (- (* v0 wj) (* v1 wi))
            (aref *aac-saved* (+ sav-off 64 j))   (+ (* v0 wi) (* v1 wj)))))
  nil)

(defmacro aac-long-win-to-pcm (pbase sav-base win-tab)
  "Fused 512-pair vector_fmul_window + f32->s16 from *AAC-SAVED* and *AUD-IMDCT-OUT* directly to *ML-AUD-PCM*."
  `(dotimes (k 512)
     (let* ((j (- 511 k))
            (v0 (aref *aac-saved* (+ ,sav-base k)))
            (v1 (aref *aud-imdct-out* j))
            (wi (aref ,win-tab k))
            (wj (aref ,win-tab (+ 512 j))))
       (declare (type u32 j) (type single-float v0 v1 wi wj))
       (setf (aref *ml-aud-pcm* (+ ,pbase k))      (aud-f32-to-s16 (- (* v0 wj) (* v1 wi)))
             (aref *ml-aud-pcm* (+ ,pbase 512 j))  (aud-f32-to-s16 (+ (* v0 wi) (* v1 wj)))))))

(defun aac-imdct-and-output (h ci dst-ch)
  "Run IMDCT, windowing, overlap-add for working channel CI, and write 1024 s16 samples to stream H, DST-CH."
  (declare (type u32 h ci dst-ch))
  (let* ((wseq (aref *aac-ics-wseq* ci))
         (kbd (aref *aac-ics-kbd* ci))
         (ch-slot (logand (+ (* h 8) dst-ch) 127))
         (prev-wseq (aref *aac-prev-wseq* ch-slot))
         (prev-kbd (aref *aac-prev-kbd* ch-slot))
         (sav-base (logand (* ch-slot 512) #xFE00))
         (qbase (logand (* ci 1024) #x400))
         (pbase (logand (+ (* h +aud-strm-stride+) (* dst-ch +aud-ch-stride+)) #x3F800)))
    (declare (type u32 wseq kbd ch-slot prev-wseq prev-kbd sav-base qbase pbase))
    ;; Fast path: long-to-long windowing fused directly from *AUD-IMDCT-OUT* -> *ML-AUD-PCM*
    (if (and (or (= wseq +aac-only-long+) (= wseq +aac-long-start+))
             (or (= prev-wseq +aac-only-long+) (= prev-wseq +aac-long-stop+)))
        (progn
          (dotimes (i 1024) (setf (aref *aud-imdct-in* i) (aref *aac-coef* (+ qbase i))))
          (aud-imdct-half-1024 #.(float (/ 1d0 (* 1024d0 32768d0)) 1.0))
          (if (/= prev-kbd 0)
              (aac-long-win-to-pcm pbase sav-base *aac-kbd-1024*)
              (aac-long-win-to-pcm pbase sav-base *aac-sine-1024*))
          (if (= wseq +aac-long-start+)
              (progn
                (dotimes (i 448) (setf (aref *aac-saved* (+ sav-base i)) (aref *aud-imdct-out* (+ 512 i))))
                (dotimes (i 64)  (setf (aref *aac-saved* (+ sav-base 448 i)) (aref *aud-imdct-out* (+ 960 i)))))
              (dotimes (i 512) (setf (aref *aac-saved* (+ sav-base i)) (aref *aud-imdct-out* (+ 512 i)))))
          (setf (aref *aac-prev-wseq* ch-slot) wseq
                (aref *aac-prev-kbd* ch-slot) kbd))
        (progn
          ;; General path (eight-short, long-stop, or transitions)
          (if (= wseq +aac-eight-short+)
              (dotimes (w 8)
                (let ((woff (* w 128)))
                  (declare (type u32 woff))
                  (dotimes (i 128) (setf (aref *aud-imdct-in* i) (aref *aac-coef* (+ qbase woff i))))
                  (aud-imdct-half-128 #.(float (/ 1d0 (* 128d0 32768d0)) 1.0))
                  (dotimes (i 128) (setf (aref *aac-mdct-buf* (+ woff i)) (aref *aud-imdct-out* i)))))
              (progn
                (dotimes (i 1024) (setf (aref *aud-imdct-in* i) (aref *aac-coef* (+ qbase i))))
                (aud-imdct-half-1024 #.(float (/ 1d0 (* 1024d0 32768d0)) 1.0))
                (dotimes (i 1024) (setf (aref *aac-mdct-buf* i) (aref *aud-imdct-out* i)))))
          (dotimes (i 448) (setf (aref *aac-out* i) (aref *aac-saved* (+ sav-base i))))
          (if (= wseq +aac-eight-short+)
              (progn
                (aac-fmul-win-to-out 448 1 (+ sav-base 448) 0 prev-kbd 1 64)
                (aac-fmul-win-to-out 576 0 64  128 kbd 1 64)
                (aac-fmul-win-to-out 704 0 192 256 kbd 1 64)
                (aac-fmul-win-to-out 832 0 320 384 kbd 1 64)
                (aac-fmul-win-to-tmp 448 512 kbd)
                (dotimes (i 64) (setf (aref *aac-out* (+ 960 i)) (aref *aac-win-tmp* i))))
              (progn
                (aac-fmul-win-to-out 448 1 (+ sav-base 448) 0 prev-kbd 1 64)
                (dotimes (i 448) (setf (aref *aac-out* (+ 576 i)) (aref *aac-mdct-buf* (+ 64 i))))))
          (cond
            ((= wseq +aac-eight-short+)
             (dotimes (i 64) (setf (aref *aac-saved* (+ sav-base i)) (aref *aac-win-tmp* (+ 64 i))))
             (aac-fmul-win-to-saved (+ sav-base 64)  576 640 kbd)
             (aac-fmul-win-to-saved (+ sav-base 192) 704 768 kbd)
             (aac-fmul-win-to-saved (+ sav-base 320) 832 896 kbd)
             (dotimes (i 64) (setf (aref *aac-saved* (+ sav-base 448 i)) (aref *aac-mdct-buf* (+ 960 i)))))
            ((= wseq +aac-long-start+)
             (dotimes (i 448) (setf (aref *aac-saved* (+ sav-base i)) (aref *aac-mdct-buf* (+ 512 i))))
             (dotimes (i 64)  (setf (aref *aac-saved* (+ sav-base 448 i)) (aref *aac-mdct-buf* (+ 960 i)))))
            (t
             (dotimes (i 512) (setf (aref *aac-saved* (+ sav-base i)) (aref *aac-mdct-buf* (+ 512 i))))))
          (setf (aref *aac-prev-wseq* ch-slot) wseq
                (aref *aac-prev-kbd* ch-slot) kbd)
          (dotimes (i 1024)
            (setf (aref *ml-aud-pcm* (+ pbase i)) (aud-f32-to-s16 (aref *aac-out* i)))))))
  nil)

;;; ---- Element decoders: CPE, PCE, DSE, FIL, and top-level frame decode ------------------------

(defun aac-decode-cpe (h sr-idx ch0 ch1)
  (declare (type u32 h sr-idx ch0 ch1))
  (let ((common-window (aud-bs-get1))
        (ms-present 0))
    (declare (type u32 common-window ms-present))
    (when (/= common-window 0)
      (let ((r (aac-decode-ics-info sr-idx 0)))
        (declare (type s32 r))
        (when (< r 0) (return-from aac-decode-cpe r)))
      ;; Share ICS info with channel 1
      (setf (aref *aac-ics-wseq* 1)   (aref *aac-ics-wseq* 0)
            (aref *aac-ics-kbd* 1)    (aref *aac-ics-kbd* 0)
            (aref *aac-ics-nwg* 1)    (aref *aac-ics-nwg* 0)
            (aref *aac-ics-nwin* 1)   (aref *aac-ics-nwin* 0)
            (aref *aac-ics-maxsfb* 1) (aref *aac-ics-maxsfb* 0)
            (aref *aac-ics-numswb* 1) (aref *aac-ics-numswb* 0)
            (aref *aac-ics-tnsmax* 1) (aref *aac-ics-tnsmax* 0))
      (dotimes (i 8) (setf (aref *aac-glens* (+ 8 i)) (aref *aac-glens* i)))
      (setq ms-present (aud-bs-get 2))
      (when (= ms-present 3) (return-from aac-decode-cpe host-media-invalid))
      (let ((cnt (* (aref *aac-ics-nwg* 0) (aref *aac-ics-maxsfb* 0))))
        (declare (type u32 cnt))
        (cond ((= ms-present 1) (dotimes (i cnt) (setf (aref *aac-ms* i) (aud-bs-get1))))
              ((= ms-present 2) (dotimes (i cnt) (setf (aref *aac-ms* i) 1)))
              (t (dotimes (i cnt) (setf (aref *aac-ms* i) 0))))))
    (let ((r0 (aac-decode-ics h sr-idx 0 common-window)))
      (declare (type s32 r0))
      (when (< r0 0) (return-from aac-decode-cpe r0)))
    (let ((r1 (aac-decode-ics h sr-idx 1 common-window)))
      (declare (type s32 r1))
      (when (< r1 0) (return-from aac-decode-cpe r1)))
    (when (and (/= common-window 0) (/= ms-present 0))
      (aac-apply-ms sr-idx))
    (when (/= *aac-has-is* 0)
      (aac-apply-is sr-idx ms-present))
    (aac-apply-tns sr-idx 0)
    (aac-apply-tns sr-idx 1)
    (when (< ch0 +aud-max-ch+) (aac-imdct-and-output h 0 ch0))
    (when (< ch1 +aud-max-ch+) (aac-imdct-and-output h 1 ch1))
    0))

(defun aac-skip-pce (h)
  "Parse program_config_element() (ISO 14496-3 Table 4.2), updating stream rate/channels."
  (declare (type u32 h))
  (aud-bs-skip 4) ; element_instance_tag
  (aud-bs-skip 2) ; object_type
  (let* ((sri (aud-bs-get 4))
         (nf (aud-bs-get 4))
         (ns (aud-bs-get 4))
         (nb (aud-bs-get 4))
         (nlfe (aud-bs-get 2))
         (ndata (aud-bs-get 3))
         (nvalid (aud-bs-get 4)))
    (declare (type u32 sri nf ns nb nlfe ndata nvalid))
    (when (<= sri 12)
      (setf (aref *aac-sr-idx* h) sri
            (aref *aac-rate* h) (aref *aac-rates* sri)))
    (when (/= (aud-bs-get1) 0) (aud-bs-skip 4)) ; mono_mixdown
    (when (/= (aud-bs-get1) 0) (aud-bs-skip 4)) ; stereo_mixdown
    (when (/= (aud-bs-get1) 0) (aud-bs-skip 3)) ; matrix_mixdown
    (let ((nch 0))
      (declare (type u32 nch))
      (dotimes (i (+ nf ns nb))
        (let ((is-cpe (aud-bs-get1)))
          (declare (type u32 is-cpe))
          (aud-bs-skip 4)
          (setq nch (+ nch (if (/= is-cpe 0) 2 1)))))
      (dotimes (i nlfe) (aud-bs-skip 4) (setq nch (+ nch 1)))
      (dotimes (i ndata) (aud-bs-skip 4))
      (dotimes (i nvalid) (aud-bs-skip 5))
      (aud-bs-align)
      (let ((clen (aud-bs-get 8)))
        (declare (type u32 clen))
        (dotimes (i clen) (aud-bs-skip 8)))
      (when (and (> nch 0) (<= nch 8))
        (setf (aref *aac-ch-cfg* h) nch))))
  nil)

(defun aac-decode-frame (h src len)
  "Decode one AAC-LC frame (ADTS or raw frame) for stream H from SRC[0..LEN-1].
   Writes planar s16 PCM into *ML-AUD-PCM* and updates *ML-AUD-{CH,RATE,SAMPLES}*[H].
   Returns samples per channel (1024), or negative HOST-MEDIA-INVALID."
  (declare (type u32 h len)
           (type (simple-array (unsigned-byte 8) (#.+media-stage-cap+)) src))
  (when (or (>= h +aud-max-streams+) (= len 0))
    (return-from aac-decode-frame host-media-invalid))
  (let ((off 0)
        (plen len))
    (declare (type u32 off plen))
    ;; Parse ADTS header if stream is not raw ASC (or starts with ADTS syncword)
    (when (= (aref *aac-raw* h) 0)
      (loop while (<= (+ off 7) len) do
        (when (and (= (aref src off) #xFF) (= (logand (aref src (+ off 1)) #xF6) #xF0))
          (return))
        (setq off (+ off 1)))
      (when (> (+ off 7) len)
        (return-from aac-decode-frame host-media-invalid))
      (let* ((b1 (aref src (+ off 1)))
             (b2 (aref src (+ off 2)))
             (b3 (aref src (+ off 3)))
             (b4 (aref src (+ off 4)))
             (b5 (aref src (+ off 5)))
             (prot-abs (logand b1 1))
             (sri (logand (ash b2 -2) #xF))
             (ch-cfg (logior (ash (logand b2 1) 2) (ash b3 -6)))
             (flen (logior (ash (logand b3 3) 11) (ash b4 3) (ash b5 -5)))
             (hdr-len (if (= prot-abs 0) 9 7)))
        (declare (type u32 b1 b2 b3 b4 b5 prot-abs sri ch-cfg flen hdr-len))
        (when (or (> sri 12) (< flen hdr-len) (> (+ off hdr-len) len))
          (return-from aac-decode-frame host-media-invalid))
        (setf (aref *aac-sr-idx* h) sri
              (aref *aac-rate* h) (aref *aac-rates* sri)
              (aref *aac-ch-cfg* h) (if (= ch-cfg 7) 8 ch-cfg))
        (let ((end (if (<= (+ off flen) len) (+ off flen) len)))
          (declare (type u32 end))
          (setq off (+ off hdr-len)
                plen (- end off)))))
    (aud-bs-load src off plen)
    ;; Decode raw_data_block()
    (let ((sr-idx (aref *aac-sr-idx* h))
          (ch-cfg (aref *aac-ch-cfg* h))
          (nch-out 0)
          (sce-n 0)
          (cpe-n 0))
      (declare (type u32 sr-idx ch-cfg nch-out sce-n cpe-n))
      (loop while (>= (aud-bs-left) 3) do
        (let ((ele (aud-bs-get 3)))
          (declare (type u32 ele))
          (cond
            ((= ele 7) (return)) ; ID_END
            ((= ele 0)           ; ID_SCE
             (aud-bs-skip 4)
             (let ((r (aac-decode-ics h sr-idx 0 0)))
               (declare (type s32 r))
               (when (< r 0) (return-from aac-decode-frame r)))
             (aac-apply-tns sr-idx 0)
             (let ((dst (cond ((and (= ch-cfg 3) (= sce-n 0)) 2)
                              ((and (= ch-cfg 4) (= sce-n 0)) 2)
                              ((and (= ch-cfg 4) (= sce-n 1)) 3)
                              ((and (>= ch-cfg 5) (= sce-n 0)) 2)
                              (t nch-out))))
               (declare (type u32 dst))
               (when (< dst +aud-max-ch+)
                 (aac-imdct-and-output h 0 dst)))
             (setq sce-n (+ sce-n 1) nch-out (+ nch-out 1)))
            ((= ele 1)           ; ID_CPE
             (aud-bs-skip 4)
             (let* ((c0 (cond ((and (>= ch-cfg 3) (= cpe-n 0)) 0)
                              ((and (= ch-cfg 5) (= cpe-n 1)) 3)
                              ((and (= ch-cfg 6) (= cpe-n 1)) 4)
                              ((and (= ch-cfg 8) (= cpe-n 1)) 6)
                              ((and (= ch-cfg 8) (= cpe-n 2)) 4)
                              (t nch-out)))
                    (c1 (+ c0 1))
                    (r (aac-decode-cpe h sr-idx c0 c1)))
               (declare (type u32 c0 c1) (type s32 r))
               (when (< r 0) (return-from aac-decode-frame r)))
             (setq cpe-n (+ cpe-n 1) nch-out (+ nch-out 2)))
            ((= ele 3)           ; ID_LFE
             (aud-bs-skip 4)
             (let ((r (aac-decode-ics h sr-idx 0 0)))
               (declare (type s32 r))
               (when (< r 0) (return-from aac-decode-frame r)))
             (aac-apply-tns sr-idx 0)
             (let ((dst (if (>= ch-cfg 6) 3 nch-out)))
               (declare (type u32 dst))
               (when (< dst +aud-max-ch+)
                 (aac-imdct-and-output h 0 dst)))
             (setq nch-out (+ nch-out 1)))
            ((= ele 4)           ; ID_DSE
             (aud-bs-skip 4)
             (let ((aln (aud-bs-get1))
                   (cnt (aud-bs-get 8)))
               (declare (type u32 aln cnt))
               (when (= cnt 255) (setq cnt (+ cnt (aud-bs-get 8))))
               (when (/= aln 0) (aud-bs-align))
               (dotimes (i cnt) (aud-bs-skip 8))))
            ((= ele 5)           ; ID_PCE
             (aac-skip-pce h)
             (setq sr-idx (aref *aac-sr-idx* h)
                   ch-cfg (aref *aac-ch-cfg* h)))
            ((= ele 6)           ; ID_FIL
             (let ((cnt (aud-bs-get 4)))
               (declare (type u32 cnt))
               (when (= cnt 15) (setq cnt (+ cnt (- (aud-bs-get 8) 1))))
               (dotimes (i cnt) (aud-bs-skip 8))))
            (t
             (return-from aac-decode-frame host-media-invalid)))))
      (when (= nch-out 0)
        (return-from aac-decode-frame host-media-invalid))
      (when (> nch-out +aud-max-ch+) (setq nch-out +aud-max-ch+))
      (setf (aref *ml-aud-ch* h) nch-out
            (aref *ml-aud-rate* h) (aref *aac-rate* h)
            (aref *ml-aud-samples* h) 1024)
      1024)))
