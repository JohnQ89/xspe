;;;; file.lisp - the File folio's calls that are implemented: a file of the disc opened and closed.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A path is names apart by "/", from the disc's root, which is the booted
;;;; program's directory. Reading a file (IOReqs, the disk streams) is not
;;;; implemented.

(in-package :os.portfolio)

(defconstant +file-node+ 2)
(defconstant +file-block+ #x40)         ; the node's private words: first block, byte count
(defconstant +file-size+ #x44)
(defconstant +ferr-nofile+ #xD556F101)  ; [3DOKIT]

(defpf open-disk-file (path)
  (let ((len (pf-strlen path)))
    (declare (type u32 len))
    (cond
      ((= *pf-disc* 0)
       (pf-refuse "OpenDiskFile: the program was not booted from a disc") 0)
      ((or (= len 0) (> len 255) (= (pf-r8 path) 47) (= (pf-r8 path) 36) (= (pf-r8 path) 94))
       (pf-refuse "OpenDiskFile: an empty path, an absolute one, an alias ($) or a parent (^) is not implemented") 0)
      ((= (pf-lookup path len) 0) +ferr-nofile+)
      (t
       (let ((i (pf-item-new +pf-file+ +file-node+ 0 #x60 path)))
         (declare (type u32 i))
         (if (= i 0)
             +err-nomem+
             (let ((n (pf-item-node (sext 32 i))))
               (declare (type u32 n))
               (pf-w32 (+ n +file-block+) *pf-ent-block*)
               (pf-w32 (+ n +file-size+) *pf-ent-size*)
               i)))))))

(defpf close-disk-file (file)
  (if (= (pf-check-item file +pf-file+ +file-node+) 0)
      +err-baditem+
      (progn (pf-item-free file) 0)))
