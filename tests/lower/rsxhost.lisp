;;;; rsxhost.lisp - C99 lowering check for src/isa/rsx/hostdraw.lisp (lower_rsx_hostdraw).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.rsx)

(declaim (type (simple-array u32 (4096)) *test-fifo*))
(defvar *test-fifo* (make-array 4096 :element-type 'u32 :initial-element 0))

(define-entry main "main" ()
  (rsx-hd-reset)
  (let ((n0 0) (n1 0) (n2 0) (n3 0))
    (declare (type u32 n0 n1 n2 n3))
    (setq n0 (rsx-hd-emit-init *test-fifo* 0 #xFEED0000 #xFEED0001))
    (setq n1 (rsx-hd-emit-clear *test-fifo* n0))
    (setq *rsx-hd-tex-en* 1 *rsx-hd-tex-dirty* 1 *rsx-hd-va-dirty* 1 *rsx-hd-count* 6)
    (setq n2 (rsx-hd-emit-draw *test-fifo* n1))
    (setq n3 (rsx-hd-emit-copy *test-fifo* n2 #xFEED0000 #xFEED0001 0 #x20000 256 256 256 64))
    (host-write-string "hostdraw words: init ") (host-write-dec n0)
    (host-write-string " clear ") (host-write-dec (- n1 n0))
    (host-write-string " draw ") (host-write-dec (- n2 n1))
    (host-write-string " copy ") (host-write-dec (- n3 n2))
    (host-newline)))

#-ctil (main)
