;;;; adlerhw.lisp - generate <build>/gen/adlerhwpl.lisp from core:adler-plan at build time.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Invoked by cmake/adlerhw.cmake (via cmake/isplans.cmake) with the host ISA and
;;;; its Adler-32 emitter loaded. Evaluates core:adler-plan, verifies host authorization,
;;;; emits host DEFINSN machine-code bytes, and writes pure static Lisp definitions in
;;;; package :lib for src/lib/adlerhw.lisp.
;;;;
;;;; Native / fixed-model builds set *adler-hw-static* = 1 (zero runtime feature check);
;;;; dynamic / portable builds set *adler-hw-static* = 0 (one-shot cached startup probe).

(in-package :core)

(defun emit-adlerhw-table-form (sym bytes)
  (let ((n (if bytes (length bytes) 0)))
    (format t "(setf (symbol-value '~A)~%  (make-array 4096 :element-type '(unsigned-byte 8) :initial-contents '(" sym)
    (dotimes (i 4096)
      (when (= (mod i 24) 0) (format t "~%    "))
      (format t "~D " (if (< i n) (aref bytes i) 0)))
    (format t ")))~%")))

(defun adlerhw-sym (name pkg)
  (let ((p (find-package pkg)))
    (and p (find-symbol name p))))

(defun adlerhw-select-x86-model ()
  "Choose the x86 cost model for adler-plan."
  (let ((m *cost-cpu*)
        (z4 (adlerhw-sym "ZNVER4" :isa.x86))
        (skl (adlerhw-sym "SKL" :isa.x86)))
    (cond ((and m (find-model m nil) (find-cost-model m nil)) m)
          ((and z4 (find-model z4 nil)) z4)
          ((and skl (find-model skl nil)) skl)
          (t m))))

(defun adlerhw-x86-host-fixed-p ()
  "True when the build targets a concrete native/fixed x86 host (not :all / portable)."
  (let ((host-sym (adlerhw-sym "HOST" :isa.x86)))
    (and host-sym (find-model host-sym nil)
         (not (eq (model-features host-sym) :all)))))

(defun adlerhw-x86-plan-authorized-p (plan)
  "True when the build CPU model authorizes every :cpuid feature of PLAN's selected forms."
  (let* ((kernel (getf plan :kernel))
         (strat (and kernel (getf kernel :strategy)))
         (forms (and (consp strat)
                     (remove nil (list (getf strat :form)
                                       (getf strat :sad-form)
                                       (getf strat :maddwd-form)))))
         (host-sym (adlerhw-sym "HOST" :isa.x86))
         (host-ok (and host-sym (find-model host-sym nil)))
         (host-feats (and host-ok (model-features host-sym)))
         (form-fn (let ((s (adlerhw-sym "X86-FORM-NAMED" :isa.x86)))
                    (and s (fboundp s) (symbol-function s))))
         (cpuid-fn (let ((s (adlerhw-sym "X86F-CPUID" :isa.x86)))
                     (and s (fboundp s) (symbol-function s)))))
    (and forms
         (or (null host-ok)
             (eq host-feats :all)
             (null form-fn)
             (null cpuid-fn)
             (every (lambda (fname)
                      (let ((f (funcall form-fn fname)))
                        (and f (model-has-all host-sym (funcall cpuid-fn f)))))
                    forms)))))

(defun adlerhw-select-a64-model ()
  (let ((a78c (adlerhw-sym "A78C" :isa.a64))
        (a57 (adlerhw-sym "A57" :isa.a64))
        (g4 (adlerhw-sym "G4" :isa.a64)))
    (cond ((and a78c (find-model a78c nil)) a78c)
          ((and a57 (find-model a57 nil)) a57)
          ((and g4 (find-model g4 nil)) g4)
          (t nil))))

