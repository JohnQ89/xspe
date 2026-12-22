;;;; rsxdepthtex.lisp - a depth texture read as colour bytes by a fragment program's grv graph (isel_rsxdepthtex).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; TEX R0 under a key whose unit 0 is a depth texture read as A8R8G8B8 (texture control bit 14): R0's channels are
;;;; bytes of the texel's 24-bit depth. The sampler here gives each lane a depth of its own.

(in-package :isel)

(defparameter *depths* (list 0.0 0.25 0.5 (/ 8388609.0 16777216.0) 0.75 0.99999994 1.0 2.0))

(defun grvrun-sample (frame imm n mask)
  "lane L's depth in the four channels"
  (declare (type (simple-array u32 (8192)) frame) (type u32 imm n mask) (ignorable imm n mask))
  (dotimes (l 8) (dotimes (c 4) (setf (aref frame (+ +gf-sres+ (* c 8) l)) (f32-bits (nth l *depths*)))))
  nil)

(let ((k (make-rsx-shade-key)) (cslots (make-array 256 :element-type 'u32 :initial-element 0)) (addr #x24000) (bad 0)
      (frame (make-array 8192 :element-type 'u32 :initial-element 0))
      (banks (make-array 4096 :element-type 'u32 :initial-element 0)))
  (loop for w in (isa.rsx::fp-memory-words
                  (list (isa.rsx::fp-assemble 'isa.rsx::tex :dst 0 :tex 0 :attr 4 :src0 (isa.rsx::fp-src-bits :input 0) :end t)))
        for a from addr by 4 do (mem-write 32 a w))
  (dotimes (u 16) (setf (aref (rsk-tex-kind k) u) 1))
  ;; R0.x to .w: the program's bytes 3, 4, 5 and 6 (its rf, gf, bf and af)
  (setf (rsk-shader-control k) #x40 (aref (rsk-tex-control k) 0) #x4000
        (aref (rsk-tex-remap k) 0) (logior 3 (ash 4 3) (ash 5 6) (ash 6 9)))
  (when (= (rsxgrv-fp-stage-graph addr k *gs-iface* cslots) #xFFFFFFFF) (error "isel_rsxdepthtex: the program is refused"))
  (grv-dead)
  (setf (aref frame +gf-ctl+) 255 (aref frame (+ +gf-ctl+ 1)) 255)
  (unless (= (grvrun frame banks) 0) (error "isel_rsxdepthtex: the graph did not run"))
  (dotimes (l 8)
    ;; the depth, no more than 1, as the nearest of 0 to 2^24 - 1: whole numbers judge it
    (let* ((d (min 1.0 (nth l *depths*))) (q (floor (+ (* (floor (* d 16777216.0)) 16777215) 8388608) 16777216)))
      (flet ((byte-of (chan) (let ((v (* 255.0 (bits-f32 (aref frame (+ +gf-out+ (* 8 chan) l)))))) (floor (+ v 0.5)))))
        (let ((got (logior (ash (byte-of 3) 16) (ash (byte-of 0) 8) (byte-of 1))))
          (unless (= got q) (incf bad))
          (format t "~:[WRONG~;ok   ~] depth ~8,'0X: bytes ~6,'0X~@[, not ~6,'0X~]~%"
                  (= got q) (f32-bits (nth l *depths*)) got (and (/= got q) q))))))
  (format t "~D wrong~%" bad)
  (when (> bad 0) (error "isel_rsxdepthtex: ~D wrong" bad)))
