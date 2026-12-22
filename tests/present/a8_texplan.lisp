;;;; a8_texplan.lisp - GPU-free test (present_a8_texplan_{a610,a830}): each PS3 texture format as the Adreno samples it against the software path's texel.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; For each format: its plan onto the chip's formats (A8R-TEX-PLAN), then two textures of random bytes, linear
;;;; with padded rows and Morton, uploaded by A8R-TEX-COPY and read back texel by texel the way the sampler is
;;;; told to (the descriptor's format, swap and swizzle, by that format's own description in
;;;; src/isa/adreno/format.lisp): every channel is SW-TEXEL's, the software path's, which reads guest memory.
;;;; Under the format's own swizzle and one that permutes it with a zero and a one. A format with no plan is
;;;; decoded texel by texel as before, and says so.

(in-package :present)

(setq isa.adreno::*kmd-trace* nil isa.adreno::*kmd-maps* nil)
(setf (aref (isa.adreno::kmd-map *a8r-k*) 6) (isa.adreno::host-adreno-map 0 0 65536))

(defun texplan-field (f name off)
  "field NAME of a texel of the host format F at byte OFF of the texture's map: (numerator . denominator), or the half
float's bits"
  (let* ((m (cdr (assoc (aref (isa.adreno::kmd-map *a8r-k*) 6) isa.adreno::*kmd-maps*)))
         (fl (texfmt-field f name)) (n (second fl)) (kind (symbol-name (third fl))) (v 0))
    (loop for (byte . bit) in (core::texfmt-field-bits f name :little) for k from 0
          do (setq v (logior v (ash (ldb (byte 1 bit) (aref m (+ off byte))) k))))
    (cond ((string= kind "UNORM") (cons v (1- (ash 1 n))))
          ((string= kind "SNORM") (let ((top (1- (ash 1 (1- n)))))
                                    (cons (max (- top) (if (logbitp (1- n) v) (- v (ash 1 n)) v)) top)))
          (t v))))

(defun texplan-sample (word swizzle off)
  "the four channels the sampler gives: WORD the descriptor's format and swap, SWIZZLE its components"
  (let ((f (texfmt-find (+ #x1A000 word))))
    (loop for k below 4
          collect (let ((c (ldb (byte 3 (* 3 k)) swizzle)))
                    (cond ((= c 4) '(0 . 1)) ((= c 5) '(1 . 1))
                          (t (let ((ch (nth c (tf-channels f)))) (if (integerp ch) (cons ch 1) (texplan-field f ch off)))))))))

(defun texplan-same-p (want bits)
  "is the single BITS the channel WANT: the fraction, to a fiftieth of its step, or the half float of these bits (a NaN
is any NaN: which one the sampler returns is not described)"
  (cond ((consp want) (< (abs (- (* (bits-f32 bits) (float (cdr want) 1.0)) (float (car want) 1.0))) 0.02))
        ((> (logand want #x7FFF) #x7C00) (> (logand bits #x7FFFFFFF) #x7F800000))
        (t (= bits (fcvt :f32 :f16 :rne want)))))

(defun texplan-check (code layout w h pitch swizzle)
  "the texels of a W x H texture that differ"
  (let* ((plan (a8r-tex-plan code)) (bytes (texfmt-texel-bytes code)) (at #x20000)
         (rows (logand (+ (* bytes w) 63) (lognot 63))) (bad 0))
    (setf (aref *sw-tx-on* 0) 1 (aref *sw-tx-kind* 0) (gfx-code texture-kind d2) (aref *sw-tx-format* 0) code
          (aref *sw-tx-address* 0) at (aref *sw-tx-layout* 0) layout (aref *sw-tx-pitch* 0) pitch
          (aref *sw-tx-width* 0) w (aref *sw-tx-height* 0) h (aref *sw-tx-depth* 0) 1 (aref *sw-tx-levels* 0) 1
          (aref *sw-tx-codec* 0) 0 (aref *sw-tx-bytes* 0) bytes (aref *sw-tx-edge* 0) 0
          (aref *sw-tx-swizzle* 0) swizzle)
    (a8r-tex-copy 0 w h 0 rows plan)
    (dotimes (y h bad)
      (dotimes (x w)
        (let ((v (sw-texel 0 0 w h x y))
              (s (texplan-sample (ldb (byte 10 0) plan) (a8r-tex-swizzle plan swizzle) (+ (* y rows) (* x bytes)))))
          (unless (loop for k below 4 always (texplan-same-p (nth k s) (vec4-ref v k)))
            (incf bad)))))))

;; guest memory: bytes of a linear congruence
(let ((r 1))
  (dotimes (i 8192)
    (setq r (logand (+ (* r 1103515245) 12345) #x7FFFFFFF))
    (mem-write 8 (+ #x20000 i) (ldb (byte 8 16) r))))

(let ((bad 0) (planned 0))
  (dolist (f (reverse *texfmts*))
    (when (and (not (tf-host f)) (member :texture (tf-usage f)))
      (let ((plan (a8r-tex-plan (tf-code f))))
        (if (= plan 0)
            (format t "~(~A~): decoded~%" (tf-name f))
            (let* ((bytes (texfmt-texel-bytes (tf-code f)))
                   (d (loop for swizzle in '(#o3210 #o5042)
                            sum (+ (texplan-check (tf-code f) (gfx-code texture-layout linear) 13 5 (+ (* 13 bytes) 24) swizzle)
                                   (texplan-check (tf-code f) (gfx-code texture-layout morton) 16 8 0 swizzle)))))
              (incf planned) (incf bad d)
              (format t "~(~A~): ~A, ~D bytes reversed, r g b a read ~{~A~^ ~}: ~:[~D texels differ~;same~]~%" (tf-name f)
                      (tf-name (texfmt-find (+ #x1A000 (ldb (byte 10 0) plan)))) (ldb (byte 5 10) plan)
                      (loop for i below 4 collect (nth (ldb (byte 3 (+ 16 (* 3 i))) plan) '(x y z w 0 1)))
                      (= d 0) d))))))
  (when (= planned 0) (error "no guest texture format has a plan: the guest's formats load before src/present/a8raster.lisp"))
  (format t "~D formats sampled as they are, ~D texels differ~%" planned bad))
