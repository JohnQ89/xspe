;;;; grvk_gen.lisp - grvkfuzz.lisp's graphs that the simulator has run right, printed as grvk_hw.lisp's tables.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The card that runs them may also draw the screen: no kernel goes to it that rdnaexec.lisp did not run to its
;;;; end with GRVRUN's results. A graph that gives none is named with its reason, and one whose kernel is longer than a
;;;; slot is counted by itself: it ran right here.

(in-package :isel)

(defconstant +gzk-slot+ 2048 "the dwords that a kernel may have")

(let ((*gz-more* (gzk-more)) (kernels nil) (words nil) (rows nil) (at 0) (wrong 0) (long 0) (left nil))
  (dotimes (seed 400)
    (when (< (length kernels) 256)
      (let ((r (gzk-one seed)))
        (cond ((and (null r) (<= *gzk-words* +gzk-slot+))
               (push (list seed at *gzk-words* *grvrdna-vgprs* *grvrdna-sgprs*) kernels)
               (dotimes (i *gzk-words*) (push (aref *rd-code* i) words))
               (incf at *gzk-words*)
               (dotimes (i 24) (push (aref *gzk-in* i) rows))
               (dotimes (i 48) (push (aref *gzk-out* i) rows)))
              ((null r) (incf long))
              (t (when (search "lane " r) (incf wrong))
                 (push (list seed r) left))))))
  (format t "(in-package :gpucard)~%")
  (format t "(defconstant +gzk-n+ ~D)~%(defconstant +gzk-slot+ ~D)~%" (length kernels) +gzk-slot+)
  (format t "(defconstant +gzk-sim-wrong+ ~D)~%(defconstant +gzk-left+ ~D)~%" wrong (- (length left) wrong))
  (format t "(defconstant +gzk-long+ ~D)~%" long)
  (dolist (l (reverse left)) (format t ";; no kernel of seed ~D: ~A~%" (first l) (second l)))
  (loop for (name list) in (list (list "*gzk-kernels*" (loop for k in (reverse kernels) append k))
                                 (list "*gzk-code*" (reverse words))
                                 (list "*gzk-rows*" (reverse rows)))
        do (format t "(defvar ~A (make-array ~D :element-type 'u32 :initial-contents '(" name (length list))
           (loop for v in list for i from 0
                 do (format t "~D " v) (when (= (mod i 16) 15) (terpri)))
           (format t ")))~%(declaim (type (simple-array u32 (~D)) ~A))~%" (length list) name)))
