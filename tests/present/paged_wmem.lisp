;;;; paged_wmem.lisp - unit tests for present-paged-put-wmem coalescing and unmapped zeroing.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :present)

(defparameter *unmapped-vas* nil)

(defun test-translate (va)
  (declare (type u64 va))
  (let ((page (ash va -12)) (off (logand va #xFFF)))
    (declare (type u64 page off))
    (case page
      ;; Pages 1, 2, 3 are physically contiguous at #x100000..#x102FFF
      (1 (+ #x100000 off))
      (2 (+ #x101000 off))
      (3 (+ #x102000 off))
      ;; Page 4 is discontiguous at #x200000
      (4 (+ #x200000 off))
      ;; Page 5 is unmapped (hole)
      (5 0)
      ;; Pages 6, 7 are physically contiguous at #x300000..#x301FFF
      (6 (+ #x300000 off))
      (7 (+ #x301000 off))
      (otherwise 0))))

(defun test-unmapped (va)
  (declare (type u64 va))
  (push va *unmapped-vas*)
  nil)

(defun paged-wmem-main ()
  (setq *present-trace* t)
  ;; 1. Contiguous 3-page span coalesces into a single host-vkp-put-wmem call
  (format t "=== contiguous 3 pages ===~%")
  (setq *unmapped-vas* nil)
  (present-paged-put-wmem 256 #x1000 12288 test-translate test-unmapped 39)
  (format t "unmapped=~S~%" (reverse *unmapped-vas*))

  ;; 2. Discontiguous + unmapped hole + resumed contiguous run with unaligned start & end
  (format t "=== mixed runs ===~%")
  (setq *unmapped-vas* nil)
  (present-paged-put-wmem 512 #x2800 #x4C00 test-translate test-unmapped 39)
  (format t "unmapped=~S~%" (reverse *unmapped-vas*)))

(paged-wmem-main)
