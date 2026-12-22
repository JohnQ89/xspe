;;;; gsfeed.lisp - primitives that sample pages they write, drawn on the device from a pre-primitive snapshot
;; SPDX-License-Identifier: GPL-3.0-or-later
;;
;; GSVK-DRAW (src/sys/ps2/gsqueue.lisp) against pre-primitive snapshot semantics (via src/isa/gs/draw.lisp),
;; through GS register writes, for primitives whose texture lies on pages they write:
;;   - the bits the texture reads are none the primitive writes (PSMT8H of a frame whose alpha FBMSK or
;;     AFAIL=RGB_ONLY keeps, or ZBUF when ATE=1/ATST=NEVER/AFAIL=FB_ONLY suppresses Z writes): fast batch;
;;   - exact scissor-clipped pixel and sprite texel bounds avoid false boundary page overlaps;
;;   - any remaining self-sampling primitive copies its sampled pages before drawing (+SNAP-ROW+) and runs
;;     fully in parallel on the GPU (or combines with page-tile/serial walk when FRAME and ZBUF share pages).
;; Local memory is filled with random words, then:
;;   A. a sprite 34 x 114 of PSMCT32 at block 11616, 320 wide, scaled from the texels 15 to 47 and 10 to 114
;;      of its own buffer (to its right and below), the depth written to a PSMZ24 buffer; then the same
;;      bilinear;
;;   B. a sprite 34 x 448 of PSMCT32 at block 256, 512 wide, alpha kept by FBMSK, its PSMT8H texture its own
;;      alpha through a CLUT; then the same with alpha written and texels one to one (each pixel its own);
;;   C. two triangles of the frame's own buffer: one copies from 64 pixels to its right (a copy), one from 48
;;      rows above (rows it drew: band after band, as before); a sprite copying from 5 pixels to its left
;;      (pre-primitive snapshot on the device);
;;   D. 200 random sprites of the frame's own buffer, texels one to one at their centres, moved by -8 to 8
;;      pixels each way, with random blending and tests (pre-primitive snapshot);
;;   E. self-sampling blur and shrink passes: horizontal (PSMCT32 and PSMCT16), vertical (PSMCT32), and 2D
;;      bilinear shrink/blur (all pre-primitive snapshot);
;;   F. 16 consecutive PSMT8H sprites reading alpha while FBMSK=#xFF000000 masks alpha (all batched into
;;      1 dispatch), followed by an alpha-writing sprite;
;;   G. boundary-adjacent pages: FBP=210/211 sampling TBP0=2240 rows 0..447 (nearest and bilinear), and
;;      FBP=238 sampling TBP0=6720 rows 0..447 (exact bounds: zero copies, zero bands, zero paged);
;;   H. cross-buffer and mixed self-sampling (pre-primitive snapshot): ZBUF-sampled-while-written (zmeet=1),
;;      mismatched pitch, STQ self-sampling triangle, self-sampling line, and combined clash=1 + fz=1;
;;   I. ATE=1, ATST=NEVER, AFAIL=FB_ONLY sampling ZBUF's pages (with ZMSK=0, ZTST=ALWAYS and GEQUAL), plus
;;      AFAIL=RGB_ONLY sampling own PSMT8H alpha (depth/alpha never written: fast batch, 0 copies/paged).
;; After each, the device's memory is read back and compared word for word. Lowered with the unix and vulkan
;; resolutes and run on the real device (gpu.cmake); prints SKIP without one or without shaderInt64/Float64.

(defpackage :present-gsfeed-test
  (:use :cl :core :isa.gs :present :gsvk))

(in-package :present-gsfeed-test)

(declaim (type gsm *g*) (type u32 *seed* *snap-mode*)
         (type (simple-array (unsigned-byte 8) (512)) *newer*)
         (type (simple-array (unsigned-byte 32) (524288)) *save*))
