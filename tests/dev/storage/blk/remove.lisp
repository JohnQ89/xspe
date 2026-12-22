;;;; remove.lisp - a commit whose overlay's file cannot be removed (another program holds it open, on Windows say),
;;;; after blk.lisp, over a host that removes no file: its blocks are in the image, but the next run would read them
;;;; from the file again, over what a run in place writes. So it is taken as not committed: no writes in place, and a
;;;; run with an overlay goes on with that file.
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :dev.storage.blk)

(setf (symbol-function 'host-file-remove) (lambda (path len) (declare (ignore path len)) -1))

(defun remove-cases (m)
  (declare (type blk m))
  (host-wmem-reserve 40)
  (set-names)
  (make-image *nm* 9 8)
  (run-start m *nm* 9 0 0)
  (write-block m 2 90)
  (process-end m)
  (chk "in place after the commit: refused" (run-start m *nm* 9 1 1) +blk-store-refused+)
  (chk "no writes" (if (blk-writable-p m) 1 0) 0)
  (chk "the image's block 2 committed (Z)" (image-block *nm* 9 2) 90)
  (process-end m)
  (chk "with an overlay after the commit: that file" (run-start m *nm* 9 0 1) +blk-store-loaded+)
  (write-block m 2 89)
  (process-end m)
  (run-start m *nm* 9 0 0)
  (chk "block 2, written after the commit (Y)" (read-block m 2) 89)
  (process-end m)
  (host-write-string "failures: ") (host-write-udec *fails*) (host-newline))

(remove-cases *m*)
