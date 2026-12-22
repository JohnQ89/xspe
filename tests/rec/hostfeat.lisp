;;;; hostfeat.lisp - what the x86-64 recompiler may emit on a build CPU without AVX-512 (hostv3.lisp).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; *REC-HOST-FEATURES* started with every bit set, so a loop idiom that asks for a form by its name (one the CPU
;;;; cannot run is found as well) took its AVX-512 tier on any CPU: strlen's zero scan ended an i3-7020U's programs
;;;; with an illegal instruction.

(in-package :rec)

(dolist (kw '(:sse2 :sse4-2 :avx :avx2 :bmi2 :fma :avx512f :avx512bw :avx512vl :sha :gfni))
  (let ((b (rec-x86-feature-bit kw)))
    (format t "~(~A~): ~A~%" kw (cond ((null b) "baseline") ((rec-host-features-allow-p (ash 1 b)) "yes") (t "no")))))
(format t "the loop idioms' tier (0 SSE2, 1 AVX2, 2 AVX-512): ~D~%" (jid-host-tier))
