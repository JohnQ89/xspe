;; SPDX-License-Identifier: GPL-3.0-or-later
;; a FLET body that assigns a captured variable through a macro while a local function reads it
(in-package :core)
(defmacro cap-bump (v) `(setq ,v (+ ,v 1)))
(defun fm-outer (x)
  (declare (type (unsigned-byte 16) x))
  (flet ((read-x () (+ x 500)))
    (cap-bump x)
    (read-x)))
(define-entry main "main" () (host-write-dec (fm-outer 5)) (host-newline))
