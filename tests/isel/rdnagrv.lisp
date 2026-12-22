;;;; rdnagrv.lisp - the nodes that the shader translator makes of RDNA's bodies against the bodies (isel_rdnagrv)
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; A plan is proved, but the reading of a body into the matcher's terms (AG-VALUE, src/isel/amdgrv.lisp) is not. Here
;;;; every statement of every RDNA 1 ALU body that has a lowering runs twice on the same constants: the body evaluated,
;;;; and its nodes folded. With gcngrv.lisp, which does it for GCN through the encodings, each rule of the reading is
;;;; run at least once. This says that the two agree, not that the body is right (tests/isa/rdna/bodies.lisp).

(in-package :isel)

(defparameter *rt-values*
  '(0 1 #xFFFFFFFF #x80000000 #x7FFFFFFF #x3F800000 #xC0200000 #x7F800000 #x7FC00000 #x00010002 #x807FFFFF #x4B000001
    31 33 #x00FFFFFF #x12345678 #x3C00BC00 #x40490FDB))
(defun rt-value (n) (nth (mod n (length *rt-values*)) *rt-values*))
(defun rt-c (v) (grv "const" :imm (ldb (byte 32 0) v)))
(defun rt-node (g) "node G's value, :open when it is no constant"
  (cond ((not (grv-const-p g)) :open) ((= (aref *grv-type* g) +grv-u64+) (grv-imm64-of g)) (t (grv-imm-of g))))
(defun rt-ldexp (x e)
  (if (fzero-p :f32 x) x (ffma-scale :f32 :rne x #x3F800000 0 (max -400 (min 400 (sext 32 (wrap 32 e)))))))

(defparameter *rt-params* '(s0 s1 s2 d scc vcc exec simm k))
(defun rt-body (f)
  "F as a function of *RT-PARAMS*"
  (eval `(lambda ,*rt-params* (declare (ignorable ,@*rt-params*))
           (macrolet ((isa.rdna::rdna-s (i) (ecase i (0 's0) (1 's1) (2 's2)))
                      (isa.rdna::rdna-d () 'd) (isa.rdna::rdna-scc () 'scc) (isa.rdna::rdna-vcc () 'vcc)
                      (isa.rdna::rdna-exec () 'exec) (isa.rdna::rdna-simm16 () 'simm) (isa.rdna::rdna-k () 'k)
                      (isa.rdna::rdna-ldexp (x e) (list 'rt-ldexp x e)) (isa.rdna::rdna-exp2 (x) (list 'fexp2 :f32 x))
                      (isa.rdna::rdna-log2 (x) (list 'flog2 :f32 x)) (isa.rdna::rdna-sin (x) (list 'fsin :f32 x))
                      (isa.rdna::rdna-cos (x) (list 'fcos :f32 x)))
             ,f))))
(defun rt-nodes (sts)
  "the statement STS (AG-STATEMENT) as a function of *RT-PARAMS* -> its nodes' values"
  (eval `(lambda ,*rt-params* (declare (ignorable ,@*rt-params*))
           (macrolet ((ag-src (x i h) (declare (ignore x)) (list 'rt-c (list 'ash (nth i '(s0 s1 s2)) (* -32 h))))
                      (ag-srcf (x i) (declare (ignore x)) (list 'rt-c (nth i '(s0 s1 s2))))
                      (ag-dold (x h) (declare (ignore x)) (list 'rt-c (list 'ash 'd (* -32 h))))
                      (ag-vcc-in (x) (declare (ignore x)) '(ag-bconst vcc)))
             (setq *ag-scc* (ag-bconst scc))
             (setf (aref *ag-sgpr* 126) (rt-c exec) (aref *ag-sgpr* 127) (rt-c (ash exec -32)))
             (let* ,(loop for (v form) in sts
                          collect (list v (subst '(rt-c simm) '(ag-c (ldb (byte 16 0) (gx-lo x)))
                                                 (subst '(rt-c k) '(ag-c (gx-literal x)) form :test #'equal) :test #'equal)))
               (mapcar #'rt-node (list ,@(mapcar #'first sts))))))))

(let ((seen nil) (bodies 0) (bad 0))
  (dolist (o (amdgrv-sem-ops :rdna '("sop2" "sop1" "sopk" "sopc" "vop2" "vop1" "vopc" "vop3a" "vop3b")))
    (destructuring-bind (index name width body) o
      (declare (ignore index))
      (unless (or (member (cons width body) seen :test #'equal) (not (ag-body name width body)))
        (push (cons width body) seen)
        (incf bodies)
        (let ((first nil))
          (dolist (s body)
            (let* ((*ag-parts* 0) (sts (ag-statement s name width)) (want (rt-body (second s))) (got (rt-nodes sts))
                   (halves (and (= (length sts) 2) (amdgrv-wide-ok s)))
                   (bits (cond ((or (ag-below 1 (second s)) (equal (ag-name s) "GCN-SET-SCC")) 1)
                               ((and (= width 64) (not (amd-word-result-p name))) 64) (t 32))))
              (dotimes (r 14)
                (flet ((in (j) (if (= width 64)
                                   (logior (rt-value (+ (* r 5) j)) (ash (rt-value (+ (* r 3) (* 7 j) 2)) 32))
                                   (rt-value (+ (* r (+ 1 j)) (* j 5) (floor r 3))))))
                  (let ((row (list (in 0) (in 1) (in 2) (in 3) (logand r 1) (logand (ash r -1) 1) (in 4)
                                   (logand (rt-value (+ r 9)) #xFFFF) (rt-value (+ r 3)))))
                    (grv-reset)
                    (let* ((a (apply want row)) (v (apply got row))
                           (g (cond ((member :open v) :open) (halves (logior (first v) (ash (second v) 32))) (t (first v)))))
                      ;; AG-LDEXP is inexact of a subnormal
                      (unless (or first (eql g (if (= bits 1) (if (eql a 0) 0 1) (ldb (byte bits 0) a)))
                                  (and (string-equal name "v_ldexp_f32") (fsubnormal-p :f32 (first row))))
                        (setq first (list (ag-name s) row a g)))))))))
          (when first
            (incf bad)
            (format t "~(~A~) ~A of (~{~X~^ ~}): the body ~X, the nodes ~X~%" name (first first) (second first)
                    (third first) (fourth first)))))))
  (format t "~D bodies lowered: ~D differ; refused by name:~%~{~(~A~)~^ ~}~%" bodies bad
          (remove-duplicates (mapcar #'first (reverse *amdgrv-uncovered*)))))

;; [RDNA2ISA] 12.2: S_CMPK compares the register that SDST names. Through the encoding: s5 and SIMM16 0xffff, where the
;; first value compares true and the second false, each run with the other in s0; by the lane's nodes and by the walk
(let ((wrong 0))
  (loop for (name yes no) in '((isa.rdna::s_cmpk_eq_i32 #xFFFFFFFF 5) (isa.rdna::s_cmpk_lg_i32 5 #xFFFFFFFF)
                               (isa.rdna::s_cmpk_gt_i32 1 #x80000000) (isa.rdna::s_cmpk_ge_i32 #xFFFFFFFF #x80000000)
                               (isa.rdna::s_cmpk_lt_i32 #x80000000 1) (isa.rdna::s_cmpk_le_i32 #xFFFFFFFF 1)
                               (isa.rdna::s_cmpk_eq_u32 #xFFFF 5) (isa.rdna::s_cmpk_lg_u32 #xFFFFFFFF #xFFFF)
                               (isa.rdna::s_cmpk_gt_u32 #x80000000 1) (isa.rdna::s_cmpk_ge_u32 #xFFFF 1)
                               (isa.rdna::s_cmpk_lt_u32 1 #x80000000) (isa.rdna::s_cmpk_le_u32 #xFFFF #x80000000))
        for lo = (ldb (byte 32 0) (isa.rdna::rdna-encode name :sdst 5 :simm16 #xFFFF))
        do (loop for (s5 s0 want) in (list (list yes no 1) (list no yes 0)) do
             (let ((x (make-gcn-xl)) (w (make-gcn-walk)))
               (grv-reset)
               (setf (gx-isa x) +amd-gfx10+ (gx-lo x) lo (gx-hi x) 0 (gx-fmt x) (amd-afmt +amd-gfx10+ lo 0)
                     (aref *ag-sgpr* 5) (rt-c s5) (aref *ag-sgpr* 0) (rt-c s0))
               (setq *ag-scc* (ag-bconst (- 1 want)))
               (rdnagrv-lane x (amd-decode +amd-gfx10+ lo 0))
               (mem-write 32 #x1000 lo :le)
               (mem-write 32 #x1004 (isa.rdna::rdna-encode 'isa.rdna::s_endpgm :simm16 0) :le)
               (mem-write 32 #x1008 0 :le)
               (setf (gw-isa w) +amd-gfx10+ (gw-vary-from w) 16 (aref (gw-sgpr w) 5) s5 (aref (gw-sgpr w) 0) s0)
               (let ((walked (gcn-walk-program w #x1000)) (lane (rt-node *ag-scc*)))
                 (unless (and (= walked 1) (eql lane want) (= (gw-scc w) want))
                   (incf wrong)
                   (format t "~(~A~) s5 ~X, s0 ~X: SCC ~D, the lane ~A, the walk ~D (walked ~D)~%" name s5 s0 want lane
                           (gw-scc w) walked))))))
  (format t "s_cmpk by its encoding, 12 opcodes: ~D wrong~%" wrong))
