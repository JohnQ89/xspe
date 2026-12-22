;;;; a8_windows.lisp - GPU-free test (present_a8_windows_{a610,a830}): the Adreno's windows of guest memory, none left.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Colour targets are drawn in place, each through a window of guest memory. A frame with more targets than there were
;;;; windows once (8), and one with more than there are now, read no target back into the CPU's floats: what was drawn is
;;;; in guest memory already. When the kernel maps no window at all, each is read back once and the draws go on in copies.

(in-package :present-a8-inplace-test)

(defparameter *loads* 0 "targets read back")
(let ((load #'present::a8r-load-guest))
  (setf (symbol-function 'present::a8r-load-guest) (lambda (slot) (incf *loads*) (funcall load slot))))

(defun frames (gfx targets n)
  "N frames that draw to each of TARGETS -> (draws taken, targets read back)"
  (setq *loads* 0)
  (let ((taken 0))
    (dotimes (f n) (dotimes (s targets) (incf taken (draw gfx s))))
    (list taken *loads*)))

(let ((gfx (make-gfx)))
  (begin gfx)
  (want "9 targets, 3 frames: draws taken, targets read back" (frames gfx 9 3) '(27 0))
  (want "40 targets, 3 frames: the same" (frames gfx 40 3) '(120 0))
  (setf (symbol-function 'isa.adreno::kmd-import-useraddr) (lambda (k at n) (declare (ignore k at n)) -1))
  (let ((held (count 1 (loop for s below 40 collect (aref present::*a8r-sf-gpu* s)))))
    (want "40 targets with no window to be had: draws taken, each target the GPU held read back once"
          (frames gfx 40 1) (list 40 held))
    (want "drawn in place still" present::*a8r-inplace* 0)))
(done "present_a8_windows")
