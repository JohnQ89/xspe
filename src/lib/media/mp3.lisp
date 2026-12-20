;;;; mp3.lisp - pure-Lisp MPEG-1 / MPEG-2 / MPEG-2.5 Layer III (MP3) audio decoder.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Complete ISO/IEC 11172-3 & 13818-3 Layer III decoder in 100% pure static Lisp
;;;; (IEEE-754 single-float DSP, compile-time tables, zero runtime libm, zero external C libraries):
;;;;   - Frame header sync & bitrate/rate tables (MPEG-1, MPEG-2 LSF, MPEG-2.5, CRC skip)
;;;;   - Side information & 4096-byte per-stream bit reservoir across frames (16 independent streams)
;;;;   - MPEG-1 & MPEG-2 LSF scalefactors (long, short, mixed blocks + scfsi reuse)
;;;;   - All 32 ISO Table B.7 Huffman codebooks (compile-time 9-bit fast LUT + sorted fallback)
;;;;     and count1 quad Tables A (6-bit LUT) & B
;;;;   - Direct float requantization (compile-time x^(4/3) LUT + precomputed per-band 2^(g/4) gains)
;;;;   - Short-block reordering, MS stereo & MPEG-1/2 intensity stereo, 8-butterfly alias reduction
;;;;   - Fast 36-point IMDCT (two 9-pt DCT-IIIs) & 12-point short IMDCT + overlap-add
;;;;   - Fast Byeong Gi Lee 32-point DCT-II + vectorized 32-band ISO polyphase synthesis -> 16-bit PCM

(in-package :lib)

(defconstant +mp3-max-streams+  16)
(defconstant +mp3-res-size+     4096)   ; per-stream bit reservoir capacity (bytes)
(defconstant +mp3-max-samples+  1152)   ; max PCM samples per channel per frame

;; Frame header bitrate (kbit/s) and sample rate (Hz) tables matching src/lib/mediafmt/mpa.lisp
(declaim (type (simple-array (unsigned-byte 16) (32)) *mp3-bitrate*)
         (type (simple-array (unsigned-byte 16) (16)) *mp3-rate*))
(defparameter *mp3-bitrate*
  (make-array 32 :element-type '(unsigned-byte 16)
              :initial-contents
              '(0 32 40 48 56 64 80 96 112 128 160 192 224 256 320 0
                0  8 16 24 32 40 48 56  64  80  96 112 128 144 160 0)))
