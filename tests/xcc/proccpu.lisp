;;;; proccpu.lisp - Q1 test: verify cpu-host and -march=native via /proc/cpuinfo (xcc-no-cpuid=1)
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :xcc)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (setq core::*own-command-line* t))

(define-entry main "main" ()
  (let ((ok 1))
    (declare (type (unsigned-byte 8) ok))
    (setf (tx nout) 0)
    (if (= (cpu-host) 0)
        (setq ok 0)
        (write-out-stdout))
    (when (= ok 1)
      (setf (tx nout) 0)
      (if (= (cpu-resolve (st-lit "native") +tg-x86-64+) 0)
          (setq ok 0)
          (progn
            (out-lit "native ")
            (out-st (cpu name))
            (out-byte 10)
            (write-out-stdout))))
    (run:host-exit-status (if (= ok 1) 0 1))))
