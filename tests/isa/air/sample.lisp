;;;; sample.lisp - a fragment samples a 2D texture (air_sample).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.air)

(defvar *air-out-dir* nil
  "When bound to a directory path, write sample.metallib there.")

(let ((sh (make-air-shader)))
  (let ((iface (make-shade-iface)))
    (shade-iface-reset iface (gfx-code shade-stage fragment))
    (shade-iface-input iface 0 (gfx-code shade-slot frag-coord) 0 (gfx-code shade-interp noperspective))
    (setf (sif-in-used iface) #b1)
    (shade-iface-output iface 0 (gfx-code shade-slot color) 0)
    (setf (sif-out-used iface) #b1)
    (ais-begin-fragment sh iface)
    (let* ((tex (ais-add-param sh +ap-tex2d-sample+ +aty-ptr-i32-dev+ 0 0))
           (smp (ais-add-param sh +ap-sampler+ +aty-ptr-i8-const+ 0 0))
           (v0 (ais-undef sh +aty-v2f32+))
           (uv (ais-insertelt sh +aty-v2f32+ v0 (ais-const-f32 sh 0) (ais-const-i32 sh 0)))
           (col (ais-sample sh tex smp uv)))
      (ais-out sh 0 col))
    (let ((n (ais-finish sh)))
      (format t "air sample: module ~D bytes, failed ~D~%" n (ais-failed sh))
      (when *air-out-dir*
        (let ((buf (air-bc-bytes (ash-bc sh))) (len (air-bc-length (ash-bc sh))))
          (with-open-file (f (format nil "~A/sample.air" *air-out-dir*)
                             :direction :output :if-exists :supersede
                             :element-type '(unsigned-byte 8))
            (dotimes (i len) (write-byte (aref buf i) f)))))
      (when (or (= n 0) (/= (ais-failed sh) 0))
        (error "air sample: the module did not finish")))))
