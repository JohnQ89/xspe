;;;; cost.lisp - Unified NVIDIA SASS (DocumentSASS) scheduling cost & pairwise latency queries.
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; Maps SASS instruction names (e.g. IADD3-RR, IMAD-WIDE-RR, UIADD3-RI, QMMA)
;;;; onto the scheduling classes, execution pipes, pipeline occupancies, and
;;;; pairwise dependency matrices of the active or requested nvsass cost model.

(in-package :isa.nvsass)

(eval-when (:compile-toplevel :load-toplevel :execute)

  (defparameter *nvsass-form-suffixes* '("-RR" "-RI" "-RC" "-IR" "-CR" "-UR" "-RU" "-U" "-IDX")
    "Operand-form suffixes stripped to obtain the canonical SASS mnemonic.")

  (defun nvsass-default-cost-model ()
    "Default DocumentSASS cost model symbol for the active nvsass model, or NIL."
    (model-prop (nvsass-model) :cost-model))

  (defun nvsass-mnemonic-base (op)
    "Canonical uppercase SASS mnemonic string for instruction symbol or string OP."
    (let* ((s (string-upcase (if (symbolp op) (symbol-name op) op)))
           (n (length s)))
      (dolist (suf *nvsass-form-suffixes*)
        (let ((sl (length suf)))
          (when (and (> n sl) (string= suf (subseq s (- n sl))))
            (setq s (subseq s 0 (- n sl)) n (length s))
            (return))))
      (cond
        ((or (string= s "IMAD-WIDE") (string= s "IMAD-HI")) "IMAD")
        ((or (string= s "UIMAD-WIDE") (string= s "UIMAD-HI")) "UIMAD")
        (t s))))

  (defun nvsass-op-sets-of (op &optional (model (nvsass-default-cost-model)))
    "List of scheduling op-set keywords in MODEL that contain OP's canonical mnemonic."
    (when model
      (let* ((m (find-cost-model model))
             (mnem (nvsass-mnemonic-base op))
             (op-sets (getf (costm-props m) :op-sets))
             (out nil))
        (dolist (entry op-sets (nreverse out))
          (when (member mnem (cdr entry) :test #'string=)
            (push (car entry) out))))))

  (defun nvsass-op-class (op &optional (model (nvsass-default-cost-model)))
    "Primary defcostmodel row class keyword for OP in MODEL (e.g. :fxu-ops, :imad-op, :udp-subset)."
    (when model
      (let ((m (find-cost-model model)))
        (dolist (cls (nvsass-op-sets-of op m))
          (when (and (not (member cls '(:mio-cbu-ops :all-ops :all-ops-without-cbu)))
                     (cost-class-entry m cls))
            (return-from nvsass-op-class cls)))
        (dolist (cls (nvsass-op-sets-of op m))
          (when (cost-class-entry m cls)
            (return-from nvsass-op-class cls)))
        nil)))

  (defun nvsass-op-pipe (op &optional (model (nvsass-default-cost-model)))
    "Hardware execution pipe keyword for OP in MODEL (e.g. :int-pipe, :fmalighter-pipe, :udp-pipe)."
    (when model
      (dolist (cls (nvsass-op-sets-of op model))
        (let* ((name (symbol-name cls))
               (len (length name)))
          (when (and (> len 5) (string= "-PIPE" (subseq name (- len 5))))
            (return-from nvsass-op-pipe cls))))
      nil))

  (defun nvsass-insn-cost (op &optional (model (nvsass-default-cost-model)))
    "-> (values cost-entry class) for SASS instruction OP under MODEL."
    (when model
      (let* ((m (find-cost-model model))
             (cls (nvsass-op-class op m)))
        (values (and cls (cost-class-entry m cls)) cls))))

  (defun nvsass-insn-cost-units (op &optional (model (nvsass-default-cost-model)))
    "Integer BURS cost units (round(1000*rtp) + round(lat)) for OP under MODEL, or NIL."
    (let ((entry (nvsass-insn-cost op model)))
      (and entry (cost-units entry))))

  (defun nvsass-pair-latency (producer consumer &key (table :true-gpr) (model (nvsass-default-cost-model)))
    "Pairwise scheduling latency in SM cycles from PRODUCER to CONSUMER in TABLE
     (:true-gpr, :output-gpr, :anti-gpr, :true-ugpr, :true-pred, :true-upred, ...).
     PRODUCER and CONSUMER may be instruction names/mnemonics or op-set keywords.
     Returns NIL if MODEL is NIL or no pairwise entry exists in TABLE."
    (when model
      (let* ((m (find-cost-model model))
             (mat (getf (costm-props m) table))
             (p-sets (if (keywordp producer) (list producer) (nvsass-op-sets-of producer m)))
             (c-sets (if (keywordp consumer) (list consumer) (nvsass-op-sets-of consumer m))))
        (dolist (ps p-sets)
          (let ((row (assoc ps mat)))
            (when row
              (dolist (cs c-sets)
                (let ((cell (assoc cs (cdr row))))
                  (when cell
                    (return-from nvsass-pair-latency (second cell))))))))
        nil)))

  (defun nvsass-pipeline-occupancy (op &optional (model (nvsass-default-cost-model)))
    "-> (values resource-keyword cycles) from MODEL's :pipeline-occupancy table for OP, or NIL."
    (when model
      (let* ((m (find-cost-model model))
             (occ (getf (costm-props m) :pipeline-occupancy))
             (sets (nvsass-op-sets-of op m))
             (primary (nvsass-op-class op m)))
        (when primary
          (let ((hit (assoc primary occ)))
            (when hit
              (return-from nvsass-pipeline-occupancy (values (second hit) (third hit))))))
        (dolist (cls sets)
          (unless (member cls '(:all-ops :all-ops-without-bar :all-ops-without-cbu :mio-cbu-ops))
            (let ((hit (assoc cls occ)))
              (when hit
                (return-from nvsass-pipeline-occupancy (values (second hit) (third hit)))))))
        (dolist (cls sets)
          (let ((hit (assoc cls occ)))
            (when hit
              (return-from nvsass-pipeline-occupancy (values (second hit) (third hit))))))
        nil)))

  (defun nvsass-grv-cost-sum (model &rest ops)
    "Sum DocumentSASS BURS cost units under MODEL for SASS instruction symbols OPS (default 2000 each)."
    (loop for op in ops
          sum (or (and model (nvsass-insn-cost-units op model)) 2000)))

  (defun nvsass-grv-leaf-cost (expr kind)
    "Cost of materialising constant leaf EXPR of KIND in grvnv.lisp (0 is +sass-rz+, non-zero u32 is MOV32I, bool is ISETP)."
    (if (integerp expr)
        (let ((model (nvsass-default-cost-model)))
          (case kind
            (:u32 (if (= expr 0) 0 (nvsass-grv-cost-sum model 'mov-ir)))
            (:u64 (nvsass-grv-cost-sum model 'mov-ir 'mov-ir))
            (:bool (nvsass-grv-cost-sum model 'isetp-rr))
            (t 0)))
        0))

  (defun nvsass-grv-leaf-key ()
    "Cache key for NVSASS-GRV-LEAF-COST under the active nvsass cost model."
    (let ((model (nvsass-default-cost-model)))
      (list :nvg-leaf model (nvsass-grv-cost-sum model 'mov-ir) (nvsass-grv-cost-sum model 'isetp-rr))))

  (defun nvsass-grv-kind-costs ()
    "Per-grv-kind direct cost alist for grvnv.lisp from the active DocumentSASS cost model."
    (let* ((m        (nvsass-default-cost-model))
           (c-iadd3  (nvsass-grv-cost-sum m 'iadd3-rr))
           (c-imad   (nvsass-grv-cost-sum m 'imad-rr))
           (c-lop3   (nvsass-grv-cost-sum m 'lop3-rr))
           (c-shf    (nvsass-grv-cost-sum m 'shf-rr))
           (c-popc   (nvsass-grv-cost-sum m 'popc-rr))
           (c-clz    (nvsass-grv-cost-sum m 'flo-rr 'isetp-ir 'mov-ir 'sel-rr))
           (c-sel    (nvsass-grv-cost-sum m 'sel-rr))
           (c-isetp  (nvsass-grv-cost-sum m 'isetp-rr))
           (c-plop3  (nvsass-grv-cost-sum m 'plop3))
           (c-movr   (nvsass-grv-cost-sum m 'mov-rr))
           (c-movi   (nvsass-grv-cost-sum m 'mov-ir))
           (c-fadd   (nvsass-grv-cost-sum m 'fadd-rr))
           (c-fmul   (nvsass-grv-cost-sum m 'fmul-rr))
           (c-ffma   (nvsass-grv-cost-sum m 'ffma-rr))
           (c-fmnmx  (nvsass-grv-cost-sum m 'fmnmx-rr))
           (c-fsetp  (nvsass-grv-cost-sum m 'fsetp-rr))
           (c-mufu   (nvsass-grv-cost-sum m 'mufu-rr))
           (c-frnd   (nvsass-grv-cost-sum m 'frnd-rr))
           (c-f2i    (nvsass-grv-cost-sum m 'f2i-rr))
           (c-i2f    (nvsass-grv-cost-sum m 'i2f-rr))
           (c-f2f    (nvsass-grv-cost-sum m 'f2f-rr))
           (c-dadd   (nvsass-grv-cost-sum m 'dadd-rr))
           (c-dmul   (nvsass-grv-cost-sum m 'dmul-rr))
           (c-dfma   (nvsass-grv-cost-sum m 'dfma-rr))
           (c-dsetp  (nvsass-grv-cost-sum m 'dsetp-rr))
           (c-frnd64 (nvsass-grv-cost-sum m 'frnd64-rr))
           (c-f2f64  (nvsass-grv-cost-sum m 'f2f64-rr))
           (c-f2i64  (nvsass-grv-cost-sum m 'f2i64-rr))
           (c-i2f64  (nvsass-grv-cost-sum m 'i2f64-rr)))
      (list
       (cons "add" c-iadd3) (cons "sub" c-iadd3) (cons "mul" c-imad)
       (cons "not" c-lop3) (cons "and" c-lop3) (cons "or" c-lop3) (cons "xor" c-lop3)
       (cons "shl" c-shf) (cons "shr" c-shf) (cons "asr" c-shf)
       (cons "popcnt" c-popc) (cons "clz" c-clz) (cons "select" c-sel)
       (cons "eq" c-isetp) (cons "ne" c-isetp) (cons "ult" c-isetp)
       (cons "ule" c-isetp) (cons "slt" c-isetp) (cons "sle" c-isetp)
       (cons "bnot" c-plop3) (cons "band" c-plop3) (cons "bor" c-plop3) (cons "bxor" c-plop3)
       (cons "zext64" (+ c-movr c-movi)) (cons "sext64" (+ c-movr c-movi c-shf))
       (cons "trunc64" c-movr) (cons "hi64" c-movr) (cons "pack64" (* 2 c-movr))
       (cons "add64" (* 2 c-iadd3)) (cons "sub64" (* 2 c-iadd3)) (cons "mul64" (* 4 c-imad))
       (cons "not64" (* 2 c-lop3)) (cons "and64" (* 2 c-lop3))
       (cons "or64" (* 2 c-lop3)) (cons "xor64" (* 2 c-lop3))
       (cons "shl64" (+ (* 2 c-shf) c-isetp (* 2 c-sel)))
       (cons "shr64" (+ (* 2 c-shf) c-isetp (* 2 c-sel)))
       (cons "asr64" (+ (* 2 c-shf) c-isetp (* 2 c-sel)))
       (cons "select64" (* 2 c-sel))
       (cons "eq64" (* 2 c-isetp)) (cons "ne64" (* 2 c-isetp)) (cons "ult64" (* 2 c-isetp))
       (cons "ule64" (* 2 c-isetp)) (cons "slt64" (* 2 c-isetp)) (cons "sle64" (* 2 c-isetp))
       (cons "fadd" c-fadd) (cons "fsub" c-fadd) (cons "fmul" c-fmul)
       (cons "fmad" c-ffma) (cons "ffma" c-ffma)
       (cons "fmin" c-fmnmx) (cons "fmax" c-fmnmx)
       (cons "fmin2" (+ c-fsetp c-sel)) (cons "fmax2" (+ c-fsetp c-sel))
       (cons "fcos" (+ c-movi c-fmul c-mufu)) (cons "fsin" (+ c-movi c-fmul c-mufu))
       (cons "fex2" c-mufu) (cons "flg2" c-mufu) (cons "frcp" c-mufu)
       (cons "frsq" c-mufu) (cons "fsqrt" c-mufu)
       (cons "fdiv" (+ c-mufu c-fmul)) (cons "fpow" (+ c-mufu c-fmul c-mufu))
       (cons "ffloor" c-frnd) (cons "ftrunc" c-frnd) (cons "fround" c-frnd)
       (cons "ffract" (+ c-frnd c-fadd))
       (cons "flt" c-fsetp) (cons "feq" c-fsetp) (cons "fle" c-fsetp) (cons "fne" c-fsetp)
       (cons "f2i" c-f2i) (cons "f2u" c-f2i) (cons "i2f" c-i2f) (cons "u2f" c-i2f)
       (cons "f2h" c-f2f) (cons "h2f" c-f2f) (cons "fquant16" (* 2 c-f2f))
       (cons "fadd64" c-dadd) (cons "fsub64" c-dadd) (cons "fmul64" c-dmul)
       (cons "fmad64" c-dfma) (cons "ffma64" c-dfma)
       (cons "ffloor64" c-frnd64) (cons "ftrunc64" c-frnd64) (cons "fround64" c-frnd64)
       (cons "flt64" c-dsetp) (cons "feq64" c-dsetp) (cons "fle64" c-dsetp) (cons "fne64" c-dsetp)
       (cons "f2d" c-f2f64) (cons "d2f" c-f2f64)
       (cons "i2d" c-i2f64) (cons "u2d" c-i2f64) (cons "d2i" c-f2i64) (cons "d2u" c-f2i64)
       (cons "i64-to-d" c-i2f64) (cons "u64-to-d" c-i2f64)
       (cons "d2i64" c-f2i64) (cons "d2u64" c-f2i64)
       (cons "i64-to-f" c-i2f64) (cons "u64-to-f" c-i2f64)
       (cons "f2i64" c-f2i64) (cons "f2u64" c-f2i64)))))
