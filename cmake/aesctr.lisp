;;;; aesctr.lisp - generate <build>/gen/aesctrpl.lisp from core:aes-counter-plan-tiers at build time.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Invoked by cmake/aesctr.cmake (via cmake/isplans.cmake) with the host ISA and
;;;; its AES emitter loaded. Evaluates core:aes-counter-plan-tiers for forward
;;;; (:encrypt) and inverse (:decrypt) rounds 10, 12, and 14 (AES-128/192/256),
;;;; emits ordered fallback tiers for all 4 parallel AES modes:
;;;;   mode 0 = AES-CTR, mode 1 = AES-CBC-DEC, mode 2 = AES-XTS-ENC, mode 3 = AES-XTS-DEC
;;;; packed into an 8-byte-aligned u64 code pool (*aes-ctr-hw-pool64*).

(in-package :core)

(defconstant +aes-ctr-pool-words+ 10240)
(defconstant +aes-ctr-pool-cap+ (* +aes-ctr-pool-words+ 8))
(defconstant +aes-ctr-max-tiers+ 3)
(defconstant +aes-ctr-modes+ 4)
(defconstant +aes-ctr-slots+ (* +aes-ctr-modes+ +aes-ctr-max-tiers+ 3))

(defun aes-ctr-emit-dynamic-p ()
  "True when cmake/aesctr_dyn.lisp enabled dynamic multi-tier generation."
  (and (boundp '*aes-ctr-emit-dynamic*) (symbol-value '*aes-ctr-emit-dynamic*)))

(defun emit-aes-ctr-u32-array (sym arr n)
  (format t "(setf (symbol-value '~A)~%  (make-array ~D :element-type 'u32 :initial-contents '(" sym n)
  (dotimes (i n)
    (format t "~D~A" (aref arr i) (if (< i (1- n)) " " "")))
  (format t ")))~%"))

