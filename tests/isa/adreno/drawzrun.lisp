;;;; drawzrun.lisp - the raw draw's depth buffer and blending on a device: four quads chained in one submit, every pixel checked.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Not a ctest (no device here): built as drawrun is (src/isa/adreno/README.md, "The raw draw") and run on the phone.
;;;; Target-wide quads, each one colour: A at z = 1 with the test ALWAYS and writes (the depth buffer's clear), B at
;;;; z = 0.5 with LESS (drawn), C at z = 0.75 with LESS (hidden: 0.75 is not less than 0.5), D at z = 0.25, alpha 1/2,
;;;; blended SRC_ALPHA / ONE_MINUS_SRC_ALPHA: every pixel (D + B) / 2, each channel within 1 of it; then E (blue) with
;;;; the test ALWAYS through the state's viewport (the whole target, given as offsets and scales) and a scissor of the
;;;; left half (W / 2 columns): the left half E, the right half still (D + B) / 2. Over E, a quarter
;;;; of the rows each: F at z = -1/2 with the clip volume's z from -w (drawn), G there with it from 0 (clipped: E stays), H at
;;;; z = 3/2, z not clipped (drawn).
;;;;   drawzrun [W [H]]   W x H the target (64)

(in-package :isa.adreno)

(defvar *zdev* (make-kmd))
(declaim (type kmd *zdev*))
(declaim (type (simple-array (unsigned-byte 32) (16)) *zb*))
(defvar *zb* (make-array 16 :element-type '(unsigned-byte 32) :initial-element 0))

(defun dzr-quad (m q z r g b a)
  "quad Q's six vertices at depth Z, its colour R G B A (floats), at 192 Q in map M"
  (declare (type (unsigned-byte 32) m q) (type single-float z r g b a))
  (dotimes (v 6)
    (let ((at (+ (* 192 q) (* 32 v))) (x (if (or (= v 1) (= v 4) (= v 5)) 1.0 -1.0))
          (y (if (or (= v 2) (= v 3) (= v 5)) 1.0 -1.0)))
      (declare (type (unsigned-byte 32) at) (type single-float x y))
      (host-adreno-map-write32 m at (f32-bits x))
      (host-adreno-map-write32 m (+ at 4) (f32-bits y))
      (host-adreno-map-write32 m (+ at 8) (f32-bits z))
      (host-adreno-map-write32 m (+ at 12) (f32-bits 1.0))
      (host-adreno-map-write32 m (+ at 16) (f32-bits r))
      (host-adreno-map-write32 m (+ at 20) (f32-bits g))
      (host-adreno-map-write32 m (+ at 24) (f32-bits b))
      (host-adreno-map-write32 m (+ at 28) (f32-bits a)))))

(defun dzr-near (got want)
  (declare (type (unsigned-byte 32) got want))
  (<= (if (> got want) (- got want) (- want got)) 1))

(define-entry main "main" ()
  (let* ((k *zdev*) (w (if (= (arg-num 0) 0) 64 (arg-num 0))) (h (if (= (arg-num 1) 0) w (arg-num 1)))
         (pitch (logand (+ (* 4 w) 63) (lognot 63))) (zpitch (logand (+ (* 4 w) 255) (lognot 255)))
         (zrows (logand (+ h 31) (lognot 31))))
    (declare (type (unsigned-byte 32) w h pitch zpitch zrows))
    (when (and (= (kmd-open-kgsl k) 1) (= (kmd-check-chip k) 1) (= (kmd-context k) 1)
               (= (kmd-alloc k 65536) 0) (= (kmd-alloc k 4096) 1) (= (kmd-alloc k 4096) 2)
               (= (kmd-alloc k (* pitch h)) 3) (= (kmd-alloc k (* zpitch zrows)) 4))
      (let* ((pm (aref (kmd-map k) 1)) (vm (aref (kmd-map k) 2)) (tm (aref (kmd-map k) 3))
             (vs-n (drp-write pm 0 (drp-vs))) (fs-n (drp-write pm 1024 (drp-fs)))
             (iova (kmd-iova k)) (scratch (+ (aref iova 0) 65472)) (at (adreno-present-init k scratch)) (wrong 0))
        (declare (type (unsigned-byte 32) pm vm tm vs-n fs-n at wrong))
        (dotimes (i (* (floor pitch 4) h)) (host-adreno-map-write32 tm (* 4 i) #xeeeeeeee))
        (dzr-quad vm 0 1.0 1.0 0.0 0.0 1.0)
        (dzr-quad vm 1 0.5 0.0 1.0 0.0 1.0)
        (dzr-quad vm 2 0.75 0.0 0.0 1.0 1.0)
        (dzr-quad vm 3 0.25 1.0 1.0 1.0 0.5)
        (dzr-quad vm 4 0.0 0.0 0.0 1.0 1.0)
        (setf (aref *zb* +adr-st-lo+) (ldb (byte 32 0) (aref iova 4)) (aref *zb* +adr-st-hi+) (ldb (byte 32 32) (aref iova 4))
              (aref *zb* +adr-st-pitch+) zpitch (aref *zb* +adr-st-rows+) zrows)
        ;; the quads: ALWAYS with writes, LESS with writes twice, LESS blended
        (dotimes (q 4)
          (setf (aref *zb* +adr-st-func+) (if (= q 0) 8 2) (aref *zb* +adr-st-write+) (if (= q 3) 0 1)
                (aref *zb* +adr-st-blend+) (if (= q 3) #x10706 0))
          (unless (= at 0)
            (setq at (adreno-draw k at scratch (aref iova 3) pitch w h (+ (aref iova 2) (* 192 q)) 6 1 (aref iova 1)
                                  vs-n (+ (aref iova 1) 1024) fs-n 2 0 0 4 *adr-no-consts* 0 0 0 *zb*))))
        (dzr-quad vm 5 -0.5 0.0 1.0 1.0 1.0)
        (dzr-quad vm 6 -0.5 1.0 0.0 1.0 1.0)
        (dzr-quad vm 7 1.5 1.0 1.0 0.0 1.0)
        ;; E: ALWAYS, no writes, the viewport given, the scissor the left half
        (setf (aref *zb* +adr-st-func+) 8 (aref *zb* +adr-st-write+) 0 (aref *zb* +adr-st-blend+) 0
              (aref *zb* +adr-st-view+) 1
              (aref *zb* +adr-st-xoff+) (f32-bits (* 0.5 (float w))) (aref *zb* +adr-st-xscale+) (f32-bits (* 0.5 (float w)))
              (aref *zb* +adr-st-yoff+) (f32-bits (* 0.5 (float h))) (aref *zb* +adr-st-yscale+) (f32-bits (* 0.5 (float h)))
              (aref *zb* +adr-st-zoff+) 0 (aref *zb* +adr-st-zscale+) (f32-bits 1.0)
              (aref *zb* +adr-st-sc-tl+) 0 (aref *zb* +adr-st-sc-br+) (logior (- (floor w 2) 1) (ash (- h 1) 16)))
        (unless (or (= at 0) (< w 2))
          (setq at (adreno-draw k at scratch (aref iova 3) pitch w h (+ (aref iova 2) (* 192 4)) 6 1 (aref iova 1)
                                vs-n (+ (aref iova 1) 1024) fs-n 2 0 0 4 *adr-no-consts* 0 0 0 *zb*)))
        ;; F, G, H over E's first three quarters of rows: F at z -1/2, the clip volume from -w; G there, it from 0; H at z
        ;; 3/2, z not clipped
        (dotimes (q 3)
          (setf (aref *zb* +adr-st-view+) (case q (0 3) (1 1) (t 5))
                (aref *zb* +adr-st-sc-tl+) (ash (* q (floor h 4)) 16)
                (aref *zb* +adr-st-sc-br+) (logior (- (floor w 2) 1) (ash (- (* (+ q 1) (floor h 4)) 1) 16)))
          (unless (or (= at 0) (< w 2) (< h 4))
            (setq at (adreno-draw k at scratch (aref iova 3) pitch w h (+ (aref iova 2) (* 192 (+ 5 q))) 6 1 (aref iova 1)
                                  vs-n (+ (aref iova 1) 1024) fs-n 2 0 0 4 *adr-no-consts* 0 0 0 *zb*))))
        (if (not (and (/= at 0) (= (kmd-submit k 0 at) 1) (= (kmd-wait k 2000) 1)))
            (progn (host-write-string "drawzrun: the draws did not run") (host-newline))
            (progn
              (dotimes (y h)
                (dotimes (x w)
                  (let ((v (host-adreno-map-read32 tm (+ (* y pitch) (* 4 x)))))
                    (declare (type (unsigned-byte 32) v))
                    ;; red, green, blue (D + B) / 2; alpha D's own (ONE, ZERO): 1/2
                    (unless (if (< x (floor w 2))
                                (= v (cond ((or (< h 4) (< w 2)) #xffff0000)
                                           ((< y (floor h 4)) #xffffff00)
                                           ((and (>= y (* 2 (floor h 4))) (< y (* 3 (floor h 4)))) #xff00ffff)
                                           (t #xffff0000)))
                                (and (dzr-near (ldb (byte 8 0) v) 128) (dzr-near (ldb (byte 8 8) v) 255)
                                     (dzr-near (ldb (byte 8 16) v) 128) (dzr-near (ldb (byte 8 24) v) 128)))
                      (when (< wrong 4)
                        (host-write-string "drawzrun: pixel (") (host-write-udec x) (host-write-string ", ")
                        (host-write-udec y) (host-write-string ") reads ") (host-write-hex v 8) (host-newline))
                      (setq wrong (+ wrong 1))))))
              (host-write-string "drawzrun: ")
              (if (= wrong 0)
                  (progn (host-write-string "every pixel of the ") (host-write-udec w) (host-write-string "x")
                         (host-write-udec h) (host-write-string " target B under D blended, C hidden, E in the scissor, F and H not clipped, G clipped: PASS"))
                  (progn (host-write-udec wrong) (host-write-string " pixels wrong: FAIL")))
              (host-newline)))))))

#-ctil (main)
