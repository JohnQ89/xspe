;;;; imgrd.lisp - what the still picture decoders share: header readers derived from the descriptions, pixels.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The formats' layouts are data (src/lib/mediafmt); DEFINE-IMG-READER derives the
;;;; run-time reader of a flat header from its syntax, so no offset is written twice;
;;;; the decoders read the file from guest memory and write 8-bit RGBA (the bytes R, G, B, A)
;;;; to guest memory, as png.lisp does; a file refused is an FMT-E- code after a line that
;;;; names the reason (level 1 of the log).
(in-package :lib)

(defmacro img-fail (tag code &rest items)
  "Log at level 1 then return CODE."
  `(progn (say 1 ,tag ": " ,@items) ,code))

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun img-layout (name)
    "Return the fields of media syntax NAME and its size in bytes."
    (let* ((syn (media-syntax name))
           (items (cddr syn))
           (fields '())
           (offset 0))
      (dolist (item items)
        (let ((field (first item)))
          (when (keywordp field)
            (error "img-layout: ~A is not a flat header: ~S" name item))
          (let* ((coding (second item))
                 (bits (second coding))
                 (order (cond ((string= (symbol-name (first coding)) "UL") :le)
                              ((string= (symbol-name (first coding)) "U") :be))))
            (unless (and order (member bits '(8 16 32)))
              (error "img-layout: ~A is not a flat header: ~S" name item))
            (push (list field offset (floor bits 8) order (cddr item)) fields)
            (incf offset (floor bits 8)))))
      (values (nreverse fields) offset)))
  (defun img-global (field)
    "Return the global symbol for FIELD."
    (intern (format nil "*~A*" (symbol-name field)) :lib)))

(defmacro define-img-reader (name syntax tag)
  "Define globals and a reader function for syntax SYNTAX."
  (multiple-value-bind (fields size) (img-layout syntax)
    (let* ((text (string-downcase (symbol-name syntax)))
           (kept (remove-if (lambda (f) (getf (nth 4 f) :local)) fields))
           (globals (loop for f in kept collect (img-global (first f))))
           (decls (loop for g in globals collect `(declaim (type u32 ,g))))
           (params (loop for g in globals collect `(defparameter ,g 0)))
           (reads (loop for f in kept
                        for g in globals
                        for offset = (nth 1 f)
                        for bytes = (nth 2 f)
                        for order = (nth 3 f)
                        collect `(setq ,g
                                       ,(if (= bytes 1)
                                            `(mem-read 8 (+ src at ,offset))
                                            `(mem-read ,(* 8 bytes) (+ src at ,offset) ,order)))))
           (checks (loop for f in kept
                         for g in globals
                         for fname = (string-downcase (symbol-name (first f)))
                         for plist = (nth 4 f)
                         append (loop for (key test word) in '((:equal /= ", not ")
                                                               (:min < ", below ")
                                                               (:max > ", above "))
                                      for v = (getf plist key)
                                      when v collect `((,test ,g ,v)
                                                       (img-fail ,tag fmt-e-format ,fname
                                                                 " is " (udec ,g) ,word (udec ,v)))))))
      `(progn
         ,@decls
         ,@params
         (defun ,name (src n at)
           ,(format nil "Read the ~A header at AT, returning a status code." text)
           (declare (type u32 src n at))
           (if (or (> at n) (< (- n at) ,size))
               (img-fail ,tag fmt-e-format "the file ends inside its " ,text " header")
               (progn
                 ,@reads
                 (cond ,@checks (t fmt-ok)))))))))

(defmacro define-img-table (global table type)
  "Define GLOBAL as a typed array from media table TABLE."
  (let ((values (getf (media-table table) :values)))
    `(progn
       (declaim (type (simple-array ,type (,(length values))) ,global))
       (defparameter ,global (make-array ,(length values) :element-type ',type :initial-contents ',values)))))

(defmacro img-member (x table)
  "True when X is a value of media table TABLE."
  (let ((values (getf (media-table table) :values)))
    `(case ,x (,values t) (t nil))))

(defun img-unorm8 (v max)
  "The 8-bit level nearest V / MAX, half up."
  (declare (type u32 v max))
  (the u32 (floor (+ (* 510 v) max) (* 2 max))))

(defun img-rgba (r g b a)
  "Pack four 8-bit channels into one u32."
  (declare (type u32 r g b a))
  (the u32 (logior r (ash g 8) (ash b 16) (ash a 24))))

(defun img-dst-check (w h size pitch)
  "Check that a W x H RGBA picture fits in SIZE bytes with row stride PITCH."
  (declare (type u32 w h pitch) (type u64 size))
  (if (and (<= (* 4 w) pitch)
           (<= (+ (* (- h 1) pitch) (* 4 w)) size))
      fmt-ok
      (img-fail "image" fmt-e-space "a " (udec w) "x" (udec h)
                " picture does not fit " (udec size) " bytes with rows of " (udec pitch))))

(declaim (type u32 *img-at*))
(defparameter *img-at* 0)

(defun img-dec (src pos end)
  "Read decimal number at POS before END, setting *IMG-AT*; -1 if none, -2 if too large."
  (declare (type u32 src pos end))
  (let ((acc 0) (at pos) (overflow 0))
    (declare (type u64 acc) (type u32 at) (type u1 overflow))
    (loop while (< at end) do
      (let ((c (mem-read 8 (+ src at))))
        (if (and (>= c 48) (<= c 57))
            (progn
              (when (= overflow 0)
                (let ((next (+ (* acc 10) (- c 48))))
                  (if (> next 2147483647)
                      (setq overflow 1)
                      (setq acc next))))
              (setq at (+ at 1)))
            (return))))
    (setq *img-at* at)
    (cond ((= at pos) -1)
          ((= overflow 1) -2)
          (t (the s64 acc)))))
