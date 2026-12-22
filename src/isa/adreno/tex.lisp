;;;; tex.lisp - a texture's and a sampler's descriptors for the raw draw: a linear 2D texture, its sampler, as Mesa's fd6_view.cc and turnip lay them out on the a6xx and the a8xx.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A descriptor is a bindless set's 64-byte slot (16 dwords; a sampler takes the first 4, the rest 0), the slot a
;;;; fragment program's sam names by its immediate texture and sampler indices (grvadreno.lisp).
;;;;
;;;;   (adreno-texture-descriptor m off addr width height pitch format swizzle) -> 1, or 0 and why
;;;;       the texture at ADDR (64-byte aligned): WIDTH x HEIGHT texels, linear, PITCH bytes a row of texels, or of a
;;;;       codec's blocks (a multiple of 64), one level. FORMAT is the a6xx_format and, from bit 8, the a3xx_color_swap (format.lisp's
;;;;       code without its base); SWIZZLE the component each of R G B A reads, 3 bits each from bit 0: 0 to 3 the
;;;;       format's red, green, blue and alpha, 4 zero, 5 one
;;;;   +ADRENO-TEX-RGBA8+, +ADRENO-TEX-XYZW+: RGBA8 unorm with red the first byte, and read as written
;;;;   (adreno-sampler-descriptor m off filter wrap-s wrap-t) -> 1, or 0 and why
;;;;       FILTER 0 nearest, 1 linear (magnifying and minifying, one level); WRAP-S, WRAP-T a6xx_tex_clamp's codes
;;;;       (0 repeat, 1 clamp to edge, 2 mirrored repeat, 3 clamp to border, 4 mirror clamp)

(in-package :isa.adreno)

(defun adr-desc-zero (m off from)
  "dwords FROM .. 15 of the slot at byte OFF of map M: 0"
  (declare (type (unsigned-byte 32) m off from))
  (loop for i from from below 16 do (host-adreno-map-write32 m (+ off (* 4 i)) 0)))

