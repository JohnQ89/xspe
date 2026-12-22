;; save states and swap (the unix resolute on Linux; stateswap.c): a page of guest memory that is in swap is in the
;; state as one in memory is, in the flat memory, in a shared range of it and in the wide space; without the process's
;; page map, which tells such a page from one never written, a save is refused and leaves the file there was
(defpackage :stateswap-test (:use :common-lisp :core))
(in-package :stateswap-test)
(declaim (type (unsigned-byte 32) *kept*))
(defvar *kept* 7)
(in-package :core)
(define-state :packages (:stateswap-test))
(defhost host-test-stateswap () nil nil)
(define-entry main "main" ()
  (setq stateswap-test::*kept* (+ stateswap-test::*kept* 1))
  (host-test-stateswap)
  nil)
