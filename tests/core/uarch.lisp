;;;; Microarchitectural ROB/PRF/LSQ pressure, bypass-domain, store-forwarding and wide-pipe tests.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
(in-package :core)

(defun uarch-assert-near (got want label &optional (eps 1.0d-4))
  (unless (and (numberp got) (<= (abs (- (float got 1.0d0) (float want 1.0d0))) eps))
    (error "~A: got ~S, expected ~S" label got want)))

(defun uarch-assert-eq (got want label)
  (unless (equal got want)
    (error "~A: got ~S, expected ~S" label got want)))

(defparameter *uarch-test-models* '(:core2 :skl :znver4 :znver5 :a57 :a78c :g4))

;;; 1. Declarative model parameters and safe defaults on generic-cpu.
(dolist (m *uarch-test-models*)
  (let ((p (uarch-model-params m)))
    (unless (and (> (getf p :rob-entries) 0)
                 (> (getf p :int-prf) 0)
                 (> (getf p :vec-prf) 0)
                 (> (getf p :load-queue) 0)
                 (> (getf p :store-queue) 0)
                 (>= (getf p :bypass-domain-penalty) 0.0d0)
                 (< (getf p :store-forward-ok-lat) (getf p :store-forward-fail-lat)))
      (error "invalid uarch params for ~S: ~S" m p))
    (format t "params ~(~A~): rob=~D int=~D vec=~D lq=~D sq=~D byp=~,1F sf=~,1F/~,1F wide=~(~A~) fpen=~,2F~%"
            m (getf p :rob-entries) (getf p :int-prf) (getf p :vec-prf)
            (getf p :load-queue) (getf p :store-queue)
            (getf p :bypass-domain-penalty)
            (getf p :store-forward-ok-lat) (getf p :store-forward-fail-lat)
            (getf p :wide-pipe-mode) (getf p :wide-freq-penalty))))

;; Minimal/unknown model falls back to conservative defaults without signaling an error.
(let ((gp (uarch-model-params :generic-cpu)))
  (uarch-assert-eq (getf gp :rob-entries) 128 "generic-cpu default rob")
  (uarch-assert-eq (getf gp :wide-pipe-mode) :none "generic-cpu default wide-pipe-mode")
  (uarch-assert-near (getf gp :wide-freq-penalty) 0.0d0 "generic-cpu default freq-penalty"))

;;; 2. ROB / PRF / LQ / SQ window-occupancy bottlenecks across unroll factors.
;; Vector-register-heavy loop: 24 uops, 16 vec-defs, 4 int-defs, 4 loads, 2 stores per iter + 12 live vecs.
(let ((vec-spec '(:uops 24 :int-defs 4 :vec-defs 16 :loads 4 :stores 2 :int-live 6 :vec-live 12)))
  ;; Unroll 1 (2 live iters = 48 uops, 44 vec-defs+live): fits inside every model's window -> 0 stall.
  (dolist (m *uarch-test-models*)
    (multiple-value-bind (st bn) (uarch-window-stall-cycles m vec-spec :unroll 1 :live-iters 2)
      (uarch-assert-near st 0.0d0 (format nil "~A unroll=1 fits" m))
      (uarch-assert-eq bn :none (format nil "~A unroll=1 no bottleneck" m))))
  ;; Unroll 6 (2 live iters = 288 uops, 204 vec-PRF, 48 loads, 24 stores):
  ;; - core2 (rob 96, sq 20): stalls heavily on :rob
  ;; - skl (rob 224, vec-prf 168): stalls on :rob (288/224=1.286 > 204/168=1.214)
  ;; - znver4 (rob 320, vec-prf 192): stalls on :vec-prf (204/192=1.0625)
  ;; - znver5 (rob 448, vec-prf 384) and g4 (rob 384, vec-prf 288): 0 stall!
  (multiple-value-bind (st-c2 bn-c2) (uarch-window-stall-cycles :core2 vec-spec :unroll 6 :live-iters 2)
    (multiple-value-bind (st-skl bn-skl) (uarch-window-stall-cycles :skl vec-spec :unroll 6 :live-iters 2)
      (multiple-value-bind (st-z4 bn-z4) (uarch-window-stall-cycles :znver4 vec-spec :unroll 6 :live-iters 2)
        (multiple-value-bind (st-z5 bn-z5) (uarch-window-stall-cycles :znver5 vec-spec :unroll 6 :live-iters 2)
          (multiple-value-bind (st-g4 bn-g4) (uarch-window-stall-cycles :g4 vec-spec :unroll 6 :live-iters 2)
            (uarch-assert-eq bn-c2 :rob "core2 unroll=6 bottleneck")
            (uarch-assert-eq bn-skl :rob "skl unroll=6 bottleneck")
            (uarch-assert-eq bn-z4 :vec-prf "znver4 unroll=6 vec-prf bottleneck")
            (uarch-assert-eq bn-z5 :none "znver5 unroll=6 fits")
            (uarch-assert-eq bn-g4 :none "g4 unroll=6 fits")
            (unless (> st-c2 st-skl st-z4 st-z5)
              (error "expected stall ordering core2 > skl > znver4 > znver5, got ~,2F ~,2F ~,2F ~,2F"
                     st-c2 st-skl st-z4 st-z5))
            (uarch-assert-near st-g4 0.0d0 "g4 unroll=6 zero stall")
            (format t "window-vec u6: core2=~,2F(~(~A~)) skl=~,2F(~(~A~)) znver4=~,2F(~(~A~)) znver5=~,2F(~(~A~)) g4=~,2F(~(~A~))~%"
                    st-c2 bn-c2 st-skl bn-skl st-z4 bn-z4 st-z5 bn-z5 st-g4 bn-g4)))))))

;; Store-queue-dominated loop: 16 stores/iter, small uop count -> hits :store-queue on core2/a57/a78c/skl.
(let ((sq-spec '(:uops 20 :stores 16 :loads 2)))
  (multiple-value-bind (st-c2 bn-c2) (uarch-window-stall-cycles :core2 sq-spec :unroll 2 :live-iters 2)
    (multiple-value-bind (st-a78 bn-a78) (uarch-window-stall-cycles :a78c sq-spec :unroll 2 :live-iters 2)
      (multiple-value-bind (st-g4 bn-g4) (uarch-window-stall-cycles :g4 sq-spec :unroll 2 :live-iters 2)
        (uarch-assert-eq bn-c2 :store-queue "core2 store-queue bottleneck")
        (uarch-assert-eq bn-a78 :store-queue "a78c store-queue bottleneck")
        (uarch-assert-eq bn-g4 :none "g4 large store-queue absorbs 64 stores")
        (unless (> st-c2 st-a78 st-g4)
          (error "expected store-queue stall core2 > a78c > g4"))
        (format t "window-sq u2: core2=~,2F(~(~A~)) a78c=~,2F(~(~A~)) g4=~,2F(~(~A~))~%"
                st-c2 bn-c2 st-a78 bn-a78 st-g4 bn-g4)))))

;; Load-queue-dominated loop: 14 loads/iter, unroll=4 (112 loads in flight) -> hits :load-queue on znver4 (88), fits znver5 (120) and g4 (128).
(let ((lq-spec '(:uops 16 :loads 14 :stores 1)))
  (multiple-value-bind (st-z4 bn-z4) (uarch-window-stall-cycles :znver4 lq-spec :unroll 4 :live-iters 2)
    (multiple-value-bind (st-z5 bn-z5) (uarch-window-stall-cycles :znver5 lq-spec :unroll 4 :live-iters 2)
      (uarch-assert-eq bn-z4 :load-queue "znver4 load-queue bottleneck")
      (uarch-assert-eq bn-z5 :none "znver5 load-queue absorbs 112 loads")
      (unless (> st-z4 st-z5) (error "expected znver4 lq stall > znver5"))
      (format t "window-lq u4: znver4=~,2F(~(~A~)) znver5=~,2F(~(~A~))~%"
              st-z4 bn-z4 st-z5 bn-z5))))

;;; 3. Bypass-domain crossing delays.
(let ((pairs '((:int :int) (:int :vec) (:vec :vec) (:vec :fp) (:fp :int))))
  (multiple-value-bind (p-skl cnt) (uarch-bypass-penalty :skl pairs :kind :critical)
    (uarch-assert-near cnt 3.0d0 "3 cross-domain pairs")
    (uarch-assert-near p-skl 3.0d0 "skl 3 crossings x 1c"))
  (multiple-value-bind (p-z5 cnt) (uarch-bypass-penalty :znver5 pairs :kind :critical)
    (declare (ignore cnt))
    (uarch-assert-near p-z5 6.0d0 "znver5 3 crossings x 2c"))
  (multiple-value-bind (p-a57 cnt) (uarch-bypass-penalty :a57 pairs :kind :critical)
    (declare (ignore cnt))
    (uarch-assert-near p-a57 9.0d0 "a57 3 crossings x 3c"))
  (multiple-value-bind (p-tp cnt) (uarch-bypass-penalty :znver5 4 :kind :throughput)
    (uarch-assert-near cnt 4.0d0 "numeric count 4")
    (uarch-assert-near p-tp 4.0d0 "znver5 throughput 4 x 2 x 0.5"))
  (format t "bypass (3x crit): skl=~,1F znver5=~,1F a57=~,1F~%"
          (uarch-bypass-penalty :skl pairs)
          (uarch-bypass-penalty :znver5 pairs)
          (uarch-bypass-penalty :a57 pairs)))

;;; 4. Store-to-load forwarding: exact hit, narrow prefix hit, wider fail, shifted fail, line-split fail, disjoint.
(let ((accesses '((:store-off 0 :store-size 8 :load-off 0 :load-size 8)       ; exact aligned hit -> :ok
                  (:store-off 16 :store-size 16 :load-off 16 :load-size 4)    ; prefix narrow hit -> :ok
                  (:store-off 32 :store-size 4 :load-off 32 :load-size 8)     ; load wider than store -> :fail
                  (:store-off 40 :store-size 8 :load-off 44 :load-size 4)     ; shifted sub-load -> :fail
                  (:store-off 60 :store-size 8 :load-off 60 :load-size 8)     ; 64B line split -> :fail
                  (:store-off 0 :store-size 8 :load-off 16 :load-size 8))))   ; disjoint -> 0
  (dolist (m *uarch-test-models*)
    (multiple-value-bind (cyc ok fail disj) (uarch-store-forward-cycles m accesses)
      (uarch-assert-eq ok 2 (format nil "~A sf ok count" m))
      (uarch-assert-eq fail 3 (format nil "~A sf fail count" m))
      (uarch-assert-eq disj 1 (format nil "~A sf disjoint count" m))
      (let* ((p (uarch-model-params m))
             (want (+ (* 2 (getf p :store-forward-ok-lat))
                      (* 3 (getf p :store-forward-fail-lat)))))
        (uarch-assert-near cyc want (format nil "~A sf total cycles" m)))))
  (format t "store-fwd (2 ok + 3 fail): core2=~,1F skl=~,1F znver4=~,1F znver5=~,1F a57=~,1F a78c=~,1F g4=~,1F~%"
          (uarch-store-forward-cycles :core2 accesses)
          (uarch-store-forward-cycles :skl accesses)
          (uarch-store-forward-cycles :znver4 accesses)
          (uarch-store-forward-cycles :znver5 accesses)
          (uarch-store-forward-cycles :a57 accesses)
          (uarch-store-forward-cycles :a78c accesses)
          (uarch-store-forward-cycles :g4 accesses)))

;;; 5. Wide-vector pipe weights: 128b vs 256b vs 512b across native / double-pumped / split / none.
(dolist (m *uarch-test-models*)
  (uarch-assert-near (uarch-wide-pipe-factor m 128) 1.0d0 (format nil "~A 128b factor" m)))

(multiple-value-bind (f-z5 p-z5 q-z5 m-z5) (uarch-wide-pipe-factor :znver5 512)
  (multiple-value-bind (f-skl p-skl q-skl m-skl) (uarch-wide-pipe-factor :skl 512)
    (multiple-value-bind (f-z4 p-z4 q-z4 m-z4) (uarch-wide-pipe-factor :znver4 512)
      (multiple-value-bind (f-c2 p-c2 q-c2 m-c2) (uarch-wide-pipe-factor :core2 512)
        (multiple-value-bind (f-g4 p-g4 q-g4 m-g4) (uarch-wide-pipe-factor :g4 512)
          (declare (ignore p-z5 q-z5 p-skl p-z4 q-z4 p-c2 q-c2 p-g4 q-g4))
          (uarch-assert-eq m-z5 :native "znver5 mode")
          (uarch-assert-eq m-skl :native "skl mode")
          (uarch-assert-eq m-z4 :double-pumped "znver4 mode")
          (uarch-assert-eq m-c2 :split "core2 mode")
          (uarch-assert-eq m-g4 :none "g4 mode")
          (uarch-assert-near f-z5 1.0d0 "znver5 512b native 0 downclock")
          (uarch-assert-near f-skl (/ 1.0d0 0.85d0) "skl 512b native 15% downclock")
          (uarch-assert-near q-skl (/ 1.0d0 0.85d0) "skl freq mult")
          (uarch-assert-near f-z4 2.0d0 "znver4 512b double-pumped 0 downclock")
          (uarch-assert-near f-c2 4.0d0 "core2 512b split 4x128")
          (uarch-assert-near f-g4 4.0d0 "g4 512b none 4x128")
          (unless (< f-z5 f-skl f-z4 f-c2)
            (error "expected 512b factor ordering znver5 < skl < znver4 < core2"))
          ;; Partial wide-fraction reduces frequency-license penalty proportionally on skl.
          (uarch-assert-near (uarch-wide-pipe-factor :skl 512 :wide-fraction 0.5d0)
                             (/ 1.0d0 0.925d0) "skl 512b half wide-fraction")
          ;; At 256b, znver4 runs at 1.0x (native 256b pipe), while core2 splits to 2.0x.
          (uarch-assert-near (uarch-wide-pipe-factor :znver4 256) 1.0d0 "znver4 256b native")
          (uarch-assert-near (uarch-wide-pipe-factor :skl 256) 1.0d0 "skl 256b no 512b downclock")
          (uarch-assert-near (uarch-wide-pipe-factor :core2 256) 2.0d0 "core2 256b split")
          (format t "wide-512: znver5=~,4F skl=~,4F znver4=~,4F core2=~,4F g4=~,4F~%"
                  f-z5 f-skl f-z4 f-c2 f-g4))))))

;;; 6. Combined loop estimator comparing all 7 models on a 512b-logical wide kernel (unroll=4).
(let ((kernel '(:base-cycles 10.0
                :uops 24 :int-defs 4 :vec-defs 16 :loads 4 :stores 4 :vec-live 12
                :crossings ((:int :vec))
                :forwarding ((:store-off 0 :store-size 8 :load-off 0 :load-size 8)
                             (:store-off 16 :store-size 4 :load-off 16 :load-size 8)))))
  (dolist (m *uarch-test-models*)
    (multiple-value-bind (adj info)
        (uarch-loop-penalty-cycles m kernel :unroll 4 :live-iters 2 :width-bits 512)
      (format t "loop-512 ~(~6A~): adj=~,2F base=~,2F win=~,2F(~(~A~)) byp=~,1F sf=~,1F wide=~,4F~%"
              m adj (getf info :scaled-base) (getf info :window-stall) (getf info :bottleneck)
              (getf info :bypass-penalty) (getf info :store-forward) (getf info :wide-factor))))
  ;; Native 512b + large ROB + low sf-fail makes znver5 strictly fastest on the 512b kernel.
  (let ((c-z5 (uarch-loop-penalty-cycles :znver5 kernel :unroll 4 :live-iters 2 :width-bits 512))
        (c-skl (uarch-loop-penalty-cycles :skl kernel :unroll 4 :live-iters 2 :width-bits 512))
        (c-z4 (uarch-loop-penalty-cycles :znver4 kernel :unroll 4 :live-iters 2 :width-bits 512))
        (c-c2 (uarch-loop-penalty-cycles :core2 kernel :unroll 4 :live-iters 2 :width-bits 512)))
    (unless (< c-z5 c-skl c-z4 c-c2)
      (error "expected loop-512 cost znver5 < skl < znver4 < core2, got ~,2F ~,2F ~,2F ~,2F"
             c-z5 c-skl c-z4 c-c2))))

;;; 7. Whole-core wide-pipe effective cycles (scalar downclock + frequency-license transition).
(multiple-value-bind (t-z5 pf-z5 fm-z5 m-z5 ta-z5)
    (uarch-wide-effective-cycles :znver5 10.0d0 512 :scalar-cycles 16.0d0 :transition-cycles 240.0d0 :loop-iters 4)
  (declare (ignore pf-z5 m-z5))
  (multiple-value-bind (t-skl512 pf-s fm-s m-s ta-s)
      (uarch-wide-effective-cycles :skl 10.0d0 512 :scalar-cycles 16.0d0 :transition-cycles 240.0d0 :loop-iters 4)
    (declare (ignore pf-s m-s))
    (multiple-value-bind (t-skl256 pf-s2 fm-s2 m-s2 ta-s2)
        (uarch-wide-effective-cycles :skl 10.0d0 256 :scalar-cycles 16.0d0 :transition-cycles 240.0d0 :loop-iters 4)
      (declare (ignore pf-s2 m-s2))
      (uarch-assert-near fm-z5 1.0d0 "znver5 512b zero downclock")
      (uarch-assert-near ta-z5 0.0d0 "znver5 zero transition amort")
      (uarch-assert-near t-z5 26.0d0 "znver5 512b total")
      (uarch-assert-near fm-s (/ 1.0d0 0.85d0) "skl 512b downclock")
      (uarch-assert-near ta-s 60.0d0 "skl 512b transition amort")
      (uarch-assert-near fm-s2 1.0d0 "skl 256b zero downclock")
      (uarch-assert-near ta-s2 0.0d0 "skl 256b zero transition")
      (unless (< t-z5 t-skl512) (error "znver5 512b should beat skl 512b"))
      (unless (< (/ t-skl256 2.0d0) (/ t-skl512 4.0d0))
        (error "short mixed loop on skl: 256b (~,2F/2) should beat downclocked 512b (~,2F/4)"
               t-skl256 t-skl512)))))

;;; 8. Declarative hardware prefetcher stride, pattern-recognition & peak-depth (~24 lines) model.
(let ((gp (uarch-model-params :generic-cpu)))
  (uarch-assert-eq (getf gp :prefetch-streams) 8 "generic-cpu default prefetch-streams")
  (uarch-assert-eq (getf gp :prefetch-peak-lines) 12 "generic-cpu default prefetch-peak-lines")
  (uarch-assert-eq (getf gp :prefetch-max-stride) 1024 "generic-cpu default prefetch-max-stride")
  (uarch-assert-eq (getf gp :prefetch-page-stop-p) t "generic-cpu default prefetch-page-stop-p"))

(dolist (m *uarch-test-models*)
  (let ((p (uarch-model-params m)))
    (unless (and (>= (getf p :prefetch-streams) 8)
                 (>= (getf p :prefetch-peak-lines) 8)
                 (>= (getf p :prefetch-max-stride) 512)
                 (member :unit-stream (getf p :prefetch-patterns)))
      (error "invalid prefetcher params for ~S: ~S" m p))
    ;; Pattern & stride recognition checks.
    (multiple-value-bind (u-ok u-why) (uarch-prefetch-recognized-p m :unit-stream 64)
      (unless (and u-ok (eq u-why :recognized))
        (error "~S must recognize 64B unit-stream" m)))
    (multiple-value-bind (s1k-ok s1k-why) (uarch-prefetch-recognized-p m :const-stride 1024)
      (if (member m '(:core2 :a57))
          (unless (and (not s1k-ok) (eq s1k-why :stride-exceeds-max))
            (error "~S should reject 1024B stride (>512), got ~S ~S" m s1k-ok s1k-why))
          (unless s1k-ok (error "~S should recognize 1024B stride" m))))
    (multiple-value-bind (s4k-ok s4k-why) (uarch-prefetch-recognized-p m :const-stride 4096)
      (if (member m '(:znver4 :znver5 :g4))
          (unless s4k-ok (error "~S should recognize 4096B stride" m))
          (unless (and (not s4k-ok) (eq s4k-why :stride-exceeds-max))
            (error "~S should reject 4096B stride, got ~S ~S" m s4k-ok s4k-why))))
    (multiple-value-bind (ind-ok ind-why) (uarch-prefetch-recognized-p m :indirect-table 64)
      (if (eq m :g4)
          (unless (and ind-ok (eq ind-why :recognized))
            (error "g4 should recognize :indirect-table"))
          (unless (and (not ind-ok) (eq ind-why :unsupported-pattern))
            (error "~S should reject :indirect-table, got ~S ~S" m ind-ok ind-why))))
    ;; Cost & mode decisions across 4 regimes: unit-stream, 1024B stride, 20 streams, indirect gather.
    (let ((c-unit (uarch-prefetch-cost m :streams 2 :stride-bytes 64 :pattern :unit-stream :lines-per-iter 2))
          (c-s1k  (uarch-prefetch-cost m :streams 4 :stride-bytes 1024 :pattern :const-stride :lines-per-iter 4))
          (c-hi   (uarch-prefetch-cost m :streams 20 :stride-bytes 64 :pattern :unit-stream :lines-per-iter 8))
          (c-ind  (uarch-prefetch-cost m :streams 4 :stride-bytes 64 :pattern :indirect-table :lines-per-iter 4)))
      ;; Unit-stride 2 streams: HW prefetcher wins cleanly on every core (0 wasted SW prefetch uops).
      (unless (and (eq (getf c-unit :mode) :hw-only) (= (getf c-unit :sw-uops) 0))
        (error "~S unit-stream should pick :hw-only with 0 sw-uops: ~S" m c-unit))
      ;; 1024B stride: core2/a57 miss HW stride -> :sw-prefetch; others stay :hw-only.
      (if (member m '(:core2 :a57))
          (unless (and (eq (getf c-s1k :mode) :sw-prefetch)
                       (<= (getf c-s1k :sw-distance) (getf p :prefetch-peak-lines))
                       (> (getf c-s1k :saved-cycles) 0.0d0))
            (error "~S 1024B stride should pick :sw-prefetch: ~S" m c-s1k))
          (unless (eq (getf c-s1k :mode) :hw-only)
            (error "~S 1024B stride should pick :hw-only: ~S" m c-s1k)))
      ;; 20 concurrent streams: znver4 (24), znver5 (32), g4 (24) track all 20 (:hw-only);
      ;; core2 (8), a57 (8), skl (16/peak 12), a78c (16) overflow stream tracker -> :sw-prefetch.
      (if (member m '(:znver4 :znver5 :g4))
          (unless (and (eq (getf c-hi :mode) :hw-only) (= (getf c-hi :stream-overflow) 0.0d0))
            (error "~S 20 streams should fit HW tracker: ~S" m c-hi))
          (unless (and (eq (getf c-hi :mode) :sw-prefetch) (> (getf c-hi :stream-overflow) 0.0d0))
            (error "~S 20 streams should overflow HW tracker and pick :sw-prefetch: ~S" m c-hi)))
      ;; Indirect gather: g4 recognizes :indirect-table (:hw-only); all others pick :sw-prefetch.
      (if (eq m :g4)
          (unless (eq (getf c-ind :mode) :hw-only)
            (error "g4 indirect gather should stay :hw-only: ~S" c-ind))
          (unless (eq (getf c-ind :mode) :sw-prefetch)
            (error "~S indirect gather should pick :sw-prefetch: ~S" m c-ind)))
      (format t "prefetch ~(~6A~): st=~2D peak=~2D maxs=~4D unit=~(~A~) s1k=~(~A~) hi20=~(~A~) ind=~(~A~)~%"
              m (getf p :prefetch-streams) (getf p :prefetch-peak-lines) (getf p :prefetch-max-stride)
              (getf c-unit :mode) (getf c-s1k :mode) (getf c-hi :mode) (getf c-ind :mode)))))

;; Peak-depth (~24 cache lines) saturation check: lookahead 20 fits znver4/znver5/g4, lookahead 36 stalls LFB.
(dolist (m '(:znver4 :znver5 :g4))
  (let ((ok (uarch-prefetch-cost m :streams 4 :pattern :indirect-table :lines-per-iter 2 :lookahead-lines 20))
        (ov (uarch-prefetch-cost m :streams 4 :pattern :indirect-table :lines-per-iter 2 :lookahead-lines 36)))
    (unless (and (= (getf ok :sw-lfb-stall) 0.0d0)
                 (> (getf ov :sw-lfb-stall) 0.0d0)
                 (> (getf ov :sw-cycles) (getf ok :sw-cycles)))
      (error "~S peak-depth saturation check failed: ok=~S ov=~S" m ok ov))))

;;; 9. DRAM refresh tail-latency (tREFI/tRFC), p^N hedging, channel aliasing & TLB walk across all 7 CPUs.
(dolist (m '(:core2 :skl :znver4 :znver5 :a57 :a78c :g4))
  (let* ((dp (uarch-dram-params m))
         (doms (getf dp :dram-refresh-domains)))
    (multiple-value-bind (p1 ppm1 e1 md1 sp1) (uarch-dram-refresh-prob m :replicas 1)
      (multiple-value-bind (p2 ppm2 e2 md2 sp2) (uarch-dram-refresh-prob m :replicas 2)
        (multiple-value-bind (p4 ppm4 e4 md4 sp4) (uarch-dram-refresh-prob m :replicas 4)
          (declare (ignore sp1 sp2 sp4))
          ;; Exact rational p^2 = (n1^2 . d1^2) and clamping to max independent domains.
          (unless (and (= md1 doms) (= md2 doms) (= md4 doms)
                       (= e1 1) (= e2 (min 2 doms)) (= e4 (min 4 doms))
                       (= (car p2) (* (car p1) (car p1)))
                       (= (cdr p2) (* (cdr p1) (cdr p1)))
                       (> ppm1 ppm2)
                       (>= ppm2 ppm4))
            (error "~S dram refresh prob invariant failed: p1=~S(~D) p2=~S(~D) p4=~S(~D)"
                   m p1 ppm1 p2 ppm2 p4 ppm4))
          (let* ((t1   (uarch-dram-tail-cycles m :replicas 1))
                 (t2   (uarch-dram-tail-cycles m :replicas 2))
                 (t3   (uarch-dram-tail-cycles m :replicas (min 3 doms)))
                 (rm   (uarch-dram-tail-cycles m :replicas 1 :row-hit-p nil))
                 (tlb4 (uarch-dram-tail-cycles m :replicas 1 :tlb-miss-p t :hugepage-p nil))
                 (tlbh (uarch-dram-tail-cycles m :replicas 1 :tlb-miss-p t :hugepage-p t))
                 (al   (uarch-dram-channel-aliasing m 8192 :count 8))
                 (al2  (uarch-dram-channel-aliasing m (getf al :padded-stride) :count 8))
                 (pl-ro (uarch-select-replica-plan m :footprint-bytes 65536 :read-ratio-pm 980 :target :p99))
                 (pl-wr (uarch-select-replica-plan m :footprint-bytes 65536 :read-ratio-pm 300 :target :p99))
                 (pl-lc (uarch-select-replica-plan m :footprint-bytes 65536 :read-ratio-pm 980 :llc-resident-p t :target :p99))
                 (pl-50 (uarch-select-replica-plan m :footprint-bytes 65536 :read-ratio-pm 980 :target :p50 :stride-bytes 8192)))
            ;; 1-way hits refresh cliff at p99 & p999; 2-way collapses p99 cliff completely!
            (unless (and (> (getf t1 :p99) (getf t1 :p50))
                         (> (getf t1 :p999) (getf t1 :p99))
                         (< (getf t2 :p99) (getf t1 :p99))
                         (<= (getf t3 :p999) (getf t2 :p999)))
              (error "~S tail cliff/collapse failed: t1=~S t2=~S t3=~S" m t1 t2 t3))
            ;; Row-miss adds tRP+tRCD; 4K TLB walk > hugepage TLB walk > TLB hit.
            (unless (and (> (getf rm :p50) (getf t1 :p50))
                         (> (getf tlb4 :p50) (getf tlbh :p50))
                         (> (getf tlbh :p50) (getf t1 :p50)))
              (error "~S row-miss/TLB ordering failed: t1=~S rm=~S tlb4=~S tlbh=~S" m t1 rm tlb4 tlbh))
            ;; 8192B power-of-two stride collapses to 1 channel & row conflict; minimal pad restores full channels!
            (unless (and (getf al :aliased-p)
                         (= (getf al :active-channels) 1)
                         (getf al :row-conflict-p)
                         (> (getf al :penalty-cyc) 0)
                         (> (getf al :pad-bytes) 0)
                         (not (getf al2 :aliased-p))
                         (= (getf al2 :active-channels) (getf al :want-channels)))
              (error "~S channel aliasing/padding failed: al=~S al2=~S" m al al2))
            ;; Hedging break-even decisions: read-mostly p99 -> hedged; write-heavy/LLC/p50 -> non-hedged.
            (unless (and (eq (getf pl-ro :strategy) :hedged-nway)
                         (>= (getf pl-ro :replicas) 2)
                         (> (getf pl-ro :saved-cycles) 0)
                         (not (eq (getf pl-wr :strategy) :hedged-nway))
                         (eq (getf pl-lc :strategy) :single)
                         (eq (getf pl-50 :strategy) :channel-padded))
              (error "~S replica planner decision failed: ro=~S wr=~S lc=~S p50=~S"
                     m pl-ro pl-wr pl-lc pl-50))
            (multiple-value-bind (w-ro _) (uarch-hedged-read-worth-p m :footprint-bytes 65536 :read-ratio-pm 980 :target :p99)
              (declare (ignore _))
              (multiple-value-bind (w-lc _) (uarch-hedged-read-worth-p m :footprint-bytes 65536 :read-ratio-pm 980 :llc-resident-p t :target :p99)
                (declare (ignore _))
                (unless (and w-ro (not w-lc))
                  (error "~S uarch-hedged-read-worth-p failed" m))))
            (format t "dram ~(~6A~): dom=~D p1=~5Dppm p2=~4Dppm p50=~3D p99=~4D->~3D p999=~4D->~4D alias_pad=~3DB ro=~(~A~)(~D) p50s=~(~A~)~%"
                    m doms ppm1 ppm2 (getf t1 :p50) (getf t1 :p99) (getf t2 :p99)
                    (getf t1 :p999) (getf t3 :p999) (getf al :pad-bytes)
                    (getf pl-ro :strategy) (getf pl-ro :replicas) (getf pl-50 :strategy))))))))

;; Generic fallback model must also produce clean deterministic DRAM tail & aliasing results.
(let ((gt (uarch-dram-tail-cycles 'generic-cpu :replicas 1))
      (ga (uarch-dram-channel-aliasing 'generic-cpu 8192 :count 8)))
  (unless (and (integerp (getf gt :p50)) (> (getf gt :p99) (getf gt :p50))
               (getf ga :aliased-p) (> (getf ga :pad-bytes) 0))
    (error "generic-cpu DRAM tail/aliasing fallback failed: ~S ~S" gt ga)))

;;; 10. Runtime DRAM channel-decorrelation & hedged table placement helpers (live allocators).
(dolist (m '(:core2 :skl :znver4 :znver5 :a57 :a78c :g4))
  (let* ((len-1m (dram-decorrelated-length 131072 8 :model m)) ; 1 MiB SoA array -> padded
         (len-sm (dram-decorrelated-length 16 8 :model m))     ; 128B small array -> unchanged
         (pad-8k (dram-padded-stride 8192 :model m))
         (pad-ok (dram-padded-stride pad-8k :model m))
         (lay-ro (dram-hedged-table-layout 8192 8 :model m :target :p99 :read-ratio-pm 980))
         (lay-lc (dram-hedged-table-layout 8192 8 :model m :target :p99 :read-ratio-pm 980 :llc-resident-p t))
         (lay-wr (dram-hedged-table-layout 8192 8 :model m :target :p99 :read-ratio-pm 300)))
    (unless (and (> len-1m 131072)
                 (= len-sm 16)
                 (> pad-8k 8192)
                 (= pad-ok pad-8k)
                 (not (getf (uarch-dram-channel-aliasing m (* len-1m 8) :count 8) :aliased-p))
                 (not (getf (uarch-dram-channel-aliasing m pad-8k :count 8) :aliased-p)))
      (error "~S dram-decorrelated-length/padded-stride failed: 1m=~D sm=~D 8k=~D ok=~D"
             m len-1m len-sm pad-8k pad-ok))
    (unless (and (eq (getf lay-ro :strategy) :hedged-nway)
                 (>= (getf lay-ro :replicas) 2)
                 (> (getf lay-ro :stride-elems) 8192)
                 (= (getf lay-ro :total-elems) (* (getf lay-ro :replicas) (getf lay-ro :stride-elems)))
                 (not (getf (uarch-dram-channel-aliasing m (* (getf lay-ro :stride-elems) 8)
                                                         :count (getf lay-ro :replicas))
                            :aliased-p))
                 (= (getf lay-lc :replicas) 1)
                 (= (getf lay-wr :replicas) 1))
      (error "~S dram-hedged-table-layout failed: ro=~S lc=~S wr=~S" m lay-ro lay-lc lay-wr))
    (format t "live ~(~6A~): soa1m=+~3De 8k->~4DB hedged=~Dx~De~%"
            m (- len-1m 131072) pad-8k (getf lay-ro :replicas) (getf lay-ro :stride-elems))))

;; Static-subset O(1) runtime stride helper (dram-rt-pad-stride)
(let ((p8k (dram-rt-pad-stride 8192))
      (p4k (dram-rt-pad-stride 4096))
      (p500 (dram-rt-pad-stride 500)))
  (unless (and (> p8k 8192) (> p4k 4096) (= p500 500)
               (= (dram-rt-pad-stride p8k) p8k))
    (error "dram-rt-pad-stride failed: 8k->~D 4k->~D 500->~D" p8k p4k p500)))

;; Declarative hedged table macro (define-dram-hedged-table):
;;   *test-hedged-lut*: read-mostly p99 table -> multi-channel hedged (R >= 2), coherent across lanes
;;   *test-llc-lut*:    LLC-resident table -> single replica (R = 1)
(define-dram-hedged-table *test-hedged-lut* 1024 u64
  :model :znver4 :target :p99 :read-ratio-pm 990)
(define-dram-hedged-table *test-llc-lut* 1024 u64
  :model :znver4 :target :p99 :read-ratio-pm 990 :llc-resident-p t)

(unless (and (>= +test-hedged-lut-replicas+ 2)
             (> +test-hedged-lut-stride+ 1024)
             (= +test-hedged-lut-len+ 1024)
             (= +test-llc-lut-replicas+ 1)
             (= (length *test-hedged-lut*) (* +test-hedged-lut-replicas+ +test-hedged-lut-stride+)))
  (error "define-dram-hedged-table sizing failed: r=~D s=~D llc-r=~D"
         +test-hedged-lut-replicas+ +test-hedged-lut-stride+ +test-llc-lut-replicas+))

(test-hedged-lut-fill 42)
(dotimes (i 64)
  (test-hedged-lut-write i (+ 1000 (* i 17))))
(dotimes (lane +test-hedged-lut-replicas+)
  (dotimes (i 64)
    (let ((got (test-hedged-lut-read i lane))
          (want (+ 1000 (* i 17))))
      (unless (= got want)
        (error "hedged table lane ~D idx ~D mismatch: got ~D want ~D" lane i got want))))
  (unless (= (test-hedged-lut-read 500 lane) 42)
    (error "hedged table fill mismatch on lane ~D" lane)))

(test-llc-lut-write 7 999)
(unless (= (test-llc-lut-read 7 0) 999)
  (error "llc single-replica table read/write failed"))

(format t "uarch ok~%")
