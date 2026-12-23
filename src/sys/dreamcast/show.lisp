;;;; show.lisp - Dreamcast picture presenter: direct Vulkan PVR2 scanout or CPU framebuffer scanout.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.dreamcast)

(define-picture-show dreamcast-show-pixels
    (dreamcast-size)
    (x y)
    (logior (ash (screen-pixel x y) 8) #xFF))

(defmacro define-dreamcast-show ()
  (let ((vk-img (find-symbol "*DC-VK-IMAGE*" :present))
        (vk-ren (find-symbol "*DC-VK-RENDERED*" :present))
        (show-img (find-symbol "PRESENT-SHOW-IMAGE" :present)))
    (if (and vk-img vk-ren show-img)
        `(defun dreamcast-show ()
           (if (and (= ,vk-ren 1) (/= ,vk-img 0))
               (,show-img ,vk-img)
               (dreamcast-show-pixels))
           nil)
        `(defun dreamcast-show ()
           (dreamcast-show-pixels)
           nil))))

(define-dreamcast-show)
