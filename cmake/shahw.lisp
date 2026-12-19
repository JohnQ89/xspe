;;;; shahw.lisp - generate <build>/gen/shahwpl.lisp from core:sha256-block-plan & sha1-block-plan.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Invoked by cmake/shahw.cmake (via cmake/isplans.cmake) with the host ISA and
;;;; its SHA kernel emitter loaded. Evaluates core:sha256-block-plan and
;;;; core:sha1-block-plan, verifies host feature authorization (for native/fixed
;;;; builds; dynamic builds emit kernels gated by a one-time cached startup probe),
;;;; emits the host DEFINSN machine-code bytes, and writes static Lisp definitions
;;;; in package :lib for sha1.lisp and sha256.lisp.

(in-package :core)

(defun emit-sha-hw-table-form (sym bytes)
  (let ((n (if bytes (length bytes) 0)))
    (format t "(setf (symbol-value '~A)~%  (make-array 4096 :element-type '(unsigned-byte 8) :initial-contents '(" sym)
    (dotimes (i 4096)
      (when (= (mod i 24) 0) (format t "~%    "))
      (format t "~D " (if (< i n) (aref bytes i) 0)))
    (format t ")))~%")))

(defun sha-hw-sym (name pkg)
  (let ((p (find-package pkg)))
    (and p (find-symbol name p))))

(defun sha-hw-select-x86-model ()
  "Choose the x86 cost model for SHA planning: *cost-cpu* when it carries :sha-costs, else znver4."
  (let ((m *cost-cpu*)
        (z4 (sha-hw-sym "ZNVER4" :isa.x86)))
    (cond ((and m (find-model m nil) (getf (find-model m) :sha-costs)) m)
          ((and z4 (find-model z4 nil)) z4)
          (t m))))