(defun emit-aes-ctr-pool64-form (sym pool used)
  (format t "(setf (symbol-value '~A)~%  (make-array ~D :element-type 'u64 :initial-contents '("
          sym +aes-ctr-pool-words+)
  (dotimes (w +aes-ctr-pool-words+)
    (when (= (mod w 12) 0) (format t "~%    "))
    (let ((base (* w 8)) (val 0))
      (when (< base used)
        (dotimes (b 8)
          (when (< (+ base b) used)
            (setq val (logior val (ash (aref pool (+ base b)) (* 8 b)))))))
      (if (= val 0)
          (format t "0 ")
          (format t "#x~X " val))))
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
         (tier-off (make-array +aes-ctr-slots+ :element-type '(unsigned-byte 32) :initial-element 0))
         (tier-len (make-array +aes-ctr-slots+ :element-type '(unsigned-byte 32) :initial-element 0))
         (pool (make-array +aes-ctr-pool-cap+ :element-type '(unsigned-byte 8) :initial-element 0))
         (x86-ctr-sym (aes-ctr-sym "X86-EMIT-AES-CTR" :isa.x86))
         (x86-cbc-sym (aes-ctr-sym "X86-EMIT-AES-CBC-DEC" :isa.x86))
         (x86-xts-sym (aes-ctr-sym "X86-EMIT-AES-XTS" :isa.x86))
         (a64-ctr-sym (aes-ctr-sym "A64-EMIT-AES-CTR" :isa.a64))
         (a64-cbc-sym (aes-ctr-sym "A64-EMIT-AES-CBC-DEC" :isa.a64))
         (a64-xts-sym (aes-ctr-sym "A64-EMIT-AES-XTS" :isa.a64)))
    (labels ((align8 (x) (logand (+ x 7) (lognot 7)))
             (store-kernel (mode tidx rslot bytes len)
               (let ((off (align8 pool-used)))
                 (when (and bytes (> len 0) (<= len 4096) (<= (+ off len) +aes-ctr-pool-cap+))
                   (let ((slot (+ (* mode 9) (* tidx 3) rslot)))
                     (setf (aref tier-off slot) off
                           (aref tier-len slot) len)
                     (dotimes (i len)
                       (setf (aref pool (+ off i)) (aref bytes i)))
                     (setq pool-used (+ off len))
                     t))))
             (append-tier (t-kind e10 e12 e14 d10 d12 d14 ctr-fn cbc-fn xts-enc-fn xts-dec-fn)
               (when (< ntiers tier-limit)
                 (multiple-value-bind (c10 n10 r10 w10 pd10) (funcall ctr-fn e10)
                   (multiple-value-bind (c12 n12 r12 w12 pd12) (funcall ctr-fn e12)
                     (declare (ignore w12 pd12))
                     (multiple-value-bind (c14 n14 r14 w14 pd14) (funcall ctr-fn e14)
                       (declare (ignore w14 pd14))
                       (when (and c10 c12 c14
                                  (> n10 0) (<= n10 4096)
                                  (> n12 0) (<= n12 4096)
                                  (> n14 0) (<= n14 4096))
                         (let ((tidx ntiers)
                               (bpv (getf e10 :blocks-per-vec 1))
                               (req-acc (logior r10 r12 r14)))
                           (setq kind t-kind)
                           (setf (aref tier-width tidx) w10
                                 (aref tier-bpv tidx) bpv
                                 (aref tier-pad tidx) pd10)
                           ;; Mode 0: AES-CTR
                           (store-kernel 0 tidx 0 c10 n10)
                           (store-kernel 0 tidx 1 c12 n12)
                           (store-kernel 0 tidx 2 c14 n14)
                           ;; Mode 1: AES-CBC-DEC
                           (when (and cbc-fn d10 d12 d14)
                             (loop for p in (list d10 d12 d14) for s from 0 do
                               (multiple-value-bind (b n r w pd) (funcall cbc-fn p)
                                 (declare (ignore w pd))
                                 (when (store-kernel 1 tidx s b n)
                                   (setq req-acc (logior req-acc r))))))
                           ;; Mode 2: AES-XTS-ENC
                           (when xts-enc-fn
                             (loop for p in (list e10 e12 e14) for s from 0 do
                               (multiple-value-bind (b n r w pd) (funcall xts-enc-fn p)
                                 (declare (ignore w pd))
                                 (when (store-kernel 2 tidx s b n)
                                   (setq req-acc (logior req-acc r))))))
                           ;; Mode 3: AES-XTS-DEC
                           (when (and xts-dec-fn d10 d12 d14)
                             (loop for p in (list d10 d12 d14) for s from 0 do
                               (multiple-value-bind (b n r w pd) (funcall xts-dec-fn p)
                                 (declare (ignore w pd))
                                 (when (store-kernel 3 tidx s b n)
                                   (setq req-acc (logior req-acc r))))))
                           (setf (aref tier-req tidx) req-acc)
                           (incf ntiers)))))))))
      (cond
        ((and x86-ctr-sym (fboundp x86-ctr-sym))
         (let ((model (aes-ctr-select-x86-model))
               (isa-sym (aes-ctr-sym "X86" :isa.x86))
               (ctr-fn (symbol-function x86-ctr-sym))
               (cbc-fn (and x86-cbc-sym (fboundp x86-cbc-sym) (symbol-function x86-cbc-sym)))
               (xts-fn (and x86-xts-sym (fboundp x86-xts-sym) (symbol-function x86-xts-sym))))
           (when (and model isa-sym (find-model model nil))
             (let ((e10s (aes-counter-plan-tiers isa-sym model :rounds 10 :direction :encrypt))
                   (e12s (aes-counter-plan-tiers isa-sym model :rounds 12 :direction :encrypt))
                   (e14s (aes-counter-plan-tiers isa-sym model :rounds 14 :direction :encrypt))
                   (d10s (aes-counter-plan-tiers isa-sym model :rounds 10 :direction :decrypt))
                   (d12s (aes-counter-plan-tiers isa-sym model :rounds 12 :direction :decrypt))
                   (d14s (aes-counter-plan-tiers isa-sym model :rounds 14 :direction :decrypt)))
               (loop for e10 in e10s for e12 in e12s for e14 in e14s do
                 (let* ((bpv (getf e10 :blocks-per-vec 1))
                        (d10 (find bpv d10s :key (lambda (p) (getf p :blocks-per-vec 1))))
                        (d12 (find bpv d12s :key (lambda (p) (getf p :blocks-per-vec 1))))
                        (d14 (find bpv d14s :key (lambda (p) (getf p :blocks-per-vec 1))))
                        (inv-ok (and d10 d12 d14
                                     (or dynamic-p
                                         (and (aes-ctr-x86-plan-authorized-p d10)
                                              (aes-ctr-x86-plan-authorized-p d12)
                                              (aes-ctr-x86-plan-authorized-p d14))))))
                   (when (or dynamic-p
                             (and (aes-ctr-x86-plan-authorized-p e10)
                                  (aes-ctr-x86-plan-authorized-p e12)
                                  (aes-ctr-x86-plan-authorized-p e14)))
                     (append-tier 1 e10 e12 e14
                                  (and inv-ok d10) (and inv-ok d12) (and inv-ok d14)
                                  ctr-fn cbc-fn
                                  (and xts-fn (lambda (p) (funcall xts-fn p :decrypt nil)))
                                  (and xts-fn (lambda (p) (funcall xts-fn p :decrypt t)))))))))))
        ((and a64-ctr-sym (fboundp a64-ctr-sym))
         (let ((model (aes-ctr-select-a64-model))
               (isa-sym (aes-ctr-sym "A64" :isa.a64))
               (ctr-fn (symbol-function a64-ctr-sym))
               (cbc-fn (and a64-cbc-sym (fboundp a64-cbc-sym) (symbol-function a64-cbc-sym)))
               (xts-fn (and a64-xts-sym (fboundp a64-xts-sym) (symbol-function a64-xts-sym))))
           (when (and model isa-sym (find-model model nil))
             (let ((e10s (aes-counter-plan-tiers isa-sym model :rounds 10 :direction :encrypt))
                   (e12s (aes-counter-plan-tiers isa-sym model :rounds 12 :direction :encrypt))
                   (e14s (aes-counter-plan-tiers isa-sym model :rounds 14 :direction :encrypt))
                   (d10s (aes-counter-plan-tiers isa-sym model :rounds 10 :direction :decrypt))
                   (d12s (aes-counter-plan-tiers isa-sym model :rounds 12 :direction :decrypt))
                   (d14s (aes-counter-plan-tiers isa-sym model :rounds 14 :direction :decrypt)))
               (loop for e10 in e10s for e12 in e12s for e14 in e14s
                     for d10 in d10s for d12 in d12s for d14 in d14s do
                 (append-tier 2 e10 e12 e14 d10 d12 d14 ctr-fn cbc-fn xts-fn xts-fn))))))))
    (let ((static-ok (if (and (not dynamic-p) (> ntiers 0)) 1 0)))
      (format t ";;;; aesctrpl.lisp - generated ~A native AES kernels (cmake/aesctr.lisp).~%"
              (if dynamic-p "dynamic tiered" "static"))
      (format t ";;;; SPDX-License-Identifier: GPL-3.0-or-later~%~%(in-package :lib)~%")
      (format t "(declaim (type u32 *aes-ctr-hw-kind* *aes-ctr-hw-tiers* *aes-ctr-hw-static*~%")
      (format t "               *aes-ctr-hw-req* *aes-ctr-hw-width* *aes-ctr-hw-pad* *aes-ctr-hw-bpv*~%")
      (format t "               *aes-ctr-hw-checked* *aes-ctr-hw-ok* *aes-ctr-hw-active*)~%")
      (format t "         (type (simple-array u32 (~D)) *aes-ctr-hw-tier-req* *aes-ctr-hw-tier-width*~%"
              +aes-ctr-max-tiers+)
      (format t "               *aes-ctr-hw-tier-bpv* *aes-ctr-hw-tier-pad*)~%")
      (format t "         (type (simple-array u32 (~D)) *aes-ctr-hw-tier-off* *aes-ctr-hw-tier-len*)~%"
              +aes-ctr-slots+)
      (format t "         (type (simple-array u64 (~D)) *aes-ctr-hw-pool64*))~%" +aes-ctr-pool-words+)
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
      (emit-aes-ctr-u32-array "*aes-ctr-hw-tier-off*" tier-off +aes-ctr-slots+)
      (emit-aes-ctr-u32-array "*aes-ctr-hw-tier-len*" tier-len +aes-ctr-slots+)
      (when (> pool-used 0)
        (emit-aes-ctr-pool64-form "*aes-ctr-hw-pool64*" pool pool-used)))))

(aes-ctr-emit-generated)
