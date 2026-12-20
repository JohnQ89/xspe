;;;; Loop-idiom recognition, formal soundness rejection, and portcost/uarch strategy selection tests.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :core)

(defun idiom-assert (cond label)
  (unless cond (error "idiom test failed: ~A" label)))

(defun idiom-assert-eq (got want label)
  (unless (equal got want)
    (error "~A: got ~S, expected ~S" label got want)))

(defparameter *idiom-test-models* '(:core2 :skl :znver4 :znver5 :a57 :a78c :g4))

;;; 1. Positive recognition of all canonical byte-at-a-time loop idioms.
(let* ((copy-idx
         '(:header-insns ((:cmp-ltu r16 r80 r83))
           :header-branch (:bnz r16 body exit)
           :body-insns ((:add r16 r81 r80)
                        (:add r17 r82 r80)
                        (:load r17 r17 1 0)
                        (:store r16 r17 1 0)
                        (:const r18 1)
                        (:add r80 r80 r18))
           :live-out (r80 r81 r82 r83)))
       (copy-ptr
         '(:header-insns ((:copy r17 r82) (:const r18 1) (:sub r82 r17 r18))
           :header-branch (:bnz r17 body exit)
           :body-insns ((:copy r16 r80) (:addi r80 r80 1)
                        (:copy r17 r81) (:addi r81 r81 1)
                        (:load r17 r17 1 0)
                        (:store r16 r17 1 0))
           :live-out (r80 r81 r82)))
       (fill-idx
         '(:header-insns ((:cmp-ltu r16 r80 r83))
           :header-branch (:bnz r16 body exit)
           :body-insns ((:add r16 r81 r80)
                        (:store r16 r82 1 0)
                        (:addi r80 r80 1))
           :live-out (r80 r81 r82 r83)))
       (fill-ptr
         '(:header-insns ((:copy r17 r82) (:addi r82 r82 -1))
           :header-branch (:bnz r17 body exit)
           :body-insns ((:copy r16 r80) (:addi r80 r80 1)
                        (:store r16 r81 1 0))
           :live-out (r80 r81 r82)))
       (strlen-idx
         '(:header-insns ((:add r16 r81 r80)
                          (:load r16 r16 1 0)
                          (:const r17 0)
                          (:sext r16 r16 8)
                          (:cmp-ne r16 r16 r17))
           :header-branch (:bnz r16 body exit)
           :body-insns ((:addi r80 r80 1))
           :live-out (r80 r81)))
       (strlen-ptr
         '(:header-insns ((:load r16 r80 1 0))
           :header-branch (:bnz r16 body exit)
           :body-insns ((:addi r80 r80 1))
           :live-out (r80)))
       (memchr-idx
         '(:header-insns ((:cmp-ltu r16 r80 r83))
           :header-branch (:bnz r16 body notfound)
           :body-insns ((:add r16 r81 r80)
                        (:load r16 r16 1 0)
                        (:cmp-eq r16 r16 r82))
           :body-branch (:bz r16 step found)
           :step-insns ((:addi r80 r80 1))
           :live-out (r80 r81 r82 r83))))
  (let ((r1 (idiom-recognize copy-idx))
        (r2 (idiom-recognize copy-ptr))
        (r3 (idiom-recognize fill-idx))
        (r4 (idiom-recognize fill-ptr))
        (r5 (idiom-recognize strlen-idx))
        (r6 (idiom-recognize strlen-ptr))
        (r7 (idiom-recognize memchr-idx)))
    (idiom-assert-eq (getf r1 :op) :copy "copy-idx op")
    (idiom-assert-eq (getf r1 :form) :indexed "copy-idx form")
    (idiom-assert-eq (getf r1 :alias-guard) t "copy-idx requires alias guard when disjoint unknown")
    (idiom-assert-eq (getf r2 :op) :copy "copy-ptr op")
    (idiom-assert-eq (getf r2 :form) :pointer-count "copy-ptr form")
    (idiom-assert-eq (getf r2 :post-dec-exit-minus1) t "copy-ptr exit semantics")
    (idiom-assert-eq (getf r3 :op) :fill "fill-idx op")
    (idiom-assert-eq (getf r4 :op) :fill "fill-ptr op")
    (idiom-assert-eq (getf r5 :op) :scan-zero "strlen-idx op")
    (idiom-assert-eq (getf r5 :page-align-guard) t "strlen-idx page guard")
    (idiom-assert-eq (getf r6 :op) :scan-zero "strlen-ptr op")
    (idiom-assert-eq (getf r7 :op) :scan-byte "memchr-idx op")
    (idiom-assert-eq (getf r7 :form) :indexed-search "memchr-idx form")))

;;; 2. Strict formal soundness rejections (zero formal holes!).
;; 2a. Side-effecting call inside loop body
(multiple-value-bind (res why)
    (idiom-recognize '(:header-insns ((:cmp-ltu r16 r80 r83))
                       :header-branch (:bnz r16 body exit)
                       :body-insns ((:add r16 r81 r80) (:store r16 r82 1 0) (:call foo) (:addi r80 r80 1))
                       :live-out (r80)))
  (idiom-assert (null res) "reject call in body")
  (idiom-assert (and (consp why) (eq (car why) :side-effect-or-unsupported)) "call rejection reason"))

