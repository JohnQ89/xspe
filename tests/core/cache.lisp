;;;; Cache geometry and branch costs through the common model API.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :core)

(defmodel split-lines :family example :cache-line 128 :l1i-line 32 :l1d-line 64)

(defun check-cache-model (model expected)
  (let* ((keys '(:l1i-size :l1i-ways :l1i-line :l1d-size :l1d-ways :l1d-line
                 :load-use-latency :uop-cache-size :loop-buffer-size :mispredict
                 :taken-branch-penalty :branch-align-window :branch-align-penalty))
         (actual (mapcar (lambda (key) (model-prop model key)) keys)))
    (unless (equal actual expected)
      (error "~S cost properties ~S, expected ~S" model actual expected))))

(check-cache-model :generic-cpu '(0 0 0 0 0 0 0 0 0 0 0 0 0))
(check-cache-model :split-lines '(0 0 32 0 0 64 0 0 0 0 0 0 0))
(check-cache-model :skl    '(32768 8 64 32768  8 64 4 1536  0 16 1 32 2))
(check-cache-model :core2  '(32768 8 64 32768  8 64 3    0 18 15 1  0 0))
(check-cache-model :znver4 '(32768 8 64 32768  8 64 4 6912  0 13 1  0 0))
(check-cache-model :znver5 '(32768 8 64 49152 12 64 4 6144  0 13 1  0 0))
(check-cache-model :a57    '(49152 3 64 32768  2 64 4    0 16 14 1  0 0))
(check-cache-model :a78c   '(65536 4 64 65536  4 64 4 1536  0 10 1  0 0))
(check-cache-model :g4     '(65536 4 64 65536  4 64 4    0  0 10 1  0 0))
(unless (= 32 (getf (costm-props (find-cost-model :skl)) :branch-align-window))
  (error "missing cost model alignment window"))
(format t "cache and branch properties ok~%")