(defvar *g* (make-gsm))
(defparameter *seed* #x68E31DA4)
(defparameter *snap-mode* 0)  ; 0 both, 1 GPU only (real overlapping TBP0), 2 CPU ref only (shifted TBP0)
(defvar *newer* (make-array 512 :element-type '(unsigned-byte 8) :initial-element 0))
(defvar *save* (make-array 524288 :element-type '(unsigned-byte 32) :initial-element 0))

(defun rnd (n)
  (declare (type u32 n))
  (setq *seed* (wrap 32 (+ (* *seed* 1664525) 1013904223)))
  (if (= n 0) 0 (mod (ash *seed* -8) n)))

(defun rnd32 () (logior (ash (rnd 65536) 16) (rnd 65536)))

;;; ---- the hooks: both draw; what only the reference draws goes up -------------------------------------

(defun gs-written (g bp bw psm x0 y0 x1 y1)
  (declare (type gsm g) (type u32 bp bw x0 y0 x1 y1) (type u8 psm) (ignorable g))
  (when (= *snap-mode* 0)
    (gsvk-pages-of *newer* bp bw psm x0 y0 x1 y1 1))
  nil)

(defun gs-transfer-begun (g)
  (declare (type gsm g))
  (let ((bb (aref (gsm-reg g) #x50)) (pos (aref (gsm-reg g) #x51)) (reg (aref (gsm-reg g) #x52)))
    (unless (= (gsvk-xfer-begin bb pos reg) 0)
      (gs-written g (gsf bb 32 14) (gsf bb 48 6) (gsf bb 56 6) 0 0 2047 2047)))
  nil)

(defun gs-transfer-word (g value)
  (declare (type gsm g) (type u64 value) (ignorable g))
  (gsvk-xfer-word value)
  nil)

(defun sync ()
  (let ((p 0))
    (declare (type u32 p))
    (loop while (< p 512) do
      (if (= (aref *newer* p) 0)
          (setq p (+ p 1))
          (let ((q p))
            (declare (type u32 q))
            (loop while (and (< q 512) (= (aref *newer* q) 1)) do (setf (aref *newer* q) 0) (setq q (+ q 1)))
            (gsvk-upload-pages *g* p (- q p))
            (setq p q)))))
  nil)

(defun gs-drawn-elsewhere (g)
  (declare (type gsm g))
  (cond ((= *snap-mode* 2) 0)
        ((= *snap-mode* 1) (sync) (if (= (gsvk-draw g) 1) 1 0))
        (t (sync) (if (= (gsvk-draw g) 1) 2 0))))

(defun gs-clut-loaded-elsewhere (g csm bp bw psm x y four base)
  (declare (type gsm g) (type u32 bp bw x y base) (type u8 csm psm four) (ignorable g))
  (if (= *snap-mode* 2)
      0
      (progn (sync) (gsvk-clut-load csm bp bw psm x y four base) 2)))

(defun save-mem-pages (spage n)
  (declare (type u32 spage n))
  (let ((m (gsm-mem *g*)) (s0 (* spage 2048)) (cnt (* n 2048)))
    (declare (type u32 s0 cnt))
    (dotimes (i cnt) (setf (aref *save* i) (aref m (+ s0 i)))))
  nil)

(defun restore-mem-pages (dpage n)
  (declare (type u32 dpage n))
  (let ((m (gsm-mem *g*)) (d0 (* dpage 2048)) (cnt (* n 2048)))
    (declare (type u32 d0 cnt))
    (dotimes (i cnt) (setf (aref m (+ d0 i)) (aref *save* i))))
  nil)

(defun dup-mem-pages (dpage spage n)
  (declare (type u32 dpage spage n))
  (let ((m (gsm-mem *g*)) (d0 (* dpage 2048)) (s0 (* spage 2048)) (cnt (* n 2048)))
    (declare (type u32 d0 s0 cnt))
    (dotimes (i cnt) (setf (aref m (+ d0 i)) (aref m (+ s0 i)))))
  nil)

(defmacro with-snap-ref ((src-page n-pages snap-page) &body body)
  "Run BODY on the GPU with the real overlapping TEX0, then run CPU draw.lisp reading from a pre-primitive
   copy of SRC-PAGE..+N-PAGES placed temporarily at SNAP-PAGE (so CPU reference uses exact snapshot semantics)."
  (let ((t0 (gensym "T0")) (s0 (gensym "S0")) (shifted (gensym "SH")))
    `(let* ((,t0 (logand (aref (gsm-reg *g*) #x06) (lognot (ash 7 61))))
            (,s0 *seed*)
            (,shifted (logior (logand ,t0 (lognot #x3FFF)) (* 32 ,snap-page))))
       (declare (type u64 ,t0 ,shifted) (type u32 ,s0))
       (save-mem-pages ,snap-page ,n-pages)
       (dup-mem-pages ,snap-page ,src-page ,n-pages)
       (setq *snap-mode* 1)
       ,@body
       (setq *seed* ,s0 *snap-mode* 2)
       (gs-write *g* #x06 ,shifted)
       ,@body
       (gs-write *g* #x06 ,t0)
       (setq *snap-mode* 0)
       (restore-mem-pages ,snap-page ,n-pages))))

;;; ---- the primitives ---------------------------------------------------------------------------------

(defun plain ()
  "context 1, 640 x 448, no blending, tests or masks"
  (gs-write *g* #x1A 1) (gs-write *g* #x18 (logior (ash 2048 4) (ash (ash 2048 4) 32)))
  (gs-write *g* #x40 (logior 0 (ash 639 16) (ash 0 32) (ash 447 48)))
  (gs-write *g* #x42 0) (gs-write *g* #x45 0) (gs-write *g* #x46 1) (gs-write *g* #x4A 0) (gs-write *g* #x22 0)
  (gs-write *g* #x49 0) (gs-write *g* #x47 0) (gs-write *g* #x4E (logior 210 (ash 1 24) (ash 1 32))))

(defun texture (tbp tbw psm mmag)
  "TEX0: the texture at block TBP, TBW wide, of PSM, 1024 x 512, decal, alpha from it; clamped; MMAG"
  (declare (type u32 tbp tbw psm mmag))
  (gs-write *g* #x06 (logior tbp (ash tbw 14) (ash psm 20) (ash 10 26) (ash 9 30) (ash 1 34) (ash 1 35)))
  (gs-write *g* #x14 (ash mmag 5)) (gs-write *g* #x08 (logior 1 (ash 1 2))))

(defun xyz (x y z)
  (declare (type u32 x y z))
  (gs-write *g* #x05 (logior (* 16 (+ 2048 x)) (ash (* 16 (+ 2048 y)) 16) (ash z 32))))

(defun uv-sprite (x0 y0 x1 y1 u0 v0 u1 v1)
  "a textured sprite of pixels X0..X1, Y0..Y1 (ends excluded), its UV (sixteenths) U0 V0 to U1 V1"
  (declare (type u32 x0 y0 x1 y1 u0 v0 u1 v1))
  (gs-write *g* #x00 (logior 6 (ash 1 4) (ash 1 8)))
  (gs-write *g* #x01 (logior #x80808080 (ash #x3F800000 32)))
  (gs-write *g* #x03 (logior u0 (ash v0 16))) (xyz x0 y0 (rnd32))
  (gs-write *g* #x03 (logior u1 (ash v1 16))) (xyz x1 y1 (rnd32)))

(defun scaled ()
  "A: the sprite scaled from texels to its right and below, nearest then bilinear"
  (plain)
  (gs-write *g* #x4C (logior 363 (ash 5 16) (ash #x00 24)))
  (gs-write *g* #x47 (logior (ash 1 16) (ash 1 17))) (gs-write *g* #x4E (logior 210 (ash 1 24)))
  (texture 11616 5 #x00 0)
  (uv-sprite 0 0 34 114 (+ 8 (* 16 15)) (+ 8 (* 16 10)) (+ 8 (* 16 47)) (+ 8 (* 16 114)))
  (texture 11616 5 #x00 1)
  (uv-sprite 0 0 34 114 (+ 8 (* 16 15)) (+ 8 (* 16 10)) (+ 8 (* 16 47)) (+ 8 (* 16 114))))

(defun alpha-index ()
  "B: the PSMT8H texture of the frame's own alpha through a CLUT (block 14000), alpha kept; then written"
  (plain)
  (gs-write *g* #x4C (logior 8 (ash 8 16) (ash #x00 24) (ash #xFF000000 32)))
  (gs-write *g* #x06 (logior 256 (ash 8 14) (ash #x1B 20) (ash 10 26) (ash 9 30) (ash 1 34) (ash 1 35)
                             (ash 14000 37) (ash 1 61)))
  (gs-write *g* #x14 0) (gs-write *g* #x08 (logior 1 (ash 1 2)))
  (uv-sprite 0 0 34 448 8 8 (+ 8 (* 16 34)) (+ 8 (* 16 448)))
  (gs-write *g* #x4C (logior 8 (ash 8 16) (ash #x00 24)))
  (uv-sprite 0 0 34 448 8 8 (+ 8 (* 16 34)) (+ 8 (* 16 448))))

(defun tri-vertex (x y u v)
  (declare (type u32 x y u v))
  (gs-write *g* #x03 (logior u (ash v 16)))
  (xyz x y #x1000))

(defun copies ()
  "C: a triangle from 64 pixels to its right, one from 48 rows above, a sprite from 5 pixels to its left"
  (plain)
  (gs-write *g* #x4C (logior 0 (ash 10 16) (ash #x00 24)))
  (texture 0 10 #x00 0)
  (gs-write *g* #x00 (logior 3 (ash 1 4) (ash 1 8)))
  (gs-write *g* #x01 (logior #x80808080 (ash #x3F800000 32)))
  (tri-vertex 20 100 (+ (* 16 (+ 20 64)) 8) (+ (* 16 100) 8))
  (tri-vertex 500 130 (+ (* 16 (+ 500 64)) 8) (+ (* 16 130) 8))
  (tri-vertex 300 400 (+ (* 16 (+ 300 64)) 8) (+ (* 16 400) 8))
  (tri-vertex 20 100 (+ (* 16 20) 8) (+ (* 16 (- 100 48)) 8))
  (tri-vertex 600 130 (+ (* 16 600) 8) (+ (* 16 (- 130 48)) 8))
  (tri-vertex 300 400 (+ (* 16 300) 8) (+ (* 16 (- 400 48)) 8))
  (with-snap-ref (0 20 256)
    (uv-sprite 100 20 300 60 (+ 8 (* 16 95)) (+ 8 (* 16 20)) (+ 8 (* 16 295)) (+ 8 (* 16 60)))))

(defun random-copy ()
  "D: a sprite of the frame's own buffer, texels one to one at their centres moved by -8 to 8 each way, with
   random blending and alpha test"
  (with-snap-ref (0 140 256)
    (let* ((x (+ 8 (rnd 560))) (y (+ 8 (rnd 380))) (w (+ 1 (rnd 60))) (h (+ 1 (rnd 50)))
           (u (- (+ x (rnd 17)) 8)) (v (- (+ y (rnd 17)) 8)))
      (declare (type u32 x y w h u v))
      (gs-write *g* #x42 (logior (rnd 3) (ash (rnd 3) 2) (ash (rnd 3) 4) (ash (rnd 3) 6) (ash (rnd 256) 32)))
      (gs-write *g* #x47 (logior (rnd 2) (ash (rnd 8) 1) (ash (rnd 256) 4) (ash (rnd 3) 12)))
      (gs-write *g* #x00 (logior 6 (ash 1 4) (ash (rnd 2) 6) (ash 1 8)))
      (gs-write *g* #x01 (logior (rnd32) (ash #x3F800000 32)))
      (gs-write *g* #x03 (logior (+ 8 (* 16 u)) (ash (+ 8 (* 16 v)) 16))) (xyz x y 0)
      (gs-write *g* #x03 (logior (+ 8 (* 16 (+ u w))) (ash (+ 8 (* 16 (+ v h))) 16))) (xyz (+ x w) (+ y h) 0))))

(defun blur-and-shrink ()
  "E: horizontal (32-bit & 16-bit), vertical (32-bit), and 2D bilinear blur/shrink (all pre-primitive snapshot)"
  (plain)
  ;; PSMCT32 at block 11616 (page 363, 320 wide), blended
  (gs-write *g* #x4C (logior 363 (ash 5 16) (ash #x00 24)))
  (gs-write *g* #x42 (logior 0 (ash 1 2) (ash 2 4) (ash 1 6) (ash #x40 32)))
  (texture 11616 5 #x00 0)
  ;; purely horizontal feedback (-4 px)
  (with-snap-ref (363 20 100)
    (gs-write *g* #x00 (logior 6 (ash 1 4) (ash 1 6) (ash 1 8)))
    (gs-write *g* #x01 (logior #x80808080 (ash #x3F800000 32)))
    (gs-write *g* #x03 (logior (+ 8 (* 16 12)) (ash (+ 8 (* 16 16)) 16))) (xyz 16 16 0)
    (gs-write *g* #x03 (logior (+ 8 (* 16 76)) (ash (+ 8 (* 16 80)) 16))) (xyz 80 80 0))
  ;; purely vertical feedback (-4 rows)
  (with-snap-ref (363 20 100)
    (gs-write *g* #x00 (logior 6 (ash 1 4) (ash 1 6) (ash 1 8)))
    (gs-write *g* #x01 (logior #x80808080 (ash #x3F800000 32)))
    (gs-write *g* #x03 (logior (+ 8 (* 16 16)) (ash (+ 8 (* 16 12)) 16))) (xyz 16 16 0)
    (gs-write *g* #x03 (logior (+ 8 (* 16 80)) (ash (+ 8 (* 16 76)) 16))) (xyz 80 80 0))
  ;; 2D bilinear blur (-3 px, -5 rows, power-of-2 span -> exact f32) + bilinear 2x shrink
  (texture 11616 5 #x00 1)
  (with-snap-ref (363 20 100)
    (gs-write *g* #x00 (logior 6 (ash 1 4) (ash 1 6) (ash 1 8)))
    (gs-write *g* #x01 (logior #x80808080 (ash #x3F800000 32)))
    (gs-write *g* #x03 (logior (+ 4 (* 16 13)) (ash (+ 4 (* 16 11)) 16))) (xyz 16 16 0)
    (gs-write *g* #x03 (logior (+ 4 (* 16 77)) (ash (+ 4 (* 16 75)) 16))) (xyz 80 80 0))
  (with-snap-ref (363 20 100)
    (gs-write *g* #x00 (logior 6 (ash 1 4) (ash 1 6) (ash 1 8)))
    (gs-write *g* #x01 (logior #x80808080 (ash #x3F800000 32)))
    (gs-write *g* #x03 (logior (+ 8 (* 16 0)) (ash (+ 8 (* 16 0)) 16))) (xyz 0 0 0)
    (gs-write *g* #x03 (logior (+ 8 (* 16 128)) (ash (+ 8 (* 16 128)) 16))) (xyz 64 64 0))
  ;; 16-bit PSMCT16 horizontal feedback (-3 px)
  (gs-write *g* #x4C (logior 300 (ash 5 16) (ash #x02 24)))
  (texture 9600 5 #x02 0)
  (with-snap-ref (300 10 100)
    (uv-sprite 16 16 80 80 (+ 8 (* 16 13)) (+ 8 (* 16 16)) (+ 8 (* 16 77)) (+ 8 (* 16 80)))))

(defun disjoint-batched ()
  "F: 16 PSMT8H sprites reading alpha with FBMSK=#xFF000000 (1 batch), then 1 sprite writing alpha"
  (plain)
  (gs-write *g* #x4C (logior 8 (ash 8 16) (ash #x00 24) (ash #xFF000000 32)))
  (gs-write *g* #x06 (logior 256 (ash 8 14) (ash #x1B 20) (ash 10 26) (ash 9 30) (ash 1 34) (ash 1 35)
                             (ash 14000 37) (ash 1 61)))
  (gs-write *g* #x14 0) (gs-write *g* #x08 (logior 1 (ash 1 2)))
  (gsvk-flush)
  (let ((b0 (gsvk-batches)) (c0 (gsvk-copied)))
    (declare (type u64 b0 c0))
    (dotimes (i 16)
      (uv-sprite (* i 8) 0 (+ (* i 8) 32) 64 (+ 8 (* 16 (* i 4))) 8 (+ 8 (* 16 (+ (* i 4) 32))) (+ 8 (* 16 64))))
    (gsvk-flush)
    (host-write-string "F-batch: batches ") (host-write-udec (- (gsvk-batches) b0))
    (host-write-string ", copies ") (host-write-udec (- (gsvk-copied) c0)) (host-newline))
  ;; now write alpha too -> must flush/snapshot cleanly
  (gs-write *g* #x4C (logior 8 (ash 8 16) (ash #x00 24)))
  (uv-sprite 0 0 64 64 8 8 (+ 8 (* 16 64)) (+ 8 (* 16 64))))

(defun boundary-adjacent ()
  "G: FBP=210/211 sampling TBP0=2240 (rows 0..447) and FBP=238 sampling TBP0=6720 (rows 0..447)"
  (plain)
  (gsvk-flush)
  (let ((c0 (gsvk-copied)) (b0 (gsvk-bands)) (p0 (gsvk-paged)))
    (declare (type u64 c0 b0 p0))
    ;; FBP=210 (page 210, 640 wide) sampling TBP0=2240 (page 70, 640 wide, pages 70..209 for rows 0..447)
    (gs-write *g* #x4C (logior 210 (ash 10 16) (ash #x00 24)))
    (texture 2240 10 #x00 0)
    (uv-sprite 0 0 640 448 8 8 (+ 8 (* 16 640)) (+ 8 (* 16 448)))
    ;; FBP=211 (page 211) sampling TBP0=2240 rows 0..447 bilinear (scissor-clipped 512->448 for exact f32)
    (gs-write *g* #x4C (logior 211 (ash 10 16) (ash #x00 24)))
    (texture 2240 10 #x00 1)
    (uv-sprite 0 0 64 512 8 8 (+ 8 (* 16 64)) (+ 8 (* 16 512)))
    ;; FBP=238 (page 238, 320 wide) sampling TBP0=6720 (page 210, 128 wide, pages 210..237 for rows 0..447)
    (gs-write *g* #x4C (logior 238 (ash 5 16) (ash #x00 24)))
    (texture 6720 2 #x00 0)
    (uv-sprite 0 0 128 448 8 8 (+ 8 (* 16 128)) (+ 8 (* 16 448)))
    (texture 6720 2 #x00 1)
    (uv-sprite 0 0 128 512 8 8 (+ 8 (* 16 128)) (+ 8 (* 16 512)))
    (gsvk-flush)
    (host-write-string "G-boundary: copies ") (host-write-udec (- (gsvk-copied) c0))
    (host-write-string ", bands ") (host-write-udec (- (gsvk-bands) b0))
    (host-write-string ", paged ") (host-write-udec (- (gsvk-paged) p0)) (host-newline)))

(defun stq-vertex (x y s tt)
  (declare (type u32 x y) (type single-float s tt))
  (gs-write *g* #x02 (logior (f32-bits s) (ash (f32-bits tt) 32)))
  (gs-write *g* #x01 (logior #x80808080 (ash #x3F800000 32)))
  (xyz x y #x1000))

(defun cross-and-misc ()
  "H: zmeet=1, mismatched pitch, STQ self-sampling triangle, self-sampling line, and combined clash=1+fz=1"
  (plain)
  ;; 1) zmeet=1: FRAME=238 w5, ZBUF=210 PSMZ32 written, TEX0=6720 (page 210) w2
  (gs-write *g* #x4C (logior 238 (ash 5 16) (ash #x00 24)))
  (gs-write *g* #x4E (logior 210 (ash #x0 24)))
  (gs-write *g* #x47 (logior (ash 1 16) (ash 1 17)))
  (texture 6720 2 #x00 0)
  (with-snap-ref (210 8 100)
    (uv-sprite 0 0 64 64 8 8 (+ 8 (* 16 64)) (+ 8 (* 16 64))))
  ;; 2) mismatched pitch: FRAME=0 w10, TEX0=0 w8
  (plain)
  (gs-write *g* #x4C (logior 0 (ash 10 16) (ash #x00 24)))
  (texture 0 8 #x00 0)
  (with-snap-ref (0 20 256)
    (uv-sprite 0 0 64 64 8 8 (+ 8 (* 16 64)) (+ 8 (* 16 64))))
  ;; 3) STQ self-sampling triangle (power-of-2 area & dims -> exact f32)
  (texture 0 10 #x00 0)
  (with-snap-ref (0 30 256)
    (gs-write *g* #x00 (logior 3 (ash 1 4)))
    (stq-vertex 16 16 (/ 12.5 1024.0) (/ 12.5 512.0))
    (stq-vertex 80 16 (/ 76.5 1024.0) (/ 12.5 512.0))
    (stq-vertex 16 80 (/ 12.5 1024.0) (/ 76.5 512.0)))
  ;; 4) self-sampling line (64 steps, UV at texel centres)
  (with-snap-ref (0 10 256)
    (gs-write *g* #x00 (logior 1 (ash 1 4) (ash 1 8)))
    (gs-write *g* #x01 (logior #x80808080 (ash #x3F800000 32)))
    (gs-write *g* #x03 (logior (+ 8 (* 16 12)) (ash (+ 8 (* 16 20)) 16))) (xyz 16 20 0)
    (gs-write *g* #x03 (logior (+ 8 (* 16 76)) (ash (+ 8 (* 16 20)) 16))) (xyz 80 20 0))
  ;; 5) combined clash=1 (self-sampling) + fz=1 (FRAME and ZBUF at same base 0, GEQUAL)
  (gs-write *g* #x4E (logior 0 (ash #x0 24)))
  (gs-write *g* #x47 (logior (ash 1 16) (ash 2 17)))
  (with-snap-ref (0 30 256)
    (uv-sprite 0 0 64 64 (+ 8 (* 16 4)) (+ 8 (* 16 4)) (+ 8 (* 16 68)) (+ 8 (* 16 68)))))

(defun ate-never-fast ()
  "I: ATE=1, ATST=NEVER, AFAIL=FB_ONLY sampling ZBUF (ZMSK=0) + AFAIL=RGB_ONLY sampling own PSMT8H -> fast batch"
  (plain)
  (gsvk-flush)
  (let ((c0 (gsvk-copied)) (b0 (gsvk-bands)) (p0 (gsvk-paged)) (bat0 (gsvk-batches)))
    (declare (type u64 c0 b0 p0 bat0))
    ;; FRAME=238 w5, ZBUF=210 PSMZ32 ZMSK=0, TEX0=6720 (page 210) w2; ATE=1 ATST=0(NEVER) AFAIL=1(FB_ONLY) ZTE=1 ZTST=1(ALWAYS)
    (gs-write *g* #x4C (logior 238 (ash 5 16) (ash #x00 24)))
    (gs-write *g* #x4E (logior 210 (ash #x0 24)))
    (gs-write *g* #x47 (logior 1 (ash 0 1) (ash 1 12) (ash 1 16) (ash 1 17)))
    (texture 6720 2 #x00 0)
    (uv-sprite 0 0 64 64 8 8 (+ 8 (* 16 64)) (+ 8 (* 16 64)))
    ;; Same with ZTST=2(GEQUAL): Z is tested (read) but never written (zw=0) -> still fast batch!
    (gs-write *g* #x47 (logior 1 (ash 0 1) (ash 1 12) (ash 1 16) (ash 2 17)))
    (uv-sprite 64 0 128 64 8 8 (+ 8 (* 16 64)) (+ 8 (* 16 64)))
    ;; AFAIL=3(RGB_ONLY) with FBMSK=0 sampling own PSMT8H alpha -> alpha never written, fast batch!
    (gs-write *g* #x4C (logior 8 (ash 8 16) (ash #x00 24)))
    (gs-write *g* #x47 (logior 1 (ash 0 1) (ash 3 12) (ash 1 16) (ash 1 17)))
    (gs-write *g* #x06 (logior 256 (ash 8 14) (ash #x1B 20) (ash 10 26) (ash 9 30) (ash 1 34) (ash 1 35)
                               (ash 14000 37) (ash 0 61)))
    (gs-write *g* #x14 0) (gs-write *g* #x08 (logior 1 (ash 1 2)))
    (uv-sprite 0 0 64 64 8 8 (+ 8 (* 16 64)) (+ 8 (* 16 64)))
    (gsvk-flush)
    (host-write-string "I-ate-never: batches ") (host-write-udec (- (gsvk-batches) bat0))
    (host-write-string ", copies ") (host-write-udec (- (gsvk-copied) c0))
    (host-write-string ", bands ") (host-write-udec (- (gsvk-bands) b0))
    (host-write-string ", paged ") (host-write-udec (- (gsvk-paged) p0)) (host-newline)))

;;; ---- the check -----------------------------------------------------------------------------------------

(defun check (what)
  "the device's memory against the reference's: the words apart, said after WHAT"
  (sync)
  (gsvk-flush)
  (gsvk-read 0 512)
  (let ((apart 0) (m (gsm-mem *g*)))
    (declare (type u32 apart))
    (dotimes (i 1048576)
      (unless (= (gsvk-word i) (aref m i)) (setq apart (+ apart 1))))
    (host-write-string what) (host-write-string ": words apart from the reference's ") (host-write-udec apart)
    (host-write-string "; drawn there ") (host-write-udec (gsvk-drawn)) (host-write-string ", from a copy ")
    (host-write-udec (gsvk-copied)) (host-write-string ", in bands ") (host-write-udec (gsvk-bands))
    (host-write-string ", declined ") (host-write-udec (gsvk-declined))
    (host-newline))
  nil)

(define-entry main "main" ()
  (cond
    ((/= (present-open 64 32 2) 0)
     (host-write-string "SKIP: no Vulkan device") (host-newline))
    ((or (= (host-vkp-shader-int64) 0) (= (host-vkp-shader-float64) 0))
     (host-write-string "SKIP: the device has no shaderInt64 or no shaderFloat64") (host-newline)
     (present-close))
    ((/= (gsvk-open) 0)
     (host-write-string "the GS's memory on the device was not opened") (host-newline)
     (present-close))
    (t
     (gs-reset *g*)
     ;; random local memory, through one transfer of all of it
     (gs-write *g* #x50 (logior (ash 0 32) (ash 16 48) (ash 0 56)))
     (gs-write *g* #x51 0)
     (gs-write *g* #x52 (logior 1024 (ash 1024 32)))
     (gs-write *g* #x53 0)
     (dotimes (i 524288) (gs-hwreg *g* (logior (ash (rnd32) 32) (rnd32))))
     (sync)
     (scaled)
     (check "A")
     (alpha-index)
     (check "B")
     (copies)
     (check "C")
     (plain)
     (gs-write *g* #x4C (logior 0 (ash 10 16) (ash #x00 24)))
     (texture 0 10 #x00 0)
     (dotimes (i 200) (random-copy))
     (check "D")
     (blur-and-shrink)
     (check "E")
     (disjoint-batched)
     (check "F")
     (boundary-adjacent)
     (check "G")
     (cross-and-misc)
     (check "H")
     (ate-never-fast)
     (check "I")
     (host-write-string "paged total ") (host-write-udec (gsvk-paged)) (host-newline)
     (present-close))))
