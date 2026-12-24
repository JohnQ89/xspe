;;;; swalias.lisp - GPU-free test (present_sw_alias): a colour and a depth target at one guest address in the software path's surface table.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A guest may leave its depth target at an address it draws colour to and never test or write it, its own colour
;;;; target's or another buffer's: an unused depth is bound nowhere, and a flip of each address finds its colour
;;;; surface. Where the depth is used, the two are one memory: a surface of the other kind there is written back,
;;;; dropped, and the new one read from guest memory.
;;;; A draw here is skipped for its programs (this test has none) once its targets are taken, which is what is asked.

(in-package :present)

(defconstant +argb+ (texfmt-code isa.rsx::rsx-surf-a8r8g8b8))
(defconstant +z16+ (texfmt-code isa.rsx::rsx-surf-z16))
(defconstant +z24s8+ (texfmt-code isa.rsx::rsx-surf-z24s8))
(defvar *g* (make-gfx))
(defparameter *bad* 0)

(defun want (what got expected)
  (unless (equal got expected) (incf *bad*))
  (format t "~:[WRONG~;ok   ~] ~A: ~A~@[, not ~A~]~%" (equal got expected) what got (and (not (equal got expected)) expected)))

(defun targets (colour zformat depth &key (test 0) (write 0) (stencil 0) (compare (gfx-code compare-op less)))
  "an 8 x 4 pass: an A8R8G8B8 target at COLOUR, a ZFORMAT one at DEPTH, its depth test, write, stencil test, compare"
  (let ((gfx *g*))
    (setf (gs pass x) 0 (gs pass y) 0 (gs pass width) 8 (gs pass height) 4 (gs color-target count) 1
          (gs color-target 0 format) +argb+ (gs attachment 0 address) colour (gs attachment 0 pitch) 64
          (gs blend 0 write-enable) 1 (gs blend 0 write-mask) 15
          (gs depth-target format) zformat (gs depth-attachment address) depth (gs depth-attachment pitch) 64
          (gs depth test) test (gs depth write) write (gs stencil test) stencil (gs depth compare) compare)))

(defun kind-at (address)
  "the surface the table holds at ADDRESS"
  (or (dotimes (i +sw-surfaces+)
        (when (and (= (aref *sw-sf-used* i) 1) (= (aref *sw-sf-address* i) address))
          (return (if (= (aref *sw-sf-depth* i) 1) :depth :colour))))
      :none))

(defun bound ()
  "what the last draw was given: the kind of its colour slot, and whether it has a depth surface"
  (list (if (= (aref *sw-sf-depth* (aref *sw-cslot* 0)) 1) :depth :colour) (if (= *sw-dslot* +sw-surfaces+) :no-depth :depth)))

(present-open 8 4 2)
(let ((gfx *g*))
  ;; 1: an unused Z16 at the colour's address
  (targets #x10000 +z16+ #x10000)
  (gfx-clear-masked gfx 1 0 15 1.0 0.5 0.25 1.0 0.0 0 0 0 8 4)
  (present-sw-clear gfx)
  (want "a clear of the colour, the depth unused there" (kind-at #x10000) :colour)
  (present-sw-draw gfx)
  (want "a draw, the depth unused there" (bound) '(:colour :no-depth))
  (want "a flip of that address" (present-sw-flip #x10000 8 4) 1)
  ;; 2: unused, at the other display buffer's address: that buffer keeps its surface
  (targets #x20000 +z16+ #x10000)
  (gfx-clear-masked gfx 1 0 15 0.0 0.0 1.0 1.0 0.0 0 0 0 8 4)
  (present-sw-clear gfx)
  (present-sw-draw gfx)
  (want "a clear and a draw of buffer B, the depth unused at A" (list (kind-at #x10000) (kind-at #x20000)) '(:colour :colour))
  (want "a flip of A after them" (present-sw-flip #x10000 8 4) 1)
  (want "a flip of B" (present-sw-flip #x20000 8 4) 1)
  ;; a test that always passes and writes nothing is no use of it; with a write it is
  (targets #x20000 +z16+ #x10000 :test 1 :compare (gfx-code compare-op always))
  (present-sw-draw gfx)
  (want "a draw of B, the depth's test at A always passing" (list (kind-at #x10000) (bound)) '(:colour (:colour :no-depth)))
  (targets #x20000 +z16+ #x40000 :test 1 :write 1 :compare (gfx-code compare-op always))
  (present-sw-draw gfx)
  (want "the same with a write, at an address of its own" (bound) '(:colour :depth))
  ;; 3: used, at the colour's address, by each of its three uses: the depth surface has the memory
  (dolist (use '((:test 1) (:write 1) (:stencil 1)))
    (apply #'targets #x10000 +z16+ #x10000 use)
    (present-sw-draw gfx)
    (want (format nil "a draw, the depth's ~(~A~) on, there" (first use)) (kind-at #x10000) :depth))
  ;; 4: bytes drawn as colour, then read as depth and stencil by another pass
  (targets #x30000 +z16+ 0)
  (gfx-clear-masked gfx 1 0 15 1.0 (/ 128.0 255.0) (/ 5.0 255.0) 1.0 0.0 0 0 0 8 4)
  (present-sw-clear gfx)
  (targets #x10000 +z24s8+ #x30000 :test 1 :stencil 1)
  (present-sw-draw gfx)
  (want "colour bytes FFFF8005 read as Z24S8" (let ((at (aref *sw-sf-base* *sw-dslot*)))
                                                (format nil "depth ~6,'0X stencil ~2,'0X" (aref *sw-depth* at) (aref *sw-stencil* at)))
        "depth FFFF80 stencil 05"))
;; 5: the far plane in guest memory: 1.0 in 24 bits is all ones, not 2^24 with its top bit lost
(setf (aref *sw-depth* 0) (sw-unorm-int 1.0 24) (aref *sw-stencil* 0) 5)
(sw-store-depth-pixel +z24s8+ #x50000 0)
(want "a depth of 1.0 with stencil 5 stored as Z24S8" (format nil "~8,'0X" (mem-read 32 #x50000)) "FFFFFF05")
;; 6: a depth word of 24 bits is three bytes, little end first, and the byte after it is the next pixel's
(defconstant +d24+ (texfmt-code isa.pica::pica-d24))
(dotimes (k 4) (mem-write 8 (+ #x60000 k) #xAA))
(setf (aref *sw-depth* 0) #x123456 (aref *sw-stencil* 0) 5 (aref *sw-depth* 1) 0 (aref *sw-stencil* 1) 7)
(want "a D24 pixel stored" (sw-store-depth-pixel +d24+ #x60000 0) 1)
(want "its bytes and the next" (format nil "~{~2,'0X~^ ~}" (list (mem-read 8 #x60000) (mem-read 8 #x60001) (mem-read 8 #x60002) (mem-read 8 #x60003)))
      "56 34 12 AA")
(want "a D24 pixel loaded" (sw-load-depth-pixel +d24+ #x60000 1) 1)
(want "its depth and stencil" (format nil "~6,'0X ~D" (aref *sw-depth* 1) (aref *sw-stencil* 1)) "123456 0")
(format t "~D wrong~%" *bad*)
(when (> *bad* 0) (error "present_sw_alias: ~D wrong" *bad*))