;; 2b. Volatile load or store
(multiple-value-bind (res why)
    (idiom-recognize '(:header-insns ((:cmp-ltu r16 r80 r83))
                       :header-branch (:bnz r16 body exit)
                       :body-insns ((:add r16 r81 r80) (:store r16 r82 1 0 t) (:addi r80 r80 1))
                       :live-out (r80)))
  (idiom-assert (null res) "reject volatile store")
  (idiom-assert-eq why :volatile-store "volatile store reason"))

;; 2c. Atomic / fence in loop
(multiple-value-bind (res why)
    (idiom-recognize '(:header-insns ((:cmp-ltu r16 r80 r83))
                       :header-branch (:bnz r16 body exit)
                       :body-insns ((:fence) (:add r16 r81 r80) (:store r16 r82 1 0) (:addi r80 r80 1))
                       :live-out (r80)))
  (idiom-assert (null res) "reject fence in body")
  (idiom-assert (consp why) "fence rejection reason"))

;; 2d. Loop-carried value mutation (fill value modified inside loop)
(idiom-assert (null (idiom-recognize
                      '(:header-insns ((:cmp-ltu r16 r80 r83))
                        :header-branch (:bnz r16 body exit)
                        :body-insns ((:add r16 r81 r80) (:store r16 r82 1 0)
                                     (:addi r82 r82 1) (:addi r80 r80 1))
                        :live-out (r80 r82))))
              "reject non-invariant fill value")

;; 2e. Arithmetic transform between load and store (d[i] = s[i] + 1 is NOT memcpy!)
(idiom-assert (null (idiom-recognize
                      '(:header-insns ((:cmp-ltu r16 r80 r83))
                        :header-branch (:bnz r16 body exit)
                        :body-insns ((:add r16 r81 r80) (:add r17 r82 r80)
                                     (:load r17 r17 1 0) (:addi r17 r17 1)
                                     (:store r16 r17 1 0) (:addi r80 r80 1))
                        :live-out (r80))))
              "reject load+add+store copy")

;; 2f. Identical copy base (d == s statically -> no-op / bad copy)
(idiom-assert (null (idiom-recognize
                      '(:header-insns ((:cmp-ltu r16 r80 r83))
                        :header-branch (:bnz r16 body exit)
                        :body-insns ((:add r16 r81 r80) (:add r17 r81 r80)
                                     (:load r17 r17 1 0) (:store r16 r17 1 0) (:addi r80 r80 1))
                        :live-out (r80))))
              "reject identical dst/src base")

;; 2g. Live-out clobber of an extra register
(idiom-assert (null (idiom-recognize
                      '(:header-insns ((:cmp-ltu r16 r80 r83))
                        :header-branch (:bnz r16 body exit)
                        :body-insns ((:add r16 r81 r80) (:store r16 r82 1 0)
                                     (:const r90 7) (:addi r80 r80 1))
                        :live-out (r80 r90))))
              "reject live-out clobber")

;; 2h. External predecessor into loop body
(idiom-assert (null (idiom-recognize
                      '(:header-insns ((:cmp-ltu r16 r80 r83))
                        :header-branch (:bnz r16 body exit)
                        :body-insns ((:add r16 r81 r80) (:store r16 r82 1 0) (:addi r80 r80 1))
                        :live-out (r80)
                        :external-preds t)))
              "reject external body predecessor")

