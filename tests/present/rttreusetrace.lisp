;; rttreuse.lisp against the reference device and the reference Vulkan:
;; no pixels (0), but each case says what its texture unit read
;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :sys.ps3.present)

(defvar *model* (isa.vk:make-vk-model))
(setq *present-arena* (isa.vk:vkm-arena *model*)
      isa.vk:*vk-reference-model* *model*)
(main)
