;;;; texrefusal.lisp - the shared refusal accounting: a format is recorded and said once, eight fit.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A reset clears both the count and the list. No message is printed here: each host owns the
;;;; sentence, and a test of it must name that host.

(in-package :present)

(defun show (what x)
  (format t "~A ~D~%" what x))

(let ((r (make-texrefusal)) (a #x10086) (b #x10087))
  (show "new" (texrefusal-record r a))
  (show "same" (texrefusal-record r a))
  (show "said" (texrefusal-said r))
  (show "other" (texrefusal-record r b))
  (show "said-two" (texrefusal-said r))
  (setf (texrefusal-count r) 3)
  (show "count" (texrefusal-count r))
  (texrefusal-reset r)
  (show "said-reset" (texrefusal-said r))
  (show "count-reset" (texrefusal-count r)))

;; eight distinct formats fit; the ninth is not said, and is still not recorded
(let ((r (make-texrefusal)))
  (dotimes (i 10)
    (texrefusal-record r (+ #x20000 i)))
  (show "said-full" (texrefusal-said r))
  (show "ninth" (texrefusal-record r #x20008)))

;; the shared render-target accounting says one format once and counts every refusal
(let ((p (make-present)))
  (present-reset-common p)
  (show "note-new" (present-note-no-format p 64 64 #x1F2A0 "host"))
  (show "note-same" (present-note-no-format p 64 64 #x1F2A0 "host"))
  (show "note-count" (texrefusal-count (pr-refusal p)))
  (show "note-said" (texrefusal-said (pr-refusal p))))
