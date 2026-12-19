;;;; Ultra-thin raw-presented mobile touch controller overlay (zero SDL, zero blending).
;;;; Callable from both tools/gui/src/ and kit presenters on 640x360 or arbitrary RGBA buffers.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :gui.xmb)

;; 1-based control ids (0 = none):
;;  1 UP, 2 DOWN, 3 LEFT, 4 RIGHT, 5 A (Cross), 6 B (Circle), 7 X (Square),
;;  8 Y (Triangle), 9 L (L1), 10 R (R1), 11 SELECT, 12 MENU (Home), 13 START.
(defconstant touch-control-count 13)
(defconstant touch-menu-bit #x10000)

(declaim (type (simple-array u32 (14)) *touch-x* *touch-y* *touch-w* *touch-h*
               *touch-bit* *touch-key* *touch-glyph*))

(defparameter *touch-x*
  (make-array 14 :element-type 'u32
              :initial-contents '(0  85  85  15 155 830 900 760 830  15 875 330 452 575)))
(defparameter *touch-y*
  (make-array 14 :element-type 'u32
              :initial-contents '(0 570 760 665 665 760 665 665 570 455 455 825 825 825)))
(defparameter *touch-w*
  (make-array 14 :element-type 'u32
              :initial-contents '(0  70  70  70  70  70  70  70  70 110 110  95  96  95)))
(defparameter *touch-h*
  (make-array 14 :element-type 'u32
              :initial-contents '(0  95  95  95  95  95  95  95  95  65  65  60  60  60)))
;; Abstract HID / host-pad-state button bits (matching src/lib/hosts.lisp and ainput.c).
(defparameter *touch-bit*
  (make-array 14 :element-type 'u32
              :initial-contents '(0 #x00010 #x00040 #x00080 #x00020
                                    #x04000 #x02000 #x08000 #x01000
                                    #x00400 #x00800 #x00001 #x10000 #x00008)))
;; USB HID keyboard usages for XMB navigation (0 = gameplay-only / menu handled specially).
(defparameter *touch-key*
  (make-array 14 :element-type 'u32
              :initial-contents '(0 82 81 80 79 40 41 0 0 80 79 0 0 40)))
;; Single ASCII glyph per button: ^ v < > A B X Y L R - M +
(defparameter *touch-glyph*
  (make-array 14 :element-type 'u32
              :initial-contents '(0 94 118 60 62 65 66 88 89 76 82 45 77 43)))

;; State layout in a 6-element u32 vector:
;;   0: mode (0 off, 1 auto on first touch, 2 always visible)
;;   1: visible (0 hidden, 1 drawn)
;;   2: buttons (current bitmask, bits 0..16)
;;   3: prev (previous frame's bitmask)
;;   4: pressed (rising edge bits = buttons & ~prev)
;;   5: active (current 1-based control id, or 0)
(defmacro make-touch-pad ()
  `(make-array 6 :element-type 'u32 :initial-element 0))

(defun tp-mode (pad)
  (declare (type (simple-array u32 (6)) pad))
  (aref pad 0))

(defun tp-visible (pad)
  (declare (type (simple-array u32 (6)) pad))
  (aref pad 1))

(defun tp-buttons (pad)
  (declare (type (simple-array u32 (6)) pad))
  (aref pad 2))

(defun tp-prev (pad)
  (declare (type (simple-array u32 (6)) pad))
  (aref pad 3))

(defun tp-pressed (pad)
  (declare (type (simple-array u32 (6)) pad))
  (aref pad 4))

(defun tp-active (pad)
  (declare (type (simple-array u32 (6)) pad))
  (aref pad 5))

(defun touch-set-mode (pad mode)
  "Set overlay MODE (0 off, 1 auto, 2 forced on) and sync visibility."
  (declare (type (simple-array u32 (6)) pad) (type u32 mode))
  (setf (aref pad 0) mode
        (aref pad 1) (if (= mode 2) 1 0))
  (when (= mode 0)
    (setf (aref pad 2) 0 (aref pad 3) 0 (aref pad 4) 0 (aref pad 5) 0))
  mode)

(defun touch-button-bit (id)
  (declare (type u32 id))
  (if (and (>= id 1) (<= id touch-control-count)) (aref *touch-bit* id) 0))

(defun touch-button-key (id)
  (declare (type u32 id))
  (if (and (>= id 1) (<= id touch-control-count)) (aref *touch-key* id) 0))

(defun touch-hit (x y)
  "Hit-test logical viewport coordinates (0..1000, 0..1000) -> 1..13 or 0."
  (declare (type u32 x y))
  (dotimes (i touch-control-count 0)
    (let* ((id (+ i 1))
           (bx (aref *touch-x* id)) (by (aref *touch-y* id))
           (bw (aref *touch-w* id)) (bh (aref *touch-h* id)))
      (declare (type u32 id bx by bw bh))
      (when (and (>= x bx) (< x (+ bx bw)) (>= y by) (< y (+ by bh)))
        (return id)))))

(defun touch-update (pad down x y)
  "Advance touch overlay state from pointer (DOWN 0/1, logical X/Y in 0..1000) -> buttons bitmask."
  (declare (type (simple-array u32 (6)) pad) (type u32 down x y))
  (let ((mode (aref pad 0)) (prev (aref pad 2)))
    (declare (type u32 mode prev))
    (when (= mode 0)
      (setf (aref pad 2) 0 (aref pad 3) prev (aref pad 4) 0 (aref pad 5) 0)
      (return-from touch-update 0))
    (when (and (= mode 1) (= down 1) (= 0 (aref pad 1)))
      (setf (aref pad 1) 1))
    (let* ((vis (aref pad 1))
           (id (if (and (= vis 1) (= down 1)) (touch-hit x y) 0))
           (bits (touch-button-bit id))
           (edge (logand bits (lognot prev))))
      (declare (type u32 vis id bits edge))
      (setf (aref pad 2) bits (aref pad 3) prev (aref pad 4) edge (aref pad 5) id)
      bits)))

(defun touch-pad-bits (pad)
  "Return host-pad-state compatible u64 (bit 32 connected + bits 0..15 buttons), or 0 when hidden."
  (declare (type (simple-array u32 (6)) pad))
  (if (= 0 (aref pad 1))
      0
      (logior (ash 1 32) (logand #xFFFF (aref pad 2)))))

(defun draw-glyph-640 (frame x y ch color)
  (declare (type u32 frame x y ch color))
  (let ((start (* 8 (- (if (and (>= ch 32) (<= ch 126)) ch 63) 32))))
    (declare (type u32 start))
    (dotimes (j 8)
      (let ((bits (aref *font* (+ start j))))
        (dotimes (k 5)
          (when (logbitp (- 7 k) bits)
            (stripe frame (+ x k) (+ y (* j 2)) 1 2 color)))))))

(defun touch-draw-rgba (pad frame)
  "Composite thin hollow geometric controller outlines onto 640x360 RGBA FRAME when visible."
  (declare (type (simple-array u32 (6)) pad) (type u32 frame))
  (when (= 0 (aref pad 1)) (return-from touch-draw-rgba 0))
  (let ((active (aref pad 5)))
    (declare (type u32 active))
    (dotimes (i touch-control-count)
      (let* ((id (+ i 1))
             (dx (floor (* 320 (aref *touch-x* id)) 1000))
             (dy (floor (* 360 (aref *touch-y* id)) 1000))
             (dw (max 7 (floor (* 320 (aref *touch-w* id)) 1000)))
             (dh (max 18 (floor (* 360 (aref *touch-h* id)) 1000)))
             (hot (= id active))
             (col (if hot #xffded954 #xffaa8855)))
        (declare (type u32 id dx dy dw dh col))
        ;; Hollow 1-design-pixel (2px physical) border: zero filled blending overhead.
        (stripe frame dx dy dw 2 col)
        (stripe frame dx (+ dy (- dh 2)) dw 2 col)
        (stripe frame dx dy 1 dh col)
        (stripe frame (+ dx (- dw 1)) dy 1 dh col)
        (when hot
          (stripe frame (+ dx 1) (+ dy 2) (- dw 2) 1 col)
          (stripe frame (+ dx 1) (+ dy (- dh 3)) (- dw 2) 1 col))
        (let ((gx (+ dx (ash (- dw 5) -1)))
              (gy (+ dy (ash (- dh 16) -1))))
          (declare (type u32 gx gy))
          (draw-glyph-640 frame gx gy (aref *touch-glyph* id)
                          (if hot #xfff8faf4 #xffeedfc9))))))
  1)

(defun rgba-hline (frame stride x y len color)
  (declare (type u32 frame stride x y len color))
  (let ((row (+ frame (* stride y) (* x 4))))
    (declare (type u32 row))
    (dotimes (i len) (mem-write 32 (+ row (* i 4)) color :le))))

(defun rgba-vline (frame stride x y len color)
  (declare (type u32 frame stride x y len color))
  (let ((col-off (* x 4)))
    (declare (type u32 col-off))
    (dotimes (j len)
      (mem-write 32 (+ frame (* stride (+ y j)) col-off) color :le))))

(defun touch-draw-rgba-sized (pad frame width height)
  "Composite thin hollow controller outlines onto an arbitrary WIDTH x HEIGHT RGBA FRAME."
  (declare (type (simple-array u32 (6)) pad) (type u32 frame width height))
  (when (or (= 0 (aref pad 1)) (< width 64) (< height 64))
    (return-from touch-draw-rgba-sized 0))
  (let ((stride (* width 4)) (active (aref pad 5)))
    (declare (type u32 stride active))
    (dotimes (i touch-control-count)
      (let* ((id (+ i 1))
             (rx (floor (* width (aref *touch-x* id)) 1000))
             (ry (floor (* height (aref *touch-y* id)) 1000))
             (rw (max 8 (floor (* width (aref *touch-w* id)) 1000)))
             (rh (max 10 (floor (* height (aref *touch-h* id)) 1000)))
             (hot (= id active))
             (col (if hot #xffded954 #xffaa8855)))
        (declare (type u32 id rx ry rw rh col))
        (when (and (< (+ rx rw) width) (< (+ ry rh) height))
          (rgba-hline frame stride rx ry rw col)
          (rgba-hline frame stride rx (+ ry 1) rw col)
          (rgba-hline frame stride rx (+ ry (- rh 2)) rw col)
          (rgba-hline frame stride rx (+ ry (- rh 1)) rw col)
          (rgba-vline frame stride rx ry rh col)
          (rgba-vline frame stride (+ rx 1) ry rh col)
          (rgba-vline frame stride (+ rx (- rw 2)) ry rh col)
          (rgba-vline frame stride (+ rx (- rw 1)) ry rh col)
          ;; Centered 5x8 glyph (1x1 pixel per glyph bit, minimal overhead).
          (let* ((ch (aref *touch-glyph* id))
                 (start (* 8 (- (if (and (>= ch 32) (<= ch 126)) ch 63) 32)))
                 (gx (+ rx (ash (- rw 5) -1)))
                 (gy (+ ry (ash (- rh 8) -1)))
                 (gcol (if hot #xfff8faf4 #xffeedfc9)))
            (declare (type u32 ch start gx gy gcol))
            (dotimes (j 8)
              (let ((bits (aref *font* (+ start j))))
                (dotimes (k 5)
                  (when (logbitp (- 7 k) bits)
                    (mem-write 32 (+ frame (* stride (+ gy j)) (* (+ gx k) 4)) gcol :le))))))))))
  1)
