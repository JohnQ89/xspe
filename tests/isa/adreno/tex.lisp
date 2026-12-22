;;;; tex.lisp - src/isa/adreno/tex.lisp's descriptors read back field by field, as cffdump prints them, and its refusals.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A 16x16 texture of 64-byte rows at 0x1_0000_1000 and a nearest, repeating sampler (grvfsdev.lisp's on the M3,
;;;; where the draws sampled it as Lisp reads it), a linear, clamped one, then a pitch at the a8xx's field's limit
;;;; and a filter that is none: each dword with its fields by the model's own descriptor layout (A6XX_ or A8XX_).

(in-package :isa.adreno)

(setq *kmd-trace* nil)
(defvar *tk* (make-kmd))
(setf (aref (kmd-map *tk*) 0) (host-adreno-map 0 0 4096))

(defun tex-show (domain off n)
  "dwords 0 .. N - 1 of the slot at OFF of map 0, each as DOMAIN's register of its index"
  (dotimes (i n)
    (let ((v (host-adreno-map-read32 (aref (kmd-map *tk*) 0) (+ off (* 4 i)))))
      (format t "  ~A[~D] ~8,'0X ~A~%" domain i v (adreno-format-reg (adreno-reg-spec (format nil "~D" i) domain) v)))))

(let ((m (aref (kmd-map *tk*) 0)) (a8 (= (adreno-chip) 8)))
  (format t "texture: ~D~%" (adreno-texture-descriptor m 0 #x100001000 16 16 64 +adreno-tex-rgba8+ +adreno-tex-xyzw+))
  (tex-show (if a8 "A8XX_TEX_MEMOBJ" "A6XX_TEX_MEMOBJ") 0 16)
  (let ((bc1 (- (texfmt-code adreno-dxt1-wzyx) +adreno-format-base+)))
    (format t "BC1, 13 x 5, 2 rows of 4 blocks: ~D~%" (adreno-texture-descriptor m 320 #x100002000 13 5 64 bc1 +adreno-tex-xyzw+))
    (tex-show (if a8 "A8XX_TEX_MEMOBJ" "A6XX_TEX_MEMOBJ") 320 7)
    (format t "BC1, 36 texels a row in 64 bytes: ~D~%" (adreno-texture-descriptor m 384 #x100002000 36 4 64 bc1 +adreno-tex-xyzw+)))
  (format t "format FF: ~D~%" (adreno-texture-descriptor m 384 #x100001000 16 16 64 255 +adreno-tex-xyzw+))
  (format t "sampler nearest repeat: ~D~%" (adreno-sampler-descriptor m 64 0 0 0))
  (tex-show (if a8 "A8XX_TEX_SAMP" "A6XX_TEX_SAMP") 64 4)
  (format t "sampler linear clamped: ~D~%" (adreno-sampler-descriptor m 128 1 1 1))
  (tex-show (if a8 "A8XX_TEX_SAMP" "A6XX_TEX_SAMP") 128 1)
  (format t "the largest pitch: ~D~%" (adreno-texture-descriptor m 192 #x100001000 16 16 2097088 +adreno-tex-rgba8+ +adreno-tex-xyzw+))
  (format t "a pitch past it: ~D~%" (adreno-texture-descriptor m 192 #x100001000 16 16 2097152 +adreno-tex-rgba8+ +adreno-tex-xyzw+))
  (format t "filter 2: ~D~%" (adreno-sampler-descriptor m 256 2 0 0)))
