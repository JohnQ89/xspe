;; SPDX-License-Identifier: GPL-3.0-or-later
;; a FLET function that assigns a captured variable through a macro: the lifted function has a copy
(in-package :core)
(defmacro cap-bump (v) `(setq ,v (+ ,v 1)))
(defun fm-count (n)
  (declare (type (unsigned-byte 8) n))
  (let ((c 0))
    (declare (type (unsigned-byte 16) c))
    (flet ((bump () (cap-bump c)))
      (dotimes (i n) (bump))
      c)))
(define-entry main "main" () (host-write-dec (fm-count 3)) (host-newline))