;;; 3. Hardware-cost strategy selection across all 7 CPU models via portcost + uarch.
(dolist (m *idiom-test-models*)
  (dolist (op '(:copy :fill :scan-zero :scan-byte))
    (let* ((sel (idiom-select-strategy m op :trip-bytes 4096))
           (strat (getf sel :strategy))
           (cpb (getf sel :cycles-per-byte))
           (scalar-cpb (getf (idiom-cost-strategy m op :scalar :trip-bytes 4096) :cycles-per-byte)))
      (idiom-assert (member strat *idiom-strategies*) (format nil "~A ~A valid strategy" m op))
      (idiom-assert (< cpb (* 0.25d0 scalar-cpb))
                    (format nil "~A ~A selected ~A cpb=~,4F beats scalar ~,4F by >4x" m op strat cpb scalar-cpb))
      (when (eq op :copy)
        (format t "select ~(~A~) ~(~A~): ~(~A~) u=~D cpb=~,4F (scalar=~,4F)~%"
                m op strat (getf sel :unroll) cpb scalar-cpb)))))

;; Verify model-sensitive width differentiation driven by portcost + uarch:
;; - core2, a57, a78c, g4 (128-bit vector units) choose :wide-128 for scan-zero
;; - skl (256-bit) and znver4 (double-pumped 512-bit) choose :wide-256 for scan-zero
;; - znver5 (native 512-bit pipes) chooses :wide-512 for load-bound scan-zero!
(dolist (m '(:core2 :a57 :a78c :g4))
  (idiom-assert-eq (getf (idiom-select-strategy m :scan-zero :trip-bytes 4096) :strategy)
                   :wide-128 (format nil "~A scan-zero picks :wide-128" m)))
(idiom-assert-eq (getf (idiom-select-strategy :skl :scan-zero :trip-bytes 4096) :strategy)
                 :wide-256 "skl scan-zero picks :wide-256")
(idiom-assert-eq (getf (idiom-select-strategy :znver4 :scan-zero :trip-bytes 4096) :strategy)
                 :wide-256 "znver4 scan-zero picks :wide-256 (double-pumped 512-bit)")
(idiom-assert-eq (getf (idiom-select-strategy :znver5 :scan-zero :trip-bytes 4096) :strategy)
                 :wide-512 "znver5 scan-zero picks :wide-512 (native 512-bit)")

;; When vector capability is disabled (:max-vec-bits 0), falls back to :word-64
(idiom-assert-eq (getf (idiom-select-strategy :generic-cpu :copy
                                              :caps '(:max-vec-bits 0 :bulk-rep-p nil :word-bits 64)
                                              :trip-bytes 4096)
                       :strategy)
                 :word-64 "no-vector caps falls back to :word-64")

;; Very short trip (4 bytes) selects :scalar over high-startup :bulk-rep / wide vector
(let ((short-sel (idiom-select-strategy :znver4 :copy :trip-bytes 4)))
  (idiom-assert (member (getf short-sel :strategy) '(:scalar :word-64))
                "4-byte trip avoids heavy startup vector/bulk"))

;;; 4. Single-block bottom-tested self-loop recognition (for JIT DEFINSN semantics).
(let* ((sl-copy-post
         (idiom-recognize-self-loop
           '(:insns ((:load r3 r1 1 0) (:addi r1 r1 1)
                     (:store r0 r3 1 0) (:addi r0 r0 1)
                     (:addi r2 r2 -1))
             :branch (:bnz r2)
             :loop-insns 4
             :flags-written (:nzcv))))
       (sl-copy-pre
         (idiom-recognize-self-loop
           '(:insns ((:addi r4 r4 1) (:load r5 r4 1 0)
                     (:addi r3 r3 1) (:store r3 r5 1 0)
                     (:addi (:rf ctr) (:rf ctr) -1))
             :branch (:bnz (:rf ctr))
             :loop-insns 3)))
       (sl-fill-post
         (idiom-recognize-self-loop
           '(:insns ((:store r0 r1 1 0) (:addi r0 r0 1) (:addi r2 r2 -1))
             :branch (:bnz r2)
             :loop-insns 3)))
       (sl-scan-zero
         (idiom-recognize-self-loop
           '(:insns ((:load r3 r0 1 0) (:addi r0 r0 1))
             :branch (:bnz r3)
             :loop-insns 2))))
  (idiom-assert-eq (getf sl-copy-post :op) :copy "self-loop post-inc copy op")
  (idiom-assert-eq (getf sl-copy-post :pre-inc) nil "self-loop post-inc pre-inc=nil")
  (idiom-assert-eq (getf sl-copy-post :loop-insns) 4 "self-loop post-inc insns")
  (idiom-assert-eq (getf sl-copy-post :ram-range-guard) t "self-loop ram guard")
  (idiom-assert-eq (getf sl-copy-post :budget-guard) t "self-loop budget guard")
  (idiom-assert-eq (getf sl-copy-pre :op) :copy "self-loop pre-inc copy op")
  (idiom-assert-eq (getf sl-copy-pre :pre-inc) t "self-loop pre-inc flag")
  (idiom-assert-eq (getf sl-fill-post :op) :fill "self-loop fill op")
  (idiom-assert-eq (getf sl-scan-zero :op) :scan-zero "self-loop scan-zero op")
  ;; Negative soundness rejections on self-loops
  (idiom-assert (null (idiom-recognize-self-loop
                        '(:insns ((:load r3 r1 1 0) (:addi r3 r3 1)
                                  (:store r0 r3 1 0) (:addi r1 r1 1) (:addi r0 r0 1) (:addi r2 r2 -1))
                          :branch (:bnz r2))))
                "reject self-loop load+add+store")
  (idiom-assert (null (idiom-recognize-self-loop
                        '(:insns ((:store r0 r1 1 0 t) (:addi r0 r0 1) (:addi r2 r2 -1))
                          :branch (:bnz r2))))
                "reject self-loop volatile store")
  (idiom-assert (null (idiom-recognize-self-loop
                        '(:insns ((:store r0 r1 1 0) (:call foo) (:addi r0 r0 1) (:addi r2 r2 -1))
                          :branch (:bnz r2))))
                "reject self-loop call in body")
  (idiom-assert (null (idiom-recognize-self-loop
                        '(:insns ((:store r0 r1 1 0) (:addi r0 r0 1) (:addi r2 r2 -1))
                          :branch (:bnz r2)
                          :external-preds t)))
                "reject self-loop external preds"))

(format t "core_idiom: all checks passed~%")
