;;;; media_vp.lisp - pure-Lisp VP8 and VP9 video decoder tests (src/lib/media/{vidsp,vp8,vp9,backend}.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Evaluated (lib_media_vp) and lowered to C (lower_lib_media_vp); both print the same.
;;;; Verifies 0-LSB bit-exact Y/U/V pixel hashes against reference libavcodec/libvpx outputs across:
;;;;   - VP8 RFC 6386 40x24 3-frame clip (keyframe + 2 interframes, B_PRED 4x4, MVs, WHT/IDCT, loop filter)
;;;;   - VP8 YUV420 -> RGBA/NV12 conversion via MEDIA-LISP-IMAGE, invisible show_frame=0 (normal vs NVDEC align=1),
;;;;     and configurable probability table export/import round-trip (VP8-EXPORT-PROBS / VP8-SET-PROBS)
;;;;   - VP9 Profile 0 32x32 2-frame clip + 1-byte show_existing_frame + invisible show_frame=0 (normal vs NVDEC)
;;;;     + configurable probability table round-trip (VP9-EXPORT-PROBS / VP9-SET-PROBS) + NVDEC SNXV 0x534E5856
;;;;   - VP9 Profile 0 66x66 10-frame conformance clip (odd non-multiple-of-8 size, Annex B superframe with
;;;;     invisible altref, 64x64->4x4 partitioning, DCT/ADST transforms, backward prob adaptation, loop filter)
;;;;   - Error / refusal checks for truncated and malformed packets

(in-package :lib)

(declaim (type (simple-array (unsigned-byte 8) (430)) *mvp-vp8*)
         (type (simple-array (unsigned-byte 8) (55)) *mvp-vp9-32*)
         (type (simple-array (unsigned-byte 8) (809)) *mvp-vp9-66*)
         (type (simple-array (unsigned-byte 16) (6)) *mvp-vp8-idx*)
         (type (simple-array (unsigned-byte 16) (4)) *mvp-vp9-32-idx*)
         (type (simple-array (unsigned-byte 16) (20)) *mvp-vp9-66-idx*)
         (type (simple-array (unsigned-byte 32) (3)) *mvp-vp8-hash*)
         (type (simple-array (unsigned-byte 32) (10)) *mvp-vp9-66-hash*)
         (type (simple-array (unsigned-byte 8) (1056)) *mvp-vp8-tok*)
         (type (simple-array (unsigned-byte 8) (4)) *mvp-vp8-y16*)
         (type (simple-array (unsigned-byte 8) (3)) *mvp-vp8-uv*)
         (type (simple-array (unsigned-byte 8) (38)) *mvp-vp8-mv*)
         (type (simple-array (unsigned-byte 8) (311)) *mvp-vp9-p*)
         (type (simple-array (unsigned-byte 8) (1728)) *mvp-vp9-coef*)
         (type (simple-array (unsigned-byte 8) (4000)) *mvp-snxv*)
         (type u32 *mvp-fails*))

(defparameter *mvp-vp8*
  (make-array 430 :element-type '(unsigned-byte 8) :initial-contents
   '(
    #x70 #x06 #x00 #x9D #x01 #x2A #x28 #x00 #x18 #x00 #x0C #x47 #x08 #x85 #x85 #x88
    #x85 #x84 #x88 #x2C #x02 #x02 #x75 #xBB #x09 #x14 #xC4 #xC8 #xF0 #x12 #x80 #xEF
    #x33 #x11 #x0F #xE3 #xE3 #xBE #xCC #x1B #x46 #xBE #xE4 #x32 #xD5 #x8A #xD7 #x06
    #xDF #x92 #x96 #x46 #x64 #xFA #x9F #x16 #x36 #xBD #x6D #xCA #x00 #xFE #xE8 #xF1
    #x87 #xDB #x04 #xBD #xC3 #xAC #x67 #x0F #x8B #x0A #x75 #x28 #xE9 #x29 #x9D #xB1
    #xED #xE8 #xDE #x14 #x2E #xB0 #x26 #x4C #x03 #x17 #x2B #x19 #xCA #x71 #xED #xC6
    #x8B #xB2 #x31 #x30 #x6D #x44 #xA6 #x6E #xE7 #x36 #x6B #x79 #x8A #x41 #x9A #xA5
    #xDF #x6B #x09 #xC6 #xBA #xD3 #x70 #xDC #x67 #xFB #xAC #x9B #x68 #x60 #x63 #xC8
    #xF2 #x16 #xF4 #x8B #xEE #xE8 #x4E #x8E #x12 #xC1 #xCE #xEC #xDF #xC2 #x31 #xA2
    #x06 #x90 #xE3 #x0E #x4D #x33 #x18 #x50 #x98 #xD7 #xDF #x28 #x06 #x8E #x92 #xBC
    #x2D #x5C #x2D #x7A #x94 #x8D #x67 #x59 #xA3 #xFA #x93 #x88 #x0E #x0F #xF3 #x2F
    #xF7 #x0B #x1D #xE2 #x7A #x9A #xAF #xDF #x3A #x06 #xCD #x6C #x31 #x4C #x0C #x3B
    #x83 #xEF #x8A #xB8 #x0A #xB3 #xFE #xCF #x99 #xFE #xA5 #x26 #x03 #x14 #x67 #xDA
    #xFA #x00 #x71 #x02 #x00 #x1F #x11 #x60 #x00 #x18 #x02 #x10 #x04 #x5D #xD1 #x5D
    #xE8 #x82 #x11 #x78 #x5E #x70 #xC3 #x00 #xFE #x5B #xE4 #x7A #xF2 #x40 #xB3 #x74
    #x14 #x87 #xEB #xD4 #xDF #x5C #x23 #x8C #xAD #x7D #x7B #xA5 #x34 #xDA #x34 #x1F
    #xB5 #x09 #x0A #x5A #xF2 #x2C #x60 #x8C #x37 #x01 #xE4 #xD1 #xDE #x18 #x24 #x17
    #x2B #xDC #x88 #x57 #xF4 #x66 #x8D #x3B #x0F #x1A #xC1 #x61 #x8B #xA9 #xC8 #x94
    #xD2 #x12 #x03 #x5F #x93 #x17 #xE8 #x76 #x40 #x00 #x00 #x59 #x5F #xB8 #x6E #xB9
    #x96 #xC2 #x5F #x4D #xA3 #x7D #x3A #xA9 #xD2 #xA7 #x5D #x30 #xAC #x15 #x2B #xDC
    #x00 #xB1 #x02 #x00 #x1E #x11 #x60 #x00 #x18 #x05 #x8B #xA8 #x20 #x07 #xFC #x07
    #x53 #xFC #x26 #x5A #x3A #x0F #x0E #x84 #x30 #xFE #xA6 #x62 #x0D #x4E #x1E #x02
    #x8C #x52 #xAE #xCB #x2B #x93 #xBD #x21 #x63 #xDF #x7B #x14 #x3A #xDA #x8B #x2E
    #xBE #xA1 #x89 #xEF #xAE #xC4 #xA0 #x7C #xF6 #x2A #xD9 #xED #xDF #x75 #xF1 #x8E
    #x66 #x87 #x68 #x92 #x90 #x3A #x2A #x3E #xFC #x10 #xBF #xBE #x50 #x9F #xAF #x5B
    #x65 #xD1 #xF7 #x39 #xFC #xC2 #xE6 #x30 #x26 #x90 #x00 #x0D #x27 #x25 #xF3 #xE5
    #xE1 #xDD #x37 #xE2 #xB5 #x29 #xFF #xB5 #x0E #x40 #x45 #x66 #x20 #x00)))

(defparameter *mvp-vp8-idx*
  (make-array 6 :element-type '(unsigned-byte 16) :initial-contents
   '(0 210 210 111 321 109)))

(defparameter *mvp-vp8-hash*
  (make-array 3 :element-type '(unsigned-byte 32) :initial-contents
   '(#x7D43CE4C #x1F533765 #xBE22393F)))

(defparameter *mvp-vp9-32*
  (make-array 55 :element-type '(unsigned-byte 8) :initial-contents
   '(
    #x82 #x49 #x83 #x42 #x00 #x01 #xF0 #x01 #xF6 #x00 #x38 #x24 #x1C #x18 #x42 #x00
    #x00 #x30 #x60 #x00 #x00 #x10 #xDF #xFF #xF9 #xA6 #x57 #xFF #xFF #xFF #xFA #x65
    #xAF #xFF #xFF #xFF #xFD #x8A #x60 #x00 #x86 #x00 #x40 #x92 #x9C #x00 #x49 #x40
    #x00 #x03 #x20 #x00 #x00 #x43 #x40)))

(defparameter *mvp-vp9-32-idx*
  (make-array 4 :element-type '(unsigned-byte 16) :initial-contents
   '(0 40 40 15)))

(defparameter *mvp-vp9-66*
  (make-array 809 :element-type '(unsigned-byte 8) :initial-contents
   '(
    #x82 #x49 #x83 #x42 #x00 #x04 #x10 #x04 #x14 #x0E #x38 #x24 #x1C #x19 #xBA #x00
    #x00 #x90 #x7C #x11 #xB4 #xCC #x7E #x19 #x86 #x00 #x00 #x7F #xC3 #xB6 #x35 #x54
    #x45 #x38 #x12 #xE2 #xD7 #xA9 #x1B #x49 #xEF #xC6 #xFC #x14 #x34 #x41 #xC7 #xA3
    #x91 #xF4 #x76 #x8A #x19 #x6B #xB0 #xA4 #xA0 #x04 #x13 #xB0 #xBE #x10 #x72 #x80
    #x0A #x58 #xBC #x18 #xF2 #xD0 #x4F #x62 #x1B #xEA #xC2 #x0B #xBA #xFC #x7B #xBC
    #xB3 #x6A #x97 #x15 #x1F #x3C #x21 #x4E #x3F #xA2 #xE9 #xE9 #xFC #x92 #xC3 #xE7
    #x7D #xB2 #x08 #x87 #x98 #x8E #x77 #x0F #x09 #x7B #xA7 #x41 #x42 #xFF #x14 #xA1
    #x0E #xF3 #x28 #x2D #xE1 #x13 #x73 #x49 #x26 #xED #x88 #x22 #x82 #x6A #x02 #x87
    #xA5 #xBE #x9C #xE5 #x3F #xC7 #xB5 #x65 #x3F #x7E #xA2 #x82 #x3E #x22 #xA1 #x03
    #xE1 #xCD #x89 #xE6 #xF0 #x47 #x62 #x81 #x89 #xAA #x7E #xBC #x4A #xC1 #x7C #x26
    #xE4 #xC0 #xD4 #xBC #xB8 #xCC #xB8 #x44 #x07 #x51 #xB4 #xB3 #xB9 #xF5 #x04 #xAF
    #x3F #x41 #x49 #x56 #x6A #x87 #x46 #x95 #xA1 #xE7 #x69 #xE7 #x3C #x32 #x06 #xC2
    #xA2 #x66 #x48 #x1F #x14 #x43 #x81 #xF0 #xA0 #x3C #xA4 #x82 #x7F #x18 #x9B #xE4
    #x22 #x2D #x64 #x2A #xD0 #x4D #xB4 #xFD #x14 #x2D #x6D #x68 #xAF #x19 #x7D #x0F
    #x0F #x60 #xC4 #x92 #x73 #x34 #xC9 #x51 #x9A #xB6 #xAC #x06 #x90 #xAF #x11 #x21
    #x0C #xB0 #x02 #xD9 #xD7 #xD1 #x06 #xA0 #x05 #xB6 #x75 #x70 #x5D #xBC #x84 #x99
    #x08 #xFD #x8B #x60 #x33 #xF5 #x0F #xAB #x42 #xAB #x63 #x1A #x37 #x1C #x5A #x89
    #xC1 #x5F #x43 #x5C #x65 #x63 #x60 #xC4 #xCA #xE9 #x59 #x72 #xEA #x93 #xF9 #xCB
    #x0D #x96 #x5E #x33 #x21 #xA9 #xE1 #xF1 #x37 #xCC #x1B #x3C #x99 #x36 #x78 #x40
    #x84 #x00 #x80 #x49 #x72 #x58 #xBA #x00 #x00 #x06 #x70 #x00 #x00 #x7F #x0A #x55
    #x64 #x1F #x77 #x22 #x11 #x64 #x86 #x41 #x2E #x75 #xE3 #xBA #x24 #xF7 #x02 #xAA
    #x1F #x9A #x97 #x84 #x24 #x83 #xA8 #xA3 #x92 #x1C #x9C #xE7 #x85 #x71 #x18 #x49
    #xC5 #x09 #x36 #xF0 #x9E #x04 #x84 #x88 #xA0 #xAD #x9C #x8E #x75 #x9D #x08 #xFB
    #xAB #xFD #x3D #x68 #xDD #x14 #x93 #x50 #xA3 #x48 #x96 #xF7 #xE6 #xA4 #x54 #x62
    #x3B #x31 #x18 #x57 #xEF #x3B #xB7 #x98 #x8E #xE9 #x3B #xDF #x63 #x0C #xFA #x5D
    #x30 #x51 #x4E #x61 #x06 #xF9 #x1F #xE5 #xC5 #x90 #xB0 #x80 #x7C #xA0 #x04 #x98
    #x5B #x00 #x86 #x00 #x40 #x96 #x61 #xF1 #x78 #x00 #x00 #x0C #x23 #x18 #x00 #x7C
    #xC1 #x46 #xAB #x45 #x25 #x66 #x9D #x6F #xA7 #x18 #x82 #xBC #xC3 #xD5 #xA0 #xBA
    #x42 #x04 #x49 #x7D #x20 #xB3 #x0F #x4C #x78 #x4C #xAE #x9B #x20 #x00 #xC1 #x72
    #x2C #xC1 #x86 #x00 #x40 #x96 #x61 #x21 #x78 #x00 #x00 #x0C #x70 #x50 #x40 #x78
    #xFC #x21 #xFF #xE1 #x45 #x85 #x50 #x5B #xFA #x35 #xC8 #x10 #x5F #x78 #x01 #xB7
    #x6B #x58 #x7E #x58 #x2F #x00 #x00 #x86 #x00 #x40 #x96 #x62 #x51 #x78 #x00 #x00
    #x0C #x60 #x63 #x00 #x7E #x6C #x4B #x84 #x3E #x1D #xE4 #x3E #x25 #x9F #x3F #x5A
    #x2A #x19 #xB6 #xDD #x80 #x97 #xF7 #x65 #x1E #xA1 #x17 #xE2 #xFF #xAC #xB3 #x4C
    #x5A #xFA #x5F #x60 #xCF #x78 #xC3 #x28 #x6F #x00 #x00 #x86 #x00 #x40 #x96 #x18
    #x70 #x5E #x00 #x00 #x03 #x23 #xA8 #x00 #x76 #x0F #xB4 #x03 #xDC #x4E #xAF #x53
    #xDE #xFE #x91 #xD9 #x66 #x0B #xAB #x76 #xBB #x44 #x2C #xA6 #x90 #x80 #x86 #x00
    #x40 #x96 #x18 #x70 #x5E #x00 #x00 #x03 #x23 #xA8 #x00 #x5D #xFC #x15 #x9D #x57
    #xB5 #x81 #x63 #x84 #xBD #x2B #xEE #x37 #x7C #xA0 #xB6 #x2F #x00 #x86 #x01 #x00
    #x96 #x18 #x48 #x5F #xE0 #x00 #x03 #x20 #x00 #x00 #x46 #x74 #x8F #xEF #xB7 #x09
    #x80 #x86 #x00 #x41 #x0A #x61 #xA1 #x78 #x00 #x00 #x0C #x20 #x00 #x00 #x72 #x25
    #x0B #x41 #x5B #x2E #x3E #x8D #x64 #x6D #xF0 #x11 #x8F #xD9 #x9F #x4F #x28 #x72
    #xF6 #xD5 #x1E #x5F #x92 #x69 #xB8 #xB0 #xF6 #xE0 #xC8 #xD6 #x7A #x00 #x86 #x00
    #x41 #x0A #x62 #x01 #x78 #x00 #x00 #x0C #x70 #x00 #x00 #x7D #x80 #x9F #xC5 #x19
    #x81 #x7A #xCD #xC4 #xC5 #x08 #x1C #x79 #x94 #xCE #xB4 #x6F #xC4 #xD8 #x8C #x45
    #x0A #xCF #xCB #xB2 #x21 #x84 #xE2 #x7E #x84 #xEB #x73 #xD9 #x4C #xAD #x10 #x50
    #x48 #x96 #xC2 #x17 #x24 #xA2 #x4C #x90 #x86 #x00 #x41 #x0A #x62 #x61 #x78 #x00
    #x00 #x0C #x20 #x00 #x00 #x7B #xEA #xAE #x37 #x81 #xBA #xC1 #x88 #x4F #xBD #xF1
    #x0C #xC5 #xF3 #x80 #x6C #x69 #x9F #xEE #xD1 #x8D #x03 #x08 #x49 #x19 #x41 #x50
    #x0F #xA8 #x85 #xBD #x27 #x49 #xF0 #xFA #x1E #x96 #x3A #x4D #x54 #xF6 #x11 #xFC
    #x1E #x10 #xE3 #x75 #x67 #xE5 #x33 #x73 #xB0)))

(defparameter *mvp-vp9-66-idx*
  (make-array 20 :element-type '(unsigned-byte 16) :initial-contents
   '(0 304 304 162 466 37 503 52 555 35 590 31 621 20 641 45 686 58 744 65)))

(defparameter *mvp-vp9-66-hash*
  (make-array 10 :element-type '(unsigned-byte 32) :initial-contents
   '(#x1771637D #x353BAE60 #x012B94D6 #x9FAD281F #xAD612BBC
     #x86C24E05 #xFA5C6F68 #xF72E91C2 #xEA894265 #x5FC05CAC)))

(defparameter *mvp-vp8-tok*  (make-array 1056 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *mvp-vp8-y16*  (make-array 4    :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *mvp-vp8-uv*   (make-array 3    :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *mvp-vp8-mv*   (make-array 38   :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *mvp-vp9-p*    (make-array 311  :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *mvp-vp9-coef* (make-array 1728 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *mvp-snxv*     (make-array 4000 :element-type '(unsigned-byte 8) :initial-element 0))
(defparameter *mvp-fails* 0)

(defun mvp-check (name ok)
  (declare (type u32 ok))
  (host-write-string name)
  (if (/= ok 0)
      (host-write-string ": ok")
      (progn
        (incf *mvp-fails*)
        (host-write-string ": FAIL")))
  (host-newline)
  nil)

(defun mvp-fnv1a-step (h b)
  (declare (type u32 h b))
  (wrap 32 (* (logxor h b) 16777619)))

(defun mvp-hash-yuv420 (hu)
  "Compute FNV-1a 32-bit hash over the decoded Y, U, V planes of handle HU."
  (declare (type u32 hu))
  (let* ((w (media-lisp-width hu))
         (h (media-lisp-height hu))
         (cw (ash (+ w 1) -1))
         (ch (ash (+ h 1) -1))
         (yn (* w h))
         (cn (* cw ch))
         (acc #x811C9DC5))
    (declare (type u32 w h cw ch yn cn acc))
    (dotimes (i yn)
      (setq acc (mvp-fnv1a-step acc (the u32 (media-lisp-sample hu 0 i)))))
    (dotimes (i cn)
      (setq acc (mvp-fnv1a-step acc (the u32 (media-lisp-sample hu 1 i)))))
    (dotimes (i cn)
      (setq acc (mvp-fnv1a-step acc (the u32 (media-lisp-sample hu 2 i)))))
    acc))

(defun mvp-feed (hu arr off len)
  (declare (type u32 hu off len))
  (dotimes (i len)
    (media-lisp-put hu i (aref arr (+ off i))))
  nil)

(defun mvp-test-vp8 ()
  ;; 1) 40x24 3-frame bit-exact Y/U/V decode (keyframe + 2 interframes)
  (let ((h (media-lisp-open media-vp8)))
    (declare (type s32 h))
    (let ((hu (the u32 h))
          (ok (if (>= h 0) 1 0)))
      (declare (type u32 hu ok))
      (when (= ok 1)
        (dotimes (f 3)
          (let* ((off (aref *mvp-vp8-idx* (* f 2)))
                 (len (aref *mvp-vp8-idx* (+ (* f 2) 1)))
                 (r (progn (mvp-feed hu *mvp-vp8* off len)
                           (media-lisp-decode hu len))))
            (declare (type u32 off len) (type s32 r))
            (when (or (/= r 1)
                      (/= (media-lisp-width hu) 40)
                      (/= (media-lisp-height hu) 24)
                      (/= (mvp-hash-yuv420 hu) (aref *mvp-vp8-hash* f)))
              (setq ok 0))))
        ;; Verify RGBA conversion via media-lisp-image (40x24, stride 160)
        (let ((img-ea #x00030000))
          (declare (type u32 img-ea))
          (let ((ir (media-lisp-image hu img-ea 160 media-pixel-rgba)))
            (declare (type s32 ir))
            (when (or (/= ir 0) (/= (mem-read 8 (+ img-ea 3)) 255))
              (setq ok 0))))
        ;; Export VP8 probs after frame 2
        (vp8-export-probs *mvp-vp8-tok* *mvp-vp8-y16* *mvp-vp8-uv* *mvp-vp8-mv*)
        (media-lisp-close hu))
      (mvp-check "vp8 40x24 3-frame bit-exact + rgba" ok)))

  ;; 2) VP8 configurable prob-table round-trip (re-decode frame 0 with exported probs then default probs)
  (let ((h (media-lisp-open media-vp8)))
    (declare (type s32 h))
    (let ((hu (the u32 h))
          (ok (if (>= h 0) 1 0)))
      (declare (type u32 hu ok))
      (when (= ok 1)
        (let ((len0 (aref *mvp-vp8-idx* 1))
              (off1 (aref *mvp-vp8-idx* 2))
              (len1 (aref *mvp-vp8-idx* 3)))
          (declare (type u32 len0 off1 len1))
          (mvp-feed hu *mvp-vp8* 0 len0)
          (when (/= (media-lisp-decode hu len0) 1) (setq ok 0))
          (vp8-export-probs *mvp-vp8-tok* *mvp-vp8-y16* *mvp-vp8-uv* *mvp-vp8-mv*)
          (vp8-set-probs *mvp-vp8-tok* *mvp-vp8-y16* *mvp-vp8-uv* *mvp-vp8-mv*)
          (mvp-feed hu *mvp-vp8* off1 len1)
          (when (or (/= (media-lisp-decode hu len1) 1)
                    (/= (mvp-hash-yuv420 hu) (aref *mvp-vp8-hash* 1)))
            (setq ok 0)))
        (media-lisp-close hu))
      (mvp-check "vp8 prob-table export/set round-trip" ok)))

  ;; 3) VP8 invisible frame (show_frame=0): normal mode returns 0, NVDEC align=1 returns 1
  (let ((h (media-lisp-open media-vp8)))
    (declare (type s32 h))
    (let ((hu (the u32 h))
          (ok (if (>= h 0) 1 0)))
      (declare (type u32 hu ok))
      (when (= ok 1)
        (let ((len0 (aref *mvp-vp8-idx* 1))
              (off1 (aref *mvp-vp8-idx* 2))
              (len1 (aref *mvp-vp8-idx* 3)))
          (declare (type u32 len0 off1 len1))
          (mvp-feed hu *mvp-vp8* 0 len0)
          (when (/= (media-lisp-decode hu len0) 1) (setq ok 0))
          ;; Feed frame 1 with show_frame bit (bit 4 of byte 0) cleared
          (mvp-feed hu *mvp-vp8* off1 len1)
          (media-lisp-put hu 0 (logand (aref *mvp-vp8* off1) #xEF))
          (when (or (/= (media-lisp-decode hu len1) 0)
                    (/= (vp8-last-invisible-p) 1))
            (setq ok 0)))
        (media-lisp-close hu))
      (mvp-check "vp8 invisible show_frame=0 normal" ok)))

  (let ((h (media-lisp-open-config media-vp8 0 0 1 0 0)))
    (declare (type s32 h))
    (let ((hu (the u32 h))
          (ok (if (>= h 0) 1 0)))
      (declare (type u32 hu ok))
      (when (= ok 1)
        (let ((len0 (aref *mvp-vp8-idx* 1))
              (off1 (aref *mvp-vp8-idx* 2))
              (len1 (aref *mvp-vp8-idx* 3)))
          (declare (type u32 len0 off1 len1))
          (mvp-feed hu *mvp-vp8* 0 len0)
          (when (/= (media-lisp-decode hu len0) 1) (setq ok 0))
          (mvp-feed hu *mvp-vp8* off1 len1)
          (media-lisp-put hu 0 (logand (aref *mvp-vp8* off1) #xEF))
          (when (or (/= (media-lisp-decode hu len1) 1)
                    (/= (vp8-last-invisible-p) 1)
                    (/= (mvp-hash-yuv420 hu) (aref *mvp-vp8-hash* 1)))
            (setq ok 0)))
        (media-lisp-close hu))
      (mvp-check "vp8 invisible show_frame=0 nvdec-align1" ok)))
  nil)

(defun mvp-test-vp9-32-and-nvdec ()
  ;; 1) 32x32 2-frame bit-exact + 1-byte show_existing_frame (slot 0) + prob export/import
  (let ((h (media-lisp-open media-vp9)))
    (declare (type s32 h))
    (let ((hu (the u32 h))
          (ok (if (>= h 0) 1 0)))
      (declare (type u32 hu ok))
      (when (= ok 1)
        (let ((len0 (aref *mvp-vp9-32-idx* 1))
              (off1 (aref *mvp-vp9-32-idx* 2))
              (len1 (aref *mvp-vp9-32-idx* 3)))
          (declare (type u32 len0 off1 len1))
          ;; Frame 0 (keyframe)
          (mvp-feed hu *mvp-vp9-32* 0 len0)
          (when (or (/= (media-lisp-decode hu len0) 1)
                    (/= (media-lisp-width hu) 32)
                    (/= (media-lisp-height hu) 32)
                    (/= (mvp-hash-yuv420 hu) #x5A49DDC5))
            (setq ok 0))
          ;; Export & re-import prob context 0 before frame 1
          (vp9-export-probs 0 *mvp-vp9-p* *mvp-vp9-coef*)
          (vp9-set-probs 0 *mvp-vp9-p* *mvp-vp9-coef*)
          ;; Frame 1 (interframe)
          (mvp-feed hu *mvp-vp9-32* off1 len1)
          (when (or (/= (media-lisp-decode hu len1) 1)
                    (/= (mvp-hash-yuv420 hu) #x5A49DDC5))
            (setq ok 0))
          ;; 1-byte show_existing_frame packet (#x88 = marker 2, prof 0, show_existing=1, idx=0)
          (media-lisp-put hu 0 #x88)
          (when (or (/= (media-lisp-decode hu 1) 1)
                    (/= (mvp-hash-yuv420 hu) #x5A49DDC5))
            (setq ok 0)))
        (media-lisp-close hu))
      (mvp-check "vp9 32x32 2-frame + prob-api + show_existing_frame" ok)))

  ;; 2) NVDEC SNXV (0x534E5856) prefix packet + last_invisible override + NVDEC align=1 mode
  (let ((h (media-lisp-open-config media-vp9 0 0 1 0 0)))
    (declare (type s32 h))
    (let ((hu (the u32 h))
          (ok (if (>= h 0) 1 0)))
      (declare (type u32 hu ok))
      (when (= ok 1)
        (let ((len0 (aref *mvp-vp9-32-idx* 1))
              (off1 (aref *mvp-vp9-32-idx* 2))
              (len1 (aref *mvp-vp9-32-idx* 3)))
          (declare (type u32 len0 off1 len1))
          ;; Decode keyframe first
          (mvp-feed hu *mvp-vp9-32* 0 len0)
          (when (/= (media-lisp-decode hu len0) 1) (setq ok 0))
          ;; Build SNXV packet: magic 'V','X','N','S' + last_invisible=1 + 3744B neutral probs + frame 1
          (dotimes (i (+ #xEA8 len1)) (setf (aref *mvp-snxv* i) 128))
          (setf (aref *mvp-snxv* 0) #x56 (aref *mvp-snxv* 1) #x58
                (aref *mvp-snxv* 2) #x4E (aref *mvp-snxv* 3) #x53
                (aref *mvp-snxv* 4) 1 (aref *mvp-snxv* 5) 0
                (aref *mvp-snxv* 6) 0 (aref *mvp-snxv* 7) 0)
          (dotimes (i len1)
            (setf (aref *mvp-snxv* (+ #xEA8 i)) (aref *mvp-vp9-32* (+ off1 i))))
          (let ((tot (+ #xEA8 len1)))
            (declare (type u32 tot))
            (mvp-feed hu *mvp-snxv* 0 tot)
            (when (or (/= (media-lisp-decode hu tot) 1)
                      (/= (mvp-hash-yuv420 hu) #x5A49DDC5))
              (setq ok 0)))
          ;; Verify VP9 invisible frame (show_frame=0) returns 1 in NVDEC align=1 mode & sets last_invisible
          (mvp-feed hu *mvp-vp9-32* 0 len0)
          (media-lisp-put hu 0 (logand (aref *mvp-vp9-32* 0) #xFD))
          (when (or (/= (media-lisp-decode hu len0) 1)
                    (/= (vp9-last-invisible-p) 1))
            (setq ok 0)))
        (media-lisp-close hu))
      (mvp-check "vp9 nvdec snxv + last_invisible + align1" ok)))
  nil)

(defun mvp-test-vp9-66x66 ()
  ;; Full 10-frame official VP9 conformance vector (odd 66x66 + Annex B superframe + invisible altref)
  (let ((h (media-lisp-open media-vp9)))
    (declare (type s32 h))
    (let ((hu (the u32 h))
          (ok (if (>= h 0) 1 0)))
      (declare (type u32 hu ok))
      (when (= ok 1)
        (dotimes (f 10)
          (let* ((off (aref *mvp-vp9-66-idx* (* f 2)))
                 (len (aref *mvp-vp9-66-idx* (+ (* f 2) 1)))
                 (r (progn (mvp-feed hu *mvp-vp9-66* off len)
                           (media-lisp-decode hu len))))
            (declare (type u32 off len) (type s32 r))
            (when (or (/= r 1)
                      (/= (media-lisp-width hu) 66)
                      (/= (media-lisp-height hu) 66)
                      (/= (mvp-hash-yuv420 hu) (aref *mvp-vp9-66-hash* f)))
              (setq ok 0))))
        ;; Verify RGBA conversion and packed NV12 interleaved chroma readback (ch=8) on odd 66x66 frame
        (let ((ir (media-lisp-image hu #x00030000 264 media-pixel-rgba))
              (u0 (media-lisp-sample hu 1 0))
              (v0 (media-lisp-sample hu 2 0))
              (uv0 (media-lisp-sample hu 8 0)))
          (declare (type s32 ir u0 v0 uv0))
          (when (or (/= ir 0) (/= (mem-read 8 #x00030003) 255)
                    (/= (logand (the u32 uv0) #xFF) (the u32 u0))
                    (/= (logand (ash (the u32 uv0) -8) #xFF) (the u32 v0)))
            (setq ok 0)))
        (when (/= (media-lisp-flush hu) 0) (setq ok 0))
        (media-lisp-close hu))
      (mvp-check "vp9 66x66 10-frame conformance + superframe + nv12" ok)))
  nil)

(defun mvp-test-errors ()
  ;; Invalid / truncated VP8 and VP9 inputs must be refused cleanly
  (let ((h8 (media-lisp-open media-vp8))
        (h9 (media-lisp-open media-vp9)))
    (declare (type s32 h8 h9))
    (let ((u8 (the u32 h8)) (u9 (the u32 h9)) (ok 1))
      (declare (type u32 u8 u9 ok))
      (media-lisp-put u8 0 #x00)
      (media-lisp-put u8 1 #x00)
      (when (>= (media-lisp-decode u8 2) 0) (setq ok 0))
      ;; Bad VP8 keyframe start code
      (dotimes (i 12) (media-lisp-put u8 i 0))
      (when (>= (media-lisp-decode u8 12) 0) (setq ok 0))
      ;; Bad VP9 frame marker (not 2)
      (media-lisp-put u9 0 #x00)
      (media-lisp-put u9 1 #x00)
      (when (>= (media-lisp-decode u9 2) 0) (setq ok 0))
      ;; Empty VP9 packet
      (when (>= (media-lisp-decode u9 0) 0) (setq ok 0))
      (media-lisp-close u8)
      (media-lisp-close u9)
      (mvp-check "vp8+vp9 err malformed/truncated" ok)))
  nil)

(define-entry main "main" ()
  (setq *mvp-fails* 0)
  (mvp-test-vp8)
  (mvp-test-vp9-32-and-nvdec)
  (mvp-test-vp9-66x66)
  (mvp-test-errors)
  (host-write-string "fails=")
  (host-write-udec *mvp-fails*)
  (host-newline)
  nil)
