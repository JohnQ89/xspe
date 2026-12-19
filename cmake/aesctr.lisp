;;;; aesctr.lisp - generate <build>/gen/aesctrpl.lisp from core:aes-counter-plan-tiers at build time.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Invoked by cmake/aesctr.cmake (via cmake/isplans.cmake) with the host ISA and
;;;; its AES-CTR emitter loaded. Evaluates core:aes-counter-plan-tiers for 10, 12,
;;;; and 14 rounds (AES-128/192/256), verifies host feature authorization, emits the
;;;; ordered fallback tiers (e.g. ZMM -> YMM -> XMM on x86-64, NEON on A64), and
;;;; writes pure static Lisp definitions in package :lib for aes-modes.lisp to
;;;; select, commit, and invoke at run time.

(in-package :core)

(defconstant +aes-ctr-pool-cap+ 16384)
(defconstant +aes-ctr-max-tiers+ 3)

(defun aes-ctr-emit-dynamic-p ()
  "True when cmake/aesctr_dyn.lisp enabled dynamic multi-tier generation."
  (and (boundp '*aes-ctr-emit-dynamic*) (symbol-value '*aes-ctr-emit-dynamic*)))

(defun emit-aes-ctr-u32-array (sym arr n)
  (format t "(setf (symbol-value '~A)~%  (make-array ~D :element-type 'u32 :initial-contents '(" sym n)
  (dotimes (i n)
    (format t "~D~A" (aref arr i) (if (< i (1- n)) " " "")))
  (format t ")))~%"))

(defun emit-aes-ctr-pool-form (sym pool used)
  (format t "(setf (symbol-value '~A)~%  (make-array ~D :element-type '(unsigned-byte 8) :initial-contents '("
          sym +aes-ctr-pool-cap+)
  (dotimes (i +aes-ctr-pool-cap+)
    (when (= (mod i 24) 0) (format t "~%    "))
    (format t "~D " (if (< i used) (aref pool i) 0)))
  (format t ")))~%"))

(defun aes-ctr-sym (name pkg)
  (let ((p (find-package pkg)))
    (and p (find-symbol name p))))

(defun aes-ctr-select-x86-model ()
  "Choose the x86 cost model for aes-counter-plan: *cost-cpu* when it carries :aes-costs, else fallback."
  (let ((m *cost-cpu*)
        (z4 (aes-ctr-sym "ZNVER4" :isa.x86))
        (skl (aes-ctr-sym "SKL" :isa.x86)))
    (cond ((and m (find-model m nil) (getf (find-model m) :aes-costs)) m)
          ((and z4 (find-model z4 nil)) z4)
          ((and skl (find-model skl nil)) skl)
          (t m))))

(defun aes-ctr-x86-plan-authorized-p (plan)
  "True when the build CPU model (isa.x86::host) supports every :cpuid feature of PLAN's forms and helpers."
  (let* ((kernel (getf plan :kernel))
         (strat (and kernel (getf kernel :strategy)))
         (bpv (getf plan :blocks-per-vec 1))
         (host-sym (aes-ctr-sym "HOST" :isa.x86))
         (host-ok (and host-sym (find-model host-sym nil)))
         (host-fn (let ((s (aes-ctr-sym "X86-FORM-HOST-P" :isa.x86)))
                    (and s (fboundp s) (symbol-function s))))
         (helper-fn (let ((s (aes-ctr-sym "X86-AES-CTR-HELPER-FORMS" :isa.x86)))
                      (and s (fboundp s) (symbol-function s))))
         (helpers (and helper-fn (funcall helper-fn bpv))))
    (and (consp strat)
         (getf strat :round)
         (getf strat :last)
         (or (null host-ok)
             (null host-fn)
             (and (every (lambda (f) (funcall host-fn f)) (getf strat :round))
                  (every (lambda (f) (funcall host-fn f)) (getf strat :last))
                  (every (lambda (f) (funcall host-fn f)) helpers))))))

(defun aes-ctr-select-a64-model ()
  (let ((a78c (aes-ctr-sym "A78C" :isa.a64))
        (a57 (aes-ctr-sym "A57" :isa.a64))
        (g4 (aes-ctr-sym "G4" :isa.a64)))
    (cond ((and a78c (find-model a78c nil)) a78c)
          ((and a57 (find-model a57 nil)) a57)
          ((and g4 (find-model g4 nil)) g4)
          (t nil))))