(defun sha-hw-x86-plan-authorized-p (plan)
  "True when the build CPU model (isa.x86::host) supports every :cpuid feature of PLAN's forms
   (plus SSSE3 for PSHUFB/PALIGNR glue), or when the CPU build model is :dynamic."
  (let* ((kernel (getf plan :kernel))
         (strat (and kernel (getf kernel :strategy)))
         (host-sym (sha-hw-sym "HOST" :isa.x86))
         (host-ok (and host-sym (find-model host-sym nil)))
         (host-fn (let ((s (sha-hw-sym "X86-FORM-HOST-P" :isa.x86)))
                    (and s (fboundp s) (symbol-function s))))
         (forms (and (consp strat)
                     (loop for (k v) on strat by #'cddr unless (eq k :kind) collect v))))
    (and (consp strat) forms
         (or (host-dynamic-p :cpu)
             (null host-ok)
             (null host-fn)
             (and (every (lambda (f) (funcall host-fn f)) forms)
                  (funcall host-fn (sha-hw-sym "PSHUFB.XMM.XMM/M128" :isa.x86))
                  (funcall host-fn (sha-hw-sym "PALIGNR.XMM.XMM/M128.IMM8" :isa.x86)))))))

(defun sha-hw-select-a64-model ()
  (let ((a78c (sha-hw-sym "A78C" :isa.a64))
        (a57 (sha-hw-sym "A57" :isa.a64))
        (g4 (sha-hw-sym "G4" :isa.a64)))
    (cond ((and a78c (find-model a78c nil)) a78c)
          ((and a57 (find-model a57 nil)) a57)
          ((and g4 (find-model g4 nil)) g4)
          (t nil))))

(defun sha-hw-a64-authorized-p (hwcap-bit)
  "True when CPU build model is :dynamic, or native A64 host model confirms HWCAP-BIT."
  (let* ((host-sym (sha-hw-sym "HOST" :isa.a64))
         (props (and host-sym (find-model host-sym nil)))
         (hwcap (and props (getf props :hwcap))))
    (or (host-dynamic-p :cpu)
        (and (integerp hwcap) (logbitp hwcap-bit hwcap)))))

(defun sha-hw-emit-generated ()
  (let ((s256-kind 0) (s256-req 0) (s256-len 0) (s256-pad 0) (s256-bytes nil)
        (s1-kind 0)   (s1-req 0)   (s1-len 0)   (s1-pad 0)   (s1-bytes nil)
        (x86-256 (sha-hw-sym "X86-EMIT-SHA256" :isa.x86))
        (x86-1   (sha-hw-sym "X86-EMIT-SHA1" :isa.x86))
        (a64-256 (sha-hw-sym "A64-EMIT-SHA256" :isa.a64))
        (a64-1   (sha-hw-sym "A64-EMIT-SHA1" :isa.a64)))
    (cond
      ((and x86-256 (fboundp x86-256) x86-1 (fboundp x86-1))
       (let ((model (sha-hw-select-x86-model))
             (isa-sym (sha-hw-sym "X86" :isa.x86)))
         (when (and model isa-sym (find-model model nil))
           (let ((p256 (sha256-block-plan isa-sym model))
                 (p1   (sha1-block-plan isa-sym model)))
             (when (sha-hw-x86-plan-authorized-p p256)
               (let* ((la (hot-section-loop-align model (or (getf p256 :loop-bytes) 960) 220))
                      (p256a (if (plusp la) (list* :loop-align la p256) p256)))
                 (multiple-value-bind (c n r cl pd) (funcall (symbol-function x86-256) p256a)
                   (declare (ignore cl))
                   (when (and c (> n 0) (<= n 4096))
                     (setq s256-kind 1 s256-req r s256-len n s256-pad pd s256-bytes c)))))
             (when (sha-hw-x86-plan-authorized-p p1)
               (let* ((la (hot-section-loop-align model (or (getf p1 :loop-bytes) 600) 150))
                      (p1a (if (plusp la) (list* :loop-align la p1) p1)))
                 (multiple-value-bind (c n r cl pd) (funcall (symbol-function x86-1) p1a)
                   (declare (ignore cl))
                   (when (and c (> n 0) (<= n 4096))
                     (setq s1-kind 1 s1-req r s1-len n s1-pad pd s1-bytes c)))))))))
      ((and a64-256 (fboundp a64-256) a64-1 (fboundp a64-1))
       (let ((model (sha-hw-select-a64-model))
             (isa-sym (sha-hw-sym "A64" :isa.a64)))
         (when (and model isa-sym (find-model model nil))
           (let ((p256 (sha256-block-plan isa-sym model))
                 (p1   (sha1-block-plan isa-sym model)))
             (when (sha-hw-a64-authorized-p 6) ; HWCAP_SHA2 = bit 6
               (multiple-value-bind (c n r cl pd) (funcall (symbol-function a64-256) p256)
                 (declare (ignore cl))
                 (when (and c (> n 0) (<= n 4096))
                   (setq s256-kind 2 s256-req r s256-len n s256-pad pd s256-bytes c))))
             (when (sha-hw-a64-authorized-p 5) ; HWCAP_SHA1 = bit 5
               (multiple-value-bind (c n r cl pd) (funcall (symbol-function a64-1) p1)
                 (declare (ignore cl))
                 (when (and c (> n 0) (<= n 4096))
                   (setq s1-kind 2 s1-req r s1-len n s1-pad pd s1-bytes c)))))))))
    (format t ";;;; shahwpl.lisp - generated native SHA-256 and SHA-1 kernels (cmake/shahw.lisp).~%")
    (format t ";;;; SPDX-License-Identifier: GPL-3.0-or-later~%~%(in-package :lib)~%")
    (format t "(declaim (type u32 *sha256-hw-kind* *sha256-hw-req* *sha256-hw-len* *sha256-hw-pad*~%")
    (format t "               *sha1-hw-kind* *sha1-hw-req* *sha1-hw-len* *sha1-hw-pad*)~%")
    (format t "         (type (simple-array (unsigned-byte 8) (4096)) *sha256-hw-code* *sha1-hw-code*))~%")
    (format t "(core:define-aligned *sha256-hw-code* 64)~%")
    (format t "(core:define-aligned *sha1-hw-code* 64)~%")
    (format t "(setf (symbol-value '*sha256-hw-kind*) ~D)~%" s256-kind)
    (format t "(setf (symbol-value '*sha256-hw-req*) ~D)~%" s256-req)
    (format t "(setf (symbol-value '*sha256-hw-len*) ~D)~%" s256-len)
    (format t "(setf (symbol-value '*sha256-hw-pad*) ~D)~%" s256-pad)
    (format t "(setf (symbol-value '*sha1-hw-kind*) ~D)~%" s1-kind)
    (format t "(setf (symbol-value '*sha1-hw-req*) ~D)~%" s1-req)
    (format t "(setf (symbol-value '*sha1-hw-len*) ~D)~%" s1-len)
    (format t "(setf (symbol-value '*sha1-hw-pad*) ~D)~%" s1-pad)
    (when (> s256-len 0) (emit-sha-hw-table-form "*sha256-hw-code*" s256-bytes))
    (when (> s1-len 0) (emit-sha-hw-table-form "*sha1-hw-code*" s1-bytes))))

(sha-hw-emit-generated)
