;;;; gpushow.lisp - the GBA's screen through the presenter: one picture of 240 x 160.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Loaded by the binary only, after the presenter (as src/sys/nds/gpushow.lisp
;;;; is). The frame is the display's own (gpu.lisp), 6 bits a channel, widened
;;;; to 8 as c << 2 | c >> 4 (a 5-bit colour c5 doubled gives c5 << 3 | c5 >> 2,
;;;; the usual widening). The colours are shown as the game writes them: the
;;;; console's unlit screen is not described.

(in-package :sys.gba)

(defun frame-rgba (c)
  "the frame's colour C (6 bits in each of its three low bytes) at 8 bits a channel, opaque: each channel's two top
   bits again under it, the three together"
  (declare (type u32 c))
  (logior #xFF000000 (ash (logand c #x3F3F3F) 2) (logand (ash c -4) #x030303)))

(defun gba-gpu-show ()
  (if (/= (present:present-picture 240 160) 1)
      (present:present-show-black)
      (progn
        (dotimes (i 38400)
          (present:present-picture-put i (frame-rgba (aref *gba-frame* i))))
        (present:present-show)))
  nil)
