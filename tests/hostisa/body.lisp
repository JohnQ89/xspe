;;;; body.lisp - a DEFHOST answered in Lisp by a host layer (src/hostisa/body.lisp), lowered.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Host functions that no resolute has: without a layer the C compiler stops at their names. Those with the names of a
;;;; GPU's interface are answered by src/hostisa/gpu/none.lisp's rule, the others by bodylayer.lisp, loaded after this
;;;; file. The reference bodies say what no answer of a layer is, so a line with "reference" is a body that was not
;;;; taken. tests/hostisa/tests.cmake: hostisa_body.

(in-package :core)

(declaim (type u32 *body-n*))
(defvar *body-n* 0)

(defhost host-vk-body-open ((width u32) (height u32) (mode u32)) s32 0)
(defhost host-vk-body-image ((width u32) (name string)) u32 77)
(defhost host-vkp-body-buffer () u64 #xB0FFE4)
(defhost host-vkp-body-put ((words (simple-array (unsigned-byte 32) (4))) (count u32)) nil
  (host-write-string "reference put") (host-newline))
(defhost host-mtlp-body-open () s32 0)
(defhost host-body-stored () u32 77)
(defhost host-body-sum ((a u32) (b u32)) u32 77)

(declaim (type (simple-array (unsigned-byte 32) (4)) *body-words*))
(defvar *body-words* (make-array 4 :element-type '(unsigned-byte 32) :initial-element 3))

(defun body-next () "an argument's effect" (setq *body-n* (wrap 32 (+ *body-n* 1))) *body-n*)
(defun body-say (what) (host-write-string what) (host-newline))

(defun body-main ()
  (if (< (host-vk-body-open 640 480 0) 0) (body-say "no GPU") (body-say "dead: reference open"))
  (when (/= (host-vk-body-image 640 "an image") 0) (body-say "dead: reference image"))
  (when (/= (host-vkp-body-buffer) 0) (body-say "dead: reference buffer"))
  (when (= (host-mtlp-body-open) 0) (body-say "dead: reference Metal"))
  (host-vkp-body-put *body-words* (body-next))
  (body-next)
  (host-write-string "a global: ") (host-write-udec (host-body-stored)) (host-newline)
  (host-write-string "a sum: ") (host-write-udec (host-body-sum (body-next) 40)) (host-newline)
  nil)

(define-entry main "main" () (body-main))
