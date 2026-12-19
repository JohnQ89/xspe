;;;; rdpgrvsw.lisp - the n64 build's model with :rdp-grv added, for n64_rdpgrv.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :core)
(eval-when (:compile-toplevel :load-toplevel :execute)
  (let ((m (copy-list (find-model 'build nil))))
    (setf (getf m :features) (append '(:rdp-grv) (getf m :features)))
    (register-model 'build m)))
