;;;; worksig.lisp - a map with :failed whose item 2 never ends: the system kills its worker (tests/core/worksig.sh).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(worker-map (lambda (i) (loop while (= i 2)) i) '(1 2 3) :what "the test's map"
            :failed (lambda (i message) (format t "refused: ~D: ~A~%" i message)))
(format t "not reached~%")
