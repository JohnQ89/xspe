;;;; ula.lisp - ZX Spectrum 48K ULA: 320x240 scanline renderer and 1-bit EAR beeper audio.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Non-linear bitmap layout at 4000h-57FFh:
;;;;   bitmap_addr(x_byte, y) = 4000h | ((y & C0h) << 5) | ((y & 07h) << 8) | ((y & 38h) << 2) | x_byte
;;;; Colour attribute layout at 5800h-5AFFh:
;;;;   attr_addr(x_byte, y) = 5800h + ((y >> 3) * 32) + x_byte
;;;;   bits 2..0 = INK, bits 5..3 = PAPER, bit 6 = BRIGHT, bit 7 = FLASH (16-frame phase)

(in-package :sys.zxspec)

(declaim (type (simple-array u32 (16)) *zx-palette*))

;; Authentic 16-colour ZX Spectrum palette: 0..7 normal, 8..15 bright (#x00RRGGBB)
(defparameter *zx-palette*
  (make-array 16 :element-type 'u32
              :initial-contents '(#x000000 #x0000D7 #xD70000 #xD700D7
                                  #x00D700 #x00D7D7 #xD7D700 #xD7D7D7
                                  #x000000 #x0000FF #xFF0000 #xFF00FF
                                  #x00FF00 #x00FFFF #xFFFF00 #xFFFFFF)))

;; The beeper swings 0.7 of the host's full scale about 0: the EAR bit is 0 or 7 tenths, less 0.35.
(define-machine-sound ula-audio
  (:clock +cpu-hz+)
  (:chips (ear :level (if (= *ula-ear* 1) 7 0)))
  (:frames 48000)
  (:full 10 -0.35))

(defun ula-power-on ()
  "reset ULA border, beeper, framebuffer and 48 kHz resampler"
  (setq *ula-border* 7 *ula-ear* 0 *ula-mic* 0)
  (ula-audio-power-on)
  (let ((white (aref *zx-palette* 7)))
    (declare (type u32 white))
    (dotimes (i (* +screen-w+ +screen-h+))
      (mem-write 32 (+ +screen+ (* i 4)) white :le)))
  nil)

(defun ula-render-line (scanline)
  "render PAL scanline SCANLINE (0..311) into 320x240 framebuffer when visible (40..279)"
  (declare (type u16 scanline))
  (when (or (< scanline +first-vis-line+)
            (>= scanline (+ +first-vis-line+ +screen-h+)))
    (return-from ula-render-line nil))
  (let* ((y (- scanline +first-vis-line+))
         (row-ea (+ +screen+ (* y +screen-w+ 4)))
         (bcol (aref *zx-palette* (logand *ula-border* 7))))
    (declare (type u32 y row-ea bcol))
    (if (or (< y +border-y+) (>= y (+ +border-y+ 192)))
        ;; Top or bottom border scanline
        (dotimes (x +screen-w+)
          (mem-write 32 (+ row-ea (* x 4)) bcol :le))
        ;; Active scanline: 32px left border + 256px paper + 32px right border
        (let* ((py (- y +border-y+))
               (bmp-base (logior #x4000
                                 (ash (logand py #xC0) 5)
                                 (ash (logand py #x07) 8)
                                 (ash (logand py #x38) 2)))
               (attr-base (+ #x5800 (* (ash py -3) 32)))
               (flash-inv (logand (ash *frames* -4) 1)))
          (declare (type u32 py bmp-base attr-base) (type u64 flash-inv))
          (dotimes (x +border-x+)
            (mem-write 32 (+ row-ea (* x 4)) bcol :le)
            (mem-write 32 (+ row-ea (* (+ +border-x+ 256 x) 4)) bcol :le))
          (dotimes (col 32)
            (let* ((bits (mem-read 8 (+ +ram+ bmp-base col)))
                   (attr (mem-read 8 (+ +ram+ attr-base col)))
                   (bright (if (logbitp 6 attr) 8 0))
                   (ink-i (logior (logand attr 7) bright))
                   (pap-i (logior (logand (ash attr -3) 7) bright))
                   (swap (and (logbitp 7 attr) (= flash-inv 1)))
                   (fg (aref *zx-palette* (if swap pap-i ink-i)))
                   (bg (aref *zx-palette* (if swap ink-i pap-i)))
                   (x0 (+ +border-x+ (* col 8))))
              (declare (type u8 bits attr bright ink-i pap-i) (type u32 fg bg x0))
              (dotimes (px 8)
                (mem-write 32 (+ row-ea (* (+ x0 px) 4))
                           (if (logbitp (- 7 px) bits) fg bg) :le)))))))
  nil)