(defparameter *mp3-rate*
  (make-array 16 :element-type '(unsigned-byte 16)
              :initial-contents
              '(11025 12000 8000 0  0 0 0 0  22050 24000 16000 0  44100 48000 32000 0)))

;; ISO/IEC 11172-3 Table B.3 synthesis prototype window (257 Q16 entries)
(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *mp3-iso-enwindow*
    '(
    0 -1 -1 -1 -1 -1 -1 -2 -2 -2 -2 -3
    -3 -4 -4 -5 -5 -6 -7 -7 -8 -9 -10 -11
    -13 -14 -16 -17 -19 -21 -24 -26 -29 -31 -35 -38
    -41 -45 -49 -53 -58 -63 -68 -73 -79 -85 -91 -97
    -104 -111 -117 -125 -132 -139 -147 -154 -161 -169 -176 -183
    -190 -196 -202 -208 213 218 222 225 227 228 228 227
    224 221 215 208 200 189 177 163 146 127 106 83
    57 29 -2 -36 -72 -111 -153 -197 -244 -294 -347 -401
    -459 -519 -581 -645 -711 -779 -848 -919 -991 -1064 -1137 -1210
    -1283 -1356 -1428 -1498 -1567 -1634 -1698 -1759 -1817 -1870 -1919 -1962
    -2001 -2032 -2057 -2075 -2085 -2087 -2080 -2063 2037 2000 1952 1893
    1822 1739 1644 1535 1414 1280 1131 970 794 605 402 185
    -45 -288 -545 -814 -1095 -1388 -1692 -2006 -2330 -2663 -3004 -3351
    -3705 -4063 -4425 -4788 -5153 -5517 -5879 -6237 -6589 -6935 -7271 -7597
    -7910 -8209 -8491 -8755 -8998 -9219 -9416 -9585 -9727 -9838 -9916 -9959
    -9966 -9935 -9863 -9750 -9592 -9389 -9139 -8840 -8492 -8092 -7640 -7134
    6574 5959 5288 4561 3776 2935 2037 1082 70 -998 -2122 -3300
    -4533 -5818 -7154 -8540 -9975 -11455 -12980 -14548 -16155 -17799 -19478 -21189
    -22929 -24694 -26482 -28289 -30112 -31947 -33791 -35640 -37489 -39336 -41176 -43006
    -44821 -46617 -48390 -50137 -51853 -53534 -55178 -56778 -58333 -59838 -61289 -62684
    -64019 -65290 -66494 -67629 -68692 -69679 -70590 -71420 -72169 -72835 -73415 -73908
    -74313 -74630 -74856 -74992 75038))
  (defparameter *mp3-iso-huff-sizes* '(4 9 9 16 16 36 36 36 64 64 64 256 256 256 256))
  (defparameter *mp3-iso-huff-lens*
    '(
    3 3 2 1 6 6 5 5 5 3 3 3 1 6 6 5 5 5 3 2 2 2 8 8
    7 6 7 7 7 7 6 6 6 6 3 3 3 1 7 7 6 6 6 5 5 5 5 4
    4 4 3 2 3 3 10 10 10 10 9 9 9 9 8 8 9 9 8 9 9 8 8 7
    7 7 8 8 8 8 7 7 7 7 6 5 6 6 4 3 3 1 11 11 10 9 10 10
    9 9 9 8 8 9 9 9 9 8 8 8 7 8 8 8 8 8 8 8 8 6 6 6
    4 4 2 3 3 2 9 9 8 8 9 9 8 8 8 8 7 7 7 8 8 7 7 7
    7 6 6 6 6 5 5 6 6 5 5 4 4 4 3 3 3 3 11 11 11 11 11 11
    10 10 10 10 10 10 10 11 11 10 9 9 10 10 9 9 10 10 9 10 10 8 8 9
    9 10 10 9 9 10 10 8 8 8 9 9 9 9 9 9 8 8 8 8 8 8 7 7
    7 7 6 6 6 6 4 3 3 1 10 10 10 10 10 10 10 11 11 10 10 9 9 9
    10 10 10 10 8 8 9 9 7 8 8 8 8 8 9 9 9 9 8 7 8 8 7 7
    8 8 8 9 9 8 8 8 8 8 8 7 7 6 6 7 7 6 5 4 5 5 3 3
    3 2 10 10 9 9 9 9 9 9 9 8 8 9 9 8 8 8 8 8 8 9 9 8
    8 8 8 8 9 9 7 7 7 8 8 8 8 8 8 7 7 7 7 8 8 7 7 7
    6 6 6 6 7 7 6 5 5 5 4 4 5 5 4 3 3 3 19 19 18 17 16 16
    16 16 16 16 16 16 16 16 17 17 15 15 16 16 15 15 15 15 15 15 15 15 15 15
    16 16 15 16 16 14 14 15 15 15 15 14 14 14 14 14 14 14 14 14 14 14 15 15
    14 13 14 14 13 13 14 14 13 14 14 13 14 14 13 14 14 13 13 14 14 12 12 12
    13 13 13 13 13 13 12 13 13 12 12 13 13 13 13 13 13 13 13 13 13 13 13 12
    12 13 13 12 12 12 12 13 13 13 13 12 13 13 12 11 12 12 12 12 12 12 12 12
    11 11 11 11 12 12 11 11 12 12 11 12 12 12 12 11 11 12 12 11 12 12 11 12
    12 11 12 12 10 10 10 11 11 11 11 11 11 11 11 10 10 10 10 11 11 10 11 11
    10 11 11 11 11 10 10 11 11 10 10 11 11 11 11 11 11 9 9 10 10 10 10 10
    11 11 9 9 9 10 10 9 9 10 10 10 10 10 10 10 10 10 10 8 9 9 9 9
    9 9 10 10 9 9 9 8 8 9 9 9 9 9 9 8 7 8 8 8 8 7 7 7
    7 7 6 6 6 6 4 4 3 1 13 13 13 13 12 13 13 13 13 13 13 12 13 13
    12 12 12 12 12 12 12 12 12 12 12 12 12 12 12 12 12 12 12 12 12 12 12 13
    13 11 11 12 12 12 12 11 11 11 11 11 11 12 12 11 11 11 11 11 11 11 11 12
    12 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11
    11 11 12 12 11 11 11 11 11 11 10 11 11 11 11 11 11 10 10 11 11 10 10 10
    10 11 11 10 10 10 10 10 10 10 11 11 10 10 10 10 10 11 11 9 10 10 10 10
    10 10 10 10 10 10 10 10 9 10 10 10 10 9 10 10 9 10 10 10 10 10 10 10
    10 9 9 9 9 9 9 9 10 10 9 9 9 9 9 9 10 10 9 9 9 9 9 9
    8 9 9 9 9 9 9 9 9 9 9 8 8 8 8 9 9 9 9 9 9 9 9 8
    8 8 8 8 8 9 9 8 8 8 8 8 8 8 9 9 8 7 8 8 7 7 7 7
    8 8 7 7 7 7 7 6 7 7 6 6 7 7 6 6 6 5 5 5 5 5 3 4
    4 3 11 11 11 11 11 11 11 11 10 11 11 11 11 10 10 10 10 10 8 10 10 9
    9 9 9 10 16 17 17 15 15 16 16 14 15 15 14 14 15 15 14 14 15 15 15 15
    14 15 15 14 13 8 9 9 8 8 13 14 14 14 14 14 14 14 14 14 14 13 13 14
    14 14 14 13 14 14 13 13 13 14 14 14 14 13 13 14 14 13 14 14 12 13 13 13
    13 13 13 13 13 13 13 13 13 13 13 12 13 13 13 13 13 13 12 13 13 12 12 13
    13 11 12 12 12 12 12 12 12 13 13 11 12 12 12 12 11 12 12 12 12 12 12 12
    12 11 12 12 11 11 11 11 12 12 12 12 12 12 12 12 11 12 12 11 12 12 11 12
    12 11 12 12 11 10 10 11 11 11 11 11 11 10 10 11 11 10 10 11 11 11 11 11
    11 11 11 10 11 11 10 10 10 11 11 10 10 11 11 10 10 11 11 10 9 9 10 10
    10 10 10 10 9 9 9 10 10 9 10 10 9 9 8 9 9 9 9 9 9 9 9 8
    8 9 9 8 8 7 7 8 8 7 6 6 6 6 4 4 3 1 8 8 8 8 8 8
    8 8 7 8 8 7 7 8 8 7 7 7 7 7 7 7 7 7 7 7 7 8 8 9
    11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11 11
    11 11 11 11 4 11 11 11 11 12 12 11 10 11 11 10 10 10 10 11 11 10 10 10
    10 11 11 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10
    10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 11 11 10 10 10 10
    10 10 10 10 10 10 10 10 10 11 11 10 11 11 10 9 10 10 10 10 11 11 10 9
    9 10 10 9 10 10 10 10 9 9 10 10 9 9 9 9 9 9 9 9 9 9 9 9
    9 9 9 9 9 9 9 9 9 9 9 9 9 9 9 9 9 9 9 9 9 9 9 9
    10 10 9 9 9 10 10 8 9 9 8 8 8 8 8 8 8 8 8 8 8 8 8 9
    9 8 8 8 8 8 8 9 9 7 8 8 7 7 7 7 7 8 8 7 7 6 6 7
    7 6 5 5 6 6 4 4 4 4))
  (defparameter *mp3-iso-huff-syms*
    '(
    17 1 16 0 34 2 18 33 32 17 1 16 0 34 2 18 33 32 16 17 1 0 51 35
    50 49 19 3 48 34 18 33 2 32 17 1 16 0 51 3 35 50 48 19 49 34 2 18
    33 32 1 17 16 0 85 69 84 83 53 68 37 82 21 81 5 52 80 67 51 36 66 20
    65 64 4 35 50 3 19 49 48 34 18 33 2 32 17 1 16 0 85 84 69 83 53 68
    37 82 5 21 81 52 67 80 51 36 66 20 65 4 64 35 50 19 49 3 48 34 2 32
    18 33 17 1 16 0 85 69 53 83 84 5 68 37 82 21 81 52 67 80 4 36 66 51
    64 20 65 35 50 19 49 3 48 34 2 18 33 32 17 1 16 0 119 103 118 87 117 102
    71 116 86 101 55 115 70 85 84 99 39 114 100 7 112 98 69 53 6 83 68 23 113 54
    38 37 82 21 81 52 67 22 97 96 5 80 36 66 51 4 20 65 64 35 50 3 19 49
    48 34 18 33 2 32 17 1 16 0 119 103 118 117 102 71 116 87 85 86 101 55 115 70
    69 84 53 83 39 114 100 7 113 23 112 54 99 96 68 37 82 5 21 98 38 6 22 97
    81 52 80 67 51 36 66 20 65 4 64 35 50 19 49 3 48 34 33 18 2 32 17 1
    16 0 119 103 118 87 117 102 71 116 101 86 55 115 85 39 114 70 100 23 113 7 112 54
    99 69 84 68 6 5 38 98 97 22 96 53 83 37 82 21 81 52 67 80 4 36 66 20
    51 65 35 50 64 3 48 19 49 34 18 33 2 32 0 17 1 16 254 252 253 237 255 239
    223 238 207 222 191 251 206 220 175 233 236 221 250 205 190 235 159 249 234 189 219 143 248 204
    174 158 142 127 126 247 218 173 188 203 246 111 232 95 157 217 245 231 172 187 79 244 202 230
    243 63 141 216 47 242 110 156 15 201 94 171 125 215 78 200 214 62 185 155 170 31 241 240
    186 229 228 140 109 227 226 46 14 30 225 224 93 213 124 199 77 139 184 212 154 169 108 198
    61 211 123 45 210 29 183 92 197 153 122 195 167 151 75 209 13 208 138 168 76 196 107 182
    60 44 194 91 181 137 28 193 152 12 192 180 106 166 121 59 179 136 90 43 165 105 164 120
    135 148 119 118 178 27 177 11 176 150 74 58 163 89 149 42 162 26 161 10 104 160 134 73
    147 57 88 133 103 41 146 87 117 56 131 102 71 116 86 101 115 25 145 9 144 72 132 114
    70 100 40 130 24 55 39 23 113 85 7 112 54 99 69 84 38 98 53 129 8 128 22 97
    6 96 83 68 37 82 5 21 81 52 67 80 36 66 51 20 65 4 64 35 50 19 49 3
    48 34 18 33 2 32 17 1 16 0 255 239 254 223 238 253 207 252 222 237 191 251 206 236
    221 175 250 190 235 205 220 159 249 234 189 219 143 248 204 158 233 127 247 173 218 188 111 174
    15 203 246 142 232 95 157 245 126 231 172 202 187 217 141 79 244 63 243 216 230 47 242 110
    240 31 241 156 201 94 171 186 229 125 215 78 228 140 200 62 109 214 227 155 185 46 170 226
    30 225 14 224 93 213 124 199 77 139 212 184 154 169 108 198 61 211 210 45 13 29 123 183
    209 92 208 197 138 168 76 196 107 182 153 12 60 195 122 167 166 192 11 194 44 91 181 28
    137 152 193 75 180 106 59 121 179 151 136 43 90 178 165 27 177 176 105 150 74 164 120 135
    58 163 89 149 42 162 26 161 10 160 104 134 73 148 57 147 119 9 88 133 41 103 118 146
    145 25 144 72 132 87 117 56 131 102 71 40 130 24 129 116 8 128 86 101 55 115 70 39
    114 100 23 85 113 7 112 54 99 69 84 38 98 22 6 96 53 97 83 68 37 82 21 81
    5 80 52 67 36 66 51 65 20 4 35 50 64 3 19 49 48 34 18 33 2 32 17 1
    16 0 239 254 223 253 207 252 191 251 175 250 159 249 248 143 127 247 111 246 255 95 245 79
    244 243 240 63 206 236 221 222 233 234 217 238 237 235 190 205 220 219 174 204 173 218 126 172
    202 201 125 94 189 242 47 15 31 241 158 188 203 142 232 157 231 187 141 216 110 230 156 171
    186 229 215 78 228 140 200 62 109 214 155 185 170 225 212 184 169 123 183 208 227 14 224 93
    213 124 199 77 139 154 108 198 61 92 197 13 138 168 153 76 182 122 60 91 137 28 192 152
    121 226 46 30 211 45 210 209 59 151 136 29 196 107 195 167 44 194 181 193 12 75 180 106
    166 179 90 165 43 178 27 177 11 176 105 150 74 164 120 135 163 58 89 42 149 104 161 134
    119 148 73 87 103 162 26 10 160 57 147 88 133 41 146 118 9 25 145 144 72 132 117 56
    131 102 40 130 71 116 24 129 128 8 86 55 115 101 70 39 114 100 85 7 23 113 112 54
    99 69 84 38 98 22 97 6 96 83 53 68 37 82 81 21 5 52 67 80 36 66 51 20
    65 4 64 35 50 19 49 3 48 34 18 33 2 32 17 1 16 0 239 254 223 253 207 252
    191 251 250 175 159 249 248 143 127 247 111 246 95 245 79 244 63 243 47 242 241 31 240 15
    238 222 237 206 236 221 190 235 205 220 174 234 189 219 204 158 233 173 218 188 203 142 232 157
    217 126 231 172 255 202 187 141 216 14 224 13 230 110 156 201 94 186 229 171 125 215 228 140
    200 78 46 62 109 214 227 155 185 170 226 30 225 93 213 124 199 77 139 184 212 154 169 108
    198 61 211 45 210 29 123 183 209 92 197 138 168 153 76 196 107 182 208 12 60 195 122 167
    44 194 91 181 28 137 152 193 75 192 11 59 176 10 26 180 106 166 121 151 160 9 144 179
    136 43 90 178 165 27 177 105 150 164 74 120 135 58 163 89 149 42 162 161 104 134 119 73
    148 57 147 88 133 41 103 118 146 25 145 72 132 87 117 56 131 102 40 130 24 71 116 129
    8 128 86 101 23 7 112 115 55 39 114 70 100 85 113 54 99 69 84 38 98 22 97 6
    96 53 83 68 37 82 21 5 80 81 52 67 36 66 51 20 65 4 64 35 50 19 49 3
    48 34 18 33 2 32 17 1 16 0))
  (defparameter *mp3-iso-huff-map* '(0 0 1 0 2 0 3 0 0 0 4 0 5 0 6 0 7 0 8 0 9 0 10 0 11 0 12 0 0 0 13 0 14 1 14 2 14 3 14 4 14 6 14 8 14 10 14 13 15 4 15 5 15 6 15 7 15 8 15 9 15 11 15 13))
  (defparameter *mp3-iso-quad-codes* '(1 5 4 5 6 5 4 4 7 3 6 0 7 2 3 1))
  (defparameter *mp3-iso-quad-bits* '(1 4 4 5 4 6 5 6 4 5 5 6 5 6 6 6)))
(declaim (type (simple-array (unsigned-byte 8) (198)) *mp3-sfb-long*)
         (type (simple-array (unsigned-byte 8) (117)) *mp3-sfb-short*)
         (type (simple-array (unsigned-byte 8) (72)) *mp3-lsf-nsf*)
         (type (simple-array (unsigned-byte 8) (22)) *mp3-pretab*)
         (type (simple-array (unsigned-byte 8) (32)) *mp3-slen12*))
(defparameter *mp3-sfb-long* (make-array 198 :element-type '(unsigned-byte 8) :initial-contents '(
    4 4 4 4 4 4 6 6 8 8 10 12 16 20 24 28 34 42 50 54 76 158
    4 4 4 4 4 4 6 6 6 8 10 12 16 18 22 28 34 40 46 54 54 192
    4 4 4 4 4 4 6 6 8 10 12 16 20 24 30 38 46 56 68 84 102 26
    6 6 6 6 6 6 8 10 12 14 16 20 24 28 32 38 46 52 60 68 58 54
    6 6 6 6 6 6 8 10 12 14 16 18 22 26 32 38 46 54 62 70 76 36
    6 6 6 6 6 6 8 10 12 14 16 20 24 28 32 38 46 52 60 68 58 54
    6 6 6 6 6 6 8 10 12 14 16 20 24 28 32 38 46 52 60 68 58 54
    6 6 6 6 6 6 8 10 12 14 16 20 24 28 32 38 46 52 60 68 58 54
    12 12 12 12 12 12 16 20 24 28 32 40 48 56 64 76 90 2 2 2 2 2)))
(defparameter *mp3-sfb-short* (make-array 117 :element-type '(unsigned-byte 8) :initial-contents '(
    4 4 4 4 6 8 10 12 14 18 22 30 56
    4 4 4 4 6 6 10 12 14 16 20 26 66
    4 4 4 4 6 8 12 16 20 26 34 42 12
    4 4 4 6 6 8 10 14 18 26 32 42 18
    4 4 4 6 8 10 12 14 18 24 32 44 12
    4 4 4 6 8 10 12 14 18 24 30 40 18
    4 4 4 6 8 10 12 14 18 24 30 40 18
    4 4 4 6 8 10 12 14 18 24 30 40 18
    8 8 8 12 16 20 24 28 36 2 2 2 26)))
(defparameter *mp3-lsf-nsf* (make-array 72 :element-type '(unsigned-byte 8) :initial-contents '(
    6 5 5 5 9 9 9 9 6 9 9 9 6 5 7 3
    9 9 12 6 6 9 12 6 11 10 0 0 18 18 0 0
    15 18 0 0 7 7 7 0 12 12 12 0 6 15 12 0
    6 6 6 3 12 9 9 6 6 12 9 6 8 8 5 0
    15 12 9 0 6 18 9 0)))
(defparameter *mp3-pretab* (make-array 22 :element-type '(unsigned-byte 8) :initial-contents '(0 0 0 0 0 0 0 0 0 0 0 1 1 1 1 2 2 3 3 3 2 0)))
(defparameter *mp3-slen12* (make-array 32 :element-type '(unsigned-byte 8) :initial-contents '(0 0 0 0 3 1 1 1 2 2 2 3 3 3 4 4 0 1 2 3 0 1 2 3 1 2 3 1 2 3 2 3)))

;; Compile-time derived IEEE-754 single-float DSP & Huffman lookup tables (zero runtime libm / zero init cost)
(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun mp3-gen-synth-d ()
    "Expand 257-entry ISO Table B.3 prototype into full 512-entry single-float synthesis window D[0..511],
     pre-scaled by 0.5 (= 32768 / 65536) so polyphase synthesis produces s16 PCM scale directly."
    (let ((src (coerce *mp3-iso-enwindow* 'vector))
          (out (make-array 512 :initial-element 0.0)))
      (dotimes (i 257) (setf (aref out i) (float (* (aref src i) 0.5d0) 1.0)))
      (loop for i from 1 to 255 do
        (let ((v (if (= (mod i 64) 0) (aref src i) (- (aref src i)))))
          (setf (aref out (- 512 i)) (float (* v 0.5d0) 1.0))))
      (coerce out 'list)))

  (defun mp3-gen-pow43 ()
    "8207 single-float entries: i^(4/3) for i = 0..8206."
    (loop for i from 0 to 8206
          collect (float (expt (float i 1d0) (/ 4d0 3d0)) 1.0)))

  (defun mp3-gen-pow2-gain ()
    "512 single-float entries: 2^((idx - 384) / 4) covering all MP3 gain_exp in [-384..+127]."
    (loop for i from 0 below 512
          collect (float (expt 2d0 (/ (- (float i 1d0) 384d0) 4d0)) 1.0)))

  (defun mp3-gen-alias-cs ()
    (loop for ci in '(-0.6d0 -0.535d0 -0.33d0 -0.185d0 -0.095d0 -0.041d0 -0.0142d0 -0.0037d0)
          collect (float (/ 1d0 (sqrt (+ 1d0 (* ci ci)))) 1.0)))

  (defun mp3-gen-alias-ca ()
    (loop for ci in '(-0.6d0 -0.535d0 -0.33d0 -0.185d0 -0.095d0 -0.041d0 -0.0142d0 -0.0037d0)
          collect (float (/ ci (sqrt (+ 1d0 (* ci ci)))) 1.0)))

  (defun mp3-gen-win ()
    "4 x 36 single-float IMDCT windows: 0=normal, 1=start, 2=short(12+zeros), 3=stop."
    (let ((pi1 3.141592653589793d0)
          (out nil))
      (dotimes (i 36) (push (float (sin (* (/ pi1 36d0) (+ i 0.5d0))) 1.0) out))
      (dotimes (i 36)
        (push (cond ((< i 18) (float (sin (* (/ pi1 36d0) (+ i 0.5d0))) 1.0))
                    ((< i 24) 1.0)
                    ((< i 30) (float (sin (* (/ pi1 12d0) (+ (- i 18) 0.5d0))) 1.0))
                    (t 0.0))
              out))
      (dotimes (i 36)
        (push (if (< i 12) (float (sin (* (/ pi1 12d0) (+ i 0.5d0))) 1.0) 0.0) out))
      (dotimes (i 36)
        (push (cond ((< i 6) 0.0)
                    ((< i 12) (float (sin (* (/ pi1 12d0) (+ (- i 6) 0.5d0))) 1.0))
                    ((< i 18) 1.0)
                    (t (float (sin (* (/ pi1 36d0) (+ i 0.5d0))) 1.0)))
              out))
      (nreverse out)))

  (defun mp3-gen-cos12 ()
    "Symmetry-reduced 6 x 6 single-float IMDCT-12 cosines for n in (0..2, 6..8), k in 0..5."
    (let ((pi1 3.141592653589793d0) (out nil))
      (dolist (n '(0 1 2 6 7 8))
        (dotimes (k 6)
          (push (float (cos (* (/ pi1 24d0) (+ (* 2 n) 7) (+ (* 2 k) 1))) 1.0) out)))
      (nreverse out)))

  (defun mp3-gen-is-mpeg1 ()
    "MPEG-1 intensity stereo ratios k/(1+k) and 1/(1+k) where k = tan(pos*pi/12), pos=0..6."
    (let ((pi1 3.141592653589793d0) (out nil))
      (dotimes (pos 7)
        (let* ((kv (tan (/ (* pos pi1) 12d0)))
               (kl (/ kv (+ 1d0 kv)))
               (kr (/ 1d0 (+ 1d0 kv))))
          (push (float kl 1.0) out)
          (push (float kr 1.0) out)))
      (nreverse out)))

  (defun mp3-gen-huff-tables ()
    "Compile all 15 ISO Table B.7 codebooks into:
       - fast9[15*512]: u16; if bit 15 = 0 -> (len << 8) | sym (1-lookup decode for len <= 9),
                             if bit 15 = 1 -> 0x8000 | start-entry-index into slow arrays!
       - slow-code[1378] (u32 left-aligned 32-bit code), slow-len[1378] (u8), slow-sym[1378] (u8)."
    (let ((lens (coerce *mp3-iso-huff-lens* 'vector))
          (syms (coerce *mp3-iso-huff-syms* 'vector))
          (fast (make-array (* 15 512) :initial-element 0))
          (codes (make-array 1378 :initial-element 0))
          (off 0))
      (loop for ti from 0 for sz in *mp3-iso-huff-sizes* do
        (let ((cur 0) (fbase (* ti 512)))
          (dotimes (k sz)
            (let* ((idx (+ off k))
                   (l (aref lens idx))
                   (sym (aref syms idx))
                   (step (ash 1 (- 32 l)))
                   (p0 (ash cur -23))
                   (p1 (ash (+ cur (- step 1)) -23)))
              (setf (aref codes idx) cur)
              (if (<= l 9)
                  (loop for p from p0 to p1 do
                    (setf (aref fast (+ fbase p)) (logior (ash l 8) sym)))
                  (when (= (aref fast (+ fbase p0)) 0)
                    (setf (aref fast (+ fbase p0)) (logior #x8000 idx))))
              (setq cur (+ cur step))))
          (setq off (+ off sz))))
      (values (coerce fast 'list) (coerce codes 'list))))

  (defun mp3-gen-quad-a ()
    "6-bit direct LUT (64 u16 entries) for ISO count1 Table A: (len << 8) | quad4."
    (let ((out (make-array 64 :initial-element 0)))
      (loop for sym from 0 below 16
            for code in *mp3-iso-quad-codes*
            for bits in *mp3-iso-quad-bits* do
        (let* ((sh (- 6 bits))
               (fill (ash 1 sh))
               (base (ash code sh))
               (ent (logior (ash bits 8) sym)))
          (dotimes (f fill)
            (setf (aref out (+ base f)) ent))))
      (coerce out 'list)))

  (defun mp3-gen-lee-c (n)
    "Compile-time Lee DCT-II half-stage weights: 0.5 / cos(pi*(2k+1)/(2N)) for k=0..N/2-1."
    (let ((pi1 3.141592653589793d0))
      (loop for k from 0 below (/ n 2)
            collect (float (/ 0.5d0 (cos (/ (* pi1 (+ (* 2 k) 1)) (* 2d0 n)))) 1.0)))))

(defmacro define-mp3-tables ()
  (multiple-value-bind (fast-list code-list) (mp3-gen-huff-tables)
    `(progn
       (declaim (type (simple-array single-float (512))  *mp3-synth-d*)
                (type (simple-array single-float (8207)) *mp3-pow43*)
                (type (simple-array single-float (512))  *mp3-pow2-gain*)
                (type (simple-array single-float (8))    *mp3-alias-cs* *mp3-alias-ca*)
                (type (simple-array single-float (144))  *mp3-win*)
                (type (simple-array single-float (36))   *mp3-cos12*)
                (type (simple-array single-float (14))   *mp3-is-m1*)
                (type (simple-array (unsigned-byte 16) (7680)) *mp3-huff-fast*)
                (type (simple-array (unsigned-byte 32) (1378)) *mp3-huff-codes*)
                (type (simple-array (unsigned-byte 8) (1378))  *mp3-huff-lens* *mp3-huff-syms*)
                (type (simple-array (unsigned-byte 8) (64))    *mp3-huff-map*)
                (type (simple-array (unsigned-byte 16) (64))   *mp3-quad-a*))
       (defparameter *mp3-synth-d*    (make-array 512  :element-type 'single-float :initial-contents ',(mp3-gen-synth-d)))
       (defparameter *mp3-pow43*      (make-array 8207 :element-type 'single-float :initial-contents ',(mp3-gen-pow43)))
       (defparameter *mp3-pow2-gain*  (make-array 512  :element-type 'single-float :initial-contents ',(mp3-gen-pow2-gain)))
       (defparameter *mp3-alias-cs*   (make-array 8    :element-type 'single-float :initial-contents ',(mp3-gen-alias-cs)))
       (defparameter *mp3-alias-ca*   (make-array 8    :element-type 'single-float :initial-contents ',(mp3-gen-alias-ca)))
       (defparameter *mp3-win*        (make-array 144  :element-type 'single-float :initial-contents ',(mp3-gen-win)))
       (defparameter *mp3-cos12*      (make-array 36   :element-type 'single-float :initial-contents ',(mp3-gen-cos12)))
       (defparameter *mp3-is-m1*      (make-array 14   :element-type 'single-float :initial-contents ',(mp3-gen-is-mpeg1)))
       (defparameter *mp3-huff-fast*  (make-array 7680 :element-type '(unsigned-byte 16) :initial-contents ',fast-list))
       (defparameter *mp3-huff-codes* (make-array 1378 :element-type '(unsigned-byte 32) :initial-contents ',code-list))
       (defparameter *mp3-huff-lens*  (make-array 1378 :element-type '(unsigned-byte 8)  :initial-contents ',*mp3-iso-huff-lens*))
       (defparameter *mp3-huff-syms*  (make-array 1378 :element-type '(unsigned-byte 8)  :initial-contents ',*mp3-iso-huff-syms*))
       (defparameter *mp3-huff-map*   (make-array 64   :element-type '(unsigned-byte 8)  :initial-contents ',*mp3-iso-huff-map*))
       (defparameter *mp3-quad-a*     (make-array 64   :element-type '(unsigned-byte 16) :initial-contents ',(mp3-gen-quad-a))))))

(define-mp3-tables)

;; Per-stream persistent MP3 decoder state (SoA across +mp3-max-streams+ = 16 streams)
(declaim (type (simple-array (unsigned-byte 8) (65536)) *mp3-res-buf*)      ; 16 * 4096 bit reservoir (power of 2)
         (type (simple-array (unsigned-byte 8) (64)) *mp3-side-buf*)        ; side-info scratch
         (type (simple-array (unsigned-byte 32) (16)) *mp3-res-len* *mp3-out-ch* *mp3-out-rate* *mp3-out-samples*)
         (type (simple-array single-float (18432)) *mp3-prev*)              ; 16 * 2 * 576
         (type (simple-array single-float (32768)) *mp3-synth-v*)           ; 16 * 2 * 1024 ring FIFO
         (type (simple-array (unsigned-byte 32) (32)) *mp3-synth-off* *mp3-prev-nz*) ; 16 * 2 ring offsets & prev nz subbands
         (type (simple-array (signed-byte 16) (36864)) *mp3-pcm*)           ; 16 * 2 * 1152 planar s16
         ;; Per-frame scratch (zero allocation)
         (type (simple-array (unsigned-byte 8) (8)) *mp3-scfsi*)
         (type (simple-array (unsigned-byte 16) (4)) *mp3-g-p23* *mp3-g-bigv* *mp3-g-sfc*)
         (type (simple-array (unsigned-byte 8) (4)) *mp3-g-gain* *mp3-g-wsw* *mp3-g-btype*
               *mp3-g-mixed* *mp3-g-r0* *mp3-g-r1* *mp3-g-preflag* *mp3-g-sfscale* *mp3-g-c1tab*)
         (type (simple-array (unsigned-byte 8) (12)) *mp3-g-tabsel* *mp3-g-sbgain*)
         (type (simple-array (unsigned-byte 8) (80)) *mp3-sf-long* *mp3-sf-short*)  ; 2 ch * 40
         (type (simple-array single-float (1152)) *mp3-xr*)                         ; 2 ch * 576
         (type (simple-array single-float (576)) *mp3-reord*)
         (type (simple-array single-float (36)) *mp3-imdct-out*)
         (type (simple-array single-float (1024)) *mp3-dct-in* *mp3-dct-out*)       ; [sb*16+ss], [n*16+ss]
         (type (simple-array single-float (64)) *mp3-sb-tail* *mp3-band-gain*)      ; tail steps 16,17: [0..31], [32..63]
         (type (simple-array single-float (32)) *mp3-out32*)
         (type (simple-array (unsigned-byte 16) (24)) *mp3-sfb-end*)
         (type (simple-array (unsigned-byte 32) (2)) *mp3-rzero*)
         (type (simple-array (unsigned-byte 8) (4)) *mp3-lsf-slen* *mp3-lsf-nr*)
         (type u32 *mp3-bs-bit* *mp3-bs-end* *mp3-bs-base*))

(defparameter *mp3-res-buf*     (make-array 65536 :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-side-buf*    (make-array 64    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-res-len*     (make-array 16    :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *mp3-out-ch*      (make-array 16    :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *mp3-out-rate*    (make-array 16    :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *mp3-out-samples* (make-array 16    :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *mp3-prev*        (make-array 18432 :element-type 'single-float       :initial-element 0.0))
(defparameter *mp3-synth-v*     (make-array 32768 :element-type 'single-float       :initial-element 0.0))
(defparameter *mp3-synth-off*   (make-array 32    :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *mp3-prev-nz*     (make-array 32    :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *mp3-pcm*         (make-array 36864 :element-type '(signed-byte 16)   :initial-element 0))

(defparameter *mp3-scfsi*     (make-array 8    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-g-p23*     (make-array 4    :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *mp3-g-bigv*    (make-array 4    :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *mp3-g-sfc*     (make-array 4    :element-type '(unsigned-byte 16) :initial-element 0))
(defparameter *mp3-g-gain*    (make-array 4    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-g-wsw*     (make-array 4    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-g-btype*   (make-array 4    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-g-mixed*   (make-array 4    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-g-r0*      (make-array 4    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-g-r1*      (make-array 4    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-g-preflag* (make-array 4    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-g-sfscale* (make-array 4    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-g-c1tab*   (make-array 4    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-g-tabsel*  (make-array 12   :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-g-sbgain*  (make-array 12   :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-sf-long*   (make-array 80   :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-sf-short*  (make-array 80   :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-xr*        (make-array 1152 :element-type 'single-float       :initial-element 0.0))
(defparameter *mp3-reord*     (make-array 576  :element-type 'single-float       :initial-element 0.0))
(defparameter *mp3-imdct-out* (make-array 36   :element-type 'single-float       :initial-element 0.0))
(defparameter *mp3-dct-in*    (make-array 1024 :element-type 'single-float       :initial-element 0.0))
(defparameter *mp3-dct-out*   (make-array 1024 :element-type 'single-float       :initial-element 0.0))
(defparameter *mp3-sb-tail*   (make-array 64   :element-type 'single-float       :initial-element 0.0))
(defparameter *mp3-out32*     (make-array 32   :element-type 'single-float       :initial-element 0.0))
(defparameter *mp3-band-gain* (make-array 64   :element-type 'single-float       :initial-element 0.0))
(defparameter *mp3-sfb-end*   (make-array 24   :element-type '(unsigned-byte 16) :initial-element 576))
(defparameter *mp3-rzero*     (make-array 2    :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *mp3-lsf-slen*  (make-array 4    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-lsf-nr*    (make-array 4    :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-bs-bit*  0)
(defparameter *mp3-bs-end*  0)
(defparameter *mp3-bs-base* 0)

(defun mp3-reset (h)
  "Reset persistent MP3 stream state (bit reservoir, IMDCT overlap, synthesis FIFO) for stream H."
  (declare (type u32 h))
  (when (< h +mp3-max-streams+)
    (setf (aref *mp3-res-len* h) 0
          (aref *mp3-out-ch* h) 0
          (aref *mp3-out-rate* h) 0
          (aref *mp3-out-samples* h) 0
          (aref *mp3-synth-off* (* h 2)) 0
          (aref *mp3-synth-off* (+ (* h 2) 1)) 0
          (aref *mp3-prev-nz* (* h 2)) 0
          (aref *mp3-prev-nz* (+ (* h 2) 1)) 0)
    (let ((pbase (* h 1152)) (vbase (* h 2048)))
      (declare (type u32 pbase vbase))
      (dotimes (i 1152) (setf (aref *mp3-prev* (+ pbase i)) 0.0))
      (dotimes (i 2048) (setf (aref *mp3-synth-v* (+ vbase i)) 0.0))))
  nil)

(declaim (inline mp3-bs-peek32 mp3-bs-get mp3-side-get mp3-f32-to-s16 mp3-huff-decode-pair))

(defun mp3-bs-peek32 (buf)
  "Branchless 32-bit MSB-first peek from zero-padded 65536-byte reservoir BUF."
  (declare (type (simple-array (unsigned-byte 8) (65536)) buf))
  (let* ((bi (+ *mp3-bs-base* (ash *mp3-bs-bit* -3)))
         (bo (logand *mp3-bs-bit* 7))
         (b0 (aref buf (logand bi #xFFFF)))
         (b1 (aref buf (logand (+ bi 1) #xFFFF)))
         (b2 (aref buf (logand (+ bi 2) #xFFFF)))
         (b3 (aref buf (logand (+ bi 3) #xFFFF)))
         (b4 (aref buf (logand (+ bi 4) #xFFFF)))
         (w32 (logior (ash b0 24) (ash b1 16) (ash b2 8) b3)))
    (declare (type u32 bi bo b0 b1 b2 b3 b4 w32))
    (if (= bo 0)
        w32
        (the u32 (logior (wrap 32 (ash w32 bo)) (ash b4 (- (the s32 bo) 8)))))))

(defun mp3-bs-get (buf n)
  (declare (type (simple-array (unsigned-byte 8) (65536)) buf) (type u32 n))
  (if (= n 0)
      0
      (let ((v (the u32 (ash (mp3-bs-peek32 buf) (- (the s32 n) 32)))))
        (declare (type u32 v))
        (setq *mp3-bs-bit* (+ *mp3-bs-bit* n))
        v)))

(defun mp3-side-get (n)
  "Read N bits (1..16) from zero-padded 64-byte *MP3-SIDE-BUF*."
  (declare (type u32 n))
  (let* ((bi (ash *mp3-bs-bit* -3))
         (bo (logand *mp3-bs-bit* 7))
         (b0 (aref *mp3-side-buf* (logand bi 63)))
         (b1 (aref *mp3-side-buf* (logand (+ bi 1) 63)))
         (b2 (aref *mp3-side-buf* (logand (+ bi 2) 63)))
         (b3 (aref *mp3-side-buf* (logand (+ bi 3) 63)))
         (w32 (logior (ash b0 24) (ash b1 16) (ash b2 8) b3))
         (sh (wrap 32 (ash w32 bo))))
    (declare (type u32 bi bo b0 b1 b2 b3 w32 sh))
    (setq *mp3-bs-bit* (+ *mp3-bs-bit* n))
    (the u32 (ash sh (- (the s32 n) 32)))))

(defun mp3-f32-to-s16 (s)
  "Branchless IEEE-754 magic-bias round-to-nearest-even + s16 clamp (auto-vectorizable)."
  (declare (type single-float s))
  (let ((c (cond ((>= s 32767.0) 32767.0)
                 ((<= s -32768.0) -32768.0)
                 (t s))))
    (declare (type single-float c))
    (the s32 (sext 16 (wrap 16 (- (the s32 (f32-bits (+ c 12582912.0))) #x4B400000))))))

(defun mp3-huff-decode-pair (buf tnum)
  "Decode one big-value Huffman pair (x, y) from ISO table TNUM (0..31); returns (x << 4) | y."
  (declare (type (simple-array (unsigned-byte 8) (65536)) buf) (type u32 tnum))
  (let ((tab (aref *mp3-huff-map* (* tnum 2))))
    (declare (type u32 tab))
    (when (= tab 0) (return-from mp3-huff-decode-pair 0))
    (let* ((ti (- tab 1))
           (w32 (mp3-bs-peek32 buf))
           (top9 (ash w32 -23))
           (ent (aref *mp3-huff-fast* (+ (* ti 512) top9))))
      (declare (type u32 ti w32 top9 ent))
      (when (= (logand ent #x8000) 0)
        (setq *mp3-bs-bit* (+ *mp3-bs-bit* (ash ent -8)))
        (return-from mp3-huff-decode-pair (logand ent #xFF)))
      (let ((idx (logand ent #x7FFF)))
        (declare (type u32 idx))
        (loop while (< idx 1378) do
          (let* ((l (aref *mp3-huff-lens* idx))
                 (code (aref *mp3-huff-codes* idx))
                 (mask (wrap 32 (ash #xFFFFFFFF (- 32 l)))))
            (declare (type u32 l code mask))
            (when (= (logand w32 mask) code)
              (setq *mp3-bs-bit* (+ *mp3-bs-bit* l))
              (return-from mp3-huff-decode-pair (aref *mp3-huff-syms* idx))))
          (setq idx (+ idx 1)))
        0))))

(defun mp3-decode-scalefactors-m1 (buf gr ch gidx)
  "Decode MPEG-1 scalefactors for granule GR, channel CH into *mp3-sf-long* / *mp3-sf-short*."
  (declare (type (simple-array (unsigned-byte 8) (65536)) buf) (type u32 gr ch gidx))
  (let* ((sfc (aref *mp3-g-sfc* gidx))
         (slen1 (aref *mp3-slen12* sfc))
         (slen2 (aref *mp3-slen12* (+ 16 sfc)))
         (wsw (aref *mp3-g-wsw* gidx))
         (btype (aref *mp3-g-btype* gidx))
         (mixed (aref *mp3-g-mixed* gidx))
         (lbase (* ch 40))
         (sbase (* ch 40)))
    (declare (type u32 sfc slen1 slen2 wsw btype mixed lbase sbase))
    (if (and (/= wsw 0) (= btype 2))
        (progn
          (when (/= mixed 0)
            (dotimes (sfb 8) (setf (aref *mp3-sf-long* (+ lbase sfb)) (mp3-bs-get buf slen1)))
            (loop for sfb from 3 below 6 do
              (dotimes (w 3) (setf (aref *mp3-sf-short* (+ sbase (* sfb 3) w)) (mp3-bs-get buf slen1))))
            (loop for sfb from 6 below 12 do
              (dotimes (w 3) (setf (aref *mp3-sf-short* (+ sbase (* sfb 3) w)) (mp3-bs-get buf slen2)))))
          (when (= mixed 0)
            (dotimes (sfb 6)
              (dotimes (w 3) (setf (aref *mp3-sf-short* (+ sbase (* sfb 3) w)) (mp3-bs-get buf slen1))))
            (loop for sfb from 6 below 12 do
              (dotimes (w 3) (setf (aref *mp3-sf-short* (+ sbase (* sfb 3) w)) (mp3-bs-get buf slen2)))))
          (dotimes (w 3) (setf (aref *mp3-sf-short* (+ sbase 36 w)) 0)))
        (let ((scbase (* ch 4)))
          (declare (type u32 scbase))
          (when (or (= gr 0) (= (aref *mp3-scfsi* scbase) 0))
            (dotimes (sfb 6) (setf (aref *mp3-sf-long* (+ lbase sfb)) (mp3-bs-get buf slen1))))
          (when (or (= gr 0) (= (aref *mp3-scfsi* (+ scbase 1)) 0))
            (loop for sfb from 6 below 11 do (setf (aref *mp3-sf-long* (+ lbase sfb)) (mp3-bs-get buf slen1))))
          (when (or (= gr 0) (= (aref *mp3-scfsi* (+ scbase 2)) 0))
            (loop for sfb from 11 below 16 do (setf (aref *mp3-sf-long* (+ lbase sfb)) (mp3-bs-get buf slen2))))
          (when (or (= gr 0) (= (aref *mp3-scfsi* (+ scbase 3)) 0))
            (loop for sfb from 16 below 21 do (setf (aref *mp3-sf-long* (+ lbase sfb)) (mp3-bs-get buf slen2))))
          (setf (aref *mp3-sf-long* (+ lbase 21)) 0))))
  nil)

(defun mp3-decode-scalefactors-lsf (buf ch gidx is-ch)
  "Decode MPEG-2 / MPEG-2.5 LSF scalefactors for channel CH."
  (declare (type (simple-array (unsigned-byte 8) (65536)) buf) (type u32 ch gidx is-ch))
  (let* ((sfc (aref *mp3-g-sfc* gidx))
         (wsw (aref *mp3-g-wsw* gidx))
         (btype (aref *mp3-g-btype* gidx))
         (mixed (aref *mp3-g-mixed* gidx))
         (short-p (and (/= wsw 0) (= btype 2)))
         (bidx (cond ((not short-p) 0) ((= mixed 0) 1) (t 2)))
         (tidx 0)
         (lbase (* ch 40))
         (sbase (* ch 40)))
    (declare (type u32 sfc wsw btype mixed bidx tidx lbase sbase))
    (setf (aref *mp3-g-preflag* gidx) 0)
    (if (= is-ch 0)
        (cond
          ((< sfc 400)
           (setf (aref *mp3-lsf-slen* 0) (ash (truncate sfc 16) -2)
                 (aref *mp3-lsf-slen* 1) (logand (truncate sfc 16) 3)
                 (aref *mp3-lsf-slen* 2) (truncate (mod sfc 16) 4)
                 (aref *mp3-lsf-slen* 3) (mod sfc 4))
           (setq tidx 0))
          ((< sfc 500)
           (let ((v (- sfc 400)))
             (declare (type u32 v))
             (setf (aref *mp3-lsf-slen* 0) (truncate v 20)
                   (aref *mp3-lsf-slen* 1) (truncate (mod v 20) 4)
                   (aref *mp3-lsf-slen* 2) (mod v 4)
                   (aref *mp3-lsf-slen* 3) 0)
             (setq tidx 1)))
          (t
           (let ((v (- sfc 500)))
             (declare (type u32 v))
             (setf (aref *mp3-lsf-slen* 0) (truncate v 3)
                   (aref *mp3-lsf-slen* 1) (mod v 3)
                   (aref *mp3-lsf-slen* 2) 0
                   (aref *mp3-lsf-slen* 3) 0)
             (setf (aref *mp3-g-preflag* gidx) 1)
             (setq tidx 2))))
        (let ((v (ash sfc -1)))
          (declare (type u32 v))
          (cond
            ((< v 180)
             (setf (aref *mp3-lsf-slen* 0) (truncate v 36)
                   (aref *mp3-lsf-slen* 1) (truncate (mod v 36) 6)
                   (aref *mp3-lsf-slen* 2) (mod v 6)
                   (aref *mp3-lsf-slen* 3) 0)
             (setq tidx 3))
            ((< v 244)
             (let ((u (- v 180)))
               (declare (type u32 u))
               (setf (aref *mp3-lsf-slen* 0) (ash u -4)
                     (aref *mp3-lsf-slen* 1) (logand (ash u -2) 3)
                     (aref *mp3-lsf-slen* 2) (logand u 3)
                     (aref *mp3-lsf-slen* 3) 0)
               (setq tidx 4)))
            (t
             (let ((u (- v 244)))
               (declare (type u32 u))
               (setf (aref *mp3-lsf-slen* 0) (truncate u 3)
                     (aref *mp3-lsf-slen* 1) (mod u 3)
                     (aref *mp3-lsf-slen* 2) 0
                     (aref *mp3-lsf-slen* 3) 0)
               (setq tidx 5))))))
    (let ((nbase (+ (* tidx 12) (* bidx 4))))
      (declare (type u32 nbase))
      (dotimes (i 4) (setf (aref *mp3-lsf-nr* i) (aref *mp3-lsf-nsf* (+ nbase i)))))
    (let ((k 0))
      (declare (type u32 k))
      (dotimes (part 4)
        (let ((nb (aref *mp3-lsf-slen* part))
              (cnt (aref *mp3-lsf-nr* part)))
          (declare (type u32 nb cnt))
          (dotimes (j cnt)
            (let ((val (mp3-bs-get buf nb)))
              (declare (type u32 val))
              (cond
                ((not short-p)
                 (when (< k 22) (setf (aref *mp3-sf-long* (+ lbase k)) val)))
                ((= mixed 0)
                 (when (< k 39) (setf (aref *mp3-sf-short* (+ sbase k)) val)))
                ((< k 6)
                 (setf (aref *mp3-sf-long* (+ lbase k)) val))
                (t
                 (let ((sk (+ 9 (- k 6))))
                   (declare (type u32 sk))
                   (when (< sk 39) (setf (aref *mp3-sf-short* (+ sbase sk)) val))))))
            (setq k (+ k 1)))))
      (setf (aref *mp3-sf-long* (+ lbase 21)) 0)
      (dotimes (w 3) (setf (aref *mp3-sf-short* (+ sbase 36 w)) 0))))
  nil)

(defun mp3-decode-huffman (buf ch gidx sr-idx p23-end)
  "Decode Huffman big-values and count1 quads, requantizing directly into float *mp3-xr*[ch*576..+575]
   using a 64-bit local register bit-cache, hoisted region tables, and precomputed per-band gains."
  (declare (type (simple-array (unsigned-byte 8) (65536)) buf)
           (type u32 ch gidx sr-idx p23-end))
  (let* ((xbase (* ch 576))
         (lbase (* ch 40))
         (sbase (* ch 40))
         (bigv (* (aref *mp3-g-bigv* gidx) 2))
         (wsw (aref *mp3-g-wsw* gidx))
         (btype (aref *mp3-g-btype* gidx))
         (mixed (aref *mp3-g-mixed* gidx))
         (short-u (if (and (/= wsw 0) (= btype 2)) 1 0))
         (gain (the s32 (aref *mp3-g-gain* gidx)))
         (sf-sh (if (/= (aref *mp3-g-sfscale* gidx) 0) 2 1))
         (preflag (aref *mp3-g-preflag* gidx))
         (tbase (* gidx 3))
         (sfb-l-row (* sr-idx 22))
         (sfb-s-row (* sr-idx 13))
         (reg1 576) (reg2 576)
         (gbase (- gain 210)))
    (declare (type u32 xbase lbase sbase bigv wsw btype mixed short-u sf-sh preflag tbase sfb-l-row sfb-s-row reg1 reg2)
             (type s32 gain gbase))
    (when (> bigv 576) (setq bigv 576))
    ;; Precompute float scalefactor gains for all bands (long 0..21 -> [0..21], short 0..38 -> [22..60])
    (dotimes (sb 22)
      (let* ((sf (+ (aref *mp3-sf-long* (+ lbase sb))
                    (if (/= preflag 0) (aref *mp3-pretab* sb) 0)))
             (e (- gbase (the s32 (ash sf sf-sh)))))
        (declare (type u32 sf) (type s32 e))
        (setf (aref *mp3-band-gain* sb) (aref *mp3-pow2-gain* (logand (+ e 384) 511)))))
    (when (/= short-u 0)
      (dotimes (sb 13)
        (dotimes (w 3)
          (let* ((sf (aref *mp3-sf-short* (+ sbase (* sb 3) w)))
                 (sbg (aref *mp3-g-sbgain* (+ tbase w)))
                 (e (- gbase (the s32 (ash sbg 3)) (the s32 (ash sf sf-sh)))))
            (declare (type u32 sf sbg) (type s32 e))
            (setf (aref *mp3-band-gain* (+ 22 (* sb 3) w))
                  (aref *mp3-pow2-gain* (logand (+ e 384) 511)))))))
    ;; Compute region1/region2 boundaries and cumulative long-band ends
    (if (/= short-u 0)
        (setq reg1 (if (= mixed 0) 36
                       (+ (aref *mp3-sfb-long* sfb-l-row) (aref *mp3-sfb-long* (+ sfb-l-row 1))
                          (aref *mp3-sfb-long* (+ sfb-l-row 2)) (aref *mp3-sfb-long* (+ sfb-l-row 3))
                          (aref *mp3-sfb-long* (+ sfb-l-row 4)) (aref *mp3-sfb-long* (+ sfb-l-row 5))
                          (aref *mp3-sfb-long* (+ sfb-l-row 6)) (aref *mp3-sfb-long* (+ sfb-l-row 7))))
              reg2 576)
        (let ((r0 (+ (aref *mp3-g-r0* gidx) 1))
              (r1 (+ (aref *mp3-g-r1* gidx) 1))
              (acc 0))
          (declare (type u32 r0 r1 acc))
          (dotimes (b 22)
            (when (= b r0) (setq reg1 acc))
            (when (= b (+ r0 r1)) (setq reg2 acc))
            (setq acc (+ acc (aref *mp3-sfb-long* (+ sfb-l-row b))))
            (setf (aref *mp3-sfb-end* b) acc))
          (setf (aref *mp3-sfb-end* 22) 576)
          (when (> r0 21) (setq reg1 576))
          (when (> (+ r0 r1) 21) (setq reg2 576))))
    ;; Zero output spectrum
    (dotimes (k 576) (setf (aref *mp3-xr* (+ xbase k)) 0.0))
    ;; Initialize 64-bit MSB-aligned local bit-cache
    (let* ((bs-base *mp3-bs-base*)
           (bpos (+ bs-base (ash *mp3-bs-bit* -3)))
           (bo (logand *mp3-bs-bit* 7))
           (w0 (logior (ash (aref buf (logand bpos #xFFFF)) 24)
                       (ash (aref buf (logand (+ bpos 1) #xFFFF)) 16)
                       (ash (aref buf (logand (+ bpos 2) #xFFFF)) 8)
                       (aref buf (logand (+ bpos 3) #xFFFF))))
           (bits (wrap 64 (ash (the u64 w0) (+ 32 bo))))
           (nbits (- 32 bo))
           (in-long (if (or (= short-u 0) (/= mixed 0)) 1 0))
           (hi 0)
           (sfb 0)
           (win 0)
           (in-band 0)
           (band-len (if (/= in-long 0) (aref *mp3-sfb-long* sfb-l-row) (aref *mp3-sfb-short* sfb-s-row)))
           (cur-gain (aref *mp3-band-gain* (if (/= in-long 0) 0 22))))
      (declare (type u32 bs-base bpos bo w0 nbits in-long hi sfb win in-band band-len)
               (type u64 bits)
               (type single-float cur-gain))
      (setq bpos (+ bpos 4))
      ;; 1. Big-values pairs across the 3 regions (hoisted table/linbits per region)
      (dotimes (reg 3)
        (let* ((r-lim (cond ((= reg 0) (if (< reg1 bigv) reg1 bigv))
                            ((= reg 1) (if (< reg2 bigv) reg2 bigv))
                            (t bigv)))
               (tnum (aref *mp3-g-tabsel* (+ tbase reg)))
               (tab (aref *mp3-huff-map* (* tnum 2)))
               (linbits (aref *mp3-huff-map* (+ (* tnum 2) 1))))
          (declare (type u32 r-lim tnum tab linbits))
          (if (= tab 0)
              ;; Table 0: all zeros — just advance cursor & band state without reading bits
              (loop while (< hi r-lim) do
                (setq hi (+ hi 2) in-band (+ in-band 2))
                (loop while (>= in-band band-len) do
                  (setq in-band (- in-band band-len))
                  (if (/= in-long 0)
                      (progn
                        (setq sfb (+ sfb 1))
                        (if (and (/= short-u 0) (/= mixed 0) (= sfb 8))
                            (setq in-long 0 sfb 3 win 0
                                  band-len (aref *mp3-sfb-short* (+ sfb-s-row 3))
                                  cur-gain (aref *mp3-band-gain* (+ 22 9)))
                            (setq band-len (if (< sfb 22) (aref *mp3-sfb-long* (+ sfb-l-row sfb)) 576)
                                  cur-gain (aref *mp3-band-gain* (if (< sfb 22) sfb 21)))))
                      (progn
                        (setq win (+ win 1))
                        (when (= win 3) (setq win 0 sfb (+ sfb 1)))
                        (setq band-len (if (< sfb 13) (aref *mp3-sfb-short* (+ sfb-s-row sfb)) 576)
                              cur-gain (aref *mp3-band-gain* (+ 22 (* (if (< sfb 13) sfb 12) 3) win)))))))
              (let ((fbase (* (- tab 1) 512)))
                (declare (type u32 fbase))
                (if (= short-u 0)
                    ;; Fast long-block loop: single cumulative sfb-end check, zero short/mixed branches
                    (let ((sfb-end (aref *mp3-sfb-end* sfb)))
                      (declare (type u32 sfb-end))
                      (loop while (< hi r-lim) do
                        (when (<= nbits 32)
                          (let ((w (logior (ash (aref buf (logand bpos #xFFFF)) 24)
                                           (ash (aref buf (logand (+ bpos 1) #xFFFF)) 16)
                                           (ash (aref buf (logand (+ bpos 2) #xFFFF)) 8)
                                           (aref buf (logand (+ bpos 3) #xFFFF)))))
                            (declare (type u32 w))
                            (setq bits (logior bits (wrap 64 (ash (the u64 w) (- 32 nbits))))
                                  nbits (+ nbits 32)
                                  bpos (wrap 32 (+ bpos 4)))))
                        (let* ((top9 (the u32 (ash bits -55)))
                               (ent (aref *mp3-huff-fast* (+ fbase top9)))
                               (xy 0))
                          (declare (type u32 top9 ent xy))
                          (if (= (logand ent #x8000) 0)
                              (let ((l (ash ent -8)))
                                (declare (type u32 l))
                                (setq bits (wrap 64 (ash bits l))
                                      nbits (- nbits l)
                                      xy (logand ent #xFF)))
                              (let ((w32 (the u32 (ash bits -32)))
                                    (idx (logand ent #x7FFF)))
                                (declare (type u32 w32 idx))
                                (loop while (< idx 1378) do
                                  (let* ((l (aref *mp3-huff-lens* idx))
                                         (code (aref *mp3-huff-codes* idx))
                                         (mask (wrap 32 (ash #xFFFFFFFF (- 32 l)))))
                                    (declare (type u32 l code mask))
                                    (when (= (logand w32 mask) code)
                                      (setq bits (wrap 64 (ash bits l))
                                            nbits (- nbits l)
                                            xy (aref *mp3-huff-syms* idx))
                                      (return)))
                                  (setq idx (+ idx 1)))))
                          (when (<= nbits 32)
                            (let ((w (logior (ash (aref buf (logand bpos #xFFFF)) 24)
                                             (ash (aref buf (logand (+ bpos 1) #xFFFF)) 16)
                                             (ash (aref buf (logand (+ bpos 2) #xFFFF)) 8)
                                             (aref buf (logand (+ bpos 3) #xFFFF)))))
                              (declare (type u32 w))
                              (setq bits (logior bits (wrap 64 (ash (the u64 w) (- 32 nbits))))
                                    nbits (+ nbits 32)
                                    bpos (wrap 32 (+ bpos 4)))))
                          (let ((x (ash xy -4))
                                (y (logand xy #xF)))
                            (declare (type u32 x y))
                            (when (and (= x 15) (> linbits 0))
                              (setq x (+ x (the u32 (ash bits (- (the s32 linbits) 64))))
                                    bits (wrap 64 (ash bits linbits))
                                    nbits (- nbits linbits)))
                            (when (/= x 0)
                              (let ((sx (the u32 (ash bits -63)))
                                    (v (* (aref *mp3-pow43* (if (> x 8206) 8206 x)) cur-gain)))
                                (declare (type u32 sx) (type single-float v))
                                (setq bits (wrap 64 (ash bits 1))
                                      nbits (- nbits 1))
                                (setf (aref *mp3-xr* (+ xbase hi)) (if (/= sx 0) (- v) v))))
                            (setq hi (+ hi 1))
                            (when (>= hi sfb-end)
                              (setq sfb (+ sfb 1)
                                    sfb-end (aref *mp3-sfb-end* (if (< sfb 22) sfb 22))
                                    cur-gain (aref *mp3-band-gain* (if (< sfb 22) sfb 21))))
                            (when (and (= y 15) (> linbits 0))
                              (setq y (+ y (the u32 (ash bits (- (the s32 linbits) 64))))
                                    bits (wrap 64 (ash bits linbits))
                                    nbits (- nbits linbits)))
                            (when (/= y 0)
                              (let ((sy (the u32 (ash bits -63)))
                                    (v (* (aref *mp3-pow43* (if (> y 8206) 8206 y)) cur-gain)))
                                (declare (type u32 sy) (type single-float v))
                                (setq bits (wrap 64 (ash bits 1))
                                      nbits (- nbits 1))
                                (when (< hi 576)
                                  (setf (aref *mp3-xr* (+ xbase hi)) (if (/= sy 0) (- v) v)))))
                            (when (< hi 576)
                              (setq hi (+ hi 1))
                              (when (>= hi sfb-end)
                                (setq sfb (+ sfb 1)
                                      sfb-end (aref *mp3-sfb-end* (if (< sfb 22) sfb 22))
                                      cur-gain (aref *mp3-band-gain* (if (< sfb 22) sfb 21))))))))
                      (setq band-len (- sfb-end hi) in-band 0))
                    (loop while (< hi r-lim) do
                      ;; Ensure >= 33 bits in cache for Huffman symbol (<= 19b)
                      (when (<= nbits 32)
                        (let ((w (logior (ash (aref buf (logand bpos #xFFFF)) 24)
                                         (ash (aref buf (logand (+ bpos 1) #xFFFF)) 16)
                                         (ash (aref buf (logand (+ bpos 2) #xFFFF)) 8)
                                         (aref buf (logand (+ bpos 3) #xFFFF)))))
                          (declare (type u32 w))
                          (setq bits (logior bits (wrap 64 (ash (the u64 w) (- 32 nbits))))
                                nbits (+ nbits 32)
                                bpos (+ bpos 4))))
                      (let* ((top9 (the u32 (ash bits -55)))
                             (ent (aref *mp3-huff-fast* (+ fbase top9)))
                             (xy 0))
                        (declare (type u32 top9 ent xy))
                        (if (= (logand ent #x8000) 0)
                            (let ((l (ash ent -8)))
                              (declare (type u32 l))
                              (setq bits (wrap 64 (ash bits l))
                                    nbits (- nbits l)
                                    xy (logand ent #xFF)))
                            (let ((w32 (the u32 (ash bits -32)))
                                  (idx (logand ent #x7FFF)))
                              (declare (type u32 w32 idx))
                              (loop while (< idx 1378) do
                                (let* ((l (aref *mp3-huff-lens* idx))
                                       (code (aref *mp3-huff-codes* idx))
                                       (mask (wrap 32 (ash #xFFFFFFFF (- 32 l)))))
                                  (declare (type u32 l code mask))
                                  (when (= (logand w32 mask) code)
                                    (setq bits (wrap 64 (ash bits l))
                                          nbits (- nbits l)
                                          xy (aref *mp3-huff-syms* idx))
                                    (return)))
                                (setq idx (+ idx 1)))))
                        (when (<= nbits 32)
                          (let ((w (logior (ash (aref buf (logand bpos #xFFFF)) 24)
                                           (ash (aref buf (logand (+ bpos 1) #xFFFF)) 16)
                                           (ash (aref buf (logand (+ bpos 2) #xFFFF)) 8)
                                           (aref buf (logand (+ bpos 3) #xFFFF)))))
                            (declare (type u32 w))
                            (setq bits (logior bits (wrap 64 (ash (the u64 w) (- 32 nbits))))
                                  nbits (+ nbits 32)
                                  bpos (wrap 32 (+ bpos 4)))))
                        (let ((x (ash xy -4))
                              (y (logand xy #xF))
                              (sx 0) (sy 0))
                          (declare (type u32 x y sx sy))
                          (when (and (= x 15) (> linbits 0))
                            (setq x (+ x (the u32 (ash bits (- (the s32 linbits) 64))))
                                  bits (wrap 64 (ash bits linbits))
                                  nbits (- nbits linbits)))
                          (when (/= x 0)
                            (setq sx (the u32 (ash bits -63))
                                  bits (wrap 64 (ash bits 1))
                                  nbits (- nbits 1))
                            (let ((v (* (aref *mp3-pow43* (if (> x 8206) 8206 x)) cur-gain)))
                              (declare (type single-float v))
                              (setf (aref *mp3-xr* (+ xbase hi)) (if (/= sx 0) (- v) v))))
                          (setq hi (+ hi 1) in-band (+ in-band 1))
                          (when (>= in-band band-len)
                            (setq in-band 0)
                            (if (/= in-long 0)
                                (progn
                                  (setq sfb (+ sfb 1))
                                  (if (and (/= short-u 0) (/= mixed 0) (= sfb 8))
                                      (setq in-long 0 sfb 3 win 0
                                            band-len (aref *mp3-sfb-short* (+ sfb-s-row 3))
                                            cur-gain (aref *mp3-band-gain* (+ 22 9)))
                                      (setq band-len (if (< sfb 22) (aref *mp3-sfb-long* (+ sfb-l-row sfb)) 576)
                                            cur-gain (aref *mp3-band-gain* (if (< sfb 22) sfb 21)))))
                                (progn
                                  (setq win (+ win 1))
                                  (when (= win 3) (setq win 0 sfb (+ sfb 1)))
                                  (setq band-len (if (< sfb 13) (aref *mp3-sfb-short* (+ sfb-s-row sfb)) 576)
                                        cur-gain (aref *mp3-band-gain* (+ 22 (* (if (< sfb 13) sfb 12) 3) win))))))
                          (when (and (= y 15) (> linbits 0))
                            (setq y (+ y (the u32 (ash bits (- (the s32 linbits) 64))))
                                  bits (wrap 64 (ash bits linbits))
                                  nbits (- nbits linbits)))
                          (when (/= y 0)
                            (setq sy (the u32 (ash bits -63))
                                  bits (wrap 64 (ash bits 1))
                                  nbits (- nbits 1))
                            (when (< hi 576)
                              (let ((v (* (aref *mp3-pow43* (if (> y 8206) 8206 y)) cur-gain)))
                                (declare (type single-float v))
                                (setf (aref *mp3-xr* (+ xbase hi)) (if (/= sy 0) (- v) v)))))
                          (when (< hi 576)
                            (setq hi (+ hi 1) in-band (+ in-band 1))
                            (when (>= in-band band-len)
                              (setq in-band 0)
                              (if (/= in-long 0)
                                  (progn
                                    (setq sfb (+ sfb 1))
                                    (if (and (/= short-u 0) (/= mixed 0) (= sfb 8))
                                        (setq in-long 0 sfb 3 win 0
                                              band-len (aref *mp3-sfb-short* (+ sfb-s-row 3))
                                              cur-gain (aref *mp3-band-gain* (+ 22 9)))
                                        (setq band-len (if (< sfb 22) (aref *mp3-sfb-long* (+ sfb-l-row sfb)) 576)
                                              cur-gain (aref *mp3-band-gain* (if (< sfb 22) sfb 21)))))
                                  (progn
                                    (setq win (+ win 1))
                                    (when (= win 3) (setq win 0 sfb (+ sfb 1)))
                                    (setq band-len (if (< sfb 13) (aref *mp3-sfb-short* (+ sfb-s-row sfb)) 576)
                                          cur-gain (aref *mp3-band-gain* (+ 22 (* (if (< sfb 13) sfb 12) 3) win)))))))))))))))
      ;; 2. Count1 quads (using same 64-bit register bit-cache!)
      (let ((c1tab (aref *mp3-g-c1tab* gidx)))
        (declare (type u32 c1tab))
        (if (= short-u 0)
            (let ((sfb-end (aref *mp3-sfb-end* (if (< sfb 22) sfb 22)))
                  (bits-left (- (the s32 p23-end) (the s32 (- (ash (- bpos bs-base) 3) nbits)))))
              (declare (type u32 sfb-end) (type s32 bits-left))
              (loop while (and (> bits-left 0) (<= (+ hi 4) 576)) do
                (when (<= nbits 32)
                  (let ((w (logior (ash (aref buf (logand bpos #xFFFF)) 24)
                                   (ash (aref buf (logand (+ bpos 1) #xFFFF)) 16)
                                   (ash (aref buf (logand (+ bpos 2) #xFFFF)) 8)
                                   (aref buf (logand (+ bpos 3) #xFFFF)))))
                    (declare (type u32 w))
                    (setq bits (logior bits (wrap 64 (ash (the u64 w) (- 32 nbits))))
                          nbits (+ nbits 32)
                          bpos (wrap 32 (+ bpos 4)))))
                (let ((q 0) (used 4))
                  (declare (type u32 q used))
                  (if (= c1tab 0)
                      (let* ((top6 (the u32 (ash bits -58)))
                             (ent (aref *mp3-quad-a* top6))
                             (l (ash ent -8)))
                        (declare (type u32 top6 ent l))
                        (setq bits (wrap 64 (ash bits l))
                              nbits (- nbits l)
                              used l
                              q (logand ent #xF)))
                      (setq q (logxor (the u32 (ash bits -60)) #xF)
                            bits (wrap 64 (ash bits 4))
                            nbits (- nbits 4)))
                  (when (/= (logand q 8) 0)
                    (let ((sn (the u32 (ash bits -63))))
                      (declare (type u32 sn))
                      (setq bits (wrap 64 (ash bits 1)) nbits (- nbits 1) used (+ used 1))
                      (setf (aref *mp3-xr* (+ xbase hi)) (if (/= sn 0) (- cur-gain) cur-gain))))
                  (setq hi (+ hi 1))
                  (when (>= hi sfb-end)
                    (setq sfb (+ sfb 1) sfb-end (aref *mp3-sfb-end* (if (< sfb 22) sfb 22))
                          cur-gain (aref *mp3-band-gain* (if (< sfb 22) sfb 21))))
                  (when (/= (logand q 4) 0)
                    (let ((sn (the u32 (ash bits -63))))
                      (declare (type u32 sn))
                      (setq bits (wrap 64 (ash bits 1)) nbits (- nbits 1) used (+ used 1))
                      (setf (aref *mp3-xr* (+ xbase hi)) (if (/= sn 0) (- cur-gain) cur-gain))))
                  (setq hi (+ hi 1))
                  (when (>= hi sfb-end)
                    (setq sfb (+ sfb 1) sfb-end (aref *mp3-sfb-end* (if (< sfb 22) sfb 22))
                          cur-gain (aref *mp3-band-gain* (if (< sfb 22) sfb 21))))
                  (when (/= (logand q 2) 0)
                    (let ((sn (the u32 (ash bits -63))))
                      (declare (type u32 sn))
                      (setq bits (wrap 64 (ash bits 1)) nbits (- nbits 1) used (+ used 1))
                      (setf (aref *mp3-xr* (+ xbase hi)) (if (/= sn 0) (- cur-gain) cur-gain))))
                  (setq hi (+ hi 1))
                  (when (>= hi sfb-end)
                    (setq sfb (+ sfb 1) sfb-end (aref *mp3-sfb-end* (if (< sfb 22) sfb 22))
                          cur-gain (aref *mp3-band-gain* (if (< sfb 22) sfb 21))))
                  (when (/= (logand q 1) 0)
                    (let ((sn (the u32 (ash bits -63))))
                      (declare (type u32 sn))
                      (setq bits (wrap 64 (ash bits 1)) nbits (- nbits 1) used (+ used 1))
                      (setf (aref *mp3-xr* (+ xbase hi)) (if (/= sn 0) (- cur-gain) cur-gain))))
                  (setq hi (+ hi 1))
                  (when (>= hi sfb-end)
                    (setq sfb (+ sfb 1) sfb-end (aref *mp3-sfb-end* (if (< sfb 22) sfb 22))
                          cur-gain (aref *mp3-band-gain* (if (< sfb 22) sfb 21))))
                  (setq bits-left (- bits-left (the s32 used))))))
            (loop while (and (< (- (ash (- bpos bs-base) 3) nbits) p23-end) (<= (+ hi 4) 576)) do
              (when (<= nbits 32)
                (let ((w (logior (ash (aref buf (logand bpos #xFFFF)) 24)
                                 (ash (aref buf (logand (+ bpos 1) #xFFFF)) 16)
                                 (ash (aref buf (logand (+ bpos 2) #xFFFF)) 8)
                                 (aref buf (logand (+ bpos 3) #xFFFF)))))
                  (declare (type u32 w))
                  (setq bits (logior bits (wrap 64 (ash (the u64 w) (- 32 nbits))))
                        nbits (+ nbits 32)
                        bpos (wrap 32 (+ bpos 4)))))
              (let ((q 0))
                (declare (type u32 q))
                (if (= c1tab 0)
                    (let* ((top6 (the u32 (ash bits -58)))
                           (ent (aref *mp3-quad-a* top6))
                           (l (ash ent -8)))
                      (declare (type u32 top6 ent l))
                      (setq bits (wrap 64 (ash bits l))
                            nbits (- nbits l)
                            q (logand ent #xF)))
                    (progn
                      (setq q (logxor (the u32 (ash bits -60)) #xF)
                            bits (wrap 64 (ash bits 4))
                            nbits (- nbits 4))))
                (dotimes (qi 4)
                  (let ((bit (logand (ash q (- qi 3)) 1)))
                    (declare (type u32 bit))
                    (when (/= bit 0)
                      (let ((sn (the u32 (ash bits -63))))
                        (declare (type u32 sn))
                        (setq bits (wrap 64 (ash bits 1))
                              nbits (- nbits 1))
                        (setf (aref *mp3-xr* (+ xbase hi)) (if (/= sn 0) (- cur-gain) cur-gain))))
                    (setq hi (+ hi 1) in-band (+ in-band 1))
                    (when (>= in-band band-len)
                      (setq in-band 0)
                      (if (/= in-long 0)
                          (progn
                            (setq sfb (+ sfb 1))
                            (if (and (/= short-u 0) (/= mixed 0) (= sfb 8))
                                (setq in-long 0 sfb 3 win 0
                                      band-len (aref *mp3-sfb-short* (+ sfb-s-row 3))
                                      cur-gain (aref *mp3-band-gain* (+ 22 9)))
                                (setq band-len (if (< sfb 22) (aref *mp3-sfb-long* (+ sfb-l-row sfb)) 576)
                                      cur-gain (aref *mp3-band-gain* (if (< sfb 22) sfb 21)))))
                          (progn
                            (setq win (+ win 1))
                            (when (= win 3) (setq win 0 sfb (+ sfb 1)))
                            (setq band-len (if (< sfb 13) (aref *mp3-sfb-short* (+ sfb-s-row sfb)) 576)
                                  cur-gain (aref *mp3-band-gain* (+ 22 (* (if (< sfb 13) sfb 12) 3) win))))))))))))
      (setf (aref *mp3-rzero* ch) hi))
    ;; Advance cleanly to exact part2_3_end boundary
    (setq *mp3-bs-bit* p23-end))
  nil)

(defun mp3-reorder (ch gidx sr-idx)
  "Reorder short-block spectral lines into subband order (ISO 11172-3 2.4.3.4)."
  (declare (type u32 ch gidx sr-idx))
  (when (or (= (aref *mp3-g-wsw* gidx) 0) (/= (aref *mp3-g-btype* gidx) 2))
    (return-from mp3-reorder nil))
  (let* ((xbase (* ch 576))
         (mixed (aref *mp3-g-mixed* gidx))
         (sfb-s-row (* sr-idx 13))
         (start-sfb (if (/= mixed 0) 3 0))
         (src (if (/= mixed 0) 36 0))
         (dst src))
    (declare (type u32 xbase mixed sfb-s-row start-sfb src dst))
    (dotimes (i src) (setf (aref *mp3-reord* i) (aref *mp3-xr* (+ xbase i))))
    (loop for sfb from start-sfb below 13 do
      (let ((bw (aref *mp3-sfb-short* (+ sfb-s-row sfb))))
        (declare (type u32 bw))
        (dotimes (w 3)
          (dotimes (k bw)
            (let ((d (+ dst (* k 3) w)))
              (declare (type u32 d))
              (when (and (< src 576) (< d 576))
                (setf (aref *mp3-reord* d) (aref *mp3-xr* (+ xbase src)))))
            (setq src (+ src 1))))
        (setq dst (+ dst (* bw 3)))))
    (dotimes (i 576) (setf (aref *mp3-xr* (+ xbase i)) (aref *mp3-reord* i))))
  nil)

(defun mp3-stereo (gr lsf mode-ext sr-idx)
  "Apply MS stereo and MPEG-1/2 intensity stereo to float *mp3-xr*[0..575] and *mp3-xr*[576..1151]."
  (declare (type u32 gr lsf mode-ext sr-idx))
  (let ((ms-p (/= (logand mode-ext 2) 0))
        (is-p (/= (logand mode-ext 1) 0))
        (g1 (+ (* gr 2) 1)))
    (declare (type u32 g1))
    (when ms-p
      (let* ((inv-sqrt2 #.(float (/ 1d0 (sqrt 2d0)) 1.0))
             (rz0 (aref *mp3-rzero* 0))
             (rz1 (aref *mp3-rzero* 1))
             (maxrz (if (> rz0 rz1) rz0 rz1))
             (limit (if is-p rz1 maxrz)))
        (declare (type single-float inv-sqrt2) (type u32 rz0 rz1 maxrz limit))
        (dotimes (i limit)
          (let ((m (aref *mp3-xr* i))
                (s (aref *mp3-xr* (+ 576 i))))
            (declare (type single-float m s))
            (setf (aref *mp3-xr* i) (* (+ m s) inv-sqrt2)
                  (aref *mp3-xr* (+ 576 i)) (* (- m s) inv-sqrt2))))
        (when (not is-p)
          (setf (aref *mp3-rzero* 0) maxrz
                (aref *mp3-rzero* 1) maxrz))))
    (when (and is-p (= lsf 0)
               (or (= (aref *mp3-g-wsw* g1) 0) (/= (aref *mp3-g-btype* g1) 2)))
      (let ((rz (aref *mp3-rzero* 1))
            (sfb-l-row (* sr-idx 22))
            (pos 0))
        (declare (type u32 rz sfb-l-row pos))
        (dotimes (sfb 22)
          (let ((bw (aref *mp3-sfb-long* (+ sfb-l-row sfb))))
            (declare (type u32 bw))
            (when (>= pos rz)
              (let ((is-pos (aref *mp3-sf-long* (+ 40 sfb))))
                (declare (type u32 is-pos))
                (when (< is-pos 7)
                  (let ((kl (aref *mp3-is-m1* (* is-pos 2)))
                        (kr (aref *mp3-is-m1* (+ (* is-pos 2) 1))))
                    (declare (type single-float kl kr))
                    (dotimes (k bw)
                      (let* ((idx (+ pos k))
                             (v (aref *mp3-xr* idx)))
                        (declare (type u32 idx) (type single-float v))
                        (setf (aref *mp3-xr* idx) (* v kl)
                              (aref *mp3-xr* (+ 576 idx)) (* v kr))))))))
            (setq pos (+ pos bw))))
        (when (> (aref *mp3-rzero* 0) (aref *mp3-rzero* 1))
          (setf (aref *mp3-rzero* 1) (aref *mp3-rzero* 0))))))
  nil)

(defun mp3-antialias (ch gidx)
  "ISO 11172-3 8-butterfly alias reduction across adjacent long-block subbands (trimmed at rzero)."
  (declare (type u32 ch gidx))
  (let* ((wsw (aref *mp3-g-wsw* gidx))
         (btype (aref *mp3-g-btype* gidx))
         (mixed (aref *mp3-g-mixed* gidx))
         (rz (aref *mp3-rzero* ch))
         (rz-sb (truncate (+ rz 17) 18))
         (sblim (if (and (/= wsw 0) (= btype 2))
                    (if (/= mixed 0) 1 0)
                    (if (< rz-sb 31) rz-sb 31)))
         (xbase (* ch 576)))
    (declare (type u32 wsw btype mixed rz rz-sb sblim xbase))
    (dotimes (sb sblim)
      (let ((lo (+ xbase (* sb 18) 17))
            (hi (+ xbase (* (+ sb 1) 18))))
        (declare (type u32 lo hi))
        (dotimes (i 8)
          (let ((a (aref *mp3-xr* (- lo i)))
                (b (aref *mp3-xr* (+ hi i)))
                (cs (aref *mp3-alias-cs* i))
                (ca (aref *mp3-alias-ca* i)))
            (declare (type single-float a b cs ca))
            (setf (aref *mp3-xr* (- lo i)) (- (* a cs) (* b ca))
                  (aref *mp3-xr* (+ hi i)) (+ (* b cs) (* a ca))))))))
  nil)

(defmacro mp3-dct3-9-bind (prefix v0 v1 v2 v3 v4 v5 v6 v7 v8 &body body)
  "Fast 9-point DCT-III: out[m] = sum_{j=0..8} v[j]*cos(pi*(2m+1)*j/18) for m=0..8 (18 float muls)."
  (let ((pi1 3.141592653589793d0)
        (syms (loop for m from 0 below 9 collect (intern (format nil "~A~D" prefix m)))))
    `(let* ((c1 #.(float (cos (/ (* 3.141592653589793d0 1d0) 18d0)) 1.0))
            (c2 #.(float (cos (/ (* 3.141592653589793d0 2d0) 18d0)) 1.0))
            (c3 #.(float (cos (/ (* 3.141592653589793d0 3d0) 18d0)) 1.0))
            (c4 #.(float (cos (/ (* 3.141592653589793d0 4d0) 18d0)) 1.0))
            (c5 #.(float (cos (/ (* 3.141592653589793d0 5d0) 18d0)) 1.0))
            (c7 #.(float (cos (/ (* 3.141592653589793d0 7d0) 18d0)) 1.0))
            (c8 #.(float (cos (/ (* 3.141592653589793d0 8d0) 18d0)) 1.0))
            (t0 (+ ,v0 (* 0.5 ,v6)))
            (t1 (- ,v0 ,v6))
            (e0 (+ t0 (* c2 ,v2) (* c4 ,v4) (* c8 ,v8)))
            (e1 (+ t1 (* 0.5 (- ,v2 ,v4 ,v8))))
            (e2 (+ t0 (- (* c8 ,v2)) (- (* c2 ,v4)) (* c4 ,v8)))
            (e3 (+ t0 (- (* c4 ,v2)) (* c8 ,v4) (- (* c2 ,v8))))
            (e4 (+ (- ,v0 ,v2) (- ,v4 ,v6) ,v8))
            (o0 (+ (* c1 ,v1) (* c3 ,v3) (* c5 ,v5) (* c7 ,v7)))
            (o1 (* c3 (- ,v1 ,v5 ,v7)))
            (o2 (+ (* c5 ,v1) (- (* c3 ,v3)) (- (* c7 ,v5)) (* c1 ,v7)))
            (o3 (+ (* c7 ,v1) (- (* c3 ,v3)) (* c1 ,v5) (- (* c5 ,v7))))
            (,(nth 0 syms) (+ e0 o0))
            (,(nth 1 syms) (+ e1 o1))
            (,(nth 2 syms) (+ e2 o2))
            (,(nth 3 syms) (+ e3 o3))
            (,(nth 4 syms) e4)
            (,(nth 5 syms) (- e3 o3))
            (,(nth 6 syms) (- e2 o2))
            (,(nth 7 syms) (- e1 o1))
            (,(nth 8 syms) (- e0 o0)))
       (declare (type single-float c1 c2 c3 c4 c5 c7 c8 t0 t1 e0 e1 e2 e3 e4 o0 o1 o2 o3 ,@syms))
       ,@body)))

(defun mp3-imdct-subband (h ch sb btype)
  "Single-subband IMDCT + overlap-add writing directly to *MP3-DCT-IN*[sb*16..+15] and *MP3-SB-TAIL*."
  (declare (type u32 h ch sb btype))
  (let ((xbase (+ (* ch 576) (* sb 18)))
        (pbase (+ (* h 1152) (* ch 576) (* sb 18)))
        (dbase (ash sb 4))
        (nz 0))
    (declare (type u32 xbase pbase dbase nz))
    (dotimes (k 18)
      (when (/= (aref *mp3-xr* (+ xbase k)) 0.0)
        (setq nz 1)
        (return)))
    (when (= nz 0)
      (let ((flip (/= (logand sb 1) 0)))
        (dotimes (i 16)
          (let ((s (aref *mp3-prev* (+ pbase i))))
            (declare (type single-float s))
            (when (and flip (/= (logand i 1) 0)) (setq s (- s)))
            (setf (aref *mp3-dct-in* (+ dbase i)) s
                  (aref *mp3-prev* (+ pbase i)) 0.0)))
        (let ((s16 (aref *mp3-prev* (+ pbase 16)))
              (s17 (aref *mp3-prev* (+ pbase 17))))
          (declare (type single-float s16 s17))
          (when flip (setq s17 (- s17)))
          (setf (aref *mp3-sb-tail* sb) s16
                (aref *mp3-sb-tail* (+ 32 sb)) s17
                (aref *mp3-prev* (+ pbase 16)) 0.0
                (aref *mp3-prev* (+ pbase 17)) 0.0)))
      (return-from mp3-imdct-subband nil))
    (if (= btype 2)
        (progn
          (dotimes (i 36) (setf (aref *mp3-imdct-out* i) 0.0))
          (dotimes (w 3)
            (let ((off (+ 6 (* w 6))))
              (declare (type u32 off))
              (dotimes (ni 6)
                (let ((acc 0.0) (cbase (* ni 6)))
                  (declare (type single-float acc) (type u32 cbase))
                  (dotimes (k 6)
                    (setq acc (+ acc (* (aref *mp3-xr* (+ xbase (* k 3) w))
                                        (aref *mp3-cos12* (+ cbase k))))))
                  (if (< ni 3)
                      (let ((n0 ni) (n1 (- 5 ni)))
                        (declare (type u32 n0 n1))
                        (setf (aref *mp3-imdct-out* (+ off n0))
                              (+ (aref *mp3-imdct-out* (+ off n0)) (* acc (aref *mp3-win* (+ 72 n0))))
                              (aref *mp3-imdct-out* (+ off n1))
                              (+ (aref *mp3-imdct-out* (+ off n1)) (* (- acc) (aref *mp3-win* (+ 72 n1))))))
                      (let ((n0 (+ ni 3)) (n1 (- 14 ni)))
                        (declare (type u32 n0 n1))
                        (setf (aref *mp3-imdct-out* (+ off n0))
                              (+ (aref *mp3-imdct-out* (+ off n0)) (* acc (aref *mp3-win* (+ 72 n0))))
                              (aref *mp3-imdct-out* (+ off n1))
                              (+ (aref *mp3-imdct-out* (+ off n1)) (* acc (aref *mp3-win* (+ 72 n1))))))))))))
        (let* ((wbase (* btype 36))
               (x0  (aref *mp3-xr* xbase))        (x1  (aref *mp3-xr* (+ xbase 1)))
               (x2  (aref *mp3-xr* (+ xbase 2)))  (x3  (aref *mp3-xr* (+ xbase 3)))
               (x4  (aref *mp3-xr* (+ xbase 4)))  (x5  (aref *mp3-xr* (+ xbase 5)))
               (x6  (aref *mp3-xr* (+ xbase 6)))  (x7  (aref *mp3-xr* (+ xbase 7)))
               (x8  (aref *mp3-xr* (+ xbase 8)))  (x9  (aref *mp3-xr* (+ xbase 9)))
               (x10 (aref *mp3-xr* (+ xbase 10))) (x11 (aref *mp3-xr* (+ xbase 11)))
               (x12 (aref *mp3-xr* (+ xbase 12))) (x13 (aref *mp3-xr* (+ xbase 13)))
               (x14 (aref *mp3-xr* (+ xbase 14))) (x15 (aref *mp3-xr* (+ xbase 15)))
               (x16 (aref *mp3-xr* (+ xbase 16))) (x17 (aref *mp3-xr* (+ xbase 17)))
               (u0 x0)         (u1 (+ x1 x0))   (u2 (+ x2 x1))   (u3 (+ x3 x2))
               (u4 (+ x4 x3))  (u5 (+ x5 x4))   (u6 (+ x6 x5))   (u7 (+ x7 x6))
               (u8 (+ x8 x7))  (u9 (+ x9 x8))   (u10 (+ x10 x9)) (u11 (+ x11 x10))
               (u12 (+ x12 x11)) (u13 (+ x13 x12)) (u14 (+ x14 x13)) (u15 (+ x15 x14))
               (u16 (+ x16 x15)) (u17 (+ x17 x16))
               (od0 u1)         (od1 (+ u3 u1))  (od2 (+ u5 u3))  (od3 (+ u7 u5))
               (od4 (+ u9 u7))  (od5 (+ u11 u9)) (od6 (+ u13 u11)) (od7 (+ u15 u13)) (od8 (+ u17 u15)))
          (declare (type u32 wbase)
                   (type single-float x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 x16 x17
                         u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17
                         od0 od1 od2 od3 od4 od5 od6 od7 od8))
          (mp3-dct3-9-bind ev u0 u2 u4 u6 u8 u10 u12 u14 u16
            (mp3-dct3-9-bind orw od0 od1 od2 od3 od4 od5 od6 od7 od8
              (let* ((o0 (* orw0 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 1d0) 36d0))) 1.0)))
                     (o1 (* orw1 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 3d0) 36d0))) 1.0)))
                     (o2 (* orw2 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 5d0) 36d0))) 1.0)))
                     (o3 (* orw3 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 7d0) 36d0))) 1.0)))
                     (o4 (* orw4 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 9d0) 36d0))) 1.0)))
                     (o5 (* orw5 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 11d0) 36d0))) 1.0)))
                     (o6 (* orw6 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 13d0) 36d0))) 1.0)))
                     (o7 (* orw7 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 15d0) 36d0))) 1.0)))
                     (o8 (* orw8 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 17d0) 36d0))) 1.0)))
                     (z0  (* (+ ev0 o0) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 1d0) 72d0))) 1.0)))
                     (z1  (* (+ ev1 o1) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 3d0) 72d0))) 1.0)))
                     (z2  (* (+ ev2 o2) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 5d0) 72d0))) 1.0)))
                     (z3  (* (+ ev3 o3) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 7d0) 72d0))) 1.0)))
                     (z4  (* (+ ev4 o4) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 9d0) 72d0))) 1.0)))
                     (z5  (* (+ ev5 o5) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 11d0) 72d0))) 1.0)))
                     (z6  (* (+ ev6 o6) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 13d0) 72d0))) 1.0)))
                     (z7  (* (+ ev7 o7) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 15d0) 72d0))) 1.0)))
                     (z8  (* (+ ev8 o8) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 17d0) 72d0))) 1.0)))
                     (z9  (* (- ev8 o8) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 19d0) 72d0))) 1.0)))
                     (z10 (* (- ev7 o7) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 21d0) 72d0))) 1.0)))
                     (z11 (* (- ev6 o6) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 23d0) 72d0))) 1.0)))
                     (z12 (* (- ev5 o5) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 25d0) 72d0))) 1.0)))
                     (z13 (* (- ev4 o4) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 27d0) 72d0))) 1.0)))
                     (z14 (* (- ev3 o3) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 29d0) 72d0))) 1.0)))
                     (z15 (* (- ev2 o2) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 31d0) 72d0))) 1.0)))
                     (z16 (* (- ev1 o1) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 33d0) 72d0))) 1.0)))
                     (z17 (* (- ev0 o0) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 35d0) 72d0))) 1.0))))
                (declare (type single-float o0 o1 o2 o3 o4 o5 o6 o7 o8
                               z0 z1 z2 z3 z4 z5 z6 z7 z8 z9 z10 z11 z12 z13 z14 z15 z16 z17))
                (setf (aref *mp3-imdct-out* 0)  (* z9  (aref *mp3-win* wbase))
                      (aref *mp3-imdct-out* 17) (* (- z9)  (aref *mp3-win* (+ wbase 17)))
                      (aref *mp3-imdct-out* 1)  (* z10 (aref *mp3-win* (+ wbase 1)))
                      (aref *mp3-imdct-out* 16) (* (- z10) (aref *mp3-win* (+ wbase 16)))
                      (aref *mp3-imdct-out* 2)  (* z11 (aref *mp3-win* (+ wbase 2)))
                      (aref *mp3-imdct-out* 15) (* (- z11) (aref *mp3-win* (+ wbase 15)))
                      (aref *mp3-imdct-out* 3)  (* z12 (aref *mp3-win* (+ wbase 3)))
                      (aref *mp3-imdct-out* 14) (* (- z12) (aref *mp3-win* (+ wbase 14)))
                      (aref *mp3-imdct-out* 4)  (* z13 (aref *mp3-win* (+ wbase 4)))
                      (aref *mp3-imdct-out* 13) (* (- z13) (aref *mp3-win* (+ wbase 13)))
                      (aref *mp3-imdct-out* 5)  (* z14 (aref *mp3-win* (+ wbase 5)))
                      (aref *mp3-imdct-out* 12) (* (- z14) (aref *mp3-win* (+ wbase 12)))
                      (aref *mp3-imdct-out* 6)  (* z15 (aref *mp3-win* (+ wbase 6)))
                      (aref *mp3-imdct-out* 11) (* (- z15) (aref *mp3-win* (+ wbase 11)))
                      (aref *mp3-imdct-out* 7)  (* z16 (aref *mp3-win* (+ wbase 7)))
                      (aref *mp3-imdct-out* 10) (* (- z16) (aref *mp3-win* (+ wbase 10)))
                      (aref *mp3-imdct-out* 8)  (* z17 (aref *mp3-win* (+ wbase 8)))
                      (aref *mp3-imdct-out* 9)  (* (- z17) (aref *mp3-win* (+ wbase 9)))
                      (aref *mp3-imdct-out* 18) (* (- z8) (aref *mp3-win* (+ wbase 18)))
                      (aref *mp3-imdct-out* 35) (* (- z8) (aref *mp3-win* (+ wbase 35)))
                      (aref *mp3-imdct-out* 19) (* (- z7) (aref *mp3-win* (+ wbase 19)))
                      (aref *mp3-imdct-out* 34) (* (- z7) (aref *mp3-win* (+ wbase 34)))
                      (aref *mp3-imdct-out* 20) (* (- z6) (aref *mp3-win* (+ wbase 20)))
                      (aref *mp3-imdct-out* 33) (* (- z6) (aref *mp3-win* (+ wbase 33)))
                      (aref *mp3-imdct-out* 21) (* (- z5) (aref *mp3-win* (+ wbase 21)))
                      (aref *mp3-imdct-out* 32) (* (- z5) (aref *mp3-win* (+ wbase 32)))
                      (aref *mp3-imdct-out* 22) (* (- z4) (aref *mp3-win* (+ wbase 22)))
                      (aref *mp3-imdct-out* 31) (* (- z4) (aref *mp3-win* (+ wbase 31)))
                      (aref *mp3-imdct-out* 23) (* (- z3) (aref *mp3-win* (+ wbase 23)))
                      (aref *mp3-imdct-out* 30) (* (- z3) (aref *mp3-win* (+ wbase 30)))
                      (aref *mp3-imdct-out* 24) (* (- z2) (aref *mp3-win* (+ wbase 24)))
                      (aref *mp3-imdct-out* 29) (* (- z2) (aref *mp3-win* (+ wbase 29)))
                      (aref *mp3-imdct-out* 25) (* (- z1) (aref *mp3-win* (+ wbase 25)))
                      (aref *mp3-imdct-out* 28) (* (- z1) (aref *mp3-win* (+ wbase 28)))
                      (aref *mp3-imdct-out* 26) (* (- z0) (aref *mp3-win* (+ wbase 26)))
                      (aref *mp3-imdct-out* 27) (* (- z0) (aref *mp3-win* (+ wbase 27)))))))))
    (let ((flip (/= (logand sb 1) 0)))
      (dotimes (i 16)
        (let ((s (+ (aref *mp3-imdct-out* i) (aref *mp3-prev* (+ pbase i)))))
          (declare (type single-float s))
          (when (and flip (/= (logand i 1) 0)) (setq s (- s)))
          (setf (aref *mp3-dct-in* (+ dbase i)) s
                (aref *mp3-prev* (+ pbase i)) (aref *mp3-imdct-out* (+ i 18)))))
      (let ((s16 (+ (aref *mp3-imdct-out* 16) (aref *mp3-prev* (+ pbase 16))))
            (s17 (+ (aref *mp3-imdct-out* 17) (aref *mp3-prev* (+ pbase 17)))))
        (declare (type single-float s16 s17))
        (when flip (setq s17 (- s17)))
        (setf (aref *mp3-sb-tail* sb) s16
              (aref *mp3-sb-tail* (+ 32 sb)) s17
              (aref *mp3-prev* (+ pbase 16)) (aref *mp3-imdct-out* 34)
              (aref *mp3-prev* (+ pbase 17)) (aref *mp3-imdct-out* 35)))))
  nil)

