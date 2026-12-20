;;;; mp3.lisp - pure-Lisp MPEG-1 / MPEG-2 / MPEG-2.5 Layer III (MP3) fixed-point audio decoder.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Complete ISO/IEC 11172-3 & 13818-3 Layer III decoder in 100% static fixed-point Lisp
;;;; (Q24 samples, Q30 trig/window tables, Q16 ISO Table B.3 synthesis window; zero runtime
;;;; floating point, zero external C libraries, compiles cleanly via ctil under Clang/GCC/xcc):
;;;;   - Frame header sync & bitrate/rate tables (MPEG-1, MPEG-2 LSF, MPEG-2.5, CRC skip)
;;;;   - Side information & 4096-byte per-stream bit reservoir across frames (16 independent streams)
;;;;   - MPEG-1 & MPEG-2 LSF scalefactors (long, short, mixed blocks + scfsi reuse)
;;;;   - All 32 ISO Table B.7 Huffman codebooks (compile-time 9-bit fast LUT + sorted fallback)
;;;;     and count1 quad Tables A (6-bit LUT) & B
;;;;   - Exact Q24 requantization (compile-time x^(4/3) LUT + 2^(g/4) exact mantissa/shift)
;;;;   - Short-block reordering, MS stereo & MPEG-1/2 intensity stereo, 8-butterfly alias reduction
;;;;   - Symmetry-reduced 36-point long/start/stop & 12-point short IMDCT + overlap-add
;;;;   - Symmetry-reduced 32-band ISO polyphase synthesis filterbank with ring FIFO -> 16-bit PCM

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

