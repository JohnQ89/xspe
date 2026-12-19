;;;; Round discovery on the actual host descriptions.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :core)

(defun check-round-plan (target model)
  (let* ((tiles (aes-round-tiles target model))
         (plan (aes-counter-plan target model))
         (kernel (getf plan :kernel))
         (bpv (getf plan :blocks-per-vec 1)))
    (unless (and (= (* (getf plan :width) bpv) (getf plan :advance))
                 (= (getf plan :cost) (loop-width-cost model kernel (getf plan :width) (getf plan :pad))))
      (error "plan cannot be repriced ~S" plan))
    (dolist (k '(1 2 4 8 16))
      (let ((cost (loop-width-cost model kernel k)))
        (when (and cost (< cost (getf plan :cost))) (error "cheaper width ~S" k))))
    (format t "~S ~S~%" model tiles)
    (format t "  ~S k=~D bpv=~D pad=~D bytes=~D~%" (getf kernel :strategy)
            (getf plan :width) bpv (getf plan :pad) (getf kernel :bytes))))

(dolist (m '(:znver4 :skl :core2)) (check-round-plan 'isa.x86::x86 m))
(dolist (m '(:a57 :a78c :g4)) (check-round-plan 'isa.a64::a64 m))

;; Unrelated names, a different encoding length, and a near miss with reversed
;; key order. Losing the last form must disqualify the complete sequence.
(defisa sample-rounds :width 16 :insn-bytes 2)
(defmodel sample-host :family sample-rounds
  :ctr-layout (:vector-budget 4 :branch-bytes 2)
  :aes-costs ((:round 4 1 1) (:last 3 1 1)))
(definsn sample-rounds first-op "00000000 d:4 s:4"
  (set-reg bank d (logxor (aes-mix-columns (aes-sub-bytes (aes-shift-rows (bank d)))) (bank s))))
(definsn sample-rounds decoy "00000001 d:4 s:4"
  (set-reg bank d (aes-shift-rows (logxor (aes-sub-bytes (bank d)) (bank s)))))
(unless (eq :table (getf (getf (aes-counter-plan 'sample-rounds :sample-host) :kernel) :strategy))
  (error "partial or invalid round selected"))
(definsn sample-rounds second-op "00000010 d:4 s:4"
  (set-reg bank d (logxor (aes-sub-bytes (aes-shift-rows (bank d))) (bank s))))
(let* ((plan (aes-counter-plan 'sample-rounds :sample-host :rounds 14))
       (kernel (getf plan :kernel)))
  (unless (and (= 4 (getf plan :width)) (= 28 (getf kernel :bytes))
               (= 55 (getf kernel :latency)) (= 14 (getf kernel :rtp))
               (= (getf plan :cost) (loop-width-cost :sample-host kernel 4))
               (equal '(first-op) (getf (getf kernel :strategy) :round))
               (equal '(second-op) (getf (getf kernel :strategy) :last)))
    (error "unexpected discovered plan ~S" plan)))

;; A matching body alone does not authorize a gated form.
(defmodel restricted :family sample-rounds :requires-key :requires :features ()
  :aes-costs ((:round 4 1 1) (:last 3 1 1)))
(unless (null (aes-round-tiles 'sample-rounds :restricted))
  (error "accepted forms without required feature evidence"))

;; A change of starting address must reach the backedge calculation.
(let ((plan (aes-counter-plan 'isa.x86::x86 :skl :offset 2)))
  (unless (and (= (getf plan :pad) 0) (= (getf plan :width) 8) (= (getf plan :blocks-per-vec) 1))
    (error "lost entry offset")))

;; Tiered fallback order: znver4 discovers 4 -> 2 -> 1 blocks/vec; skl 1; core2 none; a78c 1.
(unless (and (equal '(4 2 1) (mapcar (lambda (p) (getf p :blocks-per-vec))
                                     (aes-counter-plan-tiers 'isa.x86::x86 :znver4)))
             (equal '(1) (mapcar (lambda (p) (getf p :blocks-per-vec))
                                 (aes-counter-plan-tiers 'isa.x86::x86 :skl)))
             (null (aes-counter-plan-tiers 'isa.x86::x86 :core2))
             (equal '(1) (mapcar (lambda (p) (getf p :blocks-per-vec))
                                 (aes-counter-plan-tiers 'isa.a64::a64 :a78c))))
  (error "unexpected tier order"))

;; Inverse (:direction :decrypt) discovery & tiered fallback order across x86 and A64.
(unless (and (equal '(4 2 1) (mapcar (lambda (p) (getf p :blocks-per-vec))
                                     (aes-counter-plan-tiers 'isa.x86::x86 :znver4 :direction :decrypt)))
             (equal '(1) (mapcar (lambda (p) (getf p :blocks-per-vec))
                                 (aes-counter-plan-tiers 'isa.x86::x86 :skl :direction :decrypt)))
             (null (aes-counter-plan-tiers 'isa.x86::x86 :core2 :direction :decrypt))
             (equal '(1) (mapcar (lambda (p) (getf p :blocks-per-vec))
                                 (aes-counter-plan-tiers 'isa.a64::a64 :a78c :direction :decrypt)))
             (eq 'isa.x86::vaesdec.zmm.zmm.zmm/m512
                 (first (getf (getf (getf (aes-counter-plan 'isa.x86::x86 :znver4 :direction :decrypt) :kernel) :strategy) :round)))
             (eq 'isa.a64::aesd-advsimd
                 (first (getf (getf (getf (aes-counter-plan 'isa.a64::a64 :a78c :direction :decrypt) :kernel) :strategy) :round))))
  (error "unexpected decrypt tier discovery"))