(defun mp3-imdct-long-all (h ch btype)
  "Zero-transpose 36-pt IMDCT writing contiguous [sb*16 + ss] directly into *MP3-DCT-IN*
   for 16-wide SIMD Lee DCT-32, skipping trailing zero subbands using rzero + prev-nz."
  (declare (type u32 h ch btype))
  (when (or (>= h +mp3-max-streams+) (>= ch 2) (>= btype 4))
    (return-from mp3-imdct-long-all nil))
  (let* ((sidx (+ (* h 2) ch))
         (rz (aref *mp3-rzero* ch))
         (cur-nz (let ((n (truncate (+ rz 17) 18))) (if (> n 32) 32 n)))
         (prev-nz (aref *mp3-prev-nz* sidx))
         (xbase (* ch 576))
         (pbase0 (+ (* h 1152) (* ch 576)))
         (wb (* btype 36))
         (w0  (aref *mp3-win* wb))        (w1  (aref *mp3-win* (+ wb 1)))
         (w2  (aref *mp3-win* (+ wb 2)))  (w3  (aref *mp3-win* (+ wb 3)))
         (w4  (aref *mp3-win* (+ wb 4)))  (w5  (aref *mp3-win* (+ wb 5)))
         (w6  (aref *mp3-win* (+ wb 6)))  (w7  (aref *mp3-win* (+ wb 7)))
         (w8  (aref *mp3-win* (+ wb 8)))  (w9  (aref *mp3-win* (+ wb 9)))
         (w10 (aref *mp3-win* (+ wb 10))) (w11 (aref *mp3-win* (+ wb 11)))
         (w12 (aref *mp3-win* (+ wb 12))) (w13 (aref *mp3-win* (+ wb 13)))
         (w14 (aref *mp3-win* (+ wb 14))) (w15 (aref *mp3-win* (+ wb 15)))
         (w16 (aref *mp3-win* (+ wb 16))) (w17 (aref *mp3-win* (+ wb 17)))
         (w18 (aref *mp3-win* (+ wb 18))) (w19 (aref *mp3-win* (+ wb 19)))
         (w20 (aref *mp3-win* (+ wb 20))) (w21 (aref *mp3-win* (+ wb 21)))
         (w22 (aref *mp3-win* (+ wb 22))) (w23 (aref *mp3-win* (+ wb 23)))
         (w24 (aref *mp3-win* (+ wb 24))) (w25 (aref *mp3-win* (+ wb 25)))
         (w26 (aref *mp3-win* (+ wb 26))) (w27 (aref *mp3-win* (+ wb 27)))
         (w28 (aref *mp3-win* (+ wb 28))) (w29 (aref *mp3-win* (+ wb 29)))
         (w30 (aref *mp3-win* (+ wb 30))) (w31 (aref *mp3-win* (+ wb 31)))
         (w32 (aref *mp3-win* (+ wb 32))) (w33 (aref *mp3-win* (+ wb 33)))
         (w34 (aref *mp3-win* (+ wb 34))) (w35 (aref *mp3-win* (+ wb 35))))
    (declare (type u32 sidx rz cur-nz prev-nz xbase pbase0 wb)
             (type single-float w0 w1 w2 w3 w4 w5 w6 w7 w8 w9 w10 w11 w12 w13 w14 w15 w16 w17
                   w18 w19 w20 w21 w22 w23 w24 w25 w26 w27 w28 w29 w30 w31 w32 w33 w34 w35))
    ;; Active subbands 0 .. cur-nz - 1
    (dotimes (sb cur-nz)
      (let* ((xb (+ xbase (* sb 18)))
             (pb (+ pbase0 (* sb 18)))
             (db (ash sb 4))
             (os (if (= (logand sb 1) 0) 1.0 -1.0))
             (x0  (aref *mp3-xr* xb))          (x1  (aref *mp3-xr* (+ xb 1)))
             (x2  (aref *mp3-xr* (+ xb 2)))    (x3  (aref *mp3-xr* (+ xb 3)))
             (x4  (aref *mp3-xr* (+ xb 4)))    (x5  (aref *mp3-xr* (+ xb 5)))
             (x6  (aref *mp3-xr* (+ xb 6)))    (x7  (aref *mp3-xr* (+ xb 7)))
             (x8  (aref *mp3-xr* (+ xb 8)))    (x9  (aref *mp3-xr* (+ xb 9)))
             (x10 (aref *mp3-xr* (+ xb 10)))   (x11 (aref *mp3-xr* (+ xb 11)))
             (x12 (aref *mp3-xr* (+ xb 12)))   (x13 (aref *mp3-xr* (+ xb 13)))
             (x14 (aref *mp3-xr* (+ xb 14)))   (x15 (aref *mp3-xr* (+ xb 15)))
             (x16 (aref *mp3-xr* (+ xb 16)))   (x17 (aref *mp3-xr* (+ xb 17)))
             (u0 x0)         (u1 (+ x1 x0))   (u2 (+ x2 x1))   (u3 (+ x3 x2))
             (u4 (+ x4 x3))  (u5 (+ x5 x4))   (u6 (+ x6 x5))   (u7 (+ x7 x6))
             (u8 (+ x8 x7))  (u9 (+ x9 x8))   (u10 (+ x10 x9)) (u11 (+ x11 x10))
             (u12 (+ x12 x11)) (u13 (+ x13 x12)) (u14 (+ x14 x13)) (u15 (+ x15 x14))
             (u16 (+ x16 x15)) (u17 (+ x17 x16))
             (od0 u1)         (od1 (+ u3 u1))  (od2 (+ u5 u3))  (od3 (+ u7 u5))
             (od4 (+ u9 u7))  (od5 (+ u11 u9)) (od6 (+ u13 u11)) (od7 (+ u15 u13)) (od8 (+ u17 u15)))
        (declare (type u32 xb pb db)
                 (type single-float os x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 x16 x17
                       u0 u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17
                       od0 od1 od2 od3 od4 od5 od6 od7 od8))
        (mp3-dct3-9-bind ev u0 u2 u4 u6 u8 u10 u12 u14 u16
          (mp3-dct3-9-bind orw od0 od1 od2 od3 od4 od5 od6 od7 od8
            (let* ((o0 (* orw0 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 1d0) 36d0))) 1.0)))
                   (o1 (* orw1 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 3d0) 36d0))) 1.0)))
                   (o2 (* orw2 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 5d0) 36d0))) 1.0)))
                   (o3 (* orw3 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 7d0) 36d0))) 1.0)))
                   (o4 (* orw4 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 9d0) 36d0))) 1.0)))
                   (o5 (* orw5 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 11d0) 36d0))) 1.0)))
                   (o6 (* orw6 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 13d0) 36d0))) 1.0)))
                   (o7 (* orw7 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 15d0) 36d0))) 1.0)))
                   (o8 (* orw8 #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 17d0) 36d0))) 1.0)))
                   (z0  (* (+ ev0 o0) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 1d0) 72d0))) 1.0)))
                   (z1  (* (+ ev1 o1) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 3d0) 72d0))) 1.0)))
                   (z2  (* (+ ev2 o2) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 5d0) 72d0))) 1.0)))
                   (z3  (* (+ ev3 o3) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 7d0) 72d0))) 1.0)))
                   (z4  (* (+ ev4 o4) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 9d0) 72d0))) 1.0)))
                   (z5  (* (+ ev5 o5) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 11d0) 72d0))) 1.0)))
                   (z6  (* (+ ev6 o6) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 13d0) 72d0))) 1.0)))
                   (z7  (* (+ ev7 o7) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 15d0) 72d0))) 1.0)))
                   (z8  (* (+ ev8 o8) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 17d0) 72d0))) 1.0)))
                   (z9  (* (- ev8 o8) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 19d0) 72d0))) 1.0)))
                   (z10 (* (- ev7 o7) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 21d0) 72d0))) 1.0)))
                   (z11 (* (- ev6 o6) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 23d0) 72d0))) 1.0)))
                   (z12 (* (- ev5 o5) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 25d0) 72d0))) 1.0)))
                   (z13 (* (- ev4 o4) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 27d0) 72d0))) 1.0)))
                   (z14 (* (- ev3 o3) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 29d0) 72d0))) 1.0)))
                   (z15 (* (- ev2 o2) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 31d0) 72d0))) 1.0)))
                   (z16 (* (- ev1 o1) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 33d0) 72d0))) 1.0)))
                   (z17 (* (- ev0 o0) #.(float (/ 0.5d0 (cos (/ (* 3.141592653589793d0 35d0) 72d0))) 1.0))))
              (declare (type single-float o0 o1 o2 o3 o4 o5 o6 o7 o8
                             z0 z1 z2 z3 z4 z5 z6 z7 z8 z9 z10 z11 z12 z13 z14 z15 z16 z17))
              (setf (aref *mp3-dct-in* db)          (+ (* z9 w0) (aref *mp3-prev* pb))
                    (aref *mp3-dct-in* (+ db 1))    (* (+ (* z10 w1) (aref *mp3-prev* (+ pb 1))) os)
                    (aref *mp3-dct-in* (+ db 2))    (+ (* z11 w2) (aref *mp3-prev* (+ pb 2)))
                    (aref *mp3-dct-in* (+ db 3))    (* (+ (* z12 w3) (aref *mp3-prev* (+ pb 3))) os)
                    (aref *mp3-dct-in* (+ db 4))    (+ (* z13 w4) (aref *mp3-prev* (+ pb 4)))
                    (aref *mp3-dct-in* (+ db 5))    (* (+ (* z14 w5) (aref *mp3-prev* (+ pb 5))) os)
                    (aref *mp3-dct-in* (+ db 6))    (+ (* z15 w6) (aref *mp3-prev* (+ pb 6)))
                    (aref *mp3-dct-in* (+ db 7))    (* (+ (* z16 w7) (aref *mp3-prev* (+ pb 7))) os)
                    (aref *mp3-dct-in* (+ db 8))    (+ (* z17 w8) (aref *mp3-prev* (+ pb 8)))
                    (aref *mp3-dct-in* (+ db 9))    (* (+ (* (- z17) w9) (aref *mp3-prev* (+ pb 9))) os)
                    (aref *mp3-dct-in* (+ db 10))   (+ (* (- z16) w10) (aref *mp3-prev* (+ pb 10)))
                    (aref *mp3-dct-in* (+ db 11))   (* (+ (* (- z15) w11) (aref *mp3-prev* (+ pb 11))) os)
                    (aref *mp3-dct-in* (+ db 12))   (+ (* (- z14) w12) (aref *mp3-prev* (+ pb 12)))
                    (aref *mp3-dct-in* (+ db 13))   (* (+ (* (- z13) w13) (aref *mp3-prev* (+ pb 13))) os)
                    (aref *mp3-dct-in* (+ db 14))   (+ (* (- z12) w14) (aref *mp3-prev* (+ pb 14)))
                    (aref *mp3-dct-in* (+ db 15))   (* (+ (* (- z11) w15) (aref *mp3-prev* (+ pb 15))) os)
                    (aref *mp3-sb-tail* sb)         (+ (* (- z10) w16) (aref *mp3-prev* (+ pb 16)))
                    (aref *mp3-sb-tail* (+ 32 sb))  (* (+ (* (- z9) w17) (aref *mp3-prev* (+ pb 17))) os)
                    (aref *mp3-prev* pb)            (* (- z8) w18)
                    (aref *mp3-prev* (+ pb 1))      (* (- z7) w19)
                    (aref *mp3-prev* (+ pb 2))      (* (- z6) w20)
                    (aref *mp3-prev* (+ pb 3))      (* (- z5) w21)
                    (aref *mp3-prev* (+ pb 4))      (* (- z4) w22)
                    (aref *mp3-prev* (+ pb 5))      (* (- z3) w23)
                    (aref *mp3-prev* (+ pb 6))      (* (- z2) w24)
                    (aref *mp3-prev* (+ pb 7))      (* (- z1) w25)
                    (aref *mp3-prev* (+ pb 8))      (* (- z0) w26)
                    (aref *mp3-prev* (+ pb 9))      (* (- z0) w27)
                    (aref *mp3-prev* (+ pb 10))     (* (- z1) w28)
                    (aref *mp3-prev* (+ pb 11))     (* (- z2) w29)
                    (aref *mp3-prev* (+ pb 12))     (* (- z3) w30)
                    (aref *mp3-prev* (+ pb 13))     (* (- z4) w31)
                    (aref *mp3-prev* (+ pb 14))     (* (- z5) w32)
                    (aref *mp3-prev* (+ pb 15))     (* (- z6) w33)
                    (aref *mp3-prev* (+ pb 16))     (* (- z7) w34)
                    (aref *mp3-prev* (+ pb 17))     (* (- z8) w35)))))))
    ;; Drain prev overlap for cur-nz .. prev-nz - 1
    (loop for sb from cur-nz below prev-nz do
      (let ((pb (+ pbase0 (* sb 18)))
            (db (ash sb 4))
            (flip (/= (logand sb 1) 0)))
        (declare (type u32 pb db))
        (dotimes (i 16)
          (let ((s (aref *mp3-prev* (+ pb i))))
            (declare (type single-float s))
            (when (and flip (/= (logand i 1) 0)) (setq s (- s)))
            (setf (aref *mp3-dct-in* (+ db i)) s
                  (aref *mp3-prev* (+ pb i)) 0.0)))
        (let ((s16 (aref *mp3-prev* (+ pb 16)))
              (s17 (aref *mp3-prev* (+ pb 17))))
          (declare (type single-float s16 s17))
          (when flip (setq s17 (- s17)))
          (setf (aref *mp3-sb-tail* sb) s16
                (aref *mp3-sb-tail* (+ 32 sb)) s17
                (aref *mp3-prev* (+ pb 16)) 0.0
                (aref *mp3-prev* (+ pb 17)) 0.0))))
    ;; Fast zero fill for remaining subbands max(cur-nz, prev-nz) .. 31 (16-wide vector store!)
    (let ((zstart (if (> cur-nz prev-nz) cur-nz prev-nz)))
      (declare (type u32 zstart))
      (loop for sb from zstart below 32 do
        (let ((db (ash sb 4)))
          (declare (type u32 db))
          (dotimes (i 16) (setf (aref *mp3-dct-in* (+ db i)) 0.0))
          (setf (aref *mp3-sb-tail* sb) 0.0
                (aref *mp3-sb-tail* (+ 32 sb)) 0.0))))
    (setf (aref *mp3-prev-nz* sidx) cur-nz))
  nil)

