;;;; mxstaged.lisp - two draws from the same buffers in one frame, which the program fills again between them (kit case mxstaged)
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The presenter copies a draw's vertices and constants once and takes the copy for the next draw. When a job has ended, the
;;;; program may have written the buffers again: the second draw needs what is there now (src/sys/nx/gpuwb.lisp, MX-STAGE-LOOK).
;;;; The state and the programs are mxdraw.lisp's.

(in-package :present-mxdraw-test)

(defun staged-main ()
  (setup)
  (if (/= (present:present-open 64 32 2) 0)
      (progn (host-write-string "SKIP: no Vulkan device") (host-newline))
      (let ((p present:*present*) (space 0))
        (declare (type (unsigned-byte 32) space))
        (mxm (mxi set-color-clear-value 0) 0) (mxm (mxi set-color-clear-value 1) 0)
        (mxm (mxi set-color-clear-value 2) (f32-bits 1.0)) (mxm (mxi set-color-clear-value 3) (f32-bits 1.0))
        (mxm (mxi clear-surface) #x3C)
        (programs #xFFFFFFFF 0)
        ;; the left half in the bank's colour
        (vertices -1.0 -1.0 0.0 -1.0 -1.0 3.0)
        (draw)
        (setq space (present:pr-uploads p))
        (setq *mx-jobs* (+ *mx-jobs* 1))
        ;; the right quarter, and green in the bank
        (vertices 0.5 -1.0 3.0 -1.0 0.5 3.0)
        (put-f32 (+ #x2000000000 #x50000) 0.0) (put-f32 (+ #x2000000000 #x50004) 1.0) (put-f32 (+ #x2000000000 #x50008) 0.0)
        (draw)
        (count-line "drawn" *mx-vk-drawn*)
        (count-line "in the same upload space" (if (= space (present:pr-uploads p)) 1 0))
        (present:present-frame-end p (present:present-target p #x100000 64 32 (mx-color-texfmt #xD5)))
        (show "left (4,16), draw 1" (present:host-vkp-pixel 4 16))
        (show "between (40,16), the clear" (present:host-vkp-pixel 40 16))
        (show "right (60,16), draw 2" (present:host-vkp-pixel 60 16))
        (present:present-close))))
