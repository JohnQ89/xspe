;;;; errata.lisp - GCN semantics the generated file reads wrongly, corrected after it loads.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; gen/sem.lisp is generated from the guide's descriptions by tools/gcngen/sem.c. A
;;;; description that misleads the generator is corrected here, after the generated body
;;;; registered, so the corrected body is the one every reader sees. The generator's own
;;;; errata (k_sem_errata) is the long-term home; this file keeps a correction usable in a
;;;; tree whose guide text is not present.

(in-package :isa.gcn)

;; The guide prints "D.u = SCC = (D.u <= SIMM16)." for S_CMPK_LE_U32 [AMDCI] 5.2 SOPK opcode
;; 14. The instruction reads D and writes only SCC, as every other S_CMPK form does. The
;; generated file read the leading D.u as a D write of SCC (G-15).
(defgcnsem-hand s_cmpk_le_u32 32 "G-15: the guide's 'D.u = SCC = ...' is a compare, not a D write"
  (gcn-set-scc (b2i (<= (gcn-d) (gcn-simm16)))))

;; VOP2 7 / VOP3a 263: "D.f = S0.f * S1.f (DX9 rules, 0.0*x = 0.0)" ([AMDCI] 13).
;; The generated body is a bare fmul, which misses the zero rule.
(defgcnsem-hand v_mul_legacy_f32 32 "DX9 rule: 0.0*x = 0.0 ([AMDCI] 13 VOP2 7 / VOP3a 263)"
  (gcn-d (if (fzero-p :f32 (gcn-s 0))
             (fconst :f32 0)
             (if (fzero-p :f32 (gcn-s 1))
                 (fconst :f32 0)
                 (fmul :f32 :rne (gcn-s 0) (gcn-s 1))))))

;; VOP2 6 / VOP3a 262: "D.f = S0.F * S1.f + D.f (DX9 rules, 0.0*x = 0.0)" ([AMDCI] 13).
;; The generated body was a bare copy of S0, dropping both the legacy multiply and the accumulate.
(defgcnsem-hand v_mac_legacy_f32 32 "DX9 rule: (0.0*x = 0.0) + D.f ([AMDCI] 13 VOP2 6 / VOP3a 262)"
  (gcn-d (fadd :f32 :rne
               (if (fzero-p :f32 (gcn-s 0))
                   (fconst :f32 0)
                   (if (fzero-p :f32 (gcn-s 1))
                       (fconst :f32 0)
                       (fmul :f32 :rne (gcn-s 0) (gcn-s 1))))
               (gcn-d))))

;; VOP3a 336: "D.f = S0.f * S1.f (0.0 * x = 0.0; special INF, NaN, overflow rules)." The
;; guide states the same zero rule as the DX9 legacy multiply ([AMDCI] 13 VOP3a 336).
(defgcnsem-hand v_mullit_f32 32 "0.0*x = 0.0 for the lighting multiply ([AMDCI] 13 VOP3a 336)"
  (gcn-d (if (fzero-p :f32 (gcn-s 0))
             (fconst :f32 0)
             (if (fzero-p :f32 (gcn-s 1))
                 (fconst :f32 0)
                 (fmul :f32 :rne (gcn-s 0) (gcn-s 1))))))
