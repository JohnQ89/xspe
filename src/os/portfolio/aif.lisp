;;;; aif.lisp - a 3DO program: an executable ARM Image Format image with the 3DO binary header.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; [ARMAIF] table 13-1: word 0 a NOP (or, for a compressed image, a BL to its
;;;; decompressor), then BL or NOP to self-relocation and to zero-init, BL to the
;;;; entry, the exit instruction (+#x10), the read-only, read-write, debug and
;;;; zero-init sizes (+#x14 to +#x20), the image base (+#x28) and the address mode
;;;; (+#x30). The image is entered at its first word and prepares itself. The 3DO
;;;; binary header at +#x80 ([3DOKIT] aif.py, [3DOAIF]): node subsystem and type
;;;; (+#x88, #x0105 a program), flags (+#xA4), stack size (+#xA8), name (+#xC0).

(in-package :os.portfolio)

(defconstant +aif-nop+ #xE1A00000)
(defconstant +aif-exit+ #xEF000011)     ; SWI #x11
(defconstant +aif-program+ #x0105)
(defconstant +pf-default-stack+ #x10000) ; [3DOKIT]'s own choice, not a known fact of the console

(declaim (type u32 *pf-image-end* *pf-stack-size*))
(defparameter *pf-image-end* 0)
(defparameter *pf-stack-size* 0)

(defun pf-load-aif (buf size base room)
  "copy the SIZE-byte image at BUF, in the staging, to BASE, ROOM bytes free there -> 0, or 1 (said) when it cannot be run"
  (declare (type u32 buf size base room))
  (cond
    ((< size #x80) (say 0 "portfolio: " (udec size) " bytes are no AIF image") 1)
    ((/= (pf-s32 (+ buf #x10)) +aif-exit+)
     (say 0 "portfolio: no AIF image (no SWI #x11 at +#x10)") 1)
    ((/= (ash (pf-s32 (+ buf #x0C)) -24) #xEB)
     (say 0 "portfolio: a non-executable AIF image is not implemented") 1)
    ((= (logand (pf-s32 (+ buf #x30)) #xFF) 26)
     (say 0 "portfolio: a 26-bit AIF image is not implemented") 1)
    (t
     (let* ((reloc (pf-s32 (+ buf #x04)))
            (zinit (pf-s32 (+ buf #x08)))
            (ro (pf-s32 (+ buf #x14)))
            (rw (pf-s32 (+ buf #x18)))
            (zi (pf-s32 (+ buf #x20)))
            (link (pf-s32 (+ buf #x28)))
            (body (+ (the u64 ro) rw))
            (need (max (the u64 size) (+ body zi))))
       (declare (type u32 reloc zinit ro rw zi link) (type u64 body need))
       (cond
         ((> need room) (say 0 "portfolio: the image needs more than the " (udec room) " bytes of DRAM for it") 1)
         ((and (= reloc +aif-nop+) (/= link base))
          (say 0 "portfolio: the image does not relocate itself and is linked at " (hex link 8)) 1)
         ;; the relocation list lies where the zero-init area will: only the image may order them
         ((and (/= reloc +aif-nop+) (= zinit +aif-nop+) (/= zi 0))
          (say 0 "portfolio: a self-relocating image with a zero-init area and no zero-init code is not implemented") 1)
         (t
          (dotimes (i size) (pf-w8 (+ base i) (pf-s8 (+ buf i))))
          (when (= zinit +aif-nop+)
            (dotimes (i zi) (pf-w8 (+ base (wrap 32 body) i) 0)))
          (setq *pf-image-end* (+ base (logand (+ (wrap 32 need) 15) #xFFFFFFF0))
                *pf-stack-size* +pf-default-stack+)
          (when (and (>= size #x100) (= (ash (pf-r32 (+ base #x88)) -16) +aif-program+)
                     (/= (pf-r32 (+ base #xA8)) 0))
            (setq *pf-stack-size* (logand (+ (pf-r32 (+ base #xA8)) 7) #xFFFFFFF8)))
          0))))))
