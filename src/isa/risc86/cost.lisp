;;;; cost.lisp - true micro-op level cost modeling for AMD Zen RISC86 OpQuads.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Derives critical-path latency, reciprocal throughput, active micro-op count,
;;;; and Zen execution-port masks directly from decoded 64-bit RISC86 OpQuads
;;;; (src/isa/risc86/enc.lisp, state.lisp) across Zen 1..5 microarchitectures.
;;;;
;;;; Execution-pipe topology follows AMD Software Optimization Guides and the
;;;; ucas-generated znver1..znver5 models (src/isa/x86/cost/znver*.lisp):
;;;;   - Zen 1 / Zen 2: 4-wide dispatch, 4 ALU (ALU0..3), 3 AGU (AGU0..2: 2 load / 1-2 store)
;;;;   - Zen 3 / Zen 4: 6-wide dispatch, 4 ALU (ALU0..3), 3 AGU (AGU0..2: 3 load / 2 store)
;;;;   - Zen 5:         8-wide dispatch, 6 ALU (ALU0..5), 4 AGU (AGU0..3: 4 load / 3 store)
;;;;   - Shifts/rotates issue on ALU1/ALU2 (Zen 1..4) or ALU1/ALU2/ALU4 (Zen 5)
;;;;   - Carry-dependent ops (adc/sbb/rlc/rrc/src) & branches issue on ALU0/ALU3 (+ALU5 on Zen 5)
;;;;   - RUX-only RegOps (OPCLASS_REGX, .x suffix) restrict to ALU0/ALU1
;;;;   - Internal MS segment ops (seg=ms) serialize through the microcode/MSR engine

(in-package :isa.risc86)

;;; ---- Execution pipe classes (Data-Oriented u8 codes; 0 = none / NOP) ----------------------

(defconstant +pipe-none+    0)
(defconstant +pipe-alu+     1)  ; general ALU0..3 (Zen 5: ALU0..5)
(defconstant +pipe-alu-rux+ 2)  ; RUX-only RegOp (.x): ALU0/ALU1
(defconstant +pipe-shift+   3)  ; shift/rotate: ALU1/ALU2 (Zen 5: ALU1/ALU2/ALU4)
(defconstant +pipe-adc+     4)  ; carry-consuming RegOp: ALU0/ALU3 (Zen 5: ALU0/ALU3/ALU5)
(defconstant +pipe-br+      5)  ; BrOp jmp: ALU0/ALU3
(defconstant +pipe-ld+      6)  ; memory load (ls/ps/vs): AGU0..2 (Zen 5: AGU0..3)
(defconstant +pipe-st+      7)  ; memory store (ls/ps/vs): AGU1..2 (Zen 5: AGU1..3)
(defconstant +pipe-ms+      8)  ; internal MS / MSR access: serialized microcode pipe

;;; ---- Port-mask bitflags (canonical Zen port groups) ---------------------------------------