(defun mp3-imdct-short-all (h ch)
  "Zero-transpose 3x12-pt short IMDCT writing contiguous [sb*16 + ss] directly into *MP3-DCT-IN*."
  (declare (type u32 h ch))
  (when (or (>= h +mp3-max-streams+) (>= ch 2))
    (return-from mp3-imdct-short-all nil))
  (let* ((sidx (+ (* h 2) ch))
         (xbase (* ch 576))
         (pbase0 (+ (* h 1152) (* ch 576)))
         (w0  (aref *mp3-win* 72)) (w1  (aref *mp3-win* 73)) (w2  (aref *mp3-win* 74))
         (w3  (aref *mp3-win* 75)) (w4  (aref *mp3-win* 76)) (w5  (aref *mp3-win* 77))
         (w6  (aref *mp3-win* 78)) (w7  (aref *mp3-win* 79)) (w8  (aref *mp3-win* 80))
         (w9  (aref *mp3-win* 81)) (w10 (aref *mp3-win* 82)) (w11 (aref *mp3-win* 83))
         (c00 (aref *mp3-cos12* 0))  (c01 (aref *mp3-cos12* 1))  (c02 (aref *mp3-cos12* 2))
         (c03 (aref *mp3-cos12* 3))  (c04 (aref *mp3-cos12* 4))  (c05 (aref *mp3-cos12* 5))
         (c10 (aref *mp3-cos12* 6))  (c11 (aref *mp3-cos12* 7))  (c12 (aref *mp3-cos12* 8))
         (c13 (aref *mp3-cos12* 9))  (c14 (aref *mp3-cos12* 10)) (c15 (aref *mp3-cos12* 11))
         (c20 (aref *mp3-cos12* 12)) (c21 (aref *mp3-cos12* 13)) (c22 (aref *mp3-cos12* 14))
         (c23 (aref *mp3-cos12* 15)) (c24 (aref *mp3-cos12* 16)) (c25 (aref *mp3-cos12* 17))
         (c30 (aref *mp3-cos12* 18)) (c31 (aref *mp3-cos12* 19)) (c32 (aref *mp3-cos12* 20))
         (c33 (aref *mp3-cos12* 21)) (c34 (aref *mp3-cos12* 22)) (c35 (aref *mp3-cos12* 23))
         (c40 (aref *mp3-cos12* 24)) (c41 (aref *mp3-cos12* 25)) (c42 (aref *mp3-cos12* 26))
         (c43 (aref *mp3-cos12* 27)) (c44 (aref *mp3-cos12* 28)) (c45 (aref *mp3-cos12* 29))
         (c50 (aref *mp3-cos12* 30)) (c51 (aref *mp3-cos12* 31)) (c52 (aref *mp3-cos12* 32))
         (c53 (aref *mp3-cos12* 33)) (c54 (aref *mp3-cos12* 34)) (c55 (aref *mp3-cos12* 35)))
    (declare (type u32 sidx xbase pbase0)
             (type single-float w0 w1 w2 w3 w4 w5 w6 w7 w8 w9 w10 w11
                   c00 c01 c02 c03 c04 c05 c10 c11 c12 c13 c14 c15
                   c20 c21 c22 c23 c24 c25 c30 c31 c32 c33 c34 c35
                   c40 c41 c42 c43 c44 c45 c50 c51 c52 c53 c54 c55))
    (dotimes (sb 32)
      (let* ((os (if (= (logand sb 1) 0) 1.0 -1.0))
             (xb (+ xbase (* sb 18)))
             (pb (+ pbase0 (* sb 18)))
             (db (ash sb 4))
             (a0 (aref *mp3-xr* xb))         (a1 (aref *mp3-xr* (+ xb 3)))
             (a2 (aref *mp3-xr* (+ xb 6)))   (a3 (aref *mp3-xr* (+ xb 9)))
             (a4 (aref *mp3-xr* (+ xb 12)))  (a5 (aref *mp3-xr* (+ xb 15)))
             (ya0 (+ (* a0 c00) (* a1 c01) (* a2 c02) (* a3 c03) (* a4 c04) (* a5 c05)))
             (ya1 (+ (* a0 c10) (* a1 c11) (* a2 c12) (* a3 c13) (* a4 c14) (* a5 c15)))
             (ya2 (+ (* a0 c20) (* a1 c21) (* a2 c22) (* a3 c23) (* a4 c24) (* a5 c25)))
             (ya3 (+ (* a0 c30) (* a1 c31) (* a2 c32) (* a3 c33) (* a4 c34) (* a5 c35)))
             (ya4 (+ (* a0 c40) (* a1 c41) (* a2 c42) (* a3 c43) (* a4 c44) (* a5 c45)))
             (ya5 (+ (* a0 c50) (* a1 c51) (* a2 c52) (* a3 c53) (* a4 c54) (* a5 c55)))
             (b0 (aref *mp3-xr* (+ xb 1)))   (b1 (aref *mp3-xr* (+ xb 4)))
             (b2 (aref *mp3-xr* (+ xb 7)))   (b3 (aref *mp3-xr* (+ xb 10)))
             (b4 (aref *mp3-xr* (+ xb 13)))  (b5 (aref *mp3-xr* (+ xb 16)))
             (yb0 (+ (* b0 c00) (* b1 c01) (* b2 c02) (* b3 c03) (* b4 c04) (* b5 c05)))
             (yb1 (+ (* b0 c10) (* b1 c11) (* b2 c12) (* b3 c13) (* b4 c14) (* b5 c15)))
             (yb2 (+ (* b0 c20) (* b1 c21) (* b2 c22) (* b3 c23) (* b4 c24) (* b5 c25)))
             (yb3 (+ (* b0 c30) (* b1 c31) (* b2 c32) (* b3 c33) (* b4 c34) (* b5 c35)))
             (yb4 (+ (* b0 c40) (* b1 c41) (* b2 c42) (* b3 c43) (* b4 c44) (* b5 c45)))
             (yb5 (+ (* b0 c50) (* b1 c51) (* b2 c52) (* b3 c53) (* b4 c54) (* b5 c55)))
             (d0 (aref *mp3-xr* (+ xb 2)))   (d1 (aref *mp3-xr* (+ xb 5)))
             (d2 (aref *mp3-xr* (+ xb 8)))   (d3 (aref *mp3-xr* (+ xb 11)))
             (d4 (aref *mp3-xr* (+ xb 14)))  (d5 (aref *mp3-xr* (+ xb 17)))
             (yd0 (+ (* d0 c00) (* d1 c01) (* d2 c02) (* d3 c03) (* d4 c04) (* d5 c05)))
             (yd1 (+ (* d0 c10) (* d1 c11) (* d2 c12) (* d3 c13) (* d4 c14) (* d5 c15)))
             (yd2 (+ (* d0 c20) (* d1 c21) (* d2 c22) (* d3 c23) (* d4 c24) (* d5 c25)))
             (yd3 (+ (* d0 c30) (* d1 c31) (* d2 c32) (* d3 c33) (* d4 c34) (* d5 c35)))
             (yd4 (+ (* d0 c40) (* d1 c41) (* d2 c42) (* d3 c43) (* d4 c44) (* d5 c45)))
             (yd5 (+ (* d0 c50) (* d1 c51) (* d2 c52) (* d3 c53) (* d4 c54) (* d5 c55))))
        (declare (type u32 xb pb db)
                 (type single-float os a0 a1 a2 a3 a4 a5 ya0 ya1 ya2 ya3 ya4 ya5
                       b0 b1 b2 b3 b4 b5 yb0 yb1 yb2 yb3 yb4 yb5
                       d0 d1 d2 d3 d4 d5 yd0 yd1 yd2 yd3 yd4 yd5))
        (setf (aref *mp3-dct-in* db)          (aref *mp3-prev* pb)
              (aref *mp3-dct-in* (+ db 1))    (* (aref *mp3-prev* (+ pb 1)) os)
              (aref *mp3-dct-in* (+ db 2))    (aref *mp3-prev* (+ pb 2))
              (aref *mp3-dct-in* (+ db 3))    (* (aref *mp3-prev* (+ pb 3)) os)
              (aref *mp3-dct-in* (+ db 4))    (aref *mp3-prev* (+ pb 4))
              (aref *mp3-dct-in* (+ db 5))    (* (aref *mp3-prev* (+ pb 5)) os)
              (aref *mp3-dct-in* (+ db 6))    (+ (* ya0 w0) (aref *mp3-prev* (+ pb 6)))
              (aref *mp3-dct-in* (+ db 7))    (* (+ (* ya1 w1) (aref *mp3-prev* (+ pb 7))) os)
              (aref *mp3-dct-in* (+ db 8))    (+ (* ya2 w2) (aref *mp3-prev* (+ pb 8)))
              (aref *mp3-dct-in* (+ db 9))    (* (+ (* (- ya2) w3) (aref *mp3-prev* (+ pb 9))) os)
              (aref *mp3-dct-in* (+ db 10))   (+ (* (- ya1) w4) (aref *mp3-prev* (+ pb 10)))
              (aref *mp3-dct-in* (+ db 11))   (* (+ (* (- ya0) w5) (aref *mp3-prev* (+ pb 11))) os)
              (aref *mp3-dct-in* (+ db 12))   (+ (* ya3 w6) (* yb0 w0) (aref *mp3-prev* (+ pb 12)))
              (aref *mp3-dct-in* (+ db 13))   (* (+ (* ya4 w7) (* yb1 w1) (aref *mp3-prev* (+ pb 13))) os)
              (aref *mp3-dct-in* (+ db 14))   (+ (* ya5 w8) (* yb2 w2) (aref *mp3-prev* (+ pb 14)))
              (aref *mp3-dct-in* (+ db 15))   (* (+ (* ya5 w9) (* (- yb2) w3) (aref *mp3-prev* (+ pb 15))) os)
              (aref *mp3-sb-tail* sb)         (+ (* ya4 w10) (* (- yb1) w4) (aref *mp3-prev* (+ pb 16)))
              (aref *mp3-sb-tail* (+ 32 sb))  (* (+ (* ya3 w11) (* (- yb0) w5) (aref *mp3-prev* (+ pb 17))) os)
              (aref *mp3-prev* pb)            (+ (* yb3 w6) (* yd0 w0))
              (aref *mp3-prev* (+ pb 1))      (+ (* yb4 w7) (* yd1 w1))
              (aref *mp3-prev* (+ pb 2))      (+ (* yb5 w8) (* yd2 w2))
              (aref *mp3-prev* (+ pb 3))      (+ (* yb5 w9) (* (- yd2) w3))
              (aref *mp3-prev* (+ pb 4))      (+ (* yb4 w10) (* (- yd1) w4))
              (aref *mp3-prev* (+ pb 5))      (+ (* yb3 w11) (* (- yd0) w5))
              (aref *mp3-prev* (+ pb 6))      (* yd3 w6)
              (aref *mp3-prev* (+ pb 7))      (* yd4 w7)
              (aref *mp3-prev* (+ pb 8))      (* yd5 w8)
              (aref *mp3-prev* (+ pb 9))      (* yd5 w9)
              (aref *mp3-prev* (+ pb 10))     (* yd4 w10)
              (aref *mp3-prev* (+ pb 11))     (* yd3 w11)
              (aref *mp3-prev* (+ pb 12))     0.0
              (aref *mp3-prev* (+ pb 13))     0.0
              (aref *mp3-prev* (+ pb 14))     0.0
              (aref *mp3-prev* (+ pb 15))     0.0
              (aref *mp3-prev* (+ pb 16))     0.0
              (aref *mp3-prev* (+ pb 17))     0.0)))
    (setf (aref *mp3-prev-nz* sidx) 32))
  nil)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun mp3-expand-lee-dct (n inputs)
    "Compile-time macro helper expanding Byeong Gi Lee's N-point DCT-II into straight-line bindings.
     Returns (values bindings-list output-symbols-list)."
    (if (= n 1)
        (values nil inputs)
        (let* ((h (/ n 2))
               (pi1 3.141592653589793d0)
               (a-syms (loop for k below h collect (gensym "LA")))
               (b-syms (loop for k below h collect (gensym "LB")))
               (ab-binds
                 (append
                   (loop for k below h
                         collect `(,(nth k a-syms) (+ ,(nth k inputs) ,(nth (- n 1 k) inputs))))
                   (loop for k below h
                         for w = (float (/ 0.5d0 (cos (/ (* pi1 (+ (* 2 k) 1)) (* 2d0 n)))) 1.0)
                         collect `(,(nth k b-syms) (* (- ,(nth k inputs) ,(nth (- n 1 k) inputs)) ,w))))))
          (multiple-value-bind (a-rec a-out) (mp3-expand-lee-dct h a-syms)
            (multiple-value-bind (b-rec b-out) (mp3-expand-lee-dct h b-syms)
              (let ((c-syms (loop for i below n collect (gensym "LC")))
                    (c-binds nil))
                (dotimes (m h)
                  (push `(,(nth (* 2 m) c-syms) ,(nth m a-out)) c-binds)
                  (if (< (+ m 1) h)
                      (push `(,(nth (+ (* 2 m) 1) c-syms) (+ ,(nth m b-out) ,(nth (+ m 1) b-out))) c-binds)
                      (push `(,(nth (+ (* 2 m) 1) c-syms) ,(nth m b-out)) c-binds)))
                (values (append ab-binds a-rec b-rec (nreverse c-binds)) c-syms))))))))

(defmacro mp3-lee-dct32-into-v (in-off vbase voff)
  "Straight-line Byeong Gi Lee 32-pt DCT-II (80 float muls) reading *MP3-SB-TAIL*[IN-OFF..+31] into *MP3-SYNTH-V*."
  (let* ((in-syms (loop for k below 32 collect (gensym "LX")))
         (in-binds (loop for k below 32
                         collect `(,(nth k in-syms) (aref *mp3-sb-tail* (logand (+ ,in-off ,k) 63))))))
    (multiple-value-bind (dct-binds c-syms) (mp3-expand-lee-dct 32 in-syms)
      (let* ((all-syms (append in-syms (mapcar #'car dct-binds)))
             (vbase-sym (gensym "VB"))
             (stores
               (append
                 (list `(setf (aref *mp3-synth-v* (logand (+ ,vbase-sym 16) 32767)) 0.0
                              (aref *mp3-synth-v* (logand (+ ,vbase-sym 48) 32767)) (- ,(nth 0 c-syms))))
                 (loop for i below 16
                       collect `(setf (aref *mp3-synth-v* (logand (+ ,vbase-sym ,i) 32767)) ,(nth (+ 16 i) c-syms)
                                      (aref *mp3-synth-v* (logand (+ ,vbase-sym ,(- 32 i)) 32767)) (- ,(nth (+ 16 i) c-syms))))
                 (loop for m from 1 to 15
                       collect `(let ((nv (- ,(nth m c-syms))))
                                  (declare (type single-float nv))
                                  (setf (aref *mp3-synth-v* (logand (+ ,vbase-sym ,(- 48 m)) 32767)) nv
                                        (aref *mp3-synth-v* (logand (+ ,vbase-sym ,(+ 48 m)) 32767)) nv))))))
        `(let* ((,vbase-sym (+ ,vbase ,voff))
                ,@in-binds
                ,@dct-binds)
           (declare (type u32 ,vbase-sym) (type single-float ,@all-syms))
           ,@stores)))))

(defmacro mp3-lee-dct32-batch16 ()
  "16-wide SIMD Byeong Gi Lee 32-pt DCT-II across 16 time steps ss=0..15 simultaneously.
   Reads *MP3-DCT-IN*[k*16 + ss] (contiguous in ss), writes C[n] to *MP3-DCT-OUT*[n*16 + ss]."
  (let* ((in-syms (loop for k below 32 collect (gensym "BX")))
         (in-binds (loop for k below 32
                         collect `(,(nth k in-syms) (aref *mp3-dct-in* (+ ,(* k 16) ss))))))
    (multiple-value-bind (dct-binds c-syms) (mp3-expand-lee-dct 32 in-syms)
      (let* ((all-syms (append in-syms (mapcar #'car dct-binds)))
             (stores (loop for n below 32
                           collect `(setf (aref *mp3-dct-out* (+ ,(* n 16) ss)) ,(nth n c-syms)))))
        `(dotimes (ss 16)
           (let* (,@in-binds
                  ,@dct-binds)
             (declare (type single-float ,@all-syms))
             ,@stores))))))

(defun mp3-synth-step (h ch tail-idx pcm-off)
  "One 32-band ISO polyphase synthesis step on *MP3-SB-TAIL*[tail-idx*32..+31] -> 32 s16 PCM samples."
  (declare (type u32 h ch tail-idx pcm-off))
  (when (or (>= h +mp3-max-streams+) (>= ch 2) (> (+ pcm-off 32) 36864))
    (return-from mp3-synth-step nil))
  (let* ((sidx (+ (* h 2) ch))
         (vbase (+ (* h 2048) (* ch 1024)))
         (voff (logand (- (aref *mp3-synth-off* sidx) 64) 960)))
    (declare (type u32 sidx vbase voff))
    (setf (aref *mp3-synth-off* sidx) voff)
    (mp3-lee-dct32-into-v (ash tail-idx 5) vbase voff)
    (let ((a0 (+ vbase voff))
          (b0 (+ vbase (logand (+ voff 96) 992))))
      (declare (type u32 a0 b0))
      (dotimes (j 32)
        (setf (aref *mp3-out32* j)
              (+ (* (aref *mp3-synth-v* (+ a0 j)) (aref *mp3-synth-d* j))
                 (* (aref *mp3-synth-v* (+ b0 j)) (aref *mp3-synth-d* (+ 32 j)))))))
    (loop for blk from 1 below 8 do
      (let ((a (+ vbase (logand (+ voff (ash blk 7)) 992)))
            (b (+ vbase (logand (+ voff (ash blk 7) 96) 992)))
            (da (ash blk 6))
            (db (+ (ash blk 6) 32)))
        (declare (type u32 a b da db))
        (dotimes (j 32)
          (setf (aref *mp3-out32* j)
                (+ (aref *mp3-out32* j)
                   (* (aref *mp3-synth-v* (+ a j)) (aref *mp3-synth-d* (+ da j)))
                   (* (aref *mp3-synth-v* (+ b j)) (aref *mp3-synth-d* (+ db j))))))))
    (dotimes (j 32)
      (setf (aref *mp3-pcm* (+ pcm-off j)) (mp3-f32-to-s16 (aref *mp3-out32* j)))))
  nil)

(defun mp3-synth-granule (h ch pcm-gr)
  "Full 18-step (576 PCM samples) 32-band polyphase synthesis for stream H, channel CH.
   Zero-transpose: *MP3-DCT-IN*[sb*16+ss] is already populated by IMDCT for 16-wide SIMD Lee DCT-32."
  (declare (type u32 h ch pcm-gr))
  (when (or (>= h +mp3-max-streams+) (>= ch 2) (> (+ pcm-gr 576) 36864))
    (return-from mp3-synth-granule nil))
  ;; Run all 16 32-pt DCT-IIs simultaneously in 16-wide AVX-512 / 8-wide AVX2 / 4-wide NEON!
  (mp3-lee-dct32-batch16)
  ;; Scatter V[0..63] and run vectorized 32-wide polyphase windowing for ss = 0..15
  (let* ((sidx (+ (* h 2) ch))
         (vbase (+ (* h 2048) (* ch 1024)))
         (voff (aref *mp3-synth-off* sidx)))
    (declare (type u32 sidx vbase voff))
    (dotimes (ss 16)
      (setq voff (logand (- voff 64) 960))
      (let ((vb (+ vbase voff)))
        (declare (type u32 vb))
        (setf (aref *mp3-synth-v* (logand (+ vb 16) 32767)) 0.0
              (aref *mp3-synth-v* (logand (+ vb 48) 32767)) (- (aref *mp3-dct-out* ss)))
        (dotimes (i 16)
          (let ((v (aref *mp3-dct-out* (+ (ash (+ 16 i) 4) ss))))
            (declare (type single-float v))
            (setf (aref *mp3-synth-v* (logand (+ vb i) 32767)) v
                  (aref *mp3-synth-v* (logand (+ vb (- 32 i)) 32767)) (- v))))
        (loop for m from 1 to 15 do
          (let ((nv (- (aref *mp3-dct-out* (+ (ash m 4) ss)))))
            (declare (type single-float nv))
            (setf (aref *mp3-synth-v* (logand (+ vb (- 48 m)) 32767)) nv
                  (aref *mp3-synth-v* (logand (+ vb (+ 48 m)) 32767)) nv)))
        (let ((a0 (+ vbase voff))
              (b0 (+ vbase (logand (+ voff 96) 992)))
              (po (+ pcm-gr (ash ss 5))))
          (declare (type u32 a0 b0 po))
          (dotimes (j 32)
            (setf (aref *mp3-out32* j)
                  (+ (* (aref *mp3-synth-v* (+ a0 j)) (aref *mp3-synth-d* j))
                     (* (aref *mp3-synth-v* (+ b0 j)) (aref *mp3-synth-d* (+ 32 j))))))
          (loop for blk from 1 below 8 do
            (let ((a (+ vbase (logand (+ voff (ash blk 7)) 992)))
                  (b (+ vbase (logand (+ voff (ash blk 7) 96) 992)))
                  (da (ash blk 6))
                  (db (+ (ash blk 6) 32)))
              (declare (type u32 a b da db))
              (dotimes (j 32)
                (setf (aref *mp3-out32* j)
                      (+ (aref *mp3-out32* j)
                         (* (aref *mp3-synth-v* (+ a j)) (aref *mp3-synth-d* (+ da j)))
                         (* (aref *mp3-synth-v* (+ b j)) (aref *mp3-synth-d* (+ db j))))))))
          (dotimes (j 32)
            (setf (aref *mp3-pcm* (+ po j)) (mp3-f32-to-s16 (aref *mp3-out32* j)))))))
    (setf (aref *mp3-synth-off* sidx) voff))
  ;; Remaining 2 time steps (ss = 16, 17 from *mp3-sb-tail*[0..31], [32..63])
  (mp3-synth-step h ch 0 (+ pcm-gr 512))
  (mp3-synth-step h ch 1 (+ pcm-gr 544))
  nil)

(defun mp3-decode-frame (h src len)
  "Decode one MPEG-1 / MPEG-2 / MPEG-2.5 Layer III frame for stream H from SRC[0..LEN-1].
   Writes planar s16 PCM into *mp3-pcm*[h*2304 + ch*1152 + i] and updates *mp3-out-{ch,rate,samples}*[h].
   Returns samples per channel (1152 MPEG-1, 576 MPEG-2/2.5), 0 if buffered, or negative HOST-MEDIA-INVALID."
  (declare (type u32 h len) (type (simple-array (unsigned-byte 8) (#.+media-stage-cap+)) src))
  (when (or (>= h +mp3-max-streams+) (< len 4))
    (return-from mp3-decode-frame host-media-invalid))
  ;; Locate 11-bit syncword 0x7FF
  (let ((pos 0))
    (declare (type u32 pos))
    (loop while (<= (+ pos 4) len) do
      (when (and (= (aref src pos) #xFF) (= (logand (aref src (+ pos 1)) #xE0) #xE0))
        (return))
      (setq pos (+ pos 1)))
    (when (> (+ pos 4) len) (return-from mp3-decode-frame host-media-invalid))
    (let* ((b1 (aref src (+ pos 1)))
           (b2 (aref src (+ pos 2)))
           (b3 (aref src (+ pos 3)))
           (ver (logand (ash b1 -3) 3))
           (layer (logand (ash b1 -1) 3))
           (prot (logand b1 1))
           (br-idx (logand (ash b2 -4) #xF))
           (sr-code (logand (ash b2 -2) 3))
           (pad (logand (ash b2 -1) 1))
           (mode (logand (ash b3 -6) 3))
           (mode-ext (logand (ash b3 -4) 3)))
      (declare (type u32 b1 b2 b3 ver layer prot br-idx sr-code pad mode mode-ext))
      (when (or (= ver 1) (/= layer 1) (= br-idx 0) (= br-idx 15) (= sr-code 3))
        (return-from mp3-decode-frame host-media-invalid))
      (let* ((lsf (if (= ver 3) 0 1))
             (nch (if (= mode 3) 1 2))
             (ngr (if (= lsf 0) 2 1))
             (kbps (aref *mp3-bitrate* (+ (* lsf 16) br-idx)))
             (rate (aref *mp3-rate* (+ (* ver 4) sr-code)))
             (samples (if (= lsf 0) 1152 576))
             (fbytes (+ (truncate (* (if (= lsf 0) 144000 72000) kbps) rate) pad))
             (sr-idx (+ (cond ((= ver 3) 0) ((= ver 2) 3) (t 6)) sr-code))
             (hdr-bytes (if (= prot 0) 6 4))
             (side-bytes (if (= lsf 0) (if (= nch 1) 17 32) (if (= nch 1) 9 17))))
        (declare (type u32 lsf nch ngr kbps rate samples fbytes sr-idx hdr-bytes side-bytes))
        (when (or (= kbps 0) (= rate 0) (< (+ pos hdr-bytes side-bytes) pos)
                  (> (+ pos hdr-bytes side-bytes) len))
          (return-from mp3-decode-frame host-media-invalid))
        (when (> (+ pos fbytes) len) (setq fbytes (- len pos)))
        ;; Copy side information (<= 32 bytes) to *mp3-side-buf* with zero padding and parse
        (dotimes (i side-bytes)
          (setf (aref *mp3-side-buf* i) (aref src (+ pos hdr-bytes i))))
        (dotimes (i 8)
          (setf (aref *mp3-side-buf* (+ side-bytes i)) 0))
        (setq *mp3-bs-bit* 0
              *mp3-bs-end* (* side-bytes 8))
        (let ((md-begin (mp3-side-get (if (= lsf 0) 9 8))))
          (declare (type u32 md-begin))
          (mp3-side-get (if (= lsf 0) (if (= nch 1) 5 3) (if (= nch 1) 1 2)))
          (when (= lsf 0)
            (dotimes (ch nch)
              (dotimes (b 4) (setf (aref *mp3-scfsi* (+ (* ch 4) b)) (mp3-side-get 1)))))
          (dotimes (gr ngr)
            (dotimes (ch nch)
              (let ((gi (+ (* gr 2) ch))
                    (tb (* (+ (* gr 2) ch) 3)))
                (declare (type u32 gi tb))
                (setf (aref *mp3-g-p23* gi) (mp3-side-get 12)
                      (aref *mp3-g-bigv* gi) (mp3-side-get 9)
                      (aref *mp3-g-gain* gi) (mp3-side-get 8)
                      (aref *mp3-g-sfc* gi) (mp3-side-get (if (= lsf 0) 4 9))
                      (aref *mp3-g-wsw* gi) (mp3-side-get 1))
                (if (/= (aref *mp3-g-wsw* gi) 0)
                    (progn
                      (setf (aref *mp3-g-btype* gi) (mp3-side-get 2)
                            (aref *mp3-g-mixed* gi) (mp3-side-get 1)
                            (aref *mp3-g-tabsel* tb) (mp3-side-get 5)
                            (aref *mp3-g-tabsel* (+ tb 1)) (mp3-side-get 5)
                            (aref *mp3-g-tabsel* (+ tb 2)) 0
                            (aref *mp3-g-sbgain* tb) (mp3-side-get 3)
                            (aref *mp3-g-sbgain* (+ tb 1)) (mp3-side-get 3)
                            (aref *mp3-g-sbgain* (+ tb 2)) (mp3-side-get 3)
                            (aref *mp3-g-r0* gi) (if (= (aref *mp3-g-btype* gi) 2) 8 7)
                            (aref *mp3-g-r1* gi) (- 20 (aref *mp3-g-r0* gi))))
                    (progn
                      (setf (aref *mp3-g-btype* gi) 0
                            (aref *mp3-g-mixed* gi) 0
                            (aref *mp3-g-tabsel* tb) (mp3-side-get 5)
                            (aref *mp3-g-tabsel* (+ tb 1)) (mp3-side-get 5)
                            (aref *mp3-g-tabsel* (+ tb 2)) (mp3-side-get 5)
                            (aref *mp3-g-sbgain* tb) 0
                            (aref *mp3-g-sbgain* (+ tb 1)) 0
                            (aref *mp3-g-sbgain* (+ tb 2)) 0
                            (aref *mp3-g-r0* gi) (mp3-side-get 4)
                            (aref *mp3-g-r1* gi) (mp3-side-get 3))))
                (setf (aref *mp3-g-preflag* gi) (if (= lsf 0) (mp3-side-get 1) 0)
                      (aref *mp3-g-sfscale* gi) (mp3-side-get 1)
                      (aref *mp3-g-c1tab* gi) (mp3-side-get 1)))))
          ;; Append frame main_data into per-stream bit reservoir
          (let* ((rbase (* h +mp3-res-size+))
                 (md-off (+ pos hdr-bytes side-bytes))
                 (md-len (if (> fbytes (+ hdr-bytes side-bytes)) (- fbytes (+ hdr-bytes side-bytes)) 0))
                 (rlen (aref *mp3-res-len* h)))
            (declare (type u32 rbase md-off md-len rlen))
            (when (> (+ rlen md-len) (- +mp3-res-size+ 16))
              (let* ((keep (if (< rlen 1536) rlen 1536))
                     (drop (- rlen keep)))
                (declare (type u32 keep drop))
                (dotimes (i keep)
                  (setf (aref *mp3-res-buf* (+ rbase i)) (aref *mp3-res-buf* (+ rbase drop i))))
                (setq rlen keep)))
            (dotimes (i md-len)
              (setf (aref *mp3-res-buf* (+ rbase rlen i)) (aref src (+ md-off i))))
            (let ((new-rlen (+ rlen md-len)))
              (declare (type u32 new-rlen))
              ;; Zero-pad 8 bytes after reservoir payload so mp3-bs-peek32 needs zero end checks
              (dotimes (i 8)
                (setf (aref *mp3-res-buf* (logand (+ rbase new-rlen i) #xFFFF)) 0))
              (setf (aref *mp3-res-len* h) new-rlen)
              (setf (aref *mp3-out-ch* h) nch
                    (aref *mp3-out-rate* h) rate
                    (aref *mp3-out-samples* h) samples)
              (when (> md-begin rlen)
                (dotimes (ch nch)
                  (let ((pbase (+ (* h 2304) (* ch 1152))))
                    (declare (type u32 pbase))
                    (dotimes (i samples) (setf (aref *mp3-pcm* (+ pbase i)) 0))))
                (return-from mp3-decode-frame (the s32 samples)))
              (let ((start-byte (- rlen md-begin)))
                (declare (type u32 start-byte))
                (setq *mp3-bs-base* (+ rbase start-byte)
                      *mp3-bs-bit* 0
                      *mp3-bs-end* (* (- new-rlen start-byte) 8))
                (dotimes (gr ngr)
                  (dotimes (ch nch)
                    (let* ((gi (+ (* gr 2) ch))
                           (p23-end (+ *mp3-bs-bit* (aref *mp3-g-p23* gi)))
                           (is-ch (if (and (= ch 1) (= mode 1) (/= (logand mode-ext 1) 0)) 1 0)))
                      (declare (type u32 gi p23-end is-ch))
                      (if (= lsf 0)
                          (mp3-decode-scalefactors-m1 *mp3-res-buf* gr ch gi)
                          (mp3-decode-scalefactors-lsf *mp3-res-buf* ch gi is-ch))
                      (mp3-decode-huffman *mp3-res-buf* ch gi sr-idx p23-end)
                      (mp3-reorder ch gi sr-idx)))
                  (when (and (= nch 2) (= mode 1) (/= mode-ext 0))
                    (mp3-stereo gr lsf mode-ext sr-idx))
                  (dotimes (ch nch)
                    (let* ((gi (+ (* gr 2) ch))
                           (wsw (aref *mp3-g-wsw* gi))
                           (btype (if (/= wsw 0) (aref *mp3-g-btype* gi) 0))
                           (mixed (if (/= wsw 0) (aref *mp3-g-mixed* gi) 0))
                           (pcm-gr (+ (* h 2304) (* ch 1152) (* gr 576))))
                      (declare (type u32 gi wsw btype mixed pcm-gr))
                      (mp3-antialias ch gi)
                      (if (= btype 2)
                          (if (= mixed 0)
                              (mp3-imdct-short-all h ch)
                              (progn
                                (dotimes (sb 32)
                                  (let ((sb-bt (if (< sb 2) 0 2)))
                                    (declare (type u32 sb-bt))
                                    (mp3-imdct-subband h ch sb sb-bt)))
                                (setf (aref *mp3-prev-nz* (+ (* h 2) ch)) 32)))
                          (mp3-imdct-long-all h ch btype))
                      (mp3-synth-granule h ch pcm-gr))))
                (the s32 samples)))))))))