(defun adlerhw-a64-host-fixed-p (req)
  (let ((host-sym (adlerhw-sym "HOST" :isa.a64)))
    (and host-sym (find-model host-sym nil)
         (let ((feats (model-features host-sym)))
           (and (not (eq feats :all))
                (or (= req 0)
                    (and (consp feats)
                         (member :dotprod feats :test #'same-name-p))))))))

(defun adlerhw-emit-generated ()
  (let ((kind 0) (static-dispatch 0)
        (bytes nil) (len 0) (req 0) (width 0) (pad 0)
        (x86-sym (adlerhw-sym "X86-EMIT-ADLER32" :isa.x86))
        (a64-sym (adlerhw-sym "A64-EMIT-ADLER32" :isa.a64)))
    (cond
      ((and x86-sym (fboundp x86-sym))
       (let ((model (adlerhw-select-x86-model))
             (isa-sym (adlerhw-sym "X86" :isa.x86))
             (emit-fn (symbol-function x86-sym)))
         (when (and model isa-sym (find-model model nil))
           (let ((plan (adler-plan isa-sym model)))
             ;; Step down through narrower authorized SIMD strategies if the host lacks wider ones.
             (dolist (pref '(:madd-512 :madd-256 :madd-128))
               (unless (adlerhw-x86-plan-authorized-p plan)
                 (setq plan (adler-plan isa-sym model :prefer pref))))
             (when (adlerhw-x86-plan-authorized-p plan)
               (multiple-value-bind (c n r w pd) (funcall emit-fn plan)
                 (when (and c (> n 0))
                   (setq kind 1 bytes c len n req r width w pad pd))))
             (when (and (= kind 1) (adlerhw-x86-host-fixed-p))
               (setq static-dispatch 1))))))
      ((and a64-sym (fboundp a64-sym))
       (let ((model (adlerhw-select-a64-model))
             (isa-sym (adlerhw-sym "A64" :isa.a64))
             (emit-fn (symbol-function a64-sym)))
         (when (and model isa-sym (find-model model nil))
           (let* ((host-sym (adlerhw-sym "HOST" :isa.a64))
                  (host-feats (and host-sym (find-model host-sym nil) (model-features host-sym)))
                  (plan (adler-plan isa-sym model)))
             ;; If build host is fixed and lacks :dotprod, step down to baseline ARMv8.0 widening SIMD.
             (when (and plan (consp host-feats) (not (eq host-feats :all))
                        (let* ((k (getf plan :kernel))
                               (st (and k (getf k :strategy))))
                          (and (consp st) (eq (getf st :kind) :dot-u8)
                               (not (member :dotprod host-feats :test #'same-name-p)))))
               (setq plan (adler-plan isa-sym model :prefer :widening-128)))
             (when plan
               (multiple-value-bind (c n r w pd) (funcall emit-fn plan)
                 (when (and c (> n 0))
                   (setq kind 2 bytes c len n req r width w pad pd))))
             (when (and (= kind 2) (adlerhw-a64-host-fixed-p req))
               (setq static-dispatch 1)))))))
    (format t ";;;; adlerhwpl.lisp - build-time native SIMD Adler-32 kernel (cmake/adlerhw.lisp). GENERATED.~%")
    (format t ";;;; SPDX-License-Identifier: GPL-3.0-or-later~%~%(in-package :lib)~%")
    (format t "(eval-when (:compile-toplevel :load-toplevel :execute)~%")
    (format t "  (setf (symbol-value '*adler-hw-static*) ~D))~%" static-dispatch)
    (format t "(declaim (type u32 *adler-hw-kind* *adler32-hw-req* *adler32-hw-width* *adler32-hw-pad* *adler32-hw-len*)~%")
    (format t "         (type (simple-array (unsigned-byte 8) (4096)) *adler32-hw-code*))~%")
    (format t "(setf (symbol-value '*adler-hw-kind*) ~D)~%" kind)
    (format t "(setf (symbol-value '*adler32-hw-req*) ~D)~%" req)
    (format t "(setf (symbol-value '*adler32-hw-width*) ~D)~%" width)
    (format t "(setf (symbol-value '*adler32-hw-pad*) ~D)~%" pad)
    (format t "(setf (symbol-value '*adler32-hw-len*) ~D)~%" len)
    (when (> len 0) (emit-adlerhw-table-form "*adler32-hw-code*" bytes))))

(adlerhw-emit-generated)
