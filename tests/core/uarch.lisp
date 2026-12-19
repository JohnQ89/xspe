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

(format t "uarch ok~%")