(defconstant +pmask-alu0+  #x001)
(defconstant +pmask-alu1+  #x002)
(defconstant +pmask-alu2+  #x004)
(defconstant +pmask-alu3+  #x008)
(defconstant +pmask-agu0+  #x010)
(defconstant +pmask-agu1+  #x020)
(defconstant +pmask-agu2+  #x040)
(defconstant +pmask-ms+    #x080)
(defconstant +pmask-alu4+  #x100)
(defconstant +pmask-alu5+  #x200)
(defconstant +pmask-agu3+  #x400)

;;; ---- Static OpQuad cost report (zero heap allocation, lowers cleanly to C99) --------------

(defstruct (risc86-cost-report (:conc-name r86c-))
  (quads      0 :type u32)
  (uops       0 :type u32)
  (crit-lat   0 :type u32)
  (rtp-mcyc   0 :type u32)  ; reciprocal throughput in millicycles (1000 = 1.000 cyc)
  (ss-syncs   0 :type u32)  ; count of .ss RFLAGS/EFLAGS synchronisation uops
  (alu-uops   0 :type u32)
  (rux-uops   0 :type u32)
  (shift-uops 0 :type u32)
  (adc-uops   0 :type u32)
  (br-uops    0 :type u32)
  (ld-uops    0 :type u32)
  (st-uops    0 :type u32)
  (ms-uops    0 :type u32)
  (port-mask  0 :type u32))

;;; ---- Micro-op classification & per-generation pipe/latency facts --------------------------

(defun risc86-uop-active-p (w)
  "Return 1 if 64-bit micro-op W is an active uop, 0 if SpecOp NOP."
  (declare (type u64 w))
  (let ((cls (risc86-op-class w))
        (op (risc86-reg-type w)))
    (declare (type u8 cls op))
    (if (and (= cls +opclass-spec+) (= op +op-nop+)) 0 1)))

(defun risc86-uop-pipe (w)
  "Classify 64-bit RISC86 micro-op W into its Zen execution pipe class (+PIPE-*+)."
  (declare (type u64 w))
  (let ((cls (risc86-op-class w)))
    (declare (type u8 cls))
    (cond
      ((= cls +opclass-spec+) +pipe-none+)
      ((= cls +opclass-br+)   +pipe-br+)
      ((or (= cls +opclass-ld+) (= cls +opclass-st+) (= cls +opclass-stn+))
       (let ((seg (risc86-ldst-seg w))
             (ldst (risc86-ldst-ldst w)))
         (declare (type u8 seg ldst))
         (cond
           ((= seg +seg-ms+) +pipe-ms+)
           ((/= ldst 0)      +pipe-ld+)
           (t                +pipe-st+))))
      ((or (= cls +opclass-reg+) (= cls +opclass-regx+))
       (let ((op (risc86-reg-type w)))
         (declare (type u8 op))
         (cond
           ((or (= op +op-adc+) (= op +op-sbb+) (= op +op-rlc+) (= op +op-rrc+) (= op +op-src+))
            +pipe-adc+)
           ((or (= op +op-shl+) (= op +op-shr+) (= op +op-rol+) (= op +op-ror+)
                (= op +op-bll+) (= op +op-rrd+) (= op +op-srd+))
            +pipe-shift+)
           ((= cls +opclass-regx+)
            +pipe-alu-rux+)
           (t +pipe-alu+))))
      (t +pipe-none+))))

(defun risc86-uop-lat (w gen)
  "Execution latency in cycles of 64-bit micro-op W on Zen generation GEN (1..5)."
  (declare (type u64 w) (type u8 gen))
  (let ((pipe (risc86-uop-pipe w))
        (op (risc86-reg-type w)))
    (declare (type u8 pipe op))
    (cond
      ((= pipe +pipe-none+) 0)
      ((= pipe +pipe-ld+)   4)
      ((= pipe +pipe-st+)   1)
      ((= pipe +pipe-ms+)   (if (<= gen 2) 8 6))
      ((= pipe +pipe-br+)   1)
      ((= op +op-popcnt+)   (if (<= gen 1) 1 1))
      ((or (= op +op-rlc+) (= op +op-rrc+)) 2)
      (t 1))))

(defun risc86-pipe-port-mask (pipe gen)
  "Bitmask of Zen execution ports (+PMASK-*+) capable of issuing PIPE on generation GEN."
  (declare (type u8 pipe gen))
  (let ((z5 (if (>= gen 5) 1 0)))
    (declare (type u8 z5))
    (case pipe
      (#.+pipe-alu+
       (if (/= z5 0)
           (logior +pmask-alu0+ +pmask-alu1+ +pmask-alu2+ +pmask-alu3+ +pmask-alu4+ +pmask-alu5+)
           (logior +pmask-alu0+ +pmask-alu1+ +pmask-alu2+ +pmask-alu3+)))
      (#.+pipe-alu-rux+
       (logior +pmask-alu0+ +pmask-alu1+))
      (#.+pipe-shift+
       (if (/= z5 0)
           (logior +pmask-alu1+ +pmask-alu2+ +pmask-alu4+)
           (logior +pmask-alu1+ +pmask-alu2+)))
      (#.+pipe-adc+
       (if (/= z5 0)
           (logior +pmask-alu0+ +pmask-alu3+ +pmask-alu5+)
           (logior +pmask-alu0+ +pmask-alu3+)))
      (#.+pipe-br+
       (logior +pmask-alu0+ +pmask-alu3+))
      (#.+pipe-ld+
       (if (/= z5 0)
           (logior +pmask-agu0+ +pmask-agu1+ +pmask-agu2+ +pmask-agu3+)
           (logior +pmask-agu0+ +pmask-agu1+ +pmask-agu2+)))
      (#.+pipe-st+
       (if (/= z5 0)
           (logior +pmask-agu1+ +pmask-agu2+ +pmask-agu3+)
           (logior +pmask-agu1+ +pmask-agu2+)))
      (#.+pipe-ms+ +pmask-ms+)
      (t 0))))

(defun risc86-uop-writes-reg-p (w)
  "Return 1 if W writes micro-register reg2, 0 otherwise."
  (declare (type u64 w))
  (let ((cls (risc86-op-class w)))
    (declare (type u8 cls))
    (cond
      ((or (= cls +opclass-reg+) (= cls +opclass-regx+))
       (let ((op (risc86-reg-type w)))
         (declare (type u8 op))
         (if (or (= op +op-vzu-32b+) (= op +op-vzu-64b+)) 0 1)))
      ((or (= cls +opclass-ld+) (= cls +opclass-st+) (= cls +opclass-stn+))
       (if (/= (risc86-ldst-ldst w) 0) 1 0))
      (t 0))))

(defun risc86-uop-reads-r1-p (w)
  "Return 1 if W reads reg1."
  (declare (type u64 w))
  (let ((cls (risc86-op-class w)))
    (declare (type u8 cls))
    (cond
      ((or (= cls +opclass-reg+) (= cls +opclass-regx+))
       (let ((op (risc86-reg-type w)))
         (declare (type u8 op))
         (cond
           ((or (= op +op-vzu-32b+) (= op +op-vzu-64b+)) 0)
           ((and (or (= op +op-mov+) (= op +op-mov2+)) (/= (risc86-reg-mode3 w) 0)) 0)
           (t 1))))
      ((or (= cls +opclass-ld+) (= cls +opclass-st+) (= cls +opclass-stn+)) 1)
      (t 0))))

(defun risc86-uop-reads-r0-p (w)
  "Return 1 if W reads reg0."
  (declare (type u64 w))
  (let ((cls (risc86-op-class w)))
    (declare (type u8 cls))
    (cond
      ((or (= cls +opclass-reg+) (= cls +opclass-regx+))
       (let ((op (risc86-reg-type w)))
         (declare (type u8 op))
         (if (or (= (risc86-reg-mode3 w) 0)
                 (and (/= op +op-mov+) (/= op +op-mov2+)
                      (/= op +op-popcnt+) (/= op +op-bswap+)
                      (/= op +op-vzu-32b+) (/= op +op-vzu-64b+)))
             (if (and (= (risc86-reg-mode3 w) 0)
                      (/= op +op-mov+) (/= op +op-mov2+)
                      (/= op +op-popcnt+) (/= op +op-bswap+)
                      (/= op +op-vzu-32b+) (/= op +op-vzu-64b+))
                 1 0)
             0)))
      ((or (= cls +opclass-ld+) (= cls +opclass-st+) (= cls +opclass-stn+))
       (if (= (risc86-ldst-op3 w) 0) 1 0))
      (t 0))))

(defun risc86-uop-reads-r2-p (w)
  "Return 1 if W reads reg2 (stores, or sub-width .b/.w partial register merge)."
  (declare (type u64 w))
  (let ((cls (risc86-op-class w)))
    (declare (type u8 cls))
    (cond
      ((or (= cls +opclass-ld+) (= cls +opclass-st+) (= cls +opclass-stn+))
       (if (= (risc86-ldst-ldst w) 0) 1 0))
      ((or (= cls +opclass-reg+) (= cls +opclass-regx+))
       (if (and (= (risc86-uop-writes-reg-p w) 1) (< (risc86-reg-size w) +sz-d+)) 1 0))
      (t 0))))

(defun risc86-uop-reads-cf-p (w)
  "Return 1 if W consumes carry (ECF, or RFLAGS.CF when .ss=1)."
  (declare (type u64 w))
  (let ((cls (risc86-op-class w))
        (op (risc86-reg-type w)))
    (declare (type u8 cls op))
    (if (and (or (= cls +opclass-reg+) (= cls +opclass-regx+))
             (or (= op +op-adc+) (= op +op-sbb+) (= op +op-rlc+) (= op +op-rrc+) (= op +op-src+)))
        1 0)))

(defun risc86-uop-writes-flags-p (w)
  "Return 1 if W updates EFLAGS (and RFLAGS when .ss=1)."
  (declare (type u64 w))
  (let ((cls (risc86-op-class w))
        (op (risc86-reg-type w)))
    (declare (type u8 cls op))
    (if (and (or (= cls +opclass-reg+) (= cls +opclass-regx+))
             (/= op +op-mov+) (/= op +op-mov2+) (/= op +op-bswap+)
             (/= op +op-vzu-32b+) (/= op +op-vzu-64b+))
        1 0)))

(defun risc86-gen-dispatch (gen)
  "Dispatch width (uops/cycle) for Zen generation GEN (1..5)."
  (declare (type u8 gen))
  (cond ((<= gen 2) 4)
        ((<= gen 4) 6)
        (t 8)))

(defun risc86-max-u32 (a b)
  (declare (type u32 a b))
  (if (> a b) a b))

(defun risc86-ceil-mcyc (count width)
  "Return ceil(COUNT * 1000 / WIDTH) in millicycles."
  (declare (type u32 count width))
  (if (= width 0) 0
      (truncate (+ (* count 1000) (- width 1)) width)))

(defun risc86-analyze-quads (cpu start-pc max-quads gen out)
  "Analyze OpQuad sequence in CPU from START-PC (at most MAX-QUADS quads) for Zen GEN (1..5).
Writes exact active uop count, RAW critical-path latency, per-pipe demands, port mask, and
reciprocal throughput (millicycles) into OUT; returns OUT."
  (declare (type risc86-cpu cpu)
           (type u32 start-pc max-quads)
           (type u8 gen)
           (type risc86-cost-report out))
  (let ((reg-ready (make-array 32 :element-type 'u32 :initial-element 0))
        (efl-ready 0)
        (rfl-ready 0)
        (ms-ready 0)
        (pc start-pc)
        (quads 0)
        (uops 0)
        (crit 0)
        (ss-syncs 0)
        (n-alu 0) (n-rux 0) (n-sh 0) (n-adc 0) (n-br 0) (n-ld 0) (n-st 0) (n-ms 0)
        (pmask 0)
        (ops (risc86-quad-ops cpu))
        (seqs (risc86-quad-seq cpu)))
    (declare (type (simple-array u32 (32)) reg-ready)
             (type u32 efl-ready rfl-ready ms-ready pc quads uops crit ss-syncs
                   n-alu n-rux n-sh n-adc n-br n-ld n-st n-ms pmask))
    (loop while (and (< quads max-quads) (< pc +risc86-max-quads+)) do
      (let ((base (ash pc 2))
            (br-hit 0)
            (br-tgt 0))
        (declare (type u32 base br-tgt) (type u8 br-hit))
        (dotimes (slot 4)
          (let* ((w (aref ops (+ base slot)))
                 (pipe (risc86-uop-pipe w)))
            (declare (type u64 w) (type u8 pipe))
            (when (/= pipe +pipe-none+)
              (setq uops (+ uops 1)
                    pmask (logior pmask (risc86-pipe-port-mask pipe gen)))
              (case pipe
                (#.+pipe-alu+     (setq n-alu (+ n-alu 1)))
                (#.+pipe-alu-rux+ (setq n-rux (+ n-rux 1)))
                (#.+pipe-shift+   (setq n-sh  (+ n-sh  1)))
                (#.+pipe-adc+     (setq n-adc (+ n-adc 1)))
                (#.+pipe-br+      (setq n-br  (+ n-br  1)))
                (#.+pipe-ld+      (setq n-ld  (+ n-ld  1)))
                (#.+pipe-st+      (setq n-st  (+ n-st  1)))
                (#.+pipe-ms+      (setq n-ms  (+ n-ms  1))))
              (let ((dep 0)
                    (r0 (risc86-reg-r0 w))
                    (r1 (risc86-reg-r1 w))
                    (r2 (risc86-reg-r2 w))
                    (ss (if (or (= (risc86-op-class w) +opclass-reg+)
                                (= (risc86-op-class w) +opclass-regx+))
                            (risc86-reg-ss w) 0))
                    (lat (risc86-uop-lat w gen)))
                (declare (type u32 dep) (type u8 r0 r1 r2 ss lat))
                (when (= (risc86-uop-reads-r1-p w) 1)
                  (setq dep (risc86-max-u32 dep (aref reg-ready r1))))
                (when (= (risc86-uop-reads-r0-p w) 1)
                  (setq dep (risc86-max-u32 dep (aref reg-ready r0))))
                (when (= (risc86-uop-reads-r2-p w) 1)
                  (setq dep (risc86-max-u32 dep (aref reg-ready r2))))
                (when (= (risc86-uop-reads-cf-p w) 1)
                  (setq dep (risc86-max-u32 dep (if (/= ss 0) rfl-ready efl-ready))))
                (when (= pipe +pipe-ms+)
                  (setq dep (risc86-max-u32 dep ms-ready)))
                (when (/= ss 0)
                  (setq ss-syncs (+ ss-syncs 1)))
                (let ((done (+ dep lat)))
                  (declare (type u32 done))
                  (setq crit (risc86-max-u32 crit done))
                  (when (= (risc86-uop-writes-reg-p w) 1)
                    (setf (aref reg-ready r2) done))
                  (when (= (risc86-uop-writes-flags-p w) 1)
                    (setq efl-ready done)
                    (when (/= ss 0) (setq rfl-ready done)))
                  (when (= pipe +pipe-ms+)
                    (setq ms-ready done))))
              (when (= pipe +pipe-br+)
                (setq br-hit 1 br-tgt (logand (risc86-reg-imm16 w) #x1FFF))))))
        (setq quads (+ quads 1))
        (if (/= br-hit 0)
            (setq pc br-tgt)
            (let* ((seq (aref seqs pc))
                   (target (risc86-seq-target seq))
                   (action (risc86-seq-action seq)))
              (declare (type u32 seq target) (type u8 action))
              (cond
                ((or (= seq 0) (= action +seq-halt+)) (return))
                ((= action +seq-relative+)
                 (setq pc (+ pc (if (= target 0) 1 target))))
                ((= action +seq-absolute+)
                 (setq pc target))
                (t (return)))))))
    ;; Reciprocal throughput = max(dispatch bound, per-pipe group bounds)
    (let* ((disp-w (risc86-gen-dispatch gen))
           (alu-w  (if (>= gen 5) 6 4))
           (sh-w   (if (>= gen 5) 3 2))
           (adc-w  (if (>= gen 5) 3 2))
           (ld-w   (if (>= gen 5) 4 (if (<= gen 1) 2 3)))
           (st-w   (if (>= gen 5) 3 (if (<= gen 1) 1 2)))
           (agu-w  (if (>= gen 5) 4 3))
           (tot-alu (+ n-alu n-rux n-sh n-adc n-br))
           (tot-agu (+ n-ld n-st))
           (rtp (risc86-ceil-mcyc uops disp-w)))
      (declare (type u32 disp-w alu-w sh-w adc-w ld-w st-w agu-w tot-alu tot-agu rtp))
      (setq rtp (risc86-max-u32 rtp (risc86-ceil-mcyc tot-alu alu-w)))
      (setq rtp (risc86-max-u32 rtp (risc86-ceil-mcyc n-rux 2)))
      (setq rtp (risc86-max-u32 rtp (risc86-ceil-mcyc n-sh sh-w)))
      (setq rtp (risc86-max-u32 rtp (risc86-ceil-mcyc (+ n-adc n-br) adc-w)))
      (setq rtp (risc86-max-u32 rtp (risc86-ceil-mcyc n-ld ld-w)))
      (setq rtp (risc86-max-u32 rtp (risc86-ceil-mcyc n-st st-w)))
      (setq rtp (risc86-max-u32 rtp (risc86-ceil-mcyc tot-agu agu-w)))
      (when (> n-ms 0)
        (setq rtp (risc86-max-u32 rtp (* n-ms (if (<= gen 2) 8000 6000)))))
      ;; Multi-OpQuad microcode sequencer overhead: 1 cycle minimum per fetched OpQuad
      (when (> quads 1)
        (setq rtp (risc86-max-u32 rtp (* quads 1000))))
      (setf (r86c-quads out) quads
            (r86c-uops out) uops
            (r86c-crit-lat out) crit
            (r86c-rtp-mcyc out) rtp
            (r86c-ss-syncs out) ss-syncs
            (r86c-alu-uops out) n-alu
            (r86c-rux-uops out) n-rux
            (r86c-shift-uops out) n-sh
            (r86c-adc-uops out) n-adc
            (r86c-br-uops out) n-br
            (r86c-ld-uops out) n-ld
            (r86c-st-uops out) n-st
            (r86c-ms-uops out) n-ms
            (r86c-port-mask out) pmask))
    out))

;;; ---- Compile-time canonical port strings & core:cost model registration -------------------

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun risc86-port-mask-string (mask)
    "Format +PMASK-*+ bitmask into canonical Zen port string matching src/isa/x86/cost/znver*.lisp."
    (let ((names nil))
      (dolist (pair (list (cons +pmask-alu0+ "ALU0") (cons +pmask-alu1+ "ALU1")
                          (cons +pmask-alu2+ "ALU2") (cons +pmask-alu3+ "ALU3")
                          (cons +pmask-alu4+ "ALU4") (cons +pmask-alu5+ "ALU5")
                          (cons +pmask-agu0+ "AGU0") (cons +pmask-agu1+ "AGU1")
                          (cons +pmask-agu2+ "AGU2") (cons +pmask-agu3+ "AGU3")
                          (cons +pmask-ms+   "MS")))
        (when (/= (logand mask (car pair)) 0)
          (push (cdr pair) names)))
      (let ((ordered (nreverse names))
            (out ""))
        (dolist (n ordered out)
          (setq out (if (= (length out) 0) n (concatenate 'string out " " n)))))))

  ;; Register declarative RISC86 uop cost models (role :uop so *cost-cpu* is untouched)
  (defcostmodel risc86-zen1 :isa :risc86 :role :uop :unit :cycle
    :doc "AMD Zen 1 RISC86 micro-op pipe costs (4-wide dispatch, 4 ALU, 2 LD / 1 ST AGU)"
    :props (:gen 1 :znver "znver1" :dispatch 4 :rob 192 :alu 4 :ld 2 :st 1)
    :rows
    ((:alu     (:x 1 0.25 1 "ALU0 ALU1 ALU2 ALU3" :d))
     (:alu-rux (:x 1 0.50 1 "ALU0 ALU1" :d))
     (:shift   (:x 1 0.50 1 "ALU1 ALU2" :d))
     (:adc     (:x 1 0.50 1 "ALU0 ALU3" :d))
     (:br      (:x 1 0.50 1 "ALU0 ALU3" :d))
     (:ld      (:x 4 0.50 1 "AGU0 AGU1 AGU2" :d))
     (:st      (:x 1 1.00 1 "AGU1 AGU2" :d))
     (:ms      (:x 8 8.00 1 "MS" :e))))

  (defcostmodel risc86-zen2 :isa :risc86 :role :uop :unit :cycle
    :doc "AMD Zen 2 RISC86 micro-op pipe costs (4-wide dispatch, 4 ALU, 3 LD / 2 ST AGU)"
    :props (:gen 2 :znver "znver2" :dispatch 4 :rob 224 :alu 4 :ld 3 :st 2)
    :rows
    ((:alu     (:x 1 0.25 1 "ALU0 ALU1 ALU2 ALU3" :d))
     (:alu-rux (:x 1 0.50 1 "ALU0 ALU1" :d))
     (:shift   (:x 1 0.50 1 "ALU1 ALU2" :d))
     (:adc     (:x 1 0.50 1 "ALU0 ALU3" :d))
     (:br      (:x 1 0.50 1 "ALU0 ALU3" :d))
     (:ld      (:x 4 0.33 1 "AGU0 AGU1 AGU2" :d))
     (:st      (:x 1 0.50 1 "AGU1 AGU2" :d))
     (:ms      (:x 8 8.00 1 "MS" :e))))

  (defcostmodel risc86-zen3 :isa :risc86 :role :uop :unit :cycle
    :doc "AMD Zen 3 RISC86 micro-op pipe costs (6-wide dispatch, 4 ALU, 3 LD / 2 ST AGU)"
    :props (:gen 3 :znver "znver3" :dispatch 6 :rob 256 :alu 4 :ld 3 :st 2)
    :rows
    ((:alu     (:x 1 0.25 1 "ALU0 ALU1 ALU2 ALU3" :d))
     (:alu-rux (:x 1 0.50 1 "ALU0 ALU1" :d))
     (:shift   (:x 1 0.50 1 "ALU1 ALU2" :d))
     (:adc     (:x 1 0.50 1 "ALU0 ALU3" :d))
     (:br      (:x 1 0.50 1 "ALU0 ALU3" :d))
     (:ld      (:x 4 0.33 1 "AGU0 AGU1 AGU2" :d))
     (:st      (:x 1 0.50 1 "AGU1 AGU2" :d))
     (:ms      (:x 6 6.00 1 "MS" :e))))

  (defcostmodel risc86-zen4 :isa :risc86 :role :uop :unit :cycle
    :doc "AMD Zen 4 RISC86 micro-op pipe costs (6-wide dispatch, 4 ALU, 3 LD / 2 ST AGU)"
    :props (:gen 4 :znver "znver4" :dispatch 6 :rob 320 :alu 4 :ld 3 :st 2)
    :rows
    ((:alu     (:x 1 0.25 1 "ALU0 ALU1 ALU2 ALU3" :d))
     (:alu-rux (:x 1 0.50 1 "ALU0 ALU1" :d))
     (:shift   (:x 1 0.50 1 "ALU1 ALU2" :d))
     (:adc     (:x 1 0.50 1 "ALU0 ALU3" :d))
     (:br      (:x 1 0.50 1 "ALU0 ALU3" :d))
     (:ld      (:x 4 0.33 1 "AGU0 AGU1 AGU2" :d))
     (:st      (:x 1 0.50 1 "AGU1 AGU2" :d))
     (:ms      (:x 6 6.00 1 "MS" :e))))

  (defcostmodel risc86-zen5 :isa :risc86 :role :uop :unit :cycle
    :doc "AMD Zen 5 RISC86 micro-op pipe costs (8-wide dispatch, 6 ALU, 4 LD / 3 ST AGU)"
    :props (:gen 5 :znver "znver5" :dispatch 8 :rob 448 :alu 6 :ld 4 :st 3)
    :rows
    ((:alu     (:x 1 0.17 1 "ALU0 ALU1 ALU2 ALU3 ALU4 ALU5" :d))
     (:alu-rux (:x 1 0.50 1 "ALU0 ALU1" :d))
     (:shift   (:x 1 0.33 1 "ALU1 ALU2 ALU4" :d))
     (:adc     (:x 1 0.33 1 "ALU0 ALU3 ALU5" :d))
     (:br      (:x 1 0.50 1 "ALU0 ALU3" :d))
     (:ld      (:x 4 0.25 1 "AGU0 AGU1 AGU2 AGU3" :d))
     (:st      (:x 1 0.33 1 "AGU1 AGU2 AGU3" :d))
     (:ms      (:x 6 6.00 1 "MS" :e)))))
