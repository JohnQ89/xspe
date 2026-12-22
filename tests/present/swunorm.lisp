;;;; swunorm.lisp - GPU-free test (present_sw_unorm): a value from 0 to 1 as an unorm of 8, 16 and 24 bits, to nearest.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Each value is K / 2^24, a single that holds it exactly, so K (2^BITS - 1) / 2^24 is what SW-UNORM-INT rounds, and
;;;; whole numbers judge it. Its product is rounded once to a single, which from 2^23 on is a whole number: there the
;;;; result is the nearest one, half a step away at most. Under that the product keeps half a step or finer, and its
;;;; own rounding adds a quarter of a step at most.

(in-package :present)

(defparameter *wrong* 0)

(defun off-p (k bits)
  "true where K / 2^24 as an unorm of BITS bits is not the nearest one"
  (let* ((q (sw-unorm-int (/ (float k 1.0) 16777216.0) bits)) (away (abs (- (ash q 24) (* k (- (ash 1 bits) 1))))))
    (or (> q (- (ash 1 bits) 1)) (> away (if (>= q (ash 1 23)) (ash 1 23) (+ (ash 1 23) (ash 1 22)))))))

(dolist (bits '(8 16 24))
  (let ((n 0) (bad 0) (first nil))
    (flet ((try (k) (incf n) (when (off-p k bits) (incf bad) (unless first (setq first k)))))
      (do ((k 0 (+ k 4097))) ((> k 16777216)) (try k))
      (dotimes (i 64) (try i) (try (- 16777216 i)) (try (+ 8388608 i)) (try (- 8388608 i))))
    (incf *wrong* bad)
    (format t "~D bits: ~D of ~D values wrong~@[, the first ~D / 2^24~]; 1.0 is ~D of ~D~%"
            bits bad n first (sw-unorm-int 1.0 bits) (- (ash 1 bits) 1))))
(format t "~D wrong~%" *wrong*)
(when (> *wrong* 0) (error "present_sw_unorm: ~D wrong" *wrong*))
