;;;; savetail.lisp - what a save file has past the save memory, as SAVE-FILE-TAIL answers for each answer of the host.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; The host's files are this file's (nds_save_tail): each line is what the open, the size, the seek and the read of
;;;; a save answer, for a save memory of 32768 bytes and files of 1 MiB at most, and the bytes to write then: 32768
;;;; when there is nothing past the memory, the file's size when the rest was read, 0 when the file must stay as it
;;;; is, for a write of 32768 bytes would cut it (src/lib/savefile.lisp).

(in-package :sys.nds)

(defvar *t-open* 3)
(defvar *t-size* 0)
(defvar *t-seek* 0)
(defvar *t-read* 0)
(setf (symbol-function 'lib::host-fs-open) (lambda (p l f) (declare (ignore p l f)) *t-open*)
      (symbol-function 'lib::host-fs-close) (lambda (h) (declare (ignore h)) 0)
      (symbol-function 'lib::host-fs-size) (lambda (h) (declare (ignore h)) *t-size*)
      (symbol-function 'lib::host-fs-seek) (lambda (h off whence) (declare (ignore h off whence)) *t-seek*)
      (symbol-function 'lib::host-fs-read) (lambda (h ea n) (declare (ignore h ea n)) *t-read*))

(loop for (what open size seek read) in '(("no file" -1 0 0 0) ("the memory's size" 3 32768 32768 0)
                                          ("a shorter file" 3 512 32768 0) ("16 bytes more" 3 32784 32768 16)
                                          ("1 MiB" 3 1048576 32768 1015808) ("1 MiB and a byte" 3 1048577 32768 1015809)
                                          ("its size not told" 3 -5 32768 0) ("not to be opened" -5 0 0 0)
                                          ("the seek fails" 3 32784 -5 16) ("the read fails" 3 32784 32768 -5)
                                          ("half of it read" 3 32784 32768 8))
      do (setq *t-open* open *t-size* size *t-seek* seek *t-read* read)
         (format t "~A: ~D~%" what (lib:save-file-tail 0 0 +gbasave-store+ 32768 +gbasave-max+)))