(defconstant +adreno-tex-rgba8+ (adreno-enum-value-of "a6xx_format" "FMT6_8_8_8_8_UNORM"))
(defconstant +adreno-tex-xyzw+ #o3210)

(defmacro adr-swiz (swizzle k)
  "output K's component of SWIZZLE as the chip numbers it (a6xx_tex_swiz: X 0 .. W 3, zero 4, one 5; the a8xx's: zero 1, one
   2, X 3 .. W 6)"
  (let ((c `(ldb (byte 3 ,(* 3 k)) ,swizzle)))
    `(apr-chip-case (6 ,c) (8 (if (< ,c 4) (+ ,c 3) (- ,c 3))))))

(defmacro adr-tex-block (format)
  "the block of FORMAT by its description (format.lisp): its width and height in texels in bits 0 to 3 and 4 to 7 (1 and
   1 with no codec), its bytes from bit 8; 0 where the chip has no such format"
  (let ((groups nil))
    (dolist (r (adreno-format-rows))
      (when (and (= (third r) 0) (= (fourth r) 0))
        (let* ((w (sixth r))
               (b (if (eq (first w) :codec) (third w) (list 1 1 (floor (reduce #'+ (mapcar #'first w)) 8))))
               (v (logior (first b) (ash (second b) 4) (ash (third b) 8)))
               (g (or (assoc v groups) (first (push (list v) groups)))))
          (pushnew (second r) (cdr g)))))
    `(case (ldb (byte 8 0) ,format)
       ,@(mapcar (lambda (g) (list (sort (copy-list (cdr g)) #'<) (car g))) (reverse groups))
       (otherwise 0))))

(defun adreno-texture-row-bytes (format width)
  "the bytes of a row of WIDTH texels of FORMAT, or of its blocks; 0 where the chip has no such format"
  (declare (type (unsigned-byte 32) format width))
  (let ((b (adr-tex-block format)))
    (declare (type (unsigned-byte 32) b))
    (if (= b 0) 0 (* (ash b -8) (floor (+ width (ldb (byte 4 0) b) -1) (ldb (byte 4 0) b))))))

(defun adreno-texture-rows (format height)
  "the rows of HEIGHT texels of FORMAT, or of its blocks; 0 where the chip has no such format"
  (declare (type (unsigned-byte 32) format height))
  (let ((b (adr-tex-block format)))
    (declare (type (unsigned-byte 32) b))
    (if (= b 0) 0 (floor (+ height (ldb (byte 4 4) b) -1) (ldb (byte 4 4) b)))))

(defun adreno-texture-descriptor (m off addr width height pitch format swizzle)
  (declare (type (unsigned-byte 32) m off width height pitch format swizzle) (type (unsigned-byte 64) addr))
  (cond
    ((= (adreno-texture-rows format 1) 0)
     (host-write-string "adreno: a texture of format ") (host-write-hex (ldb (byte 8 0) format) 2)
     (host-write-string " is refused: the chip has no such format") (host-newline) 0)
    ;; the a8xx's pitch field holds 8 pitch in 24 bits: 8 p fits n bits for p under 2^(n - 3) alone (ucas: wrap of
    ;; 8 p over every u21 is exact for 0 .. 2^18 - 1), so a pitch under 2^21; the a6xx's holds 22 bits
    ((or (= width 0) (= height 0) (> width 16384) (> height 16384) (/= (logand pitch 63) 0) (< pitch (adreno-texture-row-bytes format width))
         (>= pitch 2097152) (/= (logand addr 63) 0))
     (host-write-string "adreno: a texture of ") (host-write-udec width) (host-write-string "x") (host-write-udec height)
     (host-write-string ", ") (host-write-udec pitch) (host-write-string " bytes a row at ") (host-write-hex addr 16)
     (host-write-string " is refused: 1 to 16384 a side, rows 64-byte aligned, holding the width and under 2097152 bytes,")
     (host-write-string " the base 64-byte aligned") (host-newline) 0)
    ((and (/= +apr-chip+ 6) (/= +apr-chip+ 8))
     (host-write-string "adreno: the texture descriptor is the a6xx's and the a8xx's: this build's chip is A")
     (host-write-udec +apr-chip+) (host-write-string "XX") (host-newline) 0)
    (t
     (apr-chip-case
      (6 (host-adreno-map-write32 m off (adreno-reg-value (:packet "A6XX_TEX_MEMOBJ" "0")
                                                          :tile_mode "TILE6_LINEAR" :swiz_x (adr-swiz swizzle 0)
                                                          :swiz_y (adr-swiz swizzle 1) :swiz_z (adr-swiz swizzle 2)
                                                          :swiz_w (adr-swiz swizzle 3)
                                                          :fmt (ldb (byte 8 0) format) :swap (ldb (byte 2 8) format)))
         (host-adreno-map-write32 m (+ off 4) (adreno-reg-value (:packet "A6XX_TEX_MEMOBJ" "1") :width width :height height))
         ;; the pitch in bytes; PITCHALIGN log2 of the rows' alignment less 6 (64 bytes: 0)
         (host-adreno-map-write32 m (+ off 8) (adreno-reg-value (:packet "A6XX_TEX_MEMOBJ" "2") :pitch pitch
                                                                :type "A6XX_TEX_2D"))
         ;; a layer's bytes in 4 KiB units, as Mesa writes it for a single layer too
         (host-adreno-map-write32 m (+ off 12) (adreno-reg-value (:packet "A6XX_TEX_MEMOBJ" "3")
                                                                 :array_pitch (ash (* pitch (adreno-texture-rows format height)) -12)))
         (host-adreno-map-write32 m (+ off 16) (ldb (byte 32 0) addr))
         (host-adreno-map-write32 m (+ off 20) (adreno-reg-value (:packet "A6XX_TEX_MEMOBJ" "5")
                                                                 :base_hi (ldb (byte 17 32) addr) :depth 1))
         (adr-desc-zero m off 6))
      (8 (host-adreno-map-write32 m off (ldb (byte 32 0) addr))
         (host-adreno-map-write32 m (+ off 4) (adreno-reg-value (:packet "A8XX_TEX_MEMOBJ" "1")
                                                                :base_hi (ldb (byte 17 32) addr) :type "A6XX_TEX_2D"
                                                                :depth 1))
         (host-adreno-map-write32 m (+ off 8) (adreno-reg-value (:packet "A8XX_TEX_MEMOBJ" "2") :width width :height height))
         (host-adreno-map-write32 m (+ off 12) (adreno-reg-value (:packet "A8XX_TEX_MEMOBJ" "3")
                                                                 :fmt (ldb (byte 8 0) format) :swap (ldb (byte 2 8) format)
                                                                 :swiz_x (adr-swiz swizzle 0) :swiz_y (adr-swiz swizzle 1)
                                                                 :swiz_z (adr-swiz swizzle 2) :swiz_w (adr-swiz swizzle 3)))
         (host-adreno-map-write32 m (+ off 16) (adreno-reg-value (:packet "A8XX_TEX_MEMOBJ" "4") :tile_mode "TILE6_LINEAR"))
         (host-adreno-map-write32 m (+ off 20) 0)
         ;; the pitch in bits
         (host-adreno-map-write32 m (+ off 24) (adreno-reg-value (:packet "A8XX_TEX_MEMOBJ" "6")
                                                                 :tex_line_offset (* 8 pitch)))
         (adr-desc-zero m off 7)))
     1)))

(defun adreno-sampler-descriptor (m off filter wrap-s wrap-t)
  (declare (type (unsigned-byte 32) m off filter wrap-s wrap-t))
  (cond
    ((or (> filter 1) (> wrap-s 4) (> wrap-t 4))
     (host-write-string "adreno: a sampler of filter ") (host-write-udec filter) (host-write-string ", wraps ")
     (host-write-udec wrap-s) (host-write-string " and ") (host-write-udec wrap-t)
     (host-write-string " is refused: filter 0 or 1, wraps 0 to 4") (host-newline) 0)
    ((and (/= +apr-chip+ 6) (/= +apr-chip+ 8))
     (host-write-string "adreno: the sampler descriptor is the a6xx's and the a8xx's: this build's chip is A")
     (host-write-udec +apr-chip+) (host-write-string "XX") (host-newline) 0)
    (t
     (apr-chip-case
      (6 (host-adreno-map-write32 m off (adreno-reg-value (:packet "A6XX_TEX_SAMP" "0") :xy_mag filter :xy_min filter
                                                          :wrap_s wrap-s :wrap_t wrap-t :wrap_r wrap-t)))
      (8 (host-adreno-map-write32 m off (adreno-reg-value (:packet "A8XX_TEX_SAMP" "0") :xy_mag filter :xy_min filter
                                                          :wrap_s wrap-s :wrap_t wrap-t :wrap_r wrap-t
                                                          :mipmaping_dis 1))))
     (adr-desc-zero m off 1)
     1)))
