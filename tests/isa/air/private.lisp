;;;; private.lisp - the AIR builder's private variable: alloca, store, load (air_private).
;;;; SPDX-License-Identifier: GPL-3.0-or-later

(in-package :isa.air)

(let* ((sh (make-air-shader))
       (n 0))
  (ais-begin-compute sh)
  (let* ((p (ais-alloca sh +aty-i32+ +aty-ptr-i32-priv+ 4))
         (v (ais-const-i32 sh 7)))
    (ais-store sh p v 4)
    (ais-load sh +aty-i32+ p 4)
    (ais-ret sh 0))
  (setf n (ais-finish sh))
  (format t "air private: module ~D bytes, failed ~D~%" n (ais-failed sh))
  (when (or (= n 0) (/= (ais-failed sh) 0))
    (error "air private: the module did not finish")))
