;;;; record.lisp - a vkCmd* recorded and submitted: what it does once, and what each submit does again.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A command that sets state, draws or dispatches takes effect in the model when it is recorded. A submit does not
;;;; take it again: the count stays, and so does what the next command buffer has set. A fill is the queue's work: it
;;;; writes its buffer at each submit, and not before.

(in-package :isa.vk)

(defvar *m* (make-vk-model))
(defvar *a* (vkm-arena *m*))
(vka-init *a*)

(defmacro at (type &rest members)
  `(let ((p (vk-alloc *a* ,type))) (vk-set *a* ,type p ,@members) p))

(defun say (what)
  (let ((gfx (vkm-gfx *m*)))
    (format t "~A: draws ~D, dispatches ~D, label depth ~D, viewport 0's x ~,1F, buffer 1 ~A~%" what
            (gs draw serial) (vkm-dispatch-serial *m*) (vkm-debug-label-depth *m*) (gs viewport 0 x)
            (cond ((= (aref (vkm-writers *m*) 1) 0) "not written") ((= (aref (vkm-raced *m*) 1) 0) "written")
                  (t "written twice with nothing between")))))

(defun viewport (x) (vk/cmd-set-viewport *m* 0 1 (at VkViewport :x x :width 64.0 :height 64.0 :max-depth 1.0)))

(defun submit ()
  (let ((info (at VkCommandBufferSubmitInfo :command-buffer (vk-tag-handle #xCB 0))))
    (vk/queue-submit2 *m* (vk-tag-handle #x9E 0) 1
                      (at VkSubmitInfo2 :command-buffer-info-count 1 :p-command-buffer-infos info) 0)))

(say "at the start")
(vk/begin-command-buffer *m* 0)
(viewport 11.0)
(vk/cmd-begin-debug-utils-label-ext *m* (vk-alloc *a* VkDebugUtilsLabelEXT))
(vk/cmd-draw *m* 3 1 0 0)
(vk/cmd-dispatch *m* 1 1 1)
(vk/cmd-fill-buffer *m* (vk-tag-handle #xB0 1) 0 64 0)
(vk/end-command-buffer *m*)
(say "recorded")
(viewport 22.0)
(say "a viewport set after it")
(submit)
(say "submitted")
(submit)
(say "submitted again")
