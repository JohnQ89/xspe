;;;; cls3d.lisp - the 3D class of the host's card: its method tables, the pushbuffer words from them, a clear.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The methods come by name from the tables of src/dev/gpu/nvgpu/gen ([OPENGPUDOC]), read as host classes
;;;; (hostcls.cmake there). Two tables serve the five classes of the SM table: MAXWELL_B's for Pascal and AMPERE_B's
;;;; for Turing, Ampere and Ada. What this file sends was held against the header of each card's own class
;;;; (classes/3d/clc097.h, clc197.h, clc597.h, clc797.h, clc997.h): the methods, fields and values are the same in all
;;;; five. NVRM-3D-METHOD and NVRM-3D-WORD look a name up in each table and stop the build when the tables
;;;; differ, so one pushbuffer serves every card. A method that differs needs a form for each class.

(in-package :hostisa.nvrm)

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defparameter *nvrm-3d-tables*
    '(("PASCAL_A" #xB197) ("PASCAL_B" #xB197) ("TURING_A" #xC797) ("AMPERE_B" #xC797) ("ADA_A" #xC797))
    "each 3D class of the SM table and the class whose method table it is driven with")

  (defun nvrm-3d-table-list ()
    "the tables in use as MXR's engines; an error for an SM whose 3D class has none"
    (let ((out nil))
      (dolist (row (remove 0 *nvrm-sms* :key (lambda (r) (nvrm-sm-row-value r :class-3d))) (nreverse out))
        (let ((e (find (nvrm-sm-row-value row :class-3d) *nvrm-3d-tables*
                       :key (lambda (c) (nvrm-const-value (first c))))))
          (unless e (error "nvrm: SM~D's 3D class has no method table (cls3d.lisp)" (first row)))
          (unless (member (second e) out :key #'second)
            (push (list :host (second e)) out))))))

  (defun nvrm-3d-same (what fn)
    "FN of each table, which must be the same in all"
    (let* ((all (mapcar fn (nvrm-3d-table-list))) (one (first all)))
      (unless (every (lambda (x) (equal x one)) all)
        (error "nvrm: the 3D classes' tables differ in ~A: ~S" what all))
      one))

  (defun nvrm-3d-method-index (address)
    "the number of ADDRESS, a method's name or (NAME INDEX...)"
    (let ((a (if (consp address) address (list address))))
      (nvrm-3d-same address (lambda (e) (apply #'dev.gpu.nvgpu:mx-method-index e a)))))

  (defun nvrm-3d-field (method field)
    "(hi lo (value n)...) of FIELD: the bits must be the same in all tables, and the values are the first table's"
    (nvrm-3d-same (list method field)
                  (lambda (e) (let ((f (dev.gpu.nvgpu:mx-field-find e method field))) (list (second f) (third f)))))
    (rest (dev.gpu.nvgpu:mx-field-find (first (nvrm-3d-table-list)) method field)))

  (defun nvrm-3d-value (method field name)
    "the value NAME (a keyword) of FIELD"
    (nvrm-3d-same (list method field name)
                  (lambda (e)
                    (or (second (find (symbol-name name) (cdddr (dev.gpu.nvgpu:mx-field-find e method field))
                                      :key (lambda (x) (symbol-name (first x))) :test #'string=))
                        (error "nvrm: ~A ~A has no value ~A" method field name))))))

(defmacro nvrm-3d-method (name &rest idx)
  "the byte offset of method NAME of the 3D class, or of element IDX (integers) of an array method"
  (* 4 (nvrm-3d-method-index (cons name idx))))

(defmacro nvrm-3d-word (method &rest fields)
  "a value of METHOD with each (FIELD VALUE) in its place. VALUE is a keyword, one of the field's named values; an
integer; or a u32 form, of which the field takes its low bits."
  (let ((const 0) (forms nil))
    (dolist (f fields)
      (destructuring-bind (hi lo &rest values) (nvrm-3d-field method (first f))
        (declare (ignore values))
        (let* ((width (+ 1 (- hi lo)))
               (v (if (keywordp (second f)) (nvrm-3d-value method (first f) (second f)) (second f))))
          (cond ((not (integerp v))
                 (push (if (= width 32) v `(ash (logand ,v ,(- (ash 1 width) 1)) ,lo)) forms))
                ((< -1 v (ash 1 width)) (setq const (logior const (ash v lo))))
                (t (error "nvrm: ~A ~A: ~D does not fit" method (first f) v))))))
    (cond ((null forms) const)
          ((and (= const 0) (null (rest forms))) (first forms))
          (t `(logior ,const ,@(nreverse forms))))))

(defmacro nvrm-3d-emit-body (set32 arg-off &rest sends)
  "Emit the 3D class's methods SENDS in order at ARG-OFF -> bytes. A send is (METHOD (FIELD VALUE)...): METHOD a name or
(NAME INDEX), the fields as in NVRM-3D-WORD. Methods whose numbers follow each other share one header."
  (let ((off (gensym "OFF")) (at 0) (out nil) (runs nil))
    ;; the runs of consecutive methods, the last run first: (first-number last-number word...), the last word first
    (dolist (s sends)
      (let ((m (nvrm-3d-method-index (first s)))
            (word `(nvrm-3d-word ,(if (consp (first s)) (first (first s)) (first s)) ,@(rest s))))
        (if (and runs (= m (+ 1 (second (first runs)))))
            (setf (first runs) (list* (first (first runs)) m word (cddr (first runs))))
            (push (list m m word) runs))))
    (dolist (r (reverse runs))
      (let ((words (reverse (cddr r))))
        (push `(,set32 (+ ,off ,at) ,(nvrm-pb-header (nvrm-const-value "NV_PB_MODE_INCREMENT") (* 4 (first r))
                                                     (nvrm-const-value "NVRM_3D_SUBCH") (length words)))
              out)
        (incf at 4)
        (dolist (w words)
          (push `(,set32 (+ ,off ,at) ,w) out)
          (incf at 4))))
    `(let ((,off ,arg-off))
       (declare (type u32 ,off))
       ,@(nreverse out)
       ,at)))

(defmacro nvrm-3d-emit-bind-body (set32 arg-off class-id)
  "Emit SET_OBJECT of the 3D class CLASS-ID on its subchannel -> 8."
  `(nvrm-3d-emit-body ,set32 ,arg-off (set-object (class-id ,class-id))))

(defmacro nvrm-3d-emit-release-body (set32 arg-off gpu-va payload)
  "Emit the 3D engine's release of PAYLOAD (one word) at GPU-VA, after the writes of all that came before -> 20."
  (let ((va (gensym "VA")))
    `(let ((,va ,gpu-va))
       (declare (type u64 ,va))
       (nvrm-3d-emit-body ,set32 ,arg-off
         (set-report-semaphore-a (offset-upper (wrap 32 (ash ,va -32))))
         (set-report-semaphore-b (offset-lower (wrap 32 ,va)))
         (set-report-semaphore-c (payload ,payload))
         (set-report-semaphore-d (operation :release) (release :after-all-preceeding-writes-complete)
                                 (pipeline-location :all) (structure-size :one-word) (flush-disable :false))))))

;; The state is the one a clear needs and no more, each part set here, since nothing else sets the channel's 3D state
;; yet ([MESATU] nvk_cmd_clear.c, nvk_cmd_draw.c: the same methods for a linear target). The rectangle's right and
;; bottom edges are exclusive (nvk_cmd_clear.c).
(defmacro nvrm-3d-emit-clear-body (set32 arg-off gpu-va pitch width height format x0 y0 x1 y1 r g b a)
  "Emit the clear of pixels X0 <= x < X1, Y0 <= y < Y1 of a linear, single-sampled colour target -> bytes. GPU-VA is a u64
variable, the rest u32 variables: FORMAT is a SET_COLOR_TARGET_FORMAT value, R G B A the bits of single floats."
  `(nvrm-3d-emit-body ,set32 ,arg-off
     (set-render-enable-c (mode :true))
     (set-window-clip-enable (v :false))
     (set-anti-alias (samples :mode-1x1))
     (set-surface-clip-horizontal (x 0) (width ,width))
     (set-surface-clip-vertical (y 0) (height ,height))
     ((set-color-target-a 0) (offset-upper (wrap 32 (ash ,gpu-va -32))))
     ((set-color-target-b 0) (offset-lower (wrap 32 ,gpu-va)))
     ((set-color-target-width 0) (v ,pitch))                       ; of a pitch target: its bytes a row
     ((set-color-target-height 0) (v ,height))
     ((set-color-target-format 0) (v ,format))
     ((set-color-target-memory 0) (layout :pitch)
                                  (third-dimension-control :third-dimension-defines-array-size))
     ((set-color-target-third-dimension 0) (v 1))
     ((set-color-target-array-pitch 0) (v 0))
     ((set-color-target-layer 0) (offset 0))
     ((set-color-compression 0) (enable :false))
     (set-ct-select (target-count 1))
     (set-zt-select (target-count 0))
     (set-clear-surface-control (respect-stencil-mask :false) (use-clear-rect :true) (use-scissor0 :false)
                                (use-viewport-clip0 :false))
     (set-clear-rect-horizontal (xmin ,x0) (xmax ,x1))
     (set-clear-rect-vertical (ymin ,y0) (ymax ,y1))
     ((set-color-clear-value 0) (v ,r))
     ((set-color-clear-value 1) (v ,g))
     ((set-color-clear-value 2) (v ,b))
     ((set-color-clear-value 3) (v ,a))
     (clear-surface (r-enable :true) (g-enable :true) (b-enable :true) (a-enable :true)
                    (mrt-select 0) (rt-array-index 0))))

(defmacro nvrm-3d-color-format (name)
  "the SET_COLOR_TARGET_FORMAT value NAME, a keyword"
  (nvrm-3d-value 'set-color-target-format 'v name))
