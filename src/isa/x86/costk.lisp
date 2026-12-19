;;;; costk.lisp - the x86 cost classes of core's kinds: one lane of work on the vector units.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; An item of work in core's kinds (*COST-SEM-KINDS*), as a GPU slot's item, runs on the CPU as one lane of a vector
;;;; instruction: its price is the class's reciprocal throughput over its lanes, at the cheapest width the model's
;;;; :features allow (:x 128 bits, :y 256 with AVX, :z 512 with AVX-512F). The divisions, branches and libm calls have
;;;; no vector form in the classes (xclass.lisp): one item each. docs/multigpu.md, "Prices".

(in-package :isa.x86)

(defcostkinds :x86
  ;; Intel Optimization Reference Manual (Core, Skylake), Intel Technology
  ;; Journal 14(3) (18 instructions in Core's loop detector), AMD Zen 4
  ;; Software Optimization Guide 57647 and Zen 5 architecture overview.
  ;; One cycle budgets a predicted taken redirect. Intel's JCC mitigation
  ;; excludes affected blocks from the decoded cache. Model one 2-cycle
  ;; decoder switch as an estimate, with the loop detector disabled.
  ;; Counter-loop estimates reserve four vector registers and eight general
  ;; registers. Budget six bytes per lane for key and stream XORs, a six-byte
  ;; backedge and thirty shared bytes for counter updates and loop control.
  :profiles
  ((skl :ctr-layout (:gpr-budget 8 :branch-bytes 6 :vector-budget 12 :fixed-bytes 30 :lane-overhead 6)
        :requires-key :cpuid :aes-costs ((:round :aes) (:last :aes))
        :cache-line 64 :l1i-size 32768 :l1i-ways 8 :l1d-size 32768 :l1d-ways 8
        :load-use-latency 4 :uop-cache-size 1536 :taken-branch-penalty 1
        :branch-align-window 32 :branch-align-penalty 2)
   (core2 :ctr-layout (:gpr-budget 8 :branch-bytes 6)
          :cache-line 64 :l1i-size 32768 :l1i-ways 8 :l1d-size 32768 :l1d-ways 8
          :load-use-latency 3 :loop-buffer-size 18 :mispredict 15 :taken-branch-penalty 1)
   (znver4 :ctr-layout (:gpr-budget 8 :branch-bytes 6 :vector-budget 12 :fixed-bytes 30 :lane-overhead 6)
           :requires-key :cpuid :aes-costs ((:round :aes) (:last :aes))
           :sha-features (:sha)
           :sha-costs ((:sha256-rnds2 6 2 2) (:sha256-msg0 2 1 1) (:sha256-msg2 4 2 2)
                       (:sha1-rnds4 6 2 2) (:sha1-nexte 1 0.5 1) (:sha1-msg1 2 1 1) (:sha1-msg2 4 2 2))
           :cache-line 64 :l1i-size 32768 :l1i-ways 8 :l1d-size 32768 :l1d-ways 8
           :load-use-latency 4 :uop-cache-size 6912 :taken-branch-penalty 1)
   (znver5 :ctr-layout (:gpr-budget 8 :branch-bytes 6 :vector-budget 12 :fixed-bytes 30 :lane-overhead 6)
           :requires-key :cpuid :aes-costs ((:round :aes) (:last :aes))
           :sha-features (:sha)
           :sha-costs ((:sha256-rnds2 6 2 2) (:sha256-msg0 2 1 1) (:sha256-msg2 4 2 2)
                       (:sha1-rnds4 6 2 2) (:sha1-nexte 1 0.5 1) (:sha1-msg1 2 1 1) (:sha1-msg2 4 2 2))
           :cache-line 64 :l1i-size 32768 :l1i-ways 8 :l1d-size 49152 :l1d-ways 12
           :load-use-latency 4 :uop-cache-size 6144 :taken-branch-penalty 1))
  :widths ((:x 128 nil) (:y 256 "avx") (:z 512 "avx512f"))
  :rows ((:alu :valu 32) (:setcc :valu 32) (:shift :vshift 32) (:mul :vmulld 32) (:mulh :vmul 32)
         (:div32 :div32 nil) (:div64 :div64 nil) (:bitcnt :vpopcnt 32)
         (:load :vload 32) (:store :vstore 32) (:branch :br nil)
         (:fadd :vfadd 32) (:fmul :vfmul 32) (:fma :vfma 32)
         (:fdiv32 :vfdivs 32) (:fdiv64 :vfdivd 64) (:fsqrt32 :vfsqrts 32) (:fsqrt64 :vfsqrtd 64)
         (:fminmax :vfminmax 32) (:fcmp :vfcmp 32) (:fcvt :vcvt 32) (:cvt-f2i :vcvt 32) (:cvt-i2f :vcvt 32)
         (:fround :vround 32) (:libm :libm nil)))