(defun aes-ctr-emit-generated ()
  (let* ((kind 0) (ntiers 0) (pool-used 0)
         (dynamic-p (not (null (aes-ctr-emit-dynamic-p))))
         (tier-limit (if dynamic-p +aes-ctr-max-tiers+ 1))
        (tier-req (make-array +aes-ctr-max-tiers+ :element-type '(unsigned-byte 32) :initial-element 0))
        (tier-width (make-array +aes-ctr-max-tiers+ :element-type '(unsigned-byte 32) :initial-element 0))
        (tier-bpv (make-array +aes-ctr-max-tiers+ :element-type '(unsigned-byte 32) :initial-element 0))
        (tier-pad (make-array +aes-ctr-max-tiers+ :element-type '(unsigned-byte 32) :initial-element 0))
        (tier-off (make-array (* +aes-ctr-max-tiers+ 3) :element-type '(unsigned-byte 32) :initial-element 0))
        (tier-len (make-array (* +aes-ctr-max-tiers+ 3) :element-type '(unsigned-byte 32) :initial-element 0))
        (pool (make-array +aes-ctr-pool-cap+ :element-type '(unsigned-byte 8) :initial-element 0))
        (x86-emit-sym (aes-ctr-sym "X86-EMIT-AES-CTR" :isa.x86))
        (a64-emit-sym (aes-ctr-sym "A64-EMIT-AES-CTR" :isa.a64)))
    (flet ((append-tier (t-kind p10 p12 p14 emit-fn)
             (when (< ntiers tier-limit)
               (multiple-value-bind (c10 n10 r10 w10 pd10) (funcall emit-fn p10)
                 (multiple-value-bind (c12 n12 r12 w12 pd12) (funcall emit-fn p12)
                   (declare (ignore w12 pd12))
                   (multiple-value-bind (c14 n14 r14 w14 pd14) (funcall emit-fn p14)
                     (declare (ignore w14 pd14))
                     (when (and c10 c12 c14
                                (> n10 0) (<= n10 4096)
                                (> n12 0) (<= n12 4096)
                                (> n14 0) (<= n14 4096)
                                (<= (+ pool-used n10 n12 n14) +aes-ctr-pool-cap+))
                       (let ((tidx ntiers)
                             (bpv (getf p10 :blocks-per-vec 1)))
                         (setq kind t-kind)
                         (setf (aref tier-req tidx) (logior r10 r12 r14)
                               (aref tier-width tidx) w10
                               (aref tier-bpv tidx) bpv
                               (aref tier-pad tidx) pd10)
                         (loop for (c n s) in (list (list c10 n10 0) (list c12 n12 1) (list c14 n14 2)) do
                           (let ((slot (+ (* tidx 3) s)))
                             (setf (aref tier-off slot) pool-used
                                   (aref tier-len slot) n)
                             (dotimes (i n)
                               (setf (aref pool (+ pool-used i)) (aref c i)))
                             (incf pool-used n)))
                         (incf ntiers)))))))))
      (cond
        ((and x86-emit-sym (fboundp x86-emit-sym))
         (let ((model (aes-ctr-select-x86-model))
               (isa-sym (aes-ctr-sym "X86" :isa.x86))
               (emit-fn (symbol-function x86-emit-sym)))
           (when (and model isa-sym (find-model model nil))
             (let ((t10 (aes-counter-plan-tiers isa-sym model :rounds 10))
                   (t12 (aes-counter-plan-tiers isa-sym model :rounds 12))
                   (t14 (aes-counter-plan-tiers isa-sym model :rounds 14)))
               (loop for p10 in t10 for p12 in t12 for p14 in t14 do
                 (when (or dynamic-p
                           (and (aes-ctr-x86-plan-authorized-p p10)
                                (aes-ctr-x86-plan-authorized-p p12)
                                (aes-ctr-x86-plan-authorized-p p14)))
                   (append-tier 1 p10 p12 p14 emit-fn)))))))
        ((and a64-emit-sym (fboundp a64-emit-sym))
         (let ((model (aes-ctr-select-a64-model))
               (isa-sym (aes-ctr-sym "A64" :isa.a64))
               (emit-fn (symbol-function a64-emit-sym)))
           (when (and model isa-sym (find-model model nil))
             (let ((t10 (aes-counter-plan-tiers isa-sym model :rounds 10))
                   (t12 (aes-counter-plan-tiers isa-sym model :rounds 12))
                   (t14 (aes-counter-plan-tiers isa-sym model :rounds 14)))
               (loop for p10 in t10 for p12 in t12 for p14 in t14 do
                 (append-tier 2 p10 p12 p14 emit-fn))))))))
    (let ((static-ok (if (and (not dynamic-p) (> ntiers 0)) 1 0)))
      (format t ";;;; aesctrpl.lisp - generated ~A native AES-CTR kernels (cmake/aesctr.lisp).~%"
              (if dynamic-p "dynamic tiered" "static"))
      (format t ";;;; SPDX-License-Identifier: GPL-3.0-or-later~%~%(in-package :lib)~%")
      (format t "(declaim (type u32 *aes-ctr-hw-kind* *aes-ctr-hw-tiers* *aes-ctr-hw-static*~%")
      (format t "               *aes-ctr-hw-req* *aes-ctr-hw-width* *aes-ctr-hw-pad* *aes-ctr-hw-bpv*~%")
      (format t "               *aes-ctr-hw-checked* *aes-ctr-hw-ok* *aes-ctr-hw-active*)~%")
      (format t "         (type (simple-array u32 (3)) *aes-ctr-hw-tier-req* *aes-ctr-hw-tier-width*~%")
      (format t "               *aes-ctr-hw-tier-bpv* *aes-ctr-hw-tier-pad*)~%")
      (format t "         (type (simple-array u32 (9)) *aes-ctr-hw-tier-off* *aes-ctr-hw-tier-len*)~%")
      (format t "         (type (simple-array (unsigned-byte 8) (~D)) *aes-ctr-hw-pool*))~%" +aes-ctr-pool-cap+)
      (format t "(setf (symbol-value '*aes-ctr-hw-kind*) ~D)~%" kind)
      (format t "(setf (symbol-value '*aes-ctr-hw-tiers*) ~D)~%" ntiers)
      (format t "(setf (symbol-value '*aes-ctr-hw-static*) ~D)~%" static-ok)
      (format t "(setf (symbol-value '*aes-ctr-hw-req*) ~D)~%" (if (> ntiers 0) (aref tier-req 0) 0))
      (format t "(setf (symbol-value '*aes-ctr-hw-width*) ~D)~%" (if (> ntiers 0) (aref tier-width 0) 0))
      (format t "(setf (symbol-value '*aes-ctr-hw-pad*) ~D)~%" (if (> ntiers 0) (aref tier-pad 0) 0))
      (format t "(setf (symbol-value '*aes-ctr-hw-bpv*) ~D)~%" (if (> ntiers 0) (aref tier-bpv 0) 0))
      (format t "(setf (symbol-value '*aes-ctr-hw-checked*) ~D)~%" static-ok)
      (format t "(setf (symbol-value '*aes-ctr-hw-ok*) ~D)~%" static-ok)
      (format t "(setf (symbol-value '*aes-ctr-hw-active*) ~D)~%" (if (= static-ok 1) 0 #xFFFFFFFF))
      (emit-aes-ctr-u32-array "*aes-ctr-hw-tier-req*" tier-req +aes-ctr-max-tiers+)
      (emit-aes-ctr-u32-array "*aes-ctr-hw-tier-width*" tier-width +aes-ctr-max-tiers+)
      (emit-aes-ctr-u32-array "*aes-ctr-hw-tier-bpv*" tier-bpv +aes-ctr-max-tiers+)
      (emit-aes-ctr-u32-array "*aes-ctr-hw-tier-pad*" tier-pad +aes-ctr-max-tiers+)
      (emit-aes-ctr-u32-array "*aes-ctr-hw-tier-off*" tier-off (* +aes-ctr-max-tiers+ 3))
      (emit-aes-ctr-u32-array "*aes-ctr-hw-tier-len*" tier-len (* +aes-ctr-max-tiers+ 3))
      (when (> pool-used 0)
        (emit-aes-ctr-pool-form "*aes-ctr-hw-pool*" pool pool-used)))))

(aes-ctr-emit-generated)