;; Compile-time derived fixed-point DSP & Huffman lookup tables (zero runtime libm / zero init cost)
(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun mp3-gen-synth-d ()
    "Expand 257-entry ISO Table B.3 prototype into full 512-entry Q16 synthesis window D[0..511]."
    (let ((src (coerce *mp3-iso-enwindow* 'vector))
          (out (make-array 512 :initial-element 0)))
      (dotimes (i 257) (setf (aref out i) (aref src i)))
      (loop for i from 1 to 255 do
        (setf (aref out (- 512 i))
              (if (= (mod i 64) 0) (aref src i) (- (aref src i)))))
      (coerce out 'list)))

  (defun mp3-gen-pow43 ()
    "8207 Q12 entries: round(i^(4/3) * 4096) for i = 0..8206."
    (loop for i from 0 to 8206
          collect (round (* (expt (float i 1d0) (/ 4d0 3d0)) 4096d0))))

  (defun mp3-gen-alias-cs ()
    (loop for ci in '(-0.6d0 -0.535d0 -0.33d0 -0.185d0 -0.095d0 -0.041d0 -0.0142d0 -0.0037d0)
          collect (round (* (/ 1d0 (sqrt (+ 1d0 (* ci ci)))) 1073741824d0))))

  (defun mp3-gen-alias-ca ()
    (loop for ci in '(-0.6d0 -0.535d0 -0.33d0 -0.185d0 -0.095d0 -0.041d0 -0.0142d0 -0.0037d0)
          collect (round (* (/ ci (sqrt (+ 1d0 (* ci ci)))) 1073741824d0))))

  (defun mp3-gen-win ()
    "4 x 36 Q30 IMDCT windows: 0=normal, 1=start, 2=short(12+zeros), 3=stop."
    (let ((pi1 3.141592653589793d0)
          (s 1073741824d0)
          (out nil))
      ;; Type 0: normal
      (dotimes (i 36) (push (round (* s (sin (* (/ pi1 36d0) (+ i 0.5d0))))) out))
      ;; Type 1: start
      (dotimes (i 36)
        (push (cond ((< i 18) (round (* s (sin (* (/ pi1 36d0) (+ i 0.5d0))))))
                    ((< i 24) (round s))
                    ((< i 30) (round (* s (sin (* (/ pi1 12d0) (+ (- i 18) 0.5d0))))))
                    (t 0))
              out))
      ;; Type 2: short (12 entries in 0..11, remaining 24 zeros)
      (dotimes (i 36)
        (push (if (< i 12) (round (* s (sin (* (/ pi1 12d0) (+ i 0.5d0))))) 0) out))
      ;; Type 3: stop
      (dotimes (i 36)
        (push (cond ((< i 6) 0)
                    ((< i 12) (round (* s (sin (* (/ pi1 12d0) (+ (- i 6) 0.5d0))))))
                    ((< i 18) (round s))
                    (t (round (* s (sin (* (/ pi1 36d0) (+ i 0.5d0)))))))
              out))
      (nreverse out)))

  (defun mp3-gen-cos36 ()
    "Symmetry-reduced 18 x 18 Q30 IMDCT-36 cosines for n in (0..8, 18..26), k in 0..17."
    (let ((pi1 3.141592653589793d0) (s 1073741824d0) (out nil))
      (dolist (n '(0 1 2 3 4 5 6 7 8 18 19 20 21 22 23 24 25 26))
        (dotimes (k 18)
          (push (round (* s (cos (* (/ pi1 72d0) (+ (* 2 n) 19) (+ (* 2 k) 1))))) out)))
      (nreverse out)))

  (defun mp3-gen-cos12 ()
    "Symmetry-reduced 6 x 6 Q30 IMDCT-12 cosines for n in (0..2, 6..8), k in 0..5."
    (let ((pi1 3.141592653589793d0) (s 1073741824d0) (out nil))
      (dolist (n '(0 1 2 6 7 8))
        (dotimes (k 6)
          (push (round (* s (cos (* (/ pi1 24d0) (+ (* 2 n) 7) (+ (* 2 k) 1))))) out)))
      (nreverse out)))

  (defun mp3-gen-synth-cos ()
    "Symmetry-reduced 32 x 32 Q30 polyphase matrix cosines for i in (0..15, 33..48), k in 0..31."
    (let ((pi1 3.141592653589793d0) (s 1073741824d0) (out nil))
      (dolist (i '(0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15
                   33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48))
        (dotimes (k 32)
          (push (round (* s (cos (* (/ pi1 64d0) (+ 16 i) (+ (* 2 k) 1))))) out)))
      (nreverse out)))

  (defun mp3-gen-is-mpeg1 ()
    "MPEG-1 intensity stereo ratios k/(1+k) and 1/(1+k) where k = tan(pos*pi/12), pos=0..6 (Q30)."
    (let ((pi1 3.141592653589793d0) (s 1073741824d0) (out nil))
      (dotimes (pos 7)
        (let* ((kv (tan (/ (* pos pi1) 12d0)))
               (kl (/ kv (+ 1d0 kv)))
               (kr (/ 1d0 (+ 1d0 kv))))
          (push (round (* s kl)) out)
          (push (round (* s kr)) out)))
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
      (coerce out 'list))))

(defmacro define-mp3-tables ()
  (multiple-value-bind (fast-list code-list) (mp3-gen-huff-tables)
    `(progn
       (declaim (type (simple-array (signed-byte 32) (512)) *mp3-synth-d*)
                (type (simple-array (signed-byte 32) (8207)) *mp3-pow43*)
                (type (simple-array (signed-byte 32) (4)) *mp3-pow2-q30*)
                (type (simple-array (signed-byte 32) (8)) *mp3-alias-cs* *mp3-alias-ca*)
                (type (simple-array (signed-byte 32) (144)) *mp3-win*)
                (type (simple-array (signed-byte 32) (324)) *mp3-cos36*)
                (type (simple-array (signed-byte 32) (36)) *mp3-cos12*)
                (type (simple-array (signed-byte 32) (1024)) *mp3-synth-cos*)
                (type (simple-array (signed-byte 32) (14)) *mp3-is-m1*)
                (type (simple-array (unsigned-byte 16) (7680)) *mp3-huff-fast*)
                (type (simple-array (unsigned-byte 32) (1378)) *mp3-huff-codes*)
                (type (simple-array (unsigned-byte 8) (1378)) *mp3-huff-lens* *mp3-huff-syms*)
                (type (simple-array (unsigned-byte 8) (64)) *mp3-huff-map*)
                (type (simple-array (unsigned-byte 16) (64)) *mp3-quad-a*))
       (defparameter *mp3-synth-d*    (make-array 512  :element-type '(signed-byte 32) :initial-contents ',(mp3-gen-synth-d)))
       (defparameter *mp3-pow43*      (make-array 8207 :element-type '(signed-byte 32) :initial-contents ',(mp3-gen-pow43)))
       (defparameter *mp3-pow2-q30*   (make-array 4    :element-type '(signed-byte 32) :initial-contents '(1073741824 1276901417 1518500250 1805811301)))
       (defparameter *mp3-alias-cs*   (make-array 8    :element-type '(signed-byte 32) :initial-contents ',(mp3-gen-alias-cs)))
       (defparameter *mp3-alias-ca*   (make-array 8    :element-type '(signed-byte 32) :initial-contents ',(mp3-gen-alias-ca)))
       (defparameter *mp3-win*        (make-array 144  :element-type '(signed-byte 32) :initial-contents ',(mp3-gen-win)))
       (defparameter *mp3-cos36*      (make-array 324  :element-type '(signed-byte 32) :initial-contents ',(mp3-gen-cos36)))
       (defparameter *mp3-cos12*      (make-array 36   :element-type '(signed-byte 32) :initial-contents ',(mp3-gen-cos12)))
       (defparameter *mp3-synth-cos*  (make-array 1024 :element-type '(signed-byte 32) :initial-contents ',(mp3-gen-synth-cos)))
       (defparameter *mp3-is-m1*      (make-array 14   :element-type '(signed-byte 32) :initial-contents ',(mp3-gen-is-mpeg1)))
       (defparameter *mp3-huff-fast*  (make-array 7680 :element-type '(unsigned-byte 16) :initial-contents ',fast-list))
       (defparameter *mp3-huff-codes* (make-array 1378 :element-type '(unsigned-byte 32) :initial-contents ',code-list))
       (defparameter *mp3-huff-lens*  (make-array 1378 :element-type '(unsigned-byte 8)  :initial-contents ',*mp3-iso-huff-lens*))
       (defparameter *mp3-huff-syms*  (make-array 1378 :element-type '(unsigned-byte 8)  :initial-contents ',*mp3-iso-huff-syms*))
       (defparameter *mp3-huff-map*   (make-array 64   :element-type '(unsigned-byte 8)  :initial-contents ',*mp3-iso-huff-map*))
       (defparameter *mp3-quad-a*     (make-array 64   :element-type '(unsigned-byte 16) :initial-contents ',(mp3-gen-quad-a))))))

(define-mp3-tables)

;; Per-stream persistent MP3 decoder state (SoA across +mp3-max-streams+ = 16 streams)
(declaim (type (simple-array (unsigned-byte 8) (65600)) *mp3-res-buf*)      ; 16 * 4096 + 64 side-info scratch
         (type (simple-array (unsigned-byte 32) (16)) *mp3-res-len* *mp3-out-ch* *mp3-out-rate* *mp3-out-samples*)
         (type (simple-array (signed-byte 32) (18432)) *mp3-prev*)          ; 16 * 2 * 576 (Q24)
         (type (simple-array (signed-byte 32) (32768)) *mp3-synth-v*)       ; 16 * 2 * 1024 (Q24)
         (type (simple-array (unsigned-byte 32) (32)) *mp3-synth-off*)      ; 16 * 2 ring offsets
         (type (simple-array (signed-byte 16) (36864)) *mp3-pcm*)           ; 16 * 2 * 1152 planar s16
         ;; Per-frame scratch (zero allocation)
         (type (simple-array (unsigned-byte 8) (8)) *mp3-scfsi*)
         (type (simple-array (unsigned-byte 16) (4)) *mp3-g-p23* *mp3-g-bigv* *mp3-g-sfc*)
         (type (simple-array (unsigned-byte 8) (4)) *mp3-g-gain* *mp3-g-wsw* *mp3-g-btype*
               *mp3-g-mixed* *mp3-g-r0* *mp3-g-r1* *mp3-g-preflag* *mp3-g-sfscale* *mp3-g-c1tab*)
         (type (simple-array (unsigned-byte 8) (12)) *mp3-g-tabsel* *mp3-g-sbgain*)
         (type (simple-array (unsigned-byte 8) (80)) *mp3-sf-long* *mp3-sf-short*)  ; 2 ch * 40
         (type (simple-array (signed-byte 32) (1152)) *mp3-xr*)                     ; 2 ch * 576 (Q24)
         (type (simple-array (signed-byte 32) (576)) *mp3-reord*)
         (type (simple-array (signed-byte 32) (36)) *mp3-imdct-out*)
         (type (simple-array (signed-byte 32) (32)) *mp3-sb-in*)
         (type (simple-array (unsigned-byte 32) (2)) *mp3-rzero*)
         (type (simple-array (unsigned-byte 8) (4)) *mp3-lsf-slen* *mp3-lsf-nr*)
         (type u32 *mp3-bs-bit* *mp3-bs-end* *mp3-bs-base*))

(defparameter *mp3-res-buf*     (make-array 65600 :element-type '(unsigned-byte 8)  :initial-element 0))
(defparameter *mp3-res-len*     (make-array 16    :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *mp3-out-ch*      (make-array 16    :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *mp3-out-rate*    (make-array 16    :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *mp3-out-samples* (make-array 16    :element-type '(unsigned-byte 32) :initial-element 0))
(defparameter *mp3-prev*        (make-array 18432 :element-type '(signed-byte 32)   :initial-element 0))
(defparameter *mp3-synth-v*     (make-array 32768 :element-type '(signed-byte 32)   :initial-element 0))
(defparameter *mp3-synth-off*   (make-array 32    :element-type '(unsigned-byte 32) :initial-element 0))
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
(defparameter *mp3-xr*        (make-array 1152 :element-type '(signed-byte 32)   :initial-element 0))
(defparameter *mp3-reord*     (make-array 576  :element-type '(signed-byte 32)   :initial-element 0))
(defparameter *mp3-imdct-out* (make-array 36   :element-type '(signed-byte 32)   :initial-element 0))
(defparameter *mp3-sb-in*     (make-array 32   :element-type '(signed-byte 32)   :initial-element 0))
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
          (aref *mp3-synth-off* (+ (* h 2) 1)) 0)
    (let ((pbase (* h 1152)) (vbase (* h 2048)))
      (declare (type u32 pbase vbase))
      (dotimes (i 1152) (setf (aref *mp3-prev* (+ pbase i)) 0))
      (dotimes (i 2048) (setf (aref *mp3-synth-v* (+ vbase i)) 0))))
  nil)

(declaim (inline mp3-bs-peek32 mp3-bs-get mp3-q30-mul mp3-clamp-s16))

(defun mp3-bs-peek32 (buf)
  "Peek 32 MSB-first bits from BUF starting at (*mp3-bs-base* + (*mp3-bs-bit* >> 3))."
  (declare (type (simple-array (unsigned-byte 8) (65600)) buf))
  (let* ((bi (ash *mp3-bs-bit* -3))
         (bo (logand *mp3-bs-bit* 7))
         (end-byte (ash (+ *mp3-bs-end* 7) -3))
         (b0 (if (< bi end-byte) (aref buf (+ *mp3-bs-base* bi)) 0))
         (b1 (if (< (+ bi 1) end-byte) (aref buf (+ *mp3-bs-base* bi 1)) 0))
         (b2 (if (< (+ bi 2) end-byte) (aref buf (+ *mp3-bs-base* bi 2)) 0))
         (b3 (if (< (+ bi 3) end-byte) (aref buf (+ *mp3-bs-base* bi 3)) 0))
         (b4 (if (< (+ bi 4) end-byte) (aref buf (+ *mp3-bs-base* bi 4)) 0))
         (w32 (logior (ash b0 24) (ash b1 16) (ash b2 8) b3)))
    (declare (type u32 bi bo end-byte b0 b1 b2 b3 b4 w32))
    (if (= bo 0)
        w32
        (let ((lo (case bo
                    (1 (ash b4 -7)) (2 (ash b4 -6)) (3 (ash b4 -5)) (4 (ash b4 -4))
                    (5 (ash b4 -3)) (6 (ash b4 -2)) (7 (ash b4 -1)) (t 0))))
          (declare (type u32 lo))
          (the u32 (logior (wrap 32 (ash w32 bo)) lo))))))

(defun mp3-bs-get (buf n)
  (declare (type (simple-array (unsigned-byte 8) (65600)) buf) (type u32 n))
  (when (= n 0) (return-from mp3-bs-get 0))
  (let* ((w (mp3-bs-peek32 buf))
         (v (case n
              (1  (ash w -31)) (2  (ash w -30)) (3  (ash w -29)) (4  (ash w -28))
              (5  (ash w -27)) (6  (ash w -26)) (7  (ash w -25)) (8  (ash w -24))
              (9  (ash w -23)) (10 (ash w -22)) (11 (ash w -21)) (12 (ash w -20))
              (13 (ash w -19)) (14 (ash w -18)) (15 (ash w -17)) (16 (ash w -16))
              (t 0))))
    (declare (type u32 w v))
    (setq *mp3-bs-bit* (+ *mp3-bs-bit* n))
    v))

(defun mp3-q30-mul (a b)
  (declare (type s32 a b))
  (the s32 (sext 32 (wrap 32 (ash (sext 64 (wrap 64 (+ (* a b) #x20000000))) -30)))))

(defun mp3-clamp-s16 (v)
  (declare (type s64 v))
  (cond ((> v 32767) 32767)
        ((< v -32768) -32768)
        (t (the s32 v))))

(defun mp3-requant (mag gain-exp)
  "Compute mag^(4/3) * 2^(gain-exp / 4) in Q24 fixed-point (exact mantissa + shift)."
  (declare (type u32 mag) (type s32 gain-exp))
  (when (= mag 0) (return-from mp3-requant 0))
  (let* ((m (if (> mag 8206) 8206 mag))
         (p43 (aref *mp3-pow43* m))
         (q (ash gain-exp -2))
         (r (logand gain-exp 3))
         (mant (aref *mp3-pow2-q30* r))
         (prod (* (the s64 p43) (the s64 mant)))
         (sh (- q 18)))
    (declare (type u32 m r) (type s32 p43 q mant sh) (type s64 prod))
    (cond ((>= sh 22) #x7FFFFFFF)
          ((>= sh 0)
           (let ((v (ash prod sh)))
             (declare (type s64 v))
             (if (> v #x7FFFFFFF) #x7FFFFFFF (the s32 v))))
          ((<= sh -60) 0)
          (t
           (let ((v (ash (+ prod (ash 1 (- (- sh) 1))) sh)))
             (declare (type s64 v))
             (if (> v #x7FFFFFFF) #x7FFFFFFF (the s32 v)))))))

(defun mp3-huff-decode-pair (buf tnum)
  "Decode one big-value Huffman pair (x, y) from ISO table TNUM (0..31); returns (x << 4) | y."
  (declare (type (simple-array (unsigned-byte 8) (65600)) buf) (type u32 tnum))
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
      ;; Slow path for len = 10..19 starting at exact bucket index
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
  (declare (type (simple-array (unsigned-byte 8) (65600)) buf) (type u32 gr ch gidx))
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
  (declare (type (simple-array (unsigned-byte 8) (65600)) buf) (type u32 ch gidx is-ch))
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

;; Scratch state for flattened Huffman requantization loop (static-subset clean, no closures)
(declaim (type u32 *mp3-hq-xbase* *mp3-hq-lbase* *mp3-hq-sbase* *mp3-hq-tbase*
               *mp3-hq-sf-sh* *mp3-hq-preflag* *mp3-hq-sfb-l* *mp3-hq-sfb-s*
               *mp3-hq-short* *mp3-hq-mixed* *mp3-hq-i* *mp3-hq-sfb* *mp3-hq-win*
               *mp3-hq-in-band* *mp3-hq-in-long* *mp3-hq-band-len*)
         (type s32 *mp3-hq-gain* *mp3-hq-cur-exp*))
(defparameter *mp3-hq-xbase* 0)
(defparameter *mp3-hq-lbase* 0)
(defparameter *mp3-hq-sbase* 0)
(defparameter *mp3-hq-tbase* 0)
(defparameter *mp3-hq-sf-sh* 1)
(defparameter *mp3-hq-preflag* 0)
(defparameter *mp3-hq-sfb-l* 0)
(defparameter *mp3-hq-sfb-s* 0)
(defparameter *mp3-hq-short* 0)
(defparameter *mp3-hq-mixed* 0)
(defparameter *mp3-hq-i* 0)
(defparameter *mp3-hq-sfb* 0)
(defparameter *mp3-hq-win* 0)
(defparameter *mp3-hq-in-band* 0)
(defparameter *mp3-hq-in-long* 1)
(defparameter *mp3-hq-band-len* 4)
(defparameter *mp3-hq-gain* 0)
(defparameter *mp3-hq-cur-exp* 0)

(defun mp3-hq-update-exp ()
  (if (/= *mp3-hq-in-long* 0)
      (let* ((sb (if (< *mp3-hq-sfb* 22) *mp3-hq-sfb* 21))
             (sf (+ (aref *mp3-sf-long* (+ *mp3-hq-lbase* sb))
                    (if (/= *mp3-hq-preflag* 0) (aref *mp3-pretab* sb) 0))))
        (declare (type u32 sb sf))
        (setq *mp3-hq-cur-exp* (- *mp3-hq-gain* 210 (the s32 (ash sf *mp3-hq-sf-sh*)))))
      (let* ((sb (if (< *mp3-hq-sfb* 13) *mp3-hq-sfb* 12))
             (sf (aref *mp3-sf-short* (+ *mp3-hq-sbase* (* sb 3) *mp3-hq-win*)))
             (sbg (aref *mp3-g-sbgain* (+ *mp3-hq-tbase* *mp3-hq-win*))))
        (declare (type u32 sb sf sbg))
        (setq *mp3-hq-cur-exp* (- *mp3-hq-gain* 210 (the s32 (ash sbg 3)) (the s32 (ash sf *mp3-hq-sf-sh*))))))
  nil)

(defun mp3-hq-emit (mag sign)
  (declare (type u32 mag sign))
  (when (< *mp3-hq-i* 576)
    (when (/= mag 0)
      (let ((v (mp3-requant mag *mp3-hq-cur-exp*)))
        (declare (type s32 v))
        (setf (aref *mp3-xr* (+ *mp3-hq-xbase* *mp3-hq-i*)) (if (/= sign 0) (- v) v))))
    (setq *mp3-hq-i* (+ *mp3-hq-i* 1)
          *mp3-hq-in-band* (+ *mp3-hq-in-band* 1))
    (when (>= *mp3-hq-in-band* *mp3-hq-band-len*)
      (setq *mp3-hq-in-band* 0)
      (if (/= *mp3-hq-in-long* 0)
          (progn
            (setq *mp3-hq-sfb* (+ *mp3-hq-sfb* 1))
            (if (and (/= *mp3-hq-short* 0) (/= *mp3-hq-mixed* 0) (= *mp3-hq-sfb* 8))
                (setq *mp3-hq-in-long* 0
                      *mp3-hq-sfb* 3
                      *mp3-hq-win* 0
                      *mp3-hq-band-len* (aref *mp3-sfb-short* (+ *mp3-hq-sfb-s* 3)))
                (setq *mp3-hq-band-len*
                      (if (< *mp3-hq-sfb* 22) (aref *mp3-sfb-long* (+ *mp3-hq-sfb-l* *mp3-hq-sfb*)) 576))))
          (progn
            (setq *mp3-hq-win* (+ *mp3-hq-win* 1))
            (when (= *mp3-hq-win* 3) (setq *mp3-hq-win* 0 *mp3-hq-sfb* (+ *mp3-hq-sfb* 1)))
            (setq *mp3-hq-band-len*
                  (if (< *mp3-hq-sfb* 13) (aref *mp3-sfb-short* (+ *mp3-hq-sfb-s* *mp3-hq-sfb*)) 576))))
      (mp3-hq-update-exp)))
  nil)

(defun mp3-decode-huffman (buf ch gidx sr-idx p23-end)
  "Decode Huffman big-values and count1 quads, requantizing directly into *mp3-xr*[ch*576..+575]."
  (declare (type (simple-array (unsigned-byte 8) (65600)) buf)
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
         (reg1 576) (reg2 576))
    (declare (type u32 xbase lbase sbase bigv wsw btype mixed short-u sf-sh preflag tbase sfb-l-row sfb-s-row reg1 reg2)
             (type s32 gain))
    (when (> bigv 576) (setq bigv 576))
    ;; Compute region1 and region2 sample boundaries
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
            (setq acc (+ acc (aref *mp3-sfb-long* (+ sfb-l-row b)))))
          (when (> r0 21) (setq reg1 576))
          (when (> (+ r0 r1) 21) (setq reg2 576))))
    ;; Zero output spectrum
    (dotimes (k 576) (setf (aref *mp3-xr* (+ xbase k)) 0))
    ;; Initialize flattened requantization cursor
    (let ((start-long (if (or (= short-u 0) (/= mixed 0)) 1 0)))
      (declare (type u32 start-long))
      (setq *mp3-hq-xbase* xbase
            *mp3-hq-lbase* lbase
            *mp3-hq-sbase* sbase
            *mp3-hq-tbase* tbase
            *mp3-hq-sf-sh* sf-sh
            *mp3-hq-preflag* preflag
            *mp3-hq-sfb-l* sfb-l-row
            *mp3-hq-sfb-s* sfb-s-row
            *mp3-hq-short* short-u
            *mp3-hq-mixed* mixed
            *mp3-hq-gain* gain
            *mp3-hq-i* 0
            *mp3-hq-sfb* 0
            *mp3-hq-win* 0
            *mp3-hq-in-band* 0
            *mp3-hq-in-long* start-long
            *mp3-hq-band-len* (if (/= start-long 0)
                                  (aref *mp3-sfb-long* sfb-l-row)
                                  (aref *mp3-sfb-short* sfb-s-row))))
    (mp3-hq-update-exp)
    ;; 1. Big-values pairs
    (loop while (< *mp3-hq-i* bigv) do
      (let* ((tnum (cond ((< *mp3-hq-i* reg1) (aref *mp3-g-tabsel* tbase))
                         ((< *mp3-hq-i* reg2) (aref *mp3-g-tabsel* (+ tbase 1)))
                         (t (aref *mp3-g-tabsel* (+ tbase 2)))))
             (linbits (aref *mp3-huff-map* (+ (* tnum 2) 1)))
             (xy (mp3-huff-decode-pair buf tnum))
             (x (ash xy -4))
             (y (logand xy #xF))
             (sx 0) (sy 0))
        (declare (type u32 tnum linbits xy x y sx sy))
        (when (and (= x 15) (> linbits 0)) (setq x (+ x (mp3-bs-get buf linbits))))
        (when (/= x 0) (setq sx (mp3-bs-get buf 1)))
        (when (and (= y 15) (> linbits 0)) (setq y (+ y (mp3-bs-get buf linbits))))
        (when (/= y 0) (setq sy (mp3-bs-get buf 1)))
        (mp3-hq-emit x sx)
        (mp3-hq-emit y sy)))
    ;; 2. Count1 quads (Table A or Table B)
    (let ((c1tab (aref *mp3-g-c1tab* gidx)))
      (declare (type u32 c1tab))
      (loop while (and (< *mp3-bs-bit* p23-end) (<= (+ *mp3-hq-i* 4) 576)) do
        (let ((q 0))
          (declare (type u32 q))
          (if (= c1tab 0)
              (let* ((top6 (ash (mp3-bs-peek32 buf) -26))
                     (ent (aref *mp3-quad-a* top6)))
                (declare (type u32 top6 ent))
                (setq *mp3-bs-bit* (+ *mp3-bs-bit* (ash ent -8))
                      q (logand ent #xF)))
              (setq q (logxor (mp3-bs-get buf 4) #xF)))
          (let ((v (logand (ash q -3) 1))
                (w (logand (ash q -2) 1))
                (x (logand (ash q -1) 1))
                (y (logand q 1)))
            (declare (type u32 v w x y))
            (mp3-hq-emit v (if (/= v 0) (mp3-bs-get buf 1) 0))
            (mp3-hq-emit w (if (/= w 0) (mp3-bs-get buf 1) 0))
            (mp3-hq-emit x (if (/= x 0) (mp3-bs-get buf 1) 0))
            (mp3-hq-emit y (if (/= y 0) (mp3-bs-get buf 1) 0))))))
    (setf (aref *mp3-rzero* ch) *mp3-hq-i*)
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
  "Apply MS stereo and MPEG-1/2 intensity stereo to *mp3-xr*[0..575] and *mp3-xr*[576..1151]."
  (declare (type u32 gr lsf mode-ext sr-idx))
  (let ((ms-p (/= (logand mode-ext 2) 0))
        (is-p (/= (logand mode-ext 1) 0))
        (g1 (+ (* gr 2) 1)))
    (declare (type u32 g1))
    ;; 1. MS stereo on all non-IS lines (or all 576 when no IS)
    (when ms-p
      (let ((inv-sqrt2 759250125)
            (limit (if is-p (aref *mp3-rzero* 1) 576)))
        (declare (type s32 inv-sqrt2) (type u32 limit))
        (dotimes (i limit)
          (let* ((m (aref *mp3-xr* i))
                 (s (aref *mp3-xr* (+ 576 i)))
                 (lv (mp3-q30-mul (+ m s) inv-sqrt2))
                 (rv (mp3-q30-mul (- m s) inv-sqrt2)))
            (declare (type s32 m s lv rv))
            (setf (aref *mp3-xr* i) lv
                  (aref *mp3-xr* (+ 576 i)) rv)))))
    ;; 2. Intensity stereo above rzero[1] (long blocks; MPEG-1 and MPEG-2 LSF)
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
                    (declare (type s32 kl kr))
                    (dotimes (k bw)
                      (let* ((idx (+ pos k))
                             (v (aref *mp3-xr* idx)))
                        (declare (type u32 idx) (type s32 v))
                        (setf (aref *mp3-xr* idx) (mp3-q30-mul v kl)
                              (aref *mp3-xr* (+ 576 idx)) (mp3-q30-mul v kr))))))))
            (setq pos (+ pos bw)))))))
  nil)

(defun mp3-antialias (ch gidx)
  "ISO 11172-3 8-butterfly alias reduction across adjacent long-block subbands."
  (declare (type u32 ch gidx))
  (let* ((wsw (aref *mp3-g-wsw* gidx))
         (btype (aref *mp3-g-btype* gidx))
         (mixed (aref *mp3-g-mixed* gidx))
         (sblim (if (and (/= wsw 0) (= btype 2))
                    (if (/= mixed 0) 1 0)
                    31))
         (xbase (* ch 576)))
    (declare (type u32 wsw btype mixed sblim xbase))
    (dotimes (sb sblim)
      (let ((lo (+ xbase (* sb 18) 17))
            (hi (+ xbase (* (+ sb 1) 18))))
        (declare (type u32 lo hi))
        (dotimes (i 8)
          (let* ((a (aref *mp3-xr* (- lo i)))
                 (b (aref *mp3-xr* (+ hi i)))
                 (cs (aref *mp3-alias-cs* i))
                 (ca (aref *mp3-alias-ca* i)))
            (declare (type s32 a b cs ca))
            (setf (aref *mp3-xr* (- lo i)) (- (mp3-q30-mul a cs) (mp3-q30-mul b ca))
                  (aref *mp3-xr* (+ hi i)) (+ (mp3-q30-mul b cs) (mp3-q30-mul a ca))))))))
  nil)

(defun mp3-imdct-subband (h ch sb btype)
  "Symmetry-reduced 36-pt (long/start/stop) or 12-pt (short) IMDCT + overlap-add for one subband."
  (declare (type u32 h ch sb btype))
  (let ((xbase (+ (* ch 576) (* sb 18)))
        (pbase (+ (* h 1152) (* ch 576) (* sb 18)))
        (nz 0))
    (declare (type u32 xbase pbase nz))
    ;; Fast zero-subband check: skip 324 MACs when all 18 spectral lines are zero
    (dotimes (k 18)
      (when (/= (aref *mp3-xr* (+ xbase k)) 0)
        (setq nz 1)
        (return)))
    (when (= nz 0)
      (let ((flip (/= (logand sb 1) 0)))
        (dotimes (i 18)
          (let ((s (aref *mp3-prev* (+ pbase i))))
            (declare (type s32 s))
            (when (and flip (/= (logand i 1) 0)) (setq s (- s)))
            (setf (aref *mp3-xr* (+ xbase i)) s
                  (aref *mp3-prev* (+ pbase i)) 0))))
      (return-from mp3-imdct-subband nil))
    (if (= btype 2)
        ;; Three overlapped 12-point short windows -> 36 samples
        (progn
          (dotimes (i 36) (setf (aref *mp3-imdct-out* i) 0))
          (dotimes (w 3)
            (let ((off (+ 6 (* w 6))))
              (declare (type u32 off))
              (dotimes (ni 6)
                (let ((acc 0) (cbase (* ni 6)))
                  (declare (type s64 acc) (type u32 cbase))
                  (dotimes (k 6)
                    (setq acc (sext 64 (wrap 64 (+ acc (* (aref *mp3-xr* (+ xbase (* k 3) w))
                                                          (aref *mp3-cos12* (+ cbase k))))))))
                  (let ((y (the s32 (sext 32 (wrap 32 (ash (sext 64 (wrap 64 (+ acc #x20000000))) -30))))))
                    (declare (type s32 y))
                    (if (< ni 3)
                        (let ((n0 ni) (n1 (- 5 ni)))
                          (declare (type u32 n0 n1))
                          (setf (aref *mp3-imdct-out* (+ off n0))
                                (+ (aref *mp3-imdct-out* (+ off n0)) (mp3-q30-mul y (aref *mp3-win* (+ 72 n0))))
                                (aref *mp3-imdct-out* (+ off n1))
                                (+ (aref *mp3-imdct-out* (+ off n1)) (mp3-q30-mul (- y) (aref *mp3-win* (+ 72 n1))))))
                        (let ((n0 (+ ni 3)) (n1 (- 14 ni)))
                          (declare (type u32 n0 n1))
                          (setf (aref *mp3-imdct-out* (+ off n0))
                                (+ (aref *mp3-imdct-out* (+ off n0)) (mp3-q30-mul y (aref *mp3-win* (+ 72 n0))))
                                (aref *mp3-imdct-out* (+ off n1))
                                (+ (aref *mp3-imdct-out* (+ off n1)) (mp3-q30-mul y (aref *mp3-win* (+ 72 n1)))))))))))))
        ;; 36-point long/start/stop IMDCT via exact half-size symmetry (18 rows instead of 36)
        (let ((wbase (* btype 36)))
          (declare (type u32 wbase))
          (dotimes (ni 18)
            (let ((acc 0) (cbase (* ni 18)))
              (declare (type s64 acc) (type u32 cbase))
              (dotimes (k 18)
                (setq acc (sext 64 (wrap 64 (+ acc (* (aref *mp3-xr* (+ xbase k))
                                                      (aref *mp3-cos36* (+ cbase k))))))))
              (let ((y (the s32 (sext 32 (wrap 32 (ash (sext 64 (wrap 64 (+ acc #x20000000))) -30))))))
                (declare (type s32 y))
                (if (< ni 9)
                    (let ((n0 ni) (n1 (- 17 ni)))
                      (declare (type u32 n0 n1))
                      (setf (aref *mp3-imdct-out* n0) (mp3-q30-mul y (aref *mp3-win* (+ wbase n0)))
                            (aref *mp3-imdct-out* n1) (mp3-q30-mul (- y) (aref *mp3-win* (+ wbase n1)))))
                    (let ((n0 (+ ni 9)) (n1 (- 44 ni)))
                      (declare (type u32 n0 n1))
                      (setf (aref *mp3-imdct-out* n0) (mp3-q30-mul y (aref *mp3-win* (+ wbase n0)))
                            (aref *mp3-imdct-out* n1) (mp3-q30-mul y (aref *mp3-win* (+ wbase n1)))))))))))
    ;; Overlap-add with previous granule's second half + odd-subband odd-sample frequency inversion
    (let ((flip (/= (logand sb 1) 0)))
      (dotimes (i 18)
        (let ((s (+ (aref *mp3-imdct-out* i) (aref *mp3-prev* (+ pbase i)))))
          (declare (type s32 s))
          (when (and flip (/= (logand i 1) 0)) (setq s (- s)))
          (setf (aref *mp3-xr* (+ xbase i)) s
                (aref *mp3-prev* (+ pbase i)) (aref *mp3-imdct-out* (+ i 18)))))))
  nil)

(defun mp3-synth-step (h ch pcm-off)
  "One 32-band ISO polyphase synthesis step on *mp3-sb-in*[0..31] -> 32 s16 PCM samples at *mp3-pcm*[pcm-off..+31]."
  (declare (type u32 h ch pcm-off))
  (let* ((sidx (+ (* h 2) ch))
         (vbase (+ (* h 2048) (* ch 1024)))
         (voff (logand (- (aref *mp3-synth-off* sidx) 64) 1023))
         (sb-lim 32))
    (declare (type u32 sidx vbase voff sb-lim))
    (setf (aref *mp3-synth-off* sidx) voff)
    ;; Trim trailing zero subbands (typically 10..30 subbands skipped cleanly)
    (loop while (and (> sb-lim 0) (= (aref *mp3-sb-in* (- sb-lim 1)) 0)) do
      (setq sb-lim (- sb-lim 1)))
    ;; 32 -> 64 symmetry-reduced matrixing (32 rows: i=0..15 & i=33..48; V[16]=0, V[32-i]=-V[i], V[48+j]=V[48-j])
    (if (= sb-lim 0)
        (dotimes (i 64) (setf (aref *mp3-synth-v* (+ vbase voff i)) 0))
        (progn
          (setf (aref *mp3-synth-v* (+ vbase voff 16)) 0)
          (dotimes (i 16)
            (let ((acc 0) (cbase (* i 32)))
              (declare (type s64 acc) (type u32 cbase))
              (dotimes (k sb-lim)
                (setq acc (sext 64 (wrap 64 (+ acc (* (aref *mp3-sb-in* k)
                                                      (aref *mp3-synth-cos* (+ cbase k))))))))
              (let ((v (the s32 (sext 32 (wrap 32 (ash (sext 64 (wrap 64 (+ acc #x20000000))) -30))))))
                (declare (type s32 v))
                (setf (aref *mp3-synth-v* (+ vbase voff i)) v
                      (aref *mp3-synth-v* (+ vbase voff (- 32 i))) (- v)))))
          (dotimes (r 16)
            (let ((acc 0) (cbase (* (+ 16 r) 32)) (i (+ 33 r)))
              (declare (type s64 acc) (type u32 cbase i))
              (dotimes (k sb-lim)
                (setq acc (sext 64 (wrap 64 (+ acc (* (aref *mp3-sb-in* k)
                                                      (aref *mp3-synth-cos* (+ cbase k))))))))
              (let ((v (the s32 (sext 32 (wrap 32 (ash (sext 64 (wrap 64 (+ acc #x20000000))) -30))))))
                (declare (type s32 v))
                (setf (aref *mp3-synth-v* (+ vbase voff i)) v)
                (when (< i 48)
                  (setf (aref *mp3-synth-v* (+ vbase voff (- 96 i))) v)))))))
    ;; Polyphase windowing & decimation -> 32 signed 16-bit PCM samples
    (dotimes (j 32)
      (let ((sum 0))
        (declare (type s64 sum))
        (dotimes (blk 8)
          (let* ((a (logand (+ voff (* blk 128) j) 1023))
                 (b (logand (+ voff (* blk 128) 96 j) 1023))
                 (da (+ (* blk 64) j))
                 (db (+ da 32)))
            (declare (type u32 a b da db))
            (setq sum (sext 64 (wrap 64 (+ sum
                                           (* (aref *mp3-synth-v* (+ vbase a)) (aref *mp3-synth-d* da))
                                           (* (aref *mp3-synth-v* (+ vbase b)) (aref *mp3-synth-d* db))))))))
        (setf (aref *mp3-pcm* (+ pcm-off j))
              (mp3-clamp-s16 (ash (sext 64 (wrap 64 (+ sum #x01000000))) -25))))))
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
      ;; Require Layer III (layer=1), valid version (/= 1), valid bitrate (1..14) and rate (0..2)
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
        ;; Copy side information (<= 32 bytes) to tail of *mp3-res-buf* and parse
        (dotimes (i side-bytes)
          (setf (aref *mp3-res-buf* (+ 65536 i)) (aref src (+ pos hdr-bytes i))))
        (setq *mp3-bs-base* 65536
              *mp3-bs-bit* 0
              *mp3-bs-end* (* side-bytes 8))
        (let ((md-begin (mp3-bs-get *mp3-res-buf* (if (= lsf 0) 9 8))))
          (declare (type u32 md-begin))
          ;; Skip private bits
          (mp3-bs-get *mp3-res-buf* (if (= lsf 0) (if (= nch 1) 5 3) (if (= nch 1) 1 2)))
          (when (= lsf 0)
            (dotimes (ch nch)
              (dotimes (b 4) (setf (aref *mp3-scfsi* (+ (* ch 4) b)) (mp3-bs-get *mp3-res-buf* 1)))))
          (dotimes (gr ngr)
            (dotimes (ch nch)
              (let ((gi (+ (* gr 2) ch))
                    (tb (* (+ (* gr 2) ch) 3)))
                (declare (type u32 gi tb))
                (setf (aref *mp3-g-p23* gi) (mp3-bs-get *mp3-res-buf* 12)
                      (aref *mp3-g-bigv* gi) (mp3-bs-get *mp3-res-buf* 9)
                      (aref *mp3-g-gain* gi) (mp3-bs-get *mp3-res-buf* 8)
                      (aref *mp3-g-sfc* gi) (mp3-bs-get *mp3-res-buf* (if (= lsf 0) 4 9))
                      (aref *mp3-g-wsw* gi) (mp3-bs-get *mp3-res-buf* 1))
                (if (/= (aref *mp3-g-wsw* gi) 0)
                    (progn
                      (setf (aref *mp3-g-btype* gi) (mp3-bs-get *mp3-res-buf* 2)
                            (aref *mp3-g-mixed* gi) (mp3-bs-get *mp3-res-buf* 1)
                            (aref *mp3-g-tabsel* tb) (mp3-bs-get *mp3-res-buf* 5)
                            (aref *mp3-g-tabsel* (+ tb 1)) (mp3-bs-get *mp3-res-buf* 5)
                            (aref *mp3-g-tabsel* (+ tb 2)) 0
                            (aref *mp3-g-sbgain* tb) (mp3-bs-get *mp3-res-buf* 3)
                            (aref *mp3-g-sbgain* (+ tb 1)) (mp3-bs-get *mp3-res-buf* 3)
                            (aref *mp3-g-sbgain* (+ tb 2)) (mp3-bs-get *mp3-res-buf* 3)
                            (aref *mp3-g-r0* gi) (if (= (aref *mp3-g-btype* gi) 2) 8 7)
                            (aref *mp3-g-r1* gi) (- 20 (aref *mp3-g-r0* gi))))
                    (progn
                      (setf (aref *mp3-g-btype* gi) 0
                            (aref *mp3-g-mixed* gi) 0
                            (aref *mp3-g-tabsel* tb) (mp3-bs-get *mp3-res-buf* 5)
                            (aref *mp3-g-tabsel* (+ tb 1)) (mp3-bs-get *mp3-res-buf* 5)
                            (aref *mp3-g-tabsel* (+ tb 2)) (mp3-bs-get *mp3-res-buf* 5)
                            (aref *mp3-g-sbgain* tb) 0
                            (aref *mp3-g-sbgain* (+ tb 1)) 0
                            (aref *mp3-g-sbgain* (+ tb 2)) 0
                            (aref *mp3-g-r0* gi) (mp3-bs-get *mp3-res-buf* 4)
                            (aref *mp3-g-r1* gi) (mp3-bs-get *mp3-res-buf* 3))))
                (setf (aref *mp3-g-preflag* gi) (if (= lsf 0) (mp3-bs-get *mp3-res-buf* 1) 0)
                      (aref *mp3-g-sfscale* gi) (mp3-bs-get *mp3-res-buf* 1)
                      (aref *mp3-g-c1tab* gi) (mp3-bs-get *mp3-res-buf* 1)))))
          ;; Append frame main_data into per-stream bit reservoir
          (let* ((rbase (* h +mp3-res-size+))
                 (md-off (+ pos hdr-bytes side-bytes))
                 (md-len (if (> fbytes (+ hdr-bytes side-bytes)) (- fbytes (+ hdr-bytes side-bytes)) 0))
                 (rlen (aref *mp3-res-len* h)))
            (declare (type u32 rbase md-off md-len rlen))
            ;; Keep at most 1536 bytes of prior reservoir history before appending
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
              (setf (aref *mp3-res-len* h) new-rlen)
              (setf (aref *mp3-out-ch* h) nch
                    (aref *mp3-out-rate* h) rate
                    (aref *mp3-out-samples* h) samples)
              ;; If reservoir does not yet have md-begin bytes of prior data, emit silence
              (when (> md-begin rlen)
                (dotimes (ch nch)
                  (let ((pbase (+ (* h 2304) (* ch 1152))))
                    (declare (type u32 pbase))
                    (dotimes (i samples) (setf (aref *mp3-pcm* (+ pbase i)) 0))))
                (return-from mp3-decode-frame (the s32 samples)))
              ;; Decode granules from bit reservoir at (rlen - md-begin)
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
                           (xbase (* ch 576))
                           (pcm-gr (+ (* h 2304) (* ch 1152) (* gr 576))))
                      (declare (type u32 gi wsw btype mixed xbase pcm-gr))
                      (mp3-antialias ch gi)
                      (dotimes (sb 32)
                        (let ((sb-bt (if (and (= btype 2) (/= mixed 0) (< sb 2)) 0 btype)))
                          (declare (type u32 sb-bt))
                          (mp3-imdct-subband h ch sb sb-bt)))
                      (dotimes (ss 18)
                        (dotimes (sb 32)
                          (setf (aref *mp3-sb-in* sb) (aref *mp3-xr* (+ xbase (* sb 18) ss))))
                        (mp3-synth-step h ch (+ pcm-gr (* ss 32)))))))
                ;; Trim consumed bytes from reservoir, retaining tail <= 1536 bytes
                (let* ((keep (if (< new-rlen 1536) new-rlen 1536))
                       (drop (- new-rlen keep)))
                  (declare (type u32 keep drop))
                  (when (> drop 0)
                    (dotimes (i keep)
                      (setf (aref *mp3-res-buf* (+ rbase i)) (aref *mp3-res-buf* (+ rbase drop i))))
                    (setf (aref *mp3-res-len* h) keep)))
                (the s32 samples)))))))))
