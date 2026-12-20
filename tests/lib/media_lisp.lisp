;;;; media_lisp.lisp - pure-Lisp media backend tests (src/lib/media/{yuv,jpeg,mp3,backend}.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Evaluated (lib_media_lisp) and lowered to C (lower_lib_media_lisp); both print the same.
;;;; Exercises YUV/NV12/Grey/RGB -> MEDIA-PIXEL-{ARGB,RGBA,RGB,GREY,BGRA,RGB565} across BT.601/709/2020
;;;; and full/limited range, real 16x8 JPEG decode (all pixel formats + packed plane readback),
;;;; real 3-frame stereo 440Hz/660Hz MP3 decode (bit reservoir, MS stereo, IMDCT, polyphase filterbank),
;;;; interleaved multi-stream staging, and error/refusal handling.

(in-package :lib)

(declaim (type (simple-array (unsigned-byte 8) (273)) *mlt-jpg*)
         (type (simple-array (unsigned-byte 8) (1152)) *mlt-mp3*))

(defparameter *mlt-jpg*
  (make-array 273 :element-type '(unsigned-byte 8) :initial-contents
   '(
    #xFF #xD8 #xFF #xFE #x00 #x10 #x4C #x61 #x76 #x63 #x36 #x32 #x2E #x32 #x38 #x2E
    #x31 #x30 #x33 #x00 #xFF #xDB #x00 #x43 #x00 #x08 #x04 #x04 #x04 #x04 #x04 #x05
    #x05 #x05 #x05 #x05 #x05 #x06 #x06 #x06 #x06 #x06 #x06 #x06 #x06 #x06 #x06 #x06
    #x06 #x06 #x07 #x07 #x07 #x08 #x08 #x08 #x07 #x07 #x07 #x06 #x06 #x07 #x07 #x08
    #x08 #x08 #x08 #x09 #x09 #x09 #x08 #x08 #x08 #x08 #x09 #x09 #x0A #x0A #x0A #x0C
    #x0C #x0B #x0B #x0E #x0E #x0E #x11 #x11 #x14 #xFF #xC4 #x00 #x5E #x00 #x01 #x01
    #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x05 #x07
    #x01 #x01 #x01 #x01 #x01 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00
    #x00 #x06 #x05 #x04 #x07 #x10 #x00 #x02 #x03 #x01 #x01 #x00 #x00 #x00 #x00 #x00
    #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x05 #x07 #x23 #xA2 #x32 #x42 #x11 #x00 #x02
    #x02 #x01 #x05 #x01 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x06
    #x04 #x23 #x41 #x31 #x32 #xA1 #x81 #x51 #x42 #xFF #xC0 #x00 #x11 #x08 #x00 #x08
    #x00 #x10 #x03 #x01 #x12 #x00 #x02 #x12 #x00 #x03 #x12 #x00 #xFF #xDA #x00 #x0C
    #x03 #x01 #x00 #x02 #x11 #x03 #x11 #x00 #x3F #x00 #x01 #x4C #x55 #xCD #x19 #x28
    #x4A #x7C #x94 #x66 #x38 #x6B #x67 #x21 #xA9 #x99 #x20 #xAD #xBE #xEC #xB7 #xCC
    #x84 #x16 #xFE #x3A #x03 #x53 #x15 #x73 #x46 #x4A #x12 #x9F #x26 #xF9 #x8E #x1A
    #xD9 #xC8 #x6A #x66 #x4E #xDE #xB6 #xFB #xB2 #xDF #x32 #x10 #x5B #xF8 #xE8 #xFF
    #xD9)))

(defparameter *mlt-mp3*
  (make-array 1152 :element-type '(unsigned-byte 8) :initial-contents
   '(
    #xFF #xFB #x94 #x04 #x00 #x00 #x02 #x91 #x10 #xCE #x95 #x68 #xC0 #x00 #x51 #xA2
    #x19 #xD2 #xAC #xA4 #x00 #x0B #x78 #x7D #x4D #xB9 #xB6 #x80 #x01 #x6E #x8F #xAA
    #x77 #x34 #xD0 #x00 #x07 #xAA #xF3 #x56 #xA4 #xD2 #x9D #x32 #x61 #x53 #x98 #xC7
    #x20 #x35 #xCE #x8E #x04 #x03 #x74 #xC0 #xCF #x0A #x16 #x06 #xCA #xD2 #x1D #x07
    #xD2 #x2D #x63 #xB1 #x37 #x2E #x1F #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x20 #x82
    #x17 #x64 #xC9 #x93 #x4C #x1F #x78 #x80 #x10 #x04 #x31 #x38 #x3F #xC1 #x07 #x4E
    #x74 #xFB #xBA #x7D #xDD #x3E #xEE #x9F #xE2 #x00 #x18 #x3F #x87 #xC1 #x03 #x95
    #x00 #xC3 #xFC #x10 #xE9 #xF7 #x03 #xD5 #x79 #x86 #x19 #x8A #x39 #x92 #x49 #x92
    #x49 #x8E #x19 #x7C #xDD #x20 #x01 #x86 #xE4 #x07 #xEF #x27 #xBE #x27 #x3B #x66
    #x88 #xE5 #xAF #x58 #xEC #xED #xAF #xBB #xE1 #x81 #x40 #x20 #x08 #x06 #x05 #x04
    #x88 #x18 #x9C #xD1 #xA3 #x46 #xD8 #x3E #xF1 #x00 #x20 #x08 #x62 #x70 #x7F #x82
    #x0E #x9C #xE9 #xF7 #x74 #xFB #xBA #x7D #xDD #x3F #xCA #x00 #xC1 #xFC #x3E #x08
    #x1C #xA8 #x06 #x1F #xE0 #x87 #x4F #xB8 #x00 #x00 #xB2 #xC0 #x20 #x0C #x08 #x04
    #x01 #x81 #x00 #xC0 #x00 #x01 #x23 #x86 #x9F #x8C #x0C #x05 #x35 #x1D #xD1 #xD0
    #x33 #x44 #xF3 #x38 #x20 #xD6 #x04 #x0E #xAD #xD9 #xA8 #x87 #xF9 #x91 #x8A #x18
    #x88 #x94 #x53 #xDE #x5E #x02 #x3A #x03 #xA7 #xC0 #x72 #x89 #x30 #x5E #xBF #x12
    #xE2 #x44 #x7A #xFE #x30 #xA4 #x90 #xF6 #x1E #xC6 #x3F #xF9 #x74 #x91 #x32 #x2F
    #x17 #x8E #xFC #xA8 #x48 #x1A #x12 #xFF #x09 #x03 #x42 #x50 #x97 #xF8 #x34 #x25
    #x09 #x03 #x42 #x52 #x50 #x02 #xCD #x80 #x80 #x60 #x30 #x14 #x08 #x06 #x03 #x80
    #x00 #x4A #xA0 #x68 #x09 #x84 #x77 #x94 #xA4 #xB0 #x97 #x63 #x22 #x48 #xCA #x6F
    #x0C #xB2 #x66 #x39 #x19 #xF0 #x66 #x44 #x21 #x89 #x10 #xA2 #x13 #xE1 #x88 #x9E
    #x50 #x19 #xA0 #x07 #x1F #x09 #xE8 #xEE #x18 #x6F #xC2 #x7C #x38 #x44 #xC7 #xF1
    #x19 #x24 #x87 #xB0 #xE2 #x26 #xFF #xE5 #xD2 #xE9 #x91 #x78 #xBC #x77 #xE5 #x42
    #x40 #xD0 #x97 #xF8 #x48 #x1A #x12 #x84 #xBF #xC1 #xA1 #x28 #x48 #x1A #x12 #x80
    #xFF #xFB #x94 #x04 #x00 #x08 #x82 #x96 #x08 #x44 #x47 #x7C #x00 #x00 #x55 #x42
    #x88 #xA6 #xEF #xB4 #x00 #x08 #x8C #x23 #x10 #x2E #xFF #x82 #x41 #x2F #x8A #x22
    #xA5 #xAF #xD4 #x88 #x00 #x00 #x23 #x8A #x30 #x0E #x40 #x9E #x30 #x46 #xC1 #x9C
    #x30 #x50 #xC0 #xE3 #x30 #x88 #x82 #x1B #x31 #x73 #x9B #x57 #x39 #x34 #x5D #x12
    #x33 #x0B #xC6 #x6E #x31 #x26 #xC3 #x52 #x30 #x58 #xC0 #x95 #x30 #x17 #x40 #xD1
    #x30 #x57 #x81 #x33 #x30 #x3E #x80 #xF5 #x30 #x3B #x00 #x1F #x0C #x01 #x96 #x33
    #x50 #x28 #xB5 #xED #xED #x27 #xAE #x8D #x15 #xFF #xB3 #xF5 #xF6 #xCD #x2B #xFF
    #xF7 #xFE #xEB #xE6 #xCE #xFF #xB4 #x01 #x1A #x00 #x00 #x14 #x01 #x01 #x08 #x03
    #x66 #x01 #xD0 #x0A #x66 #x04 #x20 #x14 #x66 #x01 #xC0 #x15 #x86 #x0A #x68 #x40
    #x06 #x1E #x88 #xD2 #x86 #x40 #x2B #x15 #x46 #xBC #xE0 #xCE #xE6 #x22 #xA8 #xC9
    #x86 #x17 #x08 #x43 #xC6 #x12 #xD8 #x2F #xC6 #x04 #x98 #x07 #x06 #x01 #x08 #x00
    #x26 #x01 #xA0 #x04 #xE5 #xE9 #x58 #x85 #x9A #x02 #x62 #x4A #x24 #x6D #x30 #x7F
    #xFD #x97 #x72 #xF1 #xCE #x3F #x5F #xFF #xFF #xFF #xF6 #xED #x60 #x0C #x96 #x20
    #xCC #xCF #x24 #x0D #x48 #x35 #xCE #x75 #x76 #x0C #x75 #x02 #xD7 #x4F #xC3 #x03
    #x9E #x0C #x80 #x80 #x72 #xCC #x27 #x50 #x18 #x8E #x08 #x54 #x31 #x92 #x58 #xC3
    #x09 #xB3 #x1A #xA5 #x8C #xCC #x44 #x07 #x02 #x61 #xA9 #x9D #x77 #x2A #xAD #x6F
    #xB8 #x56 #x3F #xFE #xAF #xE8 #xB7 #xAB #x57 #xFF #xE9 #xFD #x34 #xE8 #xFF #xFD
    #x60 #x99 #x60 #x2D #x39 #x88 #x0F #x01 #x14 #x33 #xA3 #xCD #xD2 #x43 #xEB #x3C
    #xC1 #x12 #x03 #x20 #xC5 #x17 #x2A #x98 #xD9 #x78 #x07 #x98 #xC1 #x76 #x15 #x90
    #x0E #x87 #x4E #x01 #x26 #x10 #x98 #x88 #x1A #x02 #x43 #x07 #x09 #x08 #xD4 #x21
    #xE4 #xF9 #x68 #xFE #x93 #x77 #xFD #xF7 #x31 #xD2 #xB1 #x4B #x95 #xFF #x7F #xAF
    #xFE #xEF #xFB #xAD #xEA #x24 #xFB #x76 #x7D #x3A #x7E #xDA #x53 #x10 #x53 #x51
    #x4C #xCB #x8C #x4C #x0C #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00
    #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00
    #xFF #xFB #x94 #x04 #x00 #x0C #x82 #x56 #x08 #x43 #x8B #x9F #xE0 #x20 #x4B #xA2
    #x98 #xCA #x7F #x85 #x46 #x08 #x10 #x23 #x10 #x2E #xFF #x82 #x41 #x2A #x0A #x62
    #xA5 #xAF #xD0 #x90 #xE2 #x8C #xB2 #xA8 #x30 #x74 #x84 #xC0 #x2E #x08 #x20 #xC0
    #xB5 #x12 #x74 #xC2 #x66 #x6E #x20 #xD4 #x08 #x8C #x4C #xC2 #xC8 #x13 #xB0 #xC1
    #x21 #x08 #x6C #xDD #x12 #xA3 #x60 #x21 #x8D #xB2 #x3D #x35 #xD0 #x88 #xE4 #x60
    #x21 #xE3 #x3B #x99 #x1B #x04 #xC7 #x53 #x3B #xDA #x9D #x27 #x11 #x7A #x77 #x78
    #xB6 #xFF #x19 #x57 #x6D #x3F #xD9 #xFD #xFB #x3B #x96 #xE5 #xDD #xFE #x40 #x00
    #x01 #x75 #x09 #x48 #x96 #x9A #x6A #xDE #x46 #x02 #x20 #x05 #xC9 #x80 #x3C #x0C
    #x02 #x48 #xC0 #xBC #x01 #x44 #xC3 #xCD #x26 #xBC #xD3 #x5E #x00 #xC4 #xC0 #xD4
    #x0F #xD8 #xD4 #x10 #x63 #x1C #x12 #xCC #x1E #x18 #x02 #x01 #x51 #x39 #x86 #xBE
    #xD5 #x6F #xCE #xDA #xD6 #xFB #xFE #xE9 #x84 #x13 #xA3 #xB7 #xE8 #xDB #xFB #xFF
    #xA7 #xF5 #x69 #xFD #x66 #x3D #x7F #xB9 #x3F #xFD #x64 #x01 #x8F #xE2 #x61 #x99
    #x01 #x49 #xAA #x60 #x20 #x3D #x2C #x31 #xEE #x40 #x73 #x3F #xDE #x40 #xA8 #x32
    #x21 #x40 #x59 #x30 #xAB #x80 #x7E #x39 #xFA #xDC #xCE #xAB #xB3 #x13 #x2A #x82
    #xAA #x31 #xC2 #x4A #x89 #x49 #x6A #x53 #x9C #x6E #x9A #xFB #xF6 #xC7 #x22 #xEA
    #x3F #xA3 #x7E #xCF #x75 #x37 #xFF #xFD #x3F #xE8 #xD0 #x03 #x94 #x2A #x2A #x62
    #xA2 #xB1 #x6C #x4C #x18 #x83 #x28 #x8C #xDD #xE0 #x30 #x2B #x81 #x59 #x30 #xF6
    #xD9 #x8F #x34 #xFD #x02 #x31 #x30 #x1D #x03 #xEA #x30 #x91 #x81 #x24 #x30 #x25
    #x00 #x59 #x03 #x6E #x88 #x0C #xA0 #xB0 #x06 #x0C #x17 #x02 #x27 #x62 #xA9 #x91
    #x75 #x26 #x98 #xBB #xEF #xFB #x6C #x67 #xF6 #xAE #xFF #xA7 #x47 #xD9 #xFE #x8A
    #xFD #x5F #xF5 #xFF #xFD #x09 #x88 #x29 #xA8 #xA6 #x65 #xC6 #x26 #x06 #x00 #x00
    #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00
    #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00
    #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00 #x00)))

(defvar *mlt-fails* 0)

(defun mlt-check (label ok)
  (declare (type u32 ok))
  (host-write-string label)
  (if (= ok 1)
      (host-write-string " ok")
      (progn (setq *mlt-fails* (+ *mlt-fails* 1)) (host-write-string " WRONG")))
  (host-newline))

(defun mlt-abs (x)
  (declare (type s32 x))
  (if (< x 0) (- x) x))

(defun mlt-test-yuv ()
  ;; 1. BT.601 full-range YUV420P -> RGBA (4x4 flat grey: Y=128, U=128, V=128 -> 128,128,128,255)
  (let ((y-ea #x00020000) (u-ea #x00020100) (v-ea #x00020200) (dst #x00021000))
    (declare (type u32 y-ea u-ea v-ea dst))
    (dotimes (i 16) (mem-write 8 (+ y-ea i) 128))
    (dotimes (i 4)  (mem-write 8 (+ u-ea i) 128) (mem-write 8 (+ v-ea i) 128))
    (let ((ok 1))
      (declare (type u32 ok))
      (when (/= (media-yuv-convert-guest y-ea u-ea v-ea 4 2 4 4 +ml-yuv420p+ +media-matrix-bt601+ +media-range-full+ dst 16 media-pixel-rgba) 0)
        (setq ok 0))
      (dotimes (i 16)
        (let ((a (+ dst (* i 4))))
          (when (or (/= (mem-read 8 a) 128) (/= (mem-read 8 (+ a 1)) 128)
                    (/= (mem-read 8 (+ a 2)) 128) (/= (mem-read 8 (+ a 3)) 255))
            (setq ok 0))))
      (mlt-check "yuv420p bt601 full grey->rgba" ok))
    ;; 2. BT.709 limited-range NV12 -> BGRA & RGB565 (Y=16 -> black 0,0,0; Y=235 -> white 255,255,255)
    (let ((nv-uv #x00020300) (ok 1))
      (declare (type u32 nv-uv ok))
      (dotimes (i 8) (mem-write 8 (+ y-ea i) 16))
      (dotimes (i 8) (mem-write 8 (+ y-ea 8 i) 235))
      (dotimes (i 8) (mem-write 8 (+ nv-uv i) 128))
      (when (/= (media-yuv-convert-guest y-ea nv-uv 0 4 4 4 4 +ml-nv12+ +media-matrix-bt709+ +media-range-limited+ dst 16 media-pixel-bgra) 0)
        (setq ok 0))
      (when (or (/= (mem-read 8 dst) 0) (/= (mem-read 8 (+ dst 3)) 255)
                (/= (mem-read 8 (+ dst 32)) 255) (/= (mem-read 8 (+ dst 33)) 255)
                (/= (mem-read 8 (+ dst 34)) 255) (/= (mem-read 8 (+ dst 35)) 255))
        (setq ok 0))
      (when (/= (media-yuv-convert-guest y-ea nv-uv 0 4 4 4 4 +ml-nv12+ +media-matrix-bt709+ +media-range-limited+ dst 8 media-pixel-rgb565) 0)
        (setq ok 0))
      (when (or (/= (mem-read 16 dst :le) 0) (/= (mem-read 16 (+ dst 16) :le) #xFFFF))
        (setq ok 0))
      (mlt-check "nv12 bt709 limited->bgra+rgb565" ok))
    ;; 3. BT.2020 full-range GRAY8 -> ARGB
    (let ((ok 1))
      (declare (type u32 ok))
      (dotimes (i 16) (mem-write 8 (+ y-ea i) (* i 16)))
      (when (/= (media-yuv-convert-guest y-ea 0 0 4 0 4 4 +ml-gray8+ +media-matrix-bt2020+ +media-range-full+ dst 16 media-pixel-argb) 0)
        (setq ok 0))
      (dotimes (i 16)
        (let ((a (+ dst (* i 4))) (v (* i 16)))
          (when (or (/= (mem-read 8 a) 255) (/= (mem-read 8 (+ a 1)) v)
                    (/= (mem-read 8 (+ a 2)) v) (/= (mem-read 8 (+ a 3)) v))
            (setq ok 0))))
      (mlt-check "gray8 bt2020 full->argb" ok))))

(defun mlt-test-jpeg ()
  (let ((src-ea #x00010000) (dst-ea #x00030000))
    (declare (type u32 src-ea dst-ea))
    (dotimes (i 273) (mem-write 8 (+ src-ea i) (aref *mlt-jpg* i)))
    (let ((h (media-lisp-open media-jpeg)))
      (declare (type s32 h))
      (mlt-check "jpeg open" (if (>= h 0) 1 0))
      (let* ((hu (the u32 h))
             (inr (media-lisp-input hu src-ea 273))
             (decr (media-lisp-decode hu 273)))
        (declare (type u32 hu) (type s32 inr decr))
        (mlt-check "jpeg input+decode" (if (and (= inr 273) (= decr 1)) 1 0))
        (mlt-check "jpeg dims+color"
                   (if (and (= (media-lisp-width hu) 16) (= (media-lisp-height hu) 8)
                            (= (media-lisp-components hu) 3) (= (media-lisp-color hu) media-color-ycbcr))
                       1 0))
        ;; Verify all 4 MEDIA-PIXEL-* formats (ARGB, RGBA, RGB, GREY) with non-contiguous pitch 80
        (let ((all-ok 1))
          (declare (type u32 all-ok))
          (loop for fmt from 1 to 4 do
            (let ((bpp (case fmt (3 3) (4 1) (t 4))))
              (declare (type u32 bpp))
              (when (/= (media-lisp-image hu dst-ea 80 fmt) 0) (setq all-ok 0))
              (dotimes (y 8)
                (dotimes (x 16)
                  (let* ((p (+ dst-ea (* 80 y) (* bpp x)))
                         (wr (* 16 x))
                         (wg (* 32 y))
                         (wb 128)
                         (wl (truncate (+ (* 299 wr) (* 587 wg) (* 114 wb) 500) 1000)))
                    (declare (type u32 p wr wg wb wl))
                    (case fmt
                      (1 (when (or (/= (mem-read 8 p) 255)
                                   (> (mlt-abs (- (the s32 (mem-read 8 (+ p 1))) (the s32 wr))) 6)
                                   (> (mlt-abs (- (the s32 (mem-read 8 (+ p 2))) (the s32 wg))) 6)
                                   (> (mlt-abs (- (the s32 (mem-read 8 (+ p 3))) (the s32 wb))) 6))
                           (setq all-ok 0)))
                      (2 (when (or (> (mlt-abs (- (the s32 (mem-read 8 p)) (the s32 wr))) 6)
                                   (> (mlt-abs (- (the s32 (mem-read 8 (+ p 1))) (the s32 wg))) 6)
                                   (> (mlt-abs (- (the s32 (mem-read 8 (+ p 2))) (the s32 wb))) 6)
                                   (/= (mem-read 8 (+ p 3)) 255))
                           (setq all-ok 0)))
                      (3 (when (or (> (mlt-abs (- (the s32 (mem-read 8 p)) (the s32 wr))) 6)
                                   (> (mlt-abs (- (the s32 (mem-read 8 (+ p 1))) (the s32 wg))) 6)
                                   (> (mlt-abs (- (the s32 (mem-read 8 (+ p 2))) (the s32 wb))) 6))
                           (setq all-ok 0)))
                      (t (when (> (mlt-abs (- (the s32 (mem-read 8 p)) (the s32 wl))) 6)
                           (setq all-ok 0)))))))))
          (mlt-check "jpeg image argb+rgba+rgb+grey" all-ok))
        ;; Verify packed picture sample readback (ch 0..2, ch 4..6, ch 8 NV12)
        (let* ((y0 (media-lisp-sample hu 0 0))
               (y1 (media-lisp-sample hu 0 1))
               (y2 (media-lisp-sample hu 0 2))
               (y3 (media-lisp-sample hu 0 3))
               (p4 (wrap 32 (media-lisp-sample hu 4 0)))
               (want4 (logior (logand y0 #xFF) (ash (logand y1 #xFF) 8)
                              (ash (logand y2 #xFF) 16) (ash (logand y3 #xFF) 24)))
               (nv (wrap 32 (media-lisp-sample hu 8 0)))
               (u0 (logand (media-lisp-sample hu 1 0) #xFF))
               (v0 (logand (media-lisp-sample hu 2 0) #xFF)))
          (declare (type s32 y0 y1 y2 y3) (type u32 p4 want4 nv u0 v0))
          (mlt-check "jpeg sample packed+nv12"
                     (if (and (= p4 want4) (= (logand nv #xFF) u0) (= (logand (ash nv -8) #xFF) v0)) 1 0)))
        (mlt-check "jpeg flush" (if (= (media-lisp-flush hu) 0) 1 0))
        (media-lisp-close hu)))))

(defun mlt-test-mp3 ()
  (let ((src-ea #x00018000))
    (declare (type u32 src-ea))
    (let ((h (media-lisp-open media-mp3)))
      (declare (type s32 h))
      (mlt-check "mp3 open" (if (>= h 0) 1 0))
      (let ((hu (the u32 h))
            (ok 1)
            (peak-l 0)
            (peak-r 0)
            (zc-l 0)
            (zc-r 0))
        (declare (type u32 hu ok peak-l peak-r zc-l zc-r))
        (dotimes (fr 3)
          (let ((off (* fr 384)))
            (declare (type u32 off))
            (dotimes (i 384) (mem-write 8 (+ src-ea i) (aref *mlt-mp3* (+ off i))))
            (let* ((inr (media-lisp-input hu src-ea 384))
                   (ns (media-lisp-decode hu 384)))
              (declare (type s32 inr ns))
              (when (or (/= inr 384) (/= ns 1152) (/= (media-lisp-channels hu) 2))
                (setq ok 0))
              ;; On frame 2 (steady-state 440Hz L / 660Hz R at 48kHz), check amplitude and zero-crossings
              (when (= fr 2)
                (let ((prev-l 0) (prev-r 0))
                  (declare (type s32 prev-l prev-r))
                  (dotimes (i 1152)
                    (let ((sl (media-lisp-sample hu 0 i))
                          (sr (media-lisp-sample hu 1 i)))
                      (declare (type s32 sl sr))
                      (let ((al (mlt-abs sl)) (ar (mlt-abs sr)))
                        (declare (type u32 al ar))
                        (when (> al peak-l) (setq peak-l al))
                        (when (> ar peak-r) (setq peak-r ar)))
                      (when (and (> i 0) (< prev-l 0) (>= sl 0)) (setq zc-l (+ zc-l 1)))
                      (when (and (> i 0) (< prev-r 0) (>= sr 0)) (setq zc-r (+ zc-r 1)))
                      (setq prev-l sl prev-r sr))))))))
        (mlt-check "mp3 3-frame decode+channels" ok)
        ;; 440Hz over 1152/48000s = 10.56 cycles (10..11 rising ZC); 660Hz = 15.84 cycles (15..16 rising ZC)
        (mlt-check "mp3 stereo 440hz/660hz tone"
                   (if (and (> peak-l 6000) (> peak-r 6000)
                            (>= zc-l 10) (<= zc-l 11)
                            (>= zc-r 15) (<= zc-r 16))
                       1 0))
        (mlt-check "mp3 flush" (if (= (media-lisp-flush hu) 0) 1 0))
        (media-lisp-close hu)))))

(defun mlt-test-errors-and-multistream ()
  ;; Unknown/unbuilt codec checks
  (mlt-check "err unknown codec" (if (= (media-lisp-open 0) host-media-unknown) 1 0))
  (mlt-check "err unbuilt codec" (if (= (media-lisp-open media-h264) host-media-unbuilt) 1 0))
  ;; Interleaved multi-stream staging (put bytes to h1 and h2 out of order, decode both cleanly)
  (let ((h1 (media-lisp-open media-jpeg))
        (h2 (media-lisp-open media-mp3)))
    (declare (type s32 h1 h2))
    (let ((u1 (the u32 h1)) (u2 (the u32 h2)))
      (declare (type u32 u1 u2))
      (dotimes (i 273) (media-lisp-put u1 i (aref *mlt-jpg* i)))
      (dotimes (i 384) (media-lisp-put u2 i (aref *mlt-mp3* i)))
      (let ((r1 (media-lisp-decode u1 273))
            (r2 (media-lisp-decode u2 384)))
        (declare (type s32 r1 r2))
        (mlt-check "interleaved multistream jpeg+mp3"
                   (if (and (= r1 1) (= (media-lisp-width u1) 16) (= r2 1152)) 1 0)))
      ;; Corrupt JPEG refused cleanly
      (media-lisp-put u1 0 #x00)
      (media-lisp-put u1 1 #x00)
      (media-lisp-put u1 2 #x00)
      (media-lisp-put u1 3 #x00)
      (mlt-check "err corrupt jpeg" (if (< (media-lisp-decode u1 4) 0) 1 0))
      (media-lisp-close u1)
      (media-lisp-close u2))))

(define-entry main "main" ()
  (setq *mlt-fails* 0)
  (mlt-test-yuv)
  (mlt-test-jpeg)
  (mlt-test-mp3)
  (mlt-test-errors-and-multistream)
  (host-write-string "fails=")
  (host-write-udec *mlt-fails*)
  (host-newline)
  nil)
